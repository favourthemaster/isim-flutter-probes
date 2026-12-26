import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "isim.probe/bridge",
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "ping":
        let args = call.arguments as? [String: Any]
        let n = args?["n"] as? Int ?? 0
        NSLog("isim bridge probe: native ping #\(n)")
        result("pong-\(n)-\(UIDevice.current.systemName)-\(ProcessInfo.processInfo.processName)")
      case "echo":
        if let args = call.arguments as? [String: Any], let text = args["text"] as? String {
          result("native-echo:\(text)")
        } else {
          result(FlutterError(code: "bad_args", message: "echo needs text", details: nil))
        }
      case "triggerNativeEvent":
        let args = call.arguments as? [String: Any]
        let n = args?["n"] as? Int ?? 0
        channel.invokeMethod("nativeEvent", arguments: "swift-to-dart-\(n)") { reply in
          NSLog("isim bridge probe: nativeEvent reply \(String(describing: reply))")
        }
        result("queued-\(n)")
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
      channel.invokeMethod("nativeEvent", arguments: "swift-boot-event") { reply in
        NSLog("isim bridge probe: boot event reply \(String(describing: reply))")
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
