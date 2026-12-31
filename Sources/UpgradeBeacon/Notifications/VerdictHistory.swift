import Foundation

struct VerdictHistory {
    private let defaults: UserDefaults
    private let key = "observedVerdicts.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Record every row, even when alerts are off, so switching scope cannot replay old news.
    func observe(_ snapshot: ReleaseSnapshot, tracked: ReleaseStatus, installed: Version) -> ReleaseNotification? {
        let previous = defaults.dictionary(forKey: key) as? [String: String]
        var observed = previous ?? [:]
        for release in snapshot.releases where release.verdict != .unknown {
            observed[release.version.description] = release.verdict.rawValue
        }
        if observed != previous { defaults.set(observed, forKey: key) }

        guard let previous, case .candidate(let release) = tracked,
              release.version > installed, release.verdict == .approved,
              previous[release.version.description] != Verdict.approved.rawValue else { return nil }
        return ReleaseNotification(approved: release, installed: installed)
    }
}
