import AppKit

@MainActor
final class LoginItemPrompt: NSObject {
    private var alert: NSAlert?
    private var approve: (() -> Void)?

    func show(onApproval: @escaping @MainActor () -> Void) {
        let alert = NSAlert()
        alert.messageText = "Open UpgradeBeacon when you log in?"
        alert.informativeText = "UpgradeBeacon can check for recommendations whenever you sign in. macOS may ask you to authenticate. You can change this in Settings."
        let accept = alert.addButton(withTitle: "Launch at Login")
        let decline = alert.addButton(withTitle: "Not Now")
        decline.keyEquivalent = "\u{1b}"
        accept.target = self
        accept.action = #selector(acceptOffer)
        decline.target = self
        decline.action = #selector(dismiss)

        self.alert = alert
        approve = onApproval
        // Keep the main queue free to finish the startup check while the user decides.
        alert.layout()
        alert.window.center()
        NSApp.activate()
        alert.window.makeKeyAndOrderFront(nil)
    }

    @objc private func acceptOffer() {
        let action = approve
        dismiss()
        action?()
    }

    @objc private func dismiss() {
        alert?.window.orderOut(nil)
        alert = nil
        approve = nil
    }
}
