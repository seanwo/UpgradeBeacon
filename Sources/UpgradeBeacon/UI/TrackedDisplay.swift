import AppKit

struct TrackedDisplay {
    let release: Release?
    let label: String
    let color: NSColor?

    @MainActor
    init(_ coordinator: RefreshCoordinator) {
        let current = coordinator.freshness == .current
        switch coordinator.tracked {
        case .unavailable:
            release = nil
            label = "Release data unavailable"
            color = nil
        case .upToDate(let row):
            release = row
            label = current ? "Up to date" : "Was up to date"
            color = current ? .systemGray : nil
        case .candidate(let row):
            release = row
            switch row.verdict {
            case .approved:
                label = current ? "Approved" : "Was approved"
                color = current ? .systemGreen : nil
            case .hold:
                label = current ? "Not recommended" : "Was not recommended"
                color = current ? .systemRed : nil
            case .pending:
                label = current ? "Pending" : "Was pending"
                color = current ? .systemYellow : nil
            case .unknown:
                label = "Release data unavailable"
                color = nil
            }
        }
    }

    var version: String { release?.version.description ?? "—" }
}
