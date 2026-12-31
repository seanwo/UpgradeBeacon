enum ReleaseStatus: Equatable {
    case unavailable
    case upToDate(Release)
    case candidate(Release)

    func approvedRelease(newerThan installed: Version) -> Release? {
        guard case .candidate(let release) = self, release.version > installed,
              release.verdict == .approved else { return nil }
        return release
    }
}

struct ReleaseEvaluation {
    let majorUpgrade: ReleaseStatus?
    let minorUpdate: ReleaseStatus

    func tracksMajorUpgrade(majorUpgrades: Bool) -> Bool {
        majorUpgrades && majorUpgrade != nil
    }

    func tracked(majorUpgrades: Bool) -> ReleaseStatus {
        tracksMajorUpgrade(majorUpgrades: majorUpgrades) ? (majorUpgrade ?? minorUpdate) : minorUpdate
    }
}

enum ReleaseEvaluator {
    static func evaluate(_ releases: [Release], installed: Version) -> ReleaseEvaluation {
        let majorUpgrade = releases.filter { $0.version.major > installed.major }
            .max { $0.version < $1.version }
        let minorUpdate = releases.filter { $0.version.major == installed.major }
            .max { $0.version < $1.version }

        func status(_ release: Release) -> ReleaseStatus {
            guard release.version >= installed, release.verdict != .unknown else { return .unavailable }
            return release.version == installed ? .upToDate(release) : .candidate(release)
        }

        return ReleaseEvaluation(majorUpgrade: majorUpgrade.map(status), minorUpdate: minorUpdate.map(status) ?? .unavailable)
    }
}
