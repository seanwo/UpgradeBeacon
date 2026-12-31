import AppKit
import Testing
import UserNotifications
@testable import UpgradeBeacon

private let installed = Version("26.7")!
private let report = URL(string: "https://greenlightpush.com/releases/macos-27-0.html")!

private func release(_ verdict: Verdict, version: String = "27.0") -> Release {
    Release(version: Version(version)!, verdict: verdict, reportURL: report)
}

private func snapshot(_ rows: [Release]) -> ReleaseSnapshot {
    ReleaseSnapshot(releases: rows, etag: nil, checkedAt: Date())
}

private final class TestHistory {
    let suite = UUID().uuidString
    var defaults: UserDefaults { UserDefaults(suiteName: suite)! }

    deinit { defaults.removePersistentDomain(forName: suite) }

    func observe(_ verdict: Verdict, version: String = "27.0") -> ReleaseNotification? {
        let row = release(verdict, version: version)
        return VerdictHistory(defaults: defaults).observe(snapshot([row]), tracked: .candidate(row), installed: installed)
    }
}

@Test func firstCheckAndRepeatedApprovalsAreSilentAcrossRestarts() {
    let history = TestHistory()
    #expect(history.observe(.approved) == nil)
    #expect(history.observe(.approved) == nil)
    #expect(history.observe(.unknown) == nil)
    #expect(history.observe(.approved) == nil)
}

@Test func onlyApprovalAndGenuineReapprovalNotify() {
    let history = TestHistory()
    #expect(history.observe(.pending) == nil)
    #expect(history.observe(.approved) != nil)
    #expect(history.observe(.hold) == nil)
    #expect(history.observe(.hold) == nil)
    #expect(history.observe(.approved) != nil)
    #expect(history.observe(.pending) == nil)
    #expect(history.observe(.hold) == nil)
    #expect(history.observe(.approved) != nil)
    #expect(history.observe(.approved) == nil)
}

@Test func firstSeenApprovalAfterTimeAwayNotifiesOnce() {
    let history = TestHistory()
    #expect(history.observe(.approved) == nil)
    #expect(history.observe(.approved, version: "27.1") != nil)
    #expect(history.observe(.approved, version: "27.1") == nil)
    #expect(history.observe(.hold, version: "27.2") == nil)
    #expect(history.observe(.approved, version: "27.2") != nil)
}

@Test func changesToUntrackedRowDoNotReplayAfterSwitchOrMajorUpgrade() {
    let store = TestHistory()
    let history = VerdictHistory(defaults: store.defaults)
    let minorUpdate = release(.approved, version: "26.7.1")
    let majorUpgrade = release(.approved)
    let both = snapshot([majorUpgrade, minorUpdate])
    #expect(history.observe(snapshot([minorUpdate]), tracked: .candidate(minorUpdate), installed: installed) == nil)
    #expect(history.observe(both, tracked: .candidate(minorUpdate), installed: installed) == nil)
    #expect(history.observe(both, tracked: .candidate(majorUpgrade), installed: installed) == nil)
    #expect(history.observe(both, tracked: .upToDate(majorUpgrade), installed: majorUpgrade.version) == nil)
    #expect(history.observe(both, tracked: .unavailable, installed: installed) == nil)
}

@Test func notificationKeepsOriginalReportAndUsesNoSound() throws {
    let history = TestHistory()
    _ = history.observe(.pending)
    let approval = try #require(history.observe(.approved))
    let request = approval.request()
    #expect(request.content.title == "macOS 27.0 approved")
    #expect(request.content.body == "Greenlight now recommends this upgrade.")
    #expect(request.content.sound == nil)
    #expect(request.trigger == nil)
    _ = history.observe(.hold, version: "28.0")
    #expect(ReleaseNotification.destination(for: request.content) == report)
    let minorUpdate = try #require(history.observe(.approved, version: "26.7.1"))
    #expect(minorUpdate.body == "Greenlight now recommends this update.")
}

#if DEBUG
@MainActor @Test func testNotificationUsesNormalDeliveryAndRespectsPreferences() async throws {
    let store = TestHistory()
    var requests: [UNNotificationRequest] = []
    let service = NotificationService(defaults: store.defaults, readAuthorization: { .authorized },
                                      deliver: { requests.append($0) })
    let alert = ReleaseNotification(testReportURL: report)
    await service.send(alert)
    let request = try #require(requests.first)
    #expect(request.content.title == "Test Notification")
    #expect(ReleaseNotification.destination(for: request.content) == report)
    await service.setEnabled(false)
    await service.send(alert)
    #expect(requests.count == 1)
}
#endif

@Test func missingOrInvalidReportUsesGreenlightHome() {
    let content = UNMutableNotificationContent()
    let home = URL(string: "https://greenlightpush.com/")
    #expect(ReleaseNotification.destination(for: content) == home)
    content.userInfo = ["reportURL": "https://example.org/releases/test"]
    #expect(ReleaseNotification.destination(for: content) == home)
}

@MainActor @Test func permissionDenialAndReenablingNeverReplayAlerts() async throws {
    let history = TestHistory()
    var permission = UNAuthorizationStatus.notDetermined
    var prompts = 0
    var deliveries = 0
    let service = NotificationService(defaults: history.defaults, readAuthorization: { permission },
        askPermission: {
            prompts += 1
            permission = .denied
            return false
        }, deliver: { _ in deliveries += 1 })
    #expect(service.desired)
    await service.configure()
    await service.configure()
    #expect(prompts == 1)
    #expect(!service.enabled)
    _ = history.observe(.pending)
    let denied = try #require(history.observe(.approved))
    await service.send(denied)
    #expect(deliveries == 0)

    permission = .authorized
    await service.setEnabled(false)
    #expect(!NotificationService(defaults: history.defaults).desired)
    let muted = try #require(history.observe(.approved, version: "27.1"))
    await service.send(muted)
    await service.setEnabled(true)
    #expect(deliveries == 0)
    #expect(history.observe(.approved, version: "27.1") == nil)
    let next = try #require(history.observe(.approved, version: "27.2"))
    await service.send(next)
    #expect(deliveries == 1)
}

@MainActor @Test func reconnectOnlyAlertsForANewTrackedApproval() async {
    let store = TestHistory()
    let history = VerdictHistory(defaults: store.defaults)
    let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: folder) }
    var rows = [release(.pending)]
    let coordinator = RefreshCoordinator(cache: ReleaseCache(file: folder.appending(path: "cache.json")),
        preferences: TrackingPreferences(defaults: store.defaults), readVersion: { installed },
        fetch: { _ in snapshot(rows) })
    var alerts: [ReleaseNotification] = []
    coordinator.onSuccessfulCheck = { snapshot, status, version in
        if let alert = history.observe(snapshot, tracked: status, installed: version) {
            alerts.append(alert)
        }
    }

    await coordinator.refresh()?.value
    coordinator.networkChanged(connected: false)
    rows = [release(.approved)]
    await coordinator.refresh(.manual)?.value
    #expect(alerts.isEmpty)
    coordinator.networkChanged(connected: true)
    await coordinator.refresh()?.value
    #expect(alerts.count == 1)
    coordinator.majorUpgrades = false
    coordinator.majorUpgrades = true
    coordinator.networkChanged(connected: false)
    coordinator.networkChanged(connected: true)
    await coordinator.refresh()?.value
    #expect(alerts.count == 1)
    rows = [release(.hold)]
    await coordinator.refresh()?.value
    #expect(TrackedDisplay(coordinator).color == .systemRed)
    #expect(alerts.count == 1)
    rows = [release(.approved)]
    await coordinator.refresh()?.value
    #expect(TrackedDisplay(coordinator).color == .systemGreen)
    #expect(alerts.count == 2)
}
