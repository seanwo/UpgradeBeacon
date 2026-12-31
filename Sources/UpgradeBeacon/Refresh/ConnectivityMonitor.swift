import AppKit
import Network

@MainActor
final class ConnectivityMonitor: NSObject {
    private let monitor = NWPathMonitor()
    private weak var coordinator: RefreshCoordinator?

    func start(_ coordinator: RefreshCoordinator) {
        self.coordinator = coordinator
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil
        )
        monitor.pathUpdateHandler = { [weak coordinator] path in
            let connected = path.status != .unsatisfied
            Task { @MainActor in coordinator?.networkChanged(connected: connected) }
        }
        monitor.start(queue: DispatchQueue(label: "UpgradeBeacon.Network"))
    }

    @objc private func didWake() {
        coordinator?.woke()
    }

    deinit { monitor.cancel() }
}
