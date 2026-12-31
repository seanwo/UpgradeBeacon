import SwiftUI

struct MainView: View {
    private static let majorUpgradesTitle = "Major Upgrades"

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
                PanelSwitch(title: "Track \(Self.majorUpgradesTitle)", isOn: $coordinator.majorUpgrades)
                refreshControls
            case .settings:
                SettingsView(preferences: preferences) { navigation.page = .about }
                    #if DEBUG
                    .environmentObject(coordinator)
                    #endif
            case .about:
                AboutView { navigation.page = .privacy }
            case .privacy:
                PrivacyView()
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
            Text(navigation.page.rawValue).font(.headline).accessibilityAddTraits(.isHeader)
            Spacer()
            if navigation.page == .releases {
                Button { navigation.page = .settings } label: {
                    Image(systemName: "gearshape").frame(width: 20, height: 20)
                }
                .accessibilityLabel("Settings")
                .help("Settings")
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
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                let manual = coordinator.active == .manual
                Button(manual ? "Checking…" : "Refresh now") { coordinator.refresh(.manual) }
                    .disabled(coordinator.active != nil)
                if manual { ProgressView() }
            }
            Group {
                if let date = coordinator.snapshot?.checkedAt {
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

struct PanelSwitch: View {
    let title: String
    @Binding var isOn: Bool

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Toggle(title, isOn: $isOn).labelsHidden()
        }
        .accessibilityElement(children: .combine)
    }
}

enum PanelPage: String {
    case releases = "UpgradeBeacon"
    case settings = "Settings"
    case about = "About"
    case privacy = "Privacy"

    var previous: Self? {
        switch self {
        case .releases: nil
        case .settings: .releases
        case .about: .settings
        case .privacy: .about
        }
    }
}

@MainActor
final class PanelNavigation: ObservableObject {
    @Published var page: PanelPage = .releases
}
