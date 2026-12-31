import SwiftUI
import ServiceManagement

struct SystemSettingsView: View {
    @EnvironmentObject private var notifications: NotificationService
    @EnvironmentObject private var login: LoginItemService

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            PanelSwitch(title: "Notifications",
                        explanation: "Get notified when Greenlight recommends the update or upgrade you’re tracking.",
                        isDisabled: notifications.requesting || notifications.authorization == .denied,
                        isOn: Binding(
                            get: { notifications.enabled },
                            set: { value in Task { await notifications.setEnabled(value) } }
                        ))
            if notifications.authorization == .denied {
                Text("Allow UpgradeBeacon in System Settings → Notifications.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            if let error = notifications.errorMessage { errorLabel(error) }
        }
        VStack(alignment: .leading, spacing: 5) {
            PanelSwitch(title: "Launch at login",
                        explanation: "Open UpgradeBeacon automatically when you sign in to your Mac. macOS may ask you to authenticate when you turn this on.",
                        isDisabled: !login.canRegister && login.status != .enabled,
                        isOn: Binding(
                            get: { login.status == .enabled }, set: login.setEnabled
                        ))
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
