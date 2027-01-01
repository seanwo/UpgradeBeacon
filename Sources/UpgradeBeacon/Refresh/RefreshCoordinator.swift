import Foundation
import Combine
import OSLog

@MainActor
final class RefreshCoordinator: ObservableObject {
    enum Freshness { case checking, current, unavailable }
    enum Trigger { case automatic, manual }

    var onSuccessfulCheck: ((ReleaseSnapshot, ReleaseStatus, Version) -> Void)?

    @Published private(set) var freshness: Freshness = .checking
    @Published private(set) var snapshot: ReleaseSnapshot?
    @Published private(set) var installed: Version
    @Published private(set) var active: Trigger?
    @Published var majorUpgrades: Bool {
        didSet { preferences.majorUpgrades = majorUpgrades }
    }

    private let cache: ReleaseCache
    private let preferences: TrackingPreferences
    private let readVersion: () -> Version
    private let fetch: (ReleaseSnapshot?) async throws -> ReleaseSnapshot
    private var connected: Bool?
    private var failures = 0
    private var request: Task<Void, Never>?
    private var timer: Task<Void, Never>?
    private var wakePending = false
    private(set) var nextDelay: Duration?

    init(cache: ReleaseCache = ReleaseCache(), preferences: TrackingPreferences = TrackingPreferences(),
         readVersion: @escaping () -> Version = { Version(ProcessInfo.processInfo.operatingSystemVersion) },
         fetch: @escaping (ReleaseSnapshot?) async throws -> ReleaseSnapshot = GreenlightClient().fetch) {
        self.cache = cache
        self.preferences = preferences
        self.readVersion = readVersion
        self.fetch = fetch
        installed = readVersion()
        snapshot = cache.load()
        majorUpgrades = preferences.majorUpgrades
    }

    var evaluation: ReleaseEvaluation {
        ReleaseEvaluator.evaluate(snapshot?.releases ?? [], installed: installed)
    }

    var tracked: ReleaseStatus {
        evaluation.tracked(majorUpgrades: majorUpgrades)
    }

    var shouldShowNoMajorUpgrade: Bool {
        majorUpgrades && freshness == .current && evaluation.majorUpgrade == nil
    }

    var shouldShowSoftwareUpdate: Bool {
        guard freshness == .current else { return false }
        let status = tracked
        if case .upToDate = status { return true }
        return status.approvedRelease(newerThan: installed) != nil
    }

    @discardableResult
    func refresh(_ trigger: Trigger = .automatic) -> Task<Void, Never>? {
        if let request {
            if trigger == .manual { active = .manual }
            return request
        }
        cancelTimer()
        installed = readVersion()
        preferences.observeInstalledVersion(installed)
        if majorUpgrades != preferences.majorUpgrades {
            majorUpgrades = preferences.majorUpgrades
        }
        guard connected != false else {
            freshness = .unavailable
            return nil
        }

        active = trigger
        request = Task { [weak self] in
            guard let self else { return }
            defer {
                active = nil
                request = nil
            }
            do {
                let result = try await fetch(snapshot)
                try Task.checkCancellation()
                accept(result)
            } catch {
                guard !Task.isCancelled else { return }
                freshness = .unavailable
                let retries = [15, 30, 60, 300]
                if timer == nil { schedule(.seconds(retries[failures])) }
                failures = min(failures + 1, retries.count - 1)
            }
        }
        return request
    }

    private func accept(_ result: ReleaseSnapshot) {
        snapshot = result
        freshness = .current
        failures = 0
        onSuccessfulCheck?(result, tracked, installed)
        do {
            try cache.save(result)
        } catch {
            Logger().error("Could not save the Greenlight cache: \(error.localizedDescription)")
        }
        if timer == nil { schedule(.seconds(3600)) }
    }

    func networkChanged(connected available: Bool) {
        let initial = connected == nil
        connected = available
        if !available {
            freshness = .unavailable
            request?.cancel()
            if !wakePending { cancelTimer() }
        } else if !initial && !wakePending {
            schedule(.seconds(2))
        }
    }

    func woke() {
        schedule(.seconds(10))
        wakePending = true
    }

    private func cancelTimer() {
        timer?.cancel()
        timer = nil
        nextDelay = nil
        wakePending = false
    }

    private func schedule(_ delay: Duration) {
        cancelTimer()
        nextDelay = delay
        timer = Task { [weak self] in
            do { try await Task.sleep(for: delay) } catch { return }
            // A cancelled transport can still be unwinding when connectivity returns.
            if let previous = self?.request, previous.isCancelled { await previous.value }
            guard !Task.isCancelled else { return }
            self?.timer = nil
            self?.nextDelay = nil
            self?.wakePending = false
            self?.refresh()
        }
    }

    deinit { timer?.cancel() }
}
