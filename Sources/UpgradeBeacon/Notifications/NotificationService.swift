import AppKit
import Combine
import UserNotifications

@MainActor
final class NotificationService: NSObject, ObservableObject {
    @Published private(set) var authorization: UNAuthorizationStatus = .notDetermined
    @Published private(set) var desired: Bool
    @Published private(set) var requesting = false
    @Published private(set) var errorMessage: String?

    private let key = "notificationsEnabled"
    private let defaults: UserDefaults
    private let readAuthorization: () async -> UNAuthorizationStatus
    private let askPermission: () async throws -> Bool
    private let deliver: (UNNotificationRequest) async throws -> Void

    init(defaults: UserDefaults = .standard,
         readAuthorization: @escaping () async -> UNAuthorizationStatus = {
             await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
         },
         askPermission: @escaping () async throws -> Bool = {
             try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert])
         },
         deliver: @escaping (UNNotificationRequest) async throws -> Void = {
             try await UNUserNotificationCenter.current().add($0)
         }) {
        self.defaults = defaults
        desired = defaults.object(forKey: key) as? Bool ?? true
        self.readAuthorization = readAuthorization
        self.askPermission = askPermission
        self.deliver = deliver
    }

    var enabled: Bool {
        desired && (authorization == .authorized || authorization == .provisional)
    }

    func refresh() async {
        authorization = await readAuthorization()
    }

    func setEnabled(_ enabled: Bool) async {
        desired = enabled
        defaults.set(enabled, forKey: key)
        await configure()
    }

    func configure() async {
        guard !requesting else { return }
        requesting = true
        defer { requesting = false }
        errorMessage = nil
        await refresh()
        guard desired, authorization == .notDetermined else { return }
        do {
            _ = try await askPermission()
            await refresh()
        } catch {
            errorMessage = "Couldn’t request notifications. \(error.localizedDescription)"
        }
    }

    func send(_ notification: ReleaseNotification) async {
        // A startup refresh can finish while the initial permission check is in flight.
        guard desired else { return }
        await refresh()
        guard enabled else { return }
        do {
            try await deliver(notification.request())
            errorMessage = nil
        } catch {
            errorMessage = "Couldn’t deliver a notification. \(error.localizedDescription)"
        }
    }
}

extension NotificationService: UNUserNotificationCenterDelegate {
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification,
                                            withCompletionHandler completion: @escaping @Sendable (UNNotificationPresentationOptions) -> Void) {
        completion([.banner, .list])
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            didReceive response: UNNotificationResponse,
                                            withCompletionHandler completion: @escaping @Sendable () -> Void) {
        guard response.actionIdentifier == UNNotificationDefaultActionIdentifier else {
            completion()
            return
        }
        let destination = ReleaseNotification.destination(for: response.notification.request.content)
        Task { @MainActor in
            NSWorkspace.shared.open(destination)
            completion()
        }
    }
}
