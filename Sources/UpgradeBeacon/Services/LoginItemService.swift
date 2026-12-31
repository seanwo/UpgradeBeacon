import AppKit
import Combine
import Security
import ServiceManagement

@MainActor
final class LoginItemService: ObservableObject {
    @Published private(set) var status: SMAppService.Status
    @Published private(set) var errorMessage: String?

    private let defaults: UserDefaults
    private let consentKey = "loginItemConsentHandled"
    private let readStatus: () -> SMAppService.Status
    private let register: () throws -> Void
    private let unregister: () throws -> Void

    init(defaults: UserDefaults = .standard,
         readStatus: @escaping () -> SMAppService.Status = { SMAppService.mainApp.status },
         register: @escaping () throws -> Void = { try SMAppService.mainApp.register() },
         unregister: @escaping () throws -> Void = { try SMAppService.mainApp.unregister() }) {
        self.defaults = defaults
        self.readStatus = readStatus
        self.register = register
        self.unregister = unregister
        status = readStatus()
    }

    func refresh() {
        let current = readStatus()
        if current != status { errorMessage = nil }
        status = current
    }

    var canRegister: Bool {
        // A never-registered main app can return notFound on macOS 27.
        status == .notRegistered || status == .notFound
    }

    func offerOnce(present: (@escaping @MainActor () -> Void) -> Void) {
        guard !defaults.bool(forKey: consentKey) else { return }
        defaults.set(true, forKey: consentKey)
        refresh()
        // The previous build recorded the offer even when notFound skipped the prompt.
        if defaults.bool(forKey: "loginItemConsentOffered") && status != .notFound { return }
        guard canRegister else { return }
        present { [weak self] in self?.setEnabled(true) }
    }

    func setEnabled(_ enabled: Bool) {
        defaults.set(true, forKey: consentKey)
        errorMessage = nil
        refresh()
        guard enabled ? canRegister : status == .enabled else { return }
        defer { refresh() }
        do {
            if enabled {
                try register()
            } else {
                try unregister()
            }
        } catch {
            guard !Self.isCancellation(error) else { return }
            errorMessage = "Couldn’t change the login item. \(error.localizedDescription)"
        }
    }

    private static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError || (error as? CocoaError)?.code == .userCancelled { return true }
        let failure = error as NSError
        if failure.domain == NSOSStatusErrorDomain,
           failure.code == Int(errAuthorizationCanceled) || failure.code == Int(errSecUserCanceled) {
            return true
        }
        return (failure.userInfo[NSUnderlyingErrorKey] as? Error).map(isCancellation) ?? false
    }
}
