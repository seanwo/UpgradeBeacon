enum ReleaseStatus: Equatable {
    case unavailable
    case upToDate(Release)
    case candidate(Release)
}

struct ReleaseEvaluation {
    let major: ReleaseStatus?
    let dot: ReleaseStatus

    func tracksMajor(majorUpgrades: Bool) -> Bool {
        majorUpgrades && major != nil
    }

    func tracked(majorUpgrades: Bool) -> ReleaseStatus {
        tracksMajor(majorUpgrades: majorUpgrades) ? (major ?? dot) : dot
    }
}

enum ReleaseEvaluator {
    static func evaluate(_ releases: [Release], installed: Version) -> ReleaseEvaluation {
        let major = releases.filter { $0.version.major > installed.major }
            .max { $0.version < $1.version }
        let dot = releases.filter { $0.version.major == installed.major }
            .max { $0.version < $1.version }

        func status(_ release: Release) -> ReleaseStatus {
            guard release.version >= installed, release.verdict != .unknown else { return .unavailable }
            return release.version == installed ? .upToDate(release) : .candidate(release)
        }

        return ReleaseEvaluation(major: major.map(status), dot: dot.map(status) ?? .unavailable)
    }
}
