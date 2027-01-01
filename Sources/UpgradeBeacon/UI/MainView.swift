import SwiftUI

struct MainView: View {
    private static let majorUpgradesTitle = "Major Upgrades"

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject var coordinator: RefreshCoordinator
    let preferences: MenuBarPreferences
    @ObservedObject var navigation: PanelNavigation
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            switch navigation.page {
            case .releases:
                releases
                Divider()
                VStack(alignment: .leading, spacing: 5) {
                    PanelSwitch(title: "Track \(Self.majorUpgradesTitle)",
                                explanation: "Track minor updates until a newer major version of macOS appears. Turn this off to keep tracking only minor updates.",
                                isOn: $coordinator.majorUpgrades)
                    if coordinator.shouldShowNoMajorUpgrade {
                        Text("No newer major version available.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Divider()
                refreshControls
            case .settings:
                SettingsView(preferences: preferences, showPage: { navigation.page = $0 })
            #if DEBUG
            case .debug:
                DebugView(reportURL: TrackedDisplay(coordinator).release?.reportURL)
            #endif
            case .about:
                AboutView()
            }
        }
        .toggleStyle(.switch)
        .controlSize(.small)
        .padding(16)
        .frame(width: 320, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .onExitCommand(perform: close)
    }

    private var header: some View {
        HStack {
            if let previous = navigation.page.previous {
                Button { navigation.page = previous } label: {
                    Image(systemName: "chevron.left").frame(width: 18, height: 20)
                }
                .accessibilityLabel("Back to \(previous.rawValue)")
                .help("Back")
            }
            if navigation.page == .releases {
                ProductLogo(size: 24)
            }
            Text(navigation.page.rawValue).font(.headline).accessibilityAddTraits(.isHeader)
            Spacer()
            if navigation.page == .releases {
                if coordinator.shouldShowSoftwareUpdate {
                    SoftwareUpdateButton(close: close)
                }
                Button { navigation.page = .settings } label: {
                    Image(systemName: "gearshape").frame(width: 20, height: 20)
                }
                .accessibilityLabel("UpgradeBeacon Settings")
                .help("UpgradeBeacon Settings")
            }
        }
        .buttonStyle(.plain)
        .font(.system(size: 15))
    }

    @ViewBuilder private var releases: some View {
        HStack {
            Text("Installed")
            Spacer()
            Text(coordinator.installed.description).monospacedDigit()
        }
        .accessibilityElement(children: .combine)
        switch coordinator.freshness {
        case .checking: Text("Checking Greenlight…")
        case .unavailable: Text("Unable to reach Greenlight")
        case .current: EmptyView()
        }
        if coordinator.snapshot != nil {
            if coordinator.freshness != .current {
                Text("Last known releases").font(.caption).foregroundStyle(.secondary)
            }
            let evaluation = coordinator.evaluation
            let tracksMajorUpgrade = evaluation.tracksMajorUpgrade(majorUpgrades: coordinator.majorUpgrades)
            VStack(spacing: 2) {
                if let majorUpgrade = evaluation.majorUpgrade {
                    row(Self.majorUpgradesTitle, majorUpgrade, tracking: tracksMajorUpgrade)
                }
                row("Minor Updates", evaluation.minorUpdate, tracking: !tracksMajorUpgrade)
            }
            .padding(.horizontal, -6)
        } else if coordinator.freshness == .unavailable {
            Text("Release data unavailable").foregroundStyle(.secondary)
        }
    }

    private func row(_ title: String, _ status: ReleaseStatus, tracking: Bool) -> some View {
        ReleaseRow(title: title, display: TrackedDisplay(status, freshness: coordinator.freshness),
                   tracking: tracking, close: close)
    }

    private var refreshControls: some View {
        let checking = coordinator.active != nil
        let spinning = checking && !reduceMotion
        return HStack(spacing: 6) {
            Button {
                coordinator.refresh(.manual)
            } label: {
                TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !spinning)) { context in
                    let turn = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1)
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 14))
                        .rotationEffect(.degrees(spinning ? turn * 360 : 0))
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
            }
            .buttonStyle(.plain)
            .disabled(checking)
            .accessibilityLabel("Refresh Greenlight")
            .help("Refresh Greenlight")
            Group {
                if coordinator.active == .manual {
                    Text("Checking…")
                } else if let date = coordinator.snapshot?.checkedAt {
                    Text("Last checked \(date, style: .relative) ago")
                } else {
                    Text("Not yet successfully checked")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }
}

enum PanelPage: String {
    case releases = "UpgradeBeacon"
    case settings = "Settings"
    case about = "About"
    #if DEBUG
    case debug = "Debug"
    #endif

    var previous: Self? {
        switch self {
        case .releases: nil
        case .settings: .releases
        case .about: .settings
        #if DEBUG
        case .debug: .settings
        #endif
        }
    }
}

@MainActor
final class PanelNavigation: ObservableObject {
    @Published var page: PanelPage = .releases
}
