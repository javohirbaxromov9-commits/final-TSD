import Foundation
import UIKit
import Capacitor

/// iOS replacement for the Android `scanner` plugin (jsName "scanner").
///
/// On Android this plugin talks to rugged handhelds (Zebra DataWedge,
/// Honeywell) through broadcast intents. iPhones have no such hardware, so
/// the plugin always reports the "soft" (camera) mode. The web app then
/// scans via the standard BarcodeScanner (ML Kit) plugin by itself.
@objc(ScannerPlugin)
public class ScannerPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "ScannerPlugin"
    public let jsName = "scanner"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "device_id", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "info", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "stop", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "barcode", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "version", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getBarcodeDebug", returnType: CAPPluginReturnPromise)
    ]

    private func machineIdentifier() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)
        return mirror.children.reduce("") { acc, element in
            guard let value = element.value as? Int8, value != 0 else { return acc }
            return acc + String(UnicodeScalar(UInt8(value)))
        }
    }

    @objc func device_id(_ call: CAPPluginCall) {
        call.resolve(["device_id": UIDevice.current.identifierForVendor?.uuidString ?? ""])
    }

    @objc func info(_ call: CAPPluginCall) {
        call.resolve([
            "model": machineIdentifier(),
            "brand": "Apple",
            "cpu": "arm64",
            // Android reports the WebView package here; there is no iOS equivalent.
            "webViewName": "unknown"
        ])
    }

    @objc func start(_ call: CAPPluginCall) {
        // No hardware scanner on iOS -> camera ("soft") mode.
        call.resolve(["message": "", "mode": "soft"])
    }

    @objc func stop(_ call: CAPPluginCall) {
        call.resolve(["message": ""])
    }

    @objc func barcode(_ call: CAPPluginCall) {
        // Only used by the web app in "hardware" mode, which never happens on iOS.
        call.reject("Hardware scanner is not available on iOS")
    }

    @objc func version(_ call: CAPPluginCall) {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        call.resolve(["version": v])
    }

    @objc func getBarcodeDebug(_ call: CAPPluginCall) {
        call.resolve(["message": "", "status": "OK"])
    }
}
