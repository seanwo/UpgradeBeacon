import Foundation

enum Verdict: String, Codable {
    case approved, pending, hold, unknown
}

struct Release: Equatable, Codable {
    let version: Version
    let verdict: Verdict
    let reportURL: URL?
}
