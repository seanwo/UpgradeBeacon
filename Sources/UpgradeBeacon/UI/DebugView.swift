#if DEBUG
import SwiftUI

struct DebugView: View {
    @EnvironmentObject private var notifications: NotificationService
    let reportURL: URL?

    var body: some View {
        Button("Send Test Notification") {
            Task { await notifications.send(ReleaseNotification(testReportURL: reportURL)) }
        }
        .disabled(!notifications.enabled || notifications.requesting)
        .task { await notifications.refresh() }
        if let error = notifications.errorMessage {
            Text(error).font(.caption).foregroundStyle(.secondary)
        } else if !notifications.enabled {
            Text("Enable notifications in Settings to send a test.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}
#endif
