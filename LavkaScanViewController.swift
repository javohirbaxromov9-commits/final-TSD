import UIKit
import AVFoundation

/// Full-screen camera barcode scanner (AVFoundation).
final class LavkaScanViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onResult: ((String) -> Void)?
    var onCancel: (() -> Void)?

    private let session = AVCaptureSession()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var device: AVCaptureDevice?
    private var finished = false

    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureSession()
        configureUI()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DispatchQueue.global(qos: .userInitiated).async { [session = self.session] in
            if !session.isRunning { session.startRunning() }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        setTorch(false)
        DispatchQueue.global(qos: .userInitiated).async { [session = self.session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    private func configureSession() {
        guard let dev = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: dev),
              session.canAddInput(input) else { return }
        device = dev
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        let wanted: [AVMetadataObject.ObjectType] = [
            .ean13, .ean8, .upce, .code128, .code39, .code93,
            .qr, .dataMatrix, .itf14, .interleaved2of5, .pdf417, .aztec
        ]
        output.metadataObjectTypes = wanted.filter { output.availableMetadataObjectTypes.contains($0) }

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = view.bounds
        view.layer.insertSublayer(layer, at: 0)
        previewLayer = layer

        do {
            try dev.lockForConfiguration()
            if dev.isFocusModeSupported(.continuousAutoFocus) {
                dev.focusMode = .continuousAutoFocus
            }
            dev.unlockForConfiguration()
        } catch {}
    }

    private func configureUI() {
        let frameView = UIView()
        frameView.translatesAutoresizingMaskIntoConstraints = false
        frameView.layer.borderColor = UIColor.white.cgColor
        frameView.layer.borderWidth = 2
        frameView.layer.cornerRadius = 12
        frameView.isUserInteractionEnabled = false
        view.addSubview(frameView)

        let hint = UILabel()
        hint.translatesAutoresizingMaskIntoConstraints = false
        hint.text = "Shtrix-kodni ramka ichiga joylashtiring"
        hint.textColor = .white
        hint.font = .systemFont(ofSize: 15, weight: .medium)
        hint.textAlignment = .center
        view.addSubview(hint)

        let close = UIButton(type: .system)
        close.translatesAutoresizingMaskIntoConstraints = false
        close.setTitle("✕ Yopish", for: .normal)
        close.setTitleColor(.white, for: .normal)
        close.titleLabel?.font = .boldSystemFont(ofSize: 17)
        close.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        close.layer.cornerRadius = 20
        close.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(close)

        var constraints: [NSLayoutConstraint] = [
            frameView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            frameView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            frameView.widthAnchor.constraint(equalToConstant: 290),
            frameView.heightAnchor.constraint(equalToConstant: 170),
            hint.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hint.topAnchor.constraint(equalTo: frameView.bottomAnchor, constant: 16),
            close.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            close.widthAnchor.constraint(equalToConstant: 110),
            close.heightAnchor.constraint(equalToConstant: 40)
        ]

        if device?.hasTorch == true {
            let torch = UIButton(type: .system)
            torch.translatesAutoresizingMaskIntoConstraints = false
            torch.setTitle("🔦 Chiroq", for: .normal)
            torch.setTitleColor(.white, for: .normal)
            torch.titleLabel?.font = .boldSystemFont(ofSize: 17)
            torch.backgroundColor = UIColor.black.withAlphaComponent(0.55)
            torch.layer.cornerRadius = 20
            torch.addTarget(self, action: #selector(torchTapped), for: .touchUpInside)
            view.addSubview(torch)
            constraints += [
                torch.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
                torch.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
                torch.widthAnchor.constraint(equalToConstant: 110),
                torch.heightAnchor.constraint(equalToConstant: 40)
            ]
        }
        NSLayoutConstraint.activate(constraints)
    }

    private func setTorch(_ on: Bool) {
        guard let d = device, d.hasTorch else { return }
        do {
            try d.lockForConfiguration()
            d.torchMode = on ? .on : .off
            d.unlockForConfiguration()
        } catch {}
    }

    @objc private func torchTapped() {
        guard let d = device else { return }
        setTorch(d.torchMode != .on)
    }

    @objc private func closeTapped() {
        guard !finished else { return }
        finished = true
        dismiss(animated: true) { [weak self] in self?.onCancel?() }
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput,
                        didOutput metadataObjects: [AVMetadataObject],
                        from connection: AVCaptureConnection) {
        guard !finished,
              let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = obj.stringValue, !value.isEmpty else { return }
        finished = true
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        dismiss(animated: true) { [weak self] in self?.onResult?(value) }
    }
}
