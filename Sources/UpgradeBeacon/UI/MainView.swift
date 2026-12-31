import SwiftUI

struct MainView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("UpgradeBeacon").font(.headline)
            Text("Release data unavailable").foregroundStyle(.secondary)
            Divider()
            Button("Quit UpgradeBeacon") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
        .padding()
        .frame(width: 260, alignment: .leading)
    }
}
