import Foundation
import Security
import ServiceManagement
import Testing
@testable import UpgradeBeacon

@MainActor @Test func loginConsentIsOfferedOnceAndDecliningDoesNotRegister() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    var attempts = 0
    func service() -> LoginItemService {
        LoginItemService(defaults: defaults, readStatus: { .notRegistered }, register: { attempts += 1 })
    }
    service().offerOnce { _ in }
    service().offerOnce { _ in Issue.record("Repeated login prompt") }
    #expect(attempts == 0)
}

@MainActor @Test func loginSwitchReflectsApprovalAndExternalChanges() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    var status = SMAppService.Status.notRegistered
    let service = LoginItemService(defaults: defaults, readStatus: { status },
        register: { status = .requiresApproval }, unregister: { status = .notRegistered })
    var approve: (@MainActor () -> Void)?
    service.offerOnce { approve = $0 }
    #expect(service.status == .notRegistered)
    service.offerOnce { _ in Issue.record("Prompt already open") }
    let accept = try #require(approve)
    accept()
    #expect(service.status == .requiresApproval)
    status = .enabled
    service.refresh()
    #expect(service.status == .enabled)
    service.setEnabled(false)
    #expect(service.status == .notRegistered)
    service.offerOnce { $0() }
    #expect(service.status == .notRegistered)
}

@MainActor @Test func failedRegistrationDoesNotShowEnabled() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let service = LoginItemService(defaults: defaults, readStatus: { .notRegistered },
        register: { throw CocoaError(.fileWriteNoPermission) })
    service.setEnabled(true)
    #expect(service.status == .notRegistered)
    #expect(service.errorMessage != nil)
}

@MainActor @Test func firstRegistrationFromNotFoundRequiresConsent() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set(true, forKey: "loginItemConsentOffered")
    var status = SMAppService.Status.notFound
    var attempts = 0
    func service() -> LoginItemService {
        LoginItemService(defaults: defaults, readStatus: { status }, register: {
            attempts += 1
            status = .enabled
        }, unregister: { status = .notRegistered })
    }
    let login = service()
    #expect(login.canRegister)
    #expect(login.errorMessage == nil)
    login.offerOnce { _ in }
    service().offerOnce { _ in Issue.record("Repeated login prompt") }
    #expect(attempts == 0)
    login.setEnabled(true)
    #expect(attempts == 1)
    #expect(login.status == .enabled)
    login.setEnabled(false)
    #expect(login.status == .notRegistered)
}

@MainActor @Test func previousConsentDecisionIsRespected() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set(true, forKey: "loginItemConsentOffered")
    let service = LoginItemService(defaults: defaults, readStatus: { .notRegistered })
    service.offerOnce { _ in
        Issue.record("A previous decision must not be requested again")
    }
}

@MainActor @Test func cancelledAuthenticationIsSilentAndNeverRetried() throws {
    let cancellation = NSError(domain: NSOSStatusErrorDomain, code: Int(errAuthorizationCanceled))
    let wrapped = NSError(domain: "Test", code: 1, userInfo: [NSUnderlyingErrorKey: cancellation])
    let errors: [Error] = [CancellationError(), CocoaError(.userCancelled), cancellation, wrapped,
                           NSError(domain: NSOSStatusErrorDomain, code: Int(errSecUserCanceled))]
    for error in errors {
        let suite = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var attempts = 0
        let login = LoginItemService(defaults: defaults, readStatus: { .notFound }, register: {
            attempts += 1
            throw error
        })
        login.offerOnce { $0() }
        login.refresh()
        login.offerOnce { $0() }
        #expect(login.errorMessage == nil)
        #expect(login.status == .notFound)
        #expect(login.canRegister)
        #expect(attempts == 1)
    }
}
