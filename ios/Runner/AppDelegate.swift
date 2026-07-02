import Flutter
import UIKit

// Battery percentage is read here via UIDevice's native battery APIs and
// exposed to Dart over a MethodChannel — the task explicitly disallows
// third-party battery plugins, so this native integration is required
// rather than a stylistic choice.
@main
@objc class AppDelegate: FlutterAppDelegate {
  private let batteryChannelName = "com.locationtracker/battery"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let batteryChannel = FlutterMethodChannel(
        name: batteryChannelName,
        binaryMessenger: controller.binaryMessenger
      )

      batteryChannel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "getBatteryLevel":
          result(self?.getBatteryLevel() ?? -1)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func getBatteryLevel() -> Int {
    UIDevice.current.isBatteryMonitoringEnabled = true
    let level = UIDevice.current.batteryLevel
    if level < 0 {
      // Negative value means unknown — always the case on the iOS Simulator,
      // which has no real battery. A physical device returns the real value.
      return -1
    }
    return Int(level * 100)
  }
}
