import UIKit
import Capacitor
import AVFoundation
import WebKit

/// Adds a floating camera button on top of the web app. Tapping it opens the
/// camera scanner; the scanned code is typed into the focused input field of
/// the page (or the first visible input) and, optionally, Enter is sent.
@objc(CameraButtonPlugin)
public class CameraButtonPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "CameraButtonPlugin"
    public let jsName = "CameraButton"
    public let pluginMethods: [CAPPluginMethod] = []

    /// true  -> after inserting the code, an Enter key is sent (like a hardware scanner does)
    /// false -> the code is only inserted into the input
    private static let sendEnterAfterScan = true

    private var button: UIButton?
    private var attempts = 0

    override public func load() {
        scheduleInstall()
    }

    private func scheduleInstall() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.installButton()
        }
    }

    private func installButton() {
        guard button == nil else { return }
        guard let webView = bridge?.webView, webView.window != nil else {
            attempts += 1
            if attempts < 40 { scheduleInstall() }
            return
        }
        let size: CGFloat = 60
        let insets = webView.safeAreaInsets
        let b = UIButton(type: .system)
        b.frame = CGRect(
            x: webView.bounds.width - size - 16 - insets.right,
            y: webView.bounds.height - size - 100 - insets.bottom,
            width: size, height: size)
        b.autoresizingMask = [.flexibleLeftMargin, .flexibleTopMargin]
        b.backgroundColor = UIColor(red: 0.98, green: 0.80, blue: 0.10, alpha: 1)
        b.tintColor = .black
        b.layer.cornerRadius = size / 2
        b.layer.shadowColor = UIColor.black.cgColor
        b.layer.shadowOpacity = 0.3
        b.layer.shadowRadius = 6
        b.layer.shadowOffset = CGSize(width: 0, height: 3)
        let cfg = UIImage.SymbolConfiguration(pointSize: 26, weight: .semibold)
        let icon = UIImage(systemName: "barcode.viewfinder", withConfiguration: cfg)
            ?? UIImage(systemName: "camera.fill", withConfiguration: cfg)
        b.setImage(icon, for: .normal)
        b.accessibilityLabel = "Kamera skaneri"
        b.addTarget(self, action: #selector(scanTapped), for: .touchUpInside)
        b.addGestureRecognizer(UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:))))
        webView.addSubview(b)
        button = b
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        guard let b = button, let parent = b.superview else { return }
        let t = g.translation(in: parent)
        var c = CGPoint(x: b.center.x + t.x, y: b.center.y + t.y)
        c.x = min(max(c.x, 30), parent.bounds.width - 30)
        c.y = min(max(c.y, 30), parent.bounds.height - 30)
        b.center = c
        g.setTranslation(.zero, in: parent)
    }

    @objc private func scanTapped() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            presentScanner()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted { self.presentScanner() } else { self.showPermissionAlert() }
                }
            }
        default:
            showPermissionAlert()
        }
    }

    private func presentScanner() {
        guard let host = bridge?.viewController, host.presentedViewController == nil else { return }
        let vc = LavkaScanViewController()
        vc.modalPresentationStyle = .fullScreen
        vc.onResult = { [weak self] code in self?.deliver(code) }
        host.present(vc, animated: true)
    }

    private func showPermissionAlert() {
        let alert = UIAlertController(
            title: "Kameraga ruxsat kerak",
            message: "Sozlamalar → Picker A → Kamera ni yoqing.",
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Sozlamalar", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        alert.addAction(UIAlertAction(title: "Bekor qilish", style: .cancel))
        bridge?.viewController?.present(alert, animated: true)
    }

    private func deliver(_ code: String) {
        notifyListeners("barcodeScanned", data: ["barcode": code])
        guard let data = try? JSONSerialization.data(withJSONObject: [code], options: []),
              let arr = String(data: data, encoding: .utf8) else { return }
        let enter = CameraButtonPlugin.sendEnterAfterScan ? "true" : "false"
        let js = """
        (function (code, sendEnter) {
          try {
            window.dispatchEvent(new CustomEvent('nativeBarcode', { detail: code }));
            var isText = function (el) {
              if (!el || el.disabled || el.readOnly) return false;
              if (el.tagName === 'TEXTAREA') return true;
              if (el.tagName !== 'INPUT') return false;
              var t = (el.type || 'text').toLowerCase();
              return ['text', 'search', 'tel', 'number', 'url', 'email', 'password', ''].indexOf(t) !== -1;
            };
            var el = document.activeElement;
            if (!isText(el)) {
              el = null;
              var list = document.querySelectorAll('input, textarea');
              for (var i = 0; i < list.length; i++) {
                if (isText(list[i]) && list[i].offsetParent !== null) { el = list[i]; break; }
              }
            }
            if (!el) return;
            var proto = el.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
            Object.getOwnPropertyDescriptor(proto, 'value').set.call(el, code);
            el.dispatchEvent(new Event('input', { bubbles: true }));
            el.dispatchEvent(new Event('change', { bubbles: true }));
            if (sendEnter) {
              ['keydown', 'keypress', 'keyup'].forEach(function (type) {
                el.dispatchEvent(new KeyboardEvent(type, { key: 'Enter', code: 'Enter', keyCode: 13, which: 13, bubbles: true }));
              });
            }
          } catch (e) { console.log('nativeBarcode error', e); }
        })(\(arr)[0], \(enter));
        """
        DispatchQueue.main.async {
            self.bridge?.webView?.evaluateJavaScript(js, completionHandler: nil)
        }
    }
}
