import SwiftUI

struct SettingsView: View {
    @ObservedObject var preferences: MenuBarPreferences
    let showPage: (PanelPage) -> Void

    var body: some View {
        SystemSettingsView()
        PanelSwitch(title: "Show version in menu bar",
                    explanation: "Show the macOS version you’re tracking next to the status dot.",
                    isOn: $preferences.showVersion)
        Divider()
        pageLink(.about)
        #if DEBUG
        pageLink(.debug)
        #endif
        Button("Quit UpgradeBeacon") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private func pageLink(_ page: PanelPage) -> some View {
        Button { showPage(page) } label: {
            HStack {
                Text(page.rawValue)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
