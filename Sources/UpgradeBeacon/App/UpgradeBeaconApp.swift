import AppKit

@main
@MainActor
final class UpgradeBeaconApp: NSObject, NSApplicationDelegate {
    private let coordinator = RefreshCoordinator()
    private let connectivity = ConnectivityMonitor()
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

    func applicationDidFinishLaunching(_ notification: Notification) {
        menuBar = MenuBarController(coordinator: coordinator)
        connectivity.start(coordinator)
        coordinator.refresh()
    }
}
