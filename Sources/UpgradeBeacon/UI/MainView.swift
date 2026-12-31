import SwiftUI

struct MainView: View {
    @ObservedObject var coordinator: RefreshCoordinator
    let close: () -> Void

    var body: some View {
        let display = TrackedDisplay(coordinator)
        VStack(alignment: .leading, spacing: 10) {
            Text("UpgradeBeacon").font(.headline)
            LabeledContent("Installed", value: coordinator.installed.description)
            switch coordinator.freshness {
            case .checking: Text("Checking Greenlight…")
            case .unavailable: Text("Unable to reach Greenlight")
            case .current: EmptyView()
            }
            if display.release != nil {
                if coordinator.freshness != .current {
                    Text("Last known releases").font(.caption).foregroundStyle(.secondary)
                }
                HStack {
                    Image(systemName: display.color == nil ? "circle" : "circle.fill")
                        .foregroundStyle(Color(nsColor: display.color ?? .secondaryLabelColor))
                        .accessibilityHidden(true)
                    Text(display.version)
                    Spacer()
                    Text(display.label)
                }
                if let url = display.release?.reportURL {
                    Button("Report ↗") {
                        if NSWorkspace.shared.open(url) { close() }
                    }
                    .buttonStyle(.link)
                    .help("View Greenlight report")
                }
            } else if coordinator.freshness != .checking {
                Text(display.label).foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                let manual = coordinator.active == .manual
                Button(manual ? "Checking…" : "Refresh now") { coordinator.refresh(.manual) }
                    .disabled(coordinator.active != nil)
                if manual { ProgressView().controlSize(.small) }
                Spacer()
                Button("Quit UpgradeBeacon") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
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
        .padding()
        .frame(width: 320, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
