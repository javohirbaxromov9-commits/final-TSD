import Foundation
import Capacitor

/// iOS stub for the Android `Installer` plugin (jsName "Installer").
/// Android uses it to download and install a new APK. iOS apps cannot
/// self-update; updates ship via TestFlight / App Store / MDM instead.
@objc(InstallerPlugin)
public class InstallerPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "InstallerPlugin"
    public let jsName = "Installer"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "install", returnType: CAPPluginReturnPromise)
    ]

    @objc func install(_ call: CAPPluginCall) {
        call.unavailable("Self-update is not supported on iOS. Update via TestFlight/App Store.")
    }
}
