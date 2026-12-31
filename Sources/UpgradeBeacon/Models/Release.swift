import Foundation

enum Verdict {
    case approved, pending, hold, unknown
}

struct Release: Equatable {
    let version: Version
    let verdict: Verdict
    let reportURL: URL?
}
