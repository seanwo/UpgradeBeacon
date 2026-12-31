import SwiftUI

struct SettingsView: View {
    @ObservedObject var preferences: MenuBarPreferences
    let showAbout: () -> Void

    var body: some View {
        ForEach(["Notifications", "Launch at login"], id: \.self) { title in
            HStack {
                Text(title)
                Spacer()
                Text("Not yet available").font(.caption).foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
        }
        PanelSwitch(title: "Show version in menu bar", isOn: $preferences.showVersion)
        Divider()
        ProjectLink()
        Button(action: showAbout) {
            HStack {
                Text("About")
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        Button("Quit UpgradeBeacon") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
        Divider()
        Text("Version \(AppInfo.version)").font(.caption).foregroundStyle(.secondary)
    }
}
