import Flutter
import UIKit
import FamilyControls
import DeviceActivity
import ManagedSettings

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let store = ManagedSettingsStore(named: ManagedSettingsStore.Name("probe"))
  private let activity = DeviceActivityName("isim.probe")
  private var selection = FamilyActivitySelection()

  private func authString(_ status: AuthorizationStatus) -> String {
    switch status {
    case .notDetermined: return "notDetermined"
    case .denied: return "denied"
    case .approved: return "approved"
    @unknown default: return "other"
    }
  }

  private func status() -> [String: Any] {
    let center = DeviceActivityCenter()
    let shields = store.shield.applications?.count ?? 0
    return [
      "authorization": authString(AuthorizationCenter.shared.authorizationStatus),
      "shieldCount": shields,
      "activity": center.activities.contains(activity) ? activity.rawValue : "none",
      "monitored": center.activities.map { $0.rawValue },
    ]
  }

  private func applySettings() throws -> [String: Any] {
    let app = Application(bundleIdentifier: "com.apple.Preferences")
    guard let token = app.token else {
      throw NSError(domain: "isim.probe", code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "no Screen Time token for Preferences"])
    }
    store.shield.applications = Set([token])
    let center = DeviceActivityCenter()
    if center.activities.contains(activity) {
      center.stopMonitoring([activity])
    }
    let now = Date()
    let cal = Calendar.current
    let start = cal.dateComponents([.hour, .minute, .second], from: now.addingTimeInterval(60))
    let end = cal.dateComponents([.hour, .minute, .second], from: now.addingTimeInterval(3 * 3600))
    let schedule = DeviceActivitySchedule(intervalStart: start, intervalEnd: end, repeats: false)
    let event = DeviceActivityEvent(applications: Set([token]), threshold: DateComponents(minute: 1))
    try center.startMonitoring(activity, during: schedule,
                               events: [DeviceActivityEvent.Name("usage-1m"): event])
    NSLog("isim screentime probe: applied shield=%d activity=%@", store.shield.applications?.count ?? 0, activity.rawValue)
    return status()
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(
      name: "isim.probe/screentime",
      binaryMessenger: controller.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      switch call.method {
      case "status":
        result(self.status())
      case "requestAuthorization":
        Task { @MainActor in
          do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            result(self.status())
          } catch {
            result(FlutterError(code: "authorization_failed",
                                message: "\(error)",
                                details: nil))
          }
        }
      case "apply":
        do {
          result(try self.applySettings())
        } catch {
          result(FlutterError(code: "apply_failed", message: "\(error)", details: nil))
        }
      case "clear":
        self.store.clearAllSettings()
        DeviceActivityCenter().stopMonitoring([self.activity])
        result(self.status())
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
