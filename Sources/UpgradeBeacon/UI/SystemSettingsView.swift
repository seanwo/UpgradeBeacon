import SwiftUI
import ServiceManagement

struct SystemSettingsView: View {
    @EnvironmentObject private var notifications: NotificationService
    @EnvironmentObject private var login: LoginItemService
    #if DEBUG
    @EnvironmentObject private var coordinator: RefreshCoordinator
    #endif

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            PanelSwitch(title: "Notifications", isOn: Binding(
                get: { notifications.enabled },
                set: { value in Task { await notifications.setEnabled(value) } }
            ))
            .disabled(notifications.requesting || notifications.authorization == .denied)
            .help("Notify only when Greenlight approves a tracked macOS release.")
            #if DEBUG
            Button("Send Test Notification") {
                let report = TrackedDisplay(coordinator).release?.reportURL
                Task { await notifications.send(ReleaseNotification(testReportURL: report)) }
            }
            .disabled(!notifications.enabled || notifications.requesting)
            #endif
            if notifications.authorization == .denied {
                Text("Allow UpgradeBeacon in System Settings → Notifications.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let error = notifications.errorMessage { errorLabel(error) }
        }
        VStack(alignment: .leading, spacing: 5) {
            PanelSwitch(title: "Launch at login", isOn: Binding(
                get: { login.status == .enabled }, set: login.setEnabled
            ))
            .disabled(!login.canRegister && login.status != .enabled)
            .help("macOS may ask you to authenticate when enabling launch at login.")
            if login.status == .requiresApproval {
                Button("Approve in Login Items ↗") { SMAppService.openSystemSettingsLoginItems() }
                    .buttonStyle(.link)
            }
            if let error = login.errorMessage { errorLabel(error) }
        }
        .task { await refresh() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { await refresh() }
        }
    }

    private func refresh() async {
        login.refresh()
        await notifications.refresh()
    }

    private func errorLabel(_ message: String) -> some View {
        Text(message).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
}
