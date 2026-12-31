import AppKit
import UserNotifications

@main
@MainActor
final class UpgradeBeaconApp: NSObject, NSApplicationDelegate {
    private let coordinator = RefreshCoordinator()
    private let connectivity = ConnectivityMonitor()
    private let notifications = NotificationService()
    private let login = LoginItemService()
    private let loginPrompt = LoginItemPrompt()
    private let history = VerdictHistory()
    private var menuBar: MenuBarController?

    static func main() throws {
        let identifier = Bundle.main.bundleIdentifier ?? "com.seanwolabs.UpgradeBeacon"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(identifier + ".lock")
        guard let lock = try InstanceLock(at: url) else { return }

        let app = NSApplication.shared
        let delegate = UpgradeBeaconApp()
        app.setActivationPolicy(.accessory)
        app.delegate = delegate
        withExtendedLifetime((lock, delegate)) { app.run() }
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        UNUserNotificationCenter.current().delegate = notifications
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        menuBar = MenuBarController(coordinator: coordinator, notifications: notifications, login: login)
        coordinator.onSuccessfulCheck = { [history, notifications] snapshot, tracked, installed in
            if let alert = history.observe(snapshot, tracked: tracked, installed: installed) {
                Task { await notifications.send(alert) }
            }
        }
        connectivity.start(coordinator)
        coordinator.refresh()
        Task {
            await notifications.configure()
            login.offerOnce(present: loginPrompt.show)
        }
    }
}
