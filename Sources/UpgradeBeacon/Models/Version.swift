import Foundation

struct Version: Comparable, Hashable, Codable, CustomStringConvertible {
    let major: Int
    let minor: Int
    let patch: Int

    init(_ version: OperatingSystemVersion) {
        major = version.majorVersion
        minor = version.minorVersion
        patch = version.patchVersion
    }

    init?(_ text: String) {
        guard let parts = text.wholeMatch(of: /([0-9]+)\.([0-9]+)(?:\.([0-9]+))?/),
              let major = Int(parts.1), major > 0,
              let minor = Int(parts.2),
              let patch = Int(parts.3 ?? "0") else { return nil }

        self.major = major
        self.minor = minor
        self.patch = patch
    }

    static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
    }

    var description: String {
        patch == 0 ? "\(major).\(minor)" : "\(major).\(minor).\(patch)"
    }
}
