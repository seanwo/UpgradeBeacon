import Foundation
import Testing
@testable import UpgradeBeacon

@MainActor
private final class RefreshFixture {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    let suite = UUID().uuidString
    var installed = Version("26.7.5")!
    var attempts = 0
    var fail = false
    let result = ReleaseSnapshot(releases: [
        Release(version: Version("27.3.1")!, verdict: .approved, reportURL: nil),
        Release(version: Version("26.7.5")!, verdict: .approved, reportURL: nil)
    ], etag: "\"a\"", checkedAt: Date(timeIntervalSince1970: 1234567890))

    var cache: ReleaseCache { ReleaseCache(file: directory.appending(path: "snapshot.json")) }

    func makeCoordinator() -> RefreshCoordinator {
        RefreshCoordinator(cache: cache, preferences: TrackingPreferences(defaults: UserDefaults(suiteName: suite)!),
                           readVersion: { self.installed }) { _ in
            self.attempts += 1
            if self.fail { throw URLError(.timedOut) }
            return self.result
        }
    }

    func cleanUp() {
        UserDefaults.standard.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: directory)
    }
}

@MainActor @Test func startupFailureAndBackoffRecoverToHourly() async {
    let fixture = RefreshFixture()
    defer { fixture.cleanUp() }
    let coordinator = fixture.makeCoordinator()
    #expect(coordinator.snapshot == nil)
    #expect(coordinator.freshness == .checking)
    fixture.fail = true
    for seconds in [15, 30, 60, 300, 300] {
        await coordinator.refresh()?.value
        #expect(coordinator.nextDelay == .seconds(seconds))
        #expect(coordinator.freshness == .unavailable)
        #expect(coordinator.snapshot == nil)
    }
    fixture.fail = false
    await coordinator.refresh()?.value
    #expect(coordinator.freshness == .current)
    #expect(coordinator.nextDelay == .seconds(3600))
    fixture.fail = true
    await coordinator.refresh()?.value
    #expect(coordinator.nextDelay == .seconds(15))
    #expect(fixture.cache.load() == fixture.result)
}

@MainActor @Test func staleRestartAndOfflineSwitchKeepLastGoodSnapshot() async throws {
    let fixture = RefreshFixture()
    defer { fixture.cleanUp() }
    try fixture.cache.save(fixture.result)
    let coordinator = fixture.makeCoordinator()
    #expect(coordinator.freshness == .checking)
    #expect(TrackedDisplay(coordinator).color == nil)
    fixture.fail = true
    await coordinator.refresh()?.value
    #expect(coordinator.freshness == .unavailable)
    #expect(TrackedDisplay(coordinator).label == "Was approved")
    coordinator.majorUpgrades = false
    #expect(TrackedDisplay(coordinator).version == "26.7.5")
    #expect(TrackedDisplay(coordinator).color == nil)
    #expect(fixture.attempts == 1)
    fixture.installed = Version("27.3.1")!
    await coordinator.refresh(.manual)?.value
    #expect(coordinator.installed == fixture.installed)
    #expect(coordinator.majorUpgrades)
    #expect(coordinator.snapshot == fixture.result)
    #expect(fixture.cache.load() == fixture.result)
}

@MainActor @Test func manualRefreshCoalescesAndKeepsFreshVerdictUntilFailure() async {
    let fixture = RefreshFixture()
    defer { fixture.cleanUp() }
    let coordinator = fixture.makeCoordinator()
    await coordinator.refresh()?.value
    fixture.fail = true
    let request = coordinator.refresh()
    let manual = coordinator.refresh(.manual)
    #expect(request == manual)
    #expect(coordinator.active == .manual)
    #expect(coordinator.freshness == .current)
    #expect(TrackedDisplay(coordinator).label == "Approved")
    await request?.value
    #expect(coordinator.active == nil)
    #expect(coordinator.freshness == .unavailable)
    #expect(fixture.attempts == 2)
}

@MainActor @Test func lossCancelsLateSuccessAndReconnectDebounces() async {
    let fixture = RefreshFixture()
    defer { fixture.cleanUp() }
    let coordinator = fixture.makeCoordinator()
    coordinator.networkChanged(connected: true)
    #expect(coordinator.nextDelay == nil)
    let request = coordinator.refresh()
    coordinator.networkChanged(connected: false)
    await request?.value
    #expect(coordinator.snapshot == nil)
    #expect(coordinator.freshness == .unavailable)
    #expect(coordinator.nextDelay == nil)
    fixture.installed = Version("27.0")!
    #expect(coordinator.refresh(.manual) == nil)
    #expect(coordinator.installed == fixture.installed)
    coordinator.networkChanged(connected: true)
    coordinator.networkChanged(connected: true)
    #expect(coordinator.nextDelay == .seconds(2))
    coordinator.woke()
    coordinator.networkChanged(connected: true)
    #expect(coordinator.nextDelay == .seconds(10))
    await coordinator.refresh(.manual)?.value
    #expect(coordinator.nextDelay == .seconds(3600))
    #expect(coordinator.freshness == .current)
    coordinator.networkChanged(connected: false)
    #expect(coordinator.freshness == .unavailable)
    #expect(coordinator.snapshot == fixture.result)
}

@MainActor @Test func reconnectWaitsForCancelledTransportWithoutOverlapping() async throws {
    let fixture = RefreshFixture()
    defer { fixture.cleanUp() }
    var pending: CheckedContinuation<Void, Never>?
    let coordinator = RefreshCoordinator(
        cache: fixture.cache,
        preferences: TrackingPreferences(defaults: UserDefaults(suiteName: fixture.suite)!),
        fetch: { _ in
            fixture.attempts += 1
            if fixture.attempts == 1 {
                await withCheckedContinuation { pending = $0 }
            }
            return fixture.result
        }
    )

    let first = coordinator.refresh()
    for _ in 0..<100 where pending == nil { await Task.yield() }
    let transport = try #require(pending)
    coordinator.networkChanged(connected: false)
    coordinator.networkChanged(connected: true)
    try await Task.sleep(for: .milliseconds(2200))
    #expect(fixture.attempts == 1)
    #expect(coordinator.snapshot == nil)
    transport.resume()
    await first?.value
    for _ in 0..<100 where coordinator.freshness != .current {
        try await Task.sleep(for: .milliseconds(10))
    }
    #expect(fixture.attempts == 2)
    #expect(coordinator.freshness == .current)
    #expect(coordinator.nextDelay == .seconds(3600))
}
