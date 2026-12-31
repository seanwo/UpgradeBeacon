import SwiftUI

@MainActor
final class MenuBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()

    override init() {
        super.init()
        let host = NSHostingController(rootView: MainView())
        popover.behavior = .transient
        popover.animates = false
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize

        guard let button = item.button else { return }
        // Let the menu bar choose the foreground for both the ring and the title.
        let ring = NSImage(systemSymbolName: "circle", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: button.font?.pointSize ?? NSFont.systemFontSize,
                                           weight: .semibold))
        ring?.isTemplate = true
        button.image = ring
        button.imagePosition = .imageLeading
        button.imageHugsTitle = true
        button.title = "—"
        button.setAccessibilityLabel("UpgradeBeacon, release status unavailable")
        button.target = self
        button.action = #selector(togglePanel)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func togglePanel(_ button: NSStatusBarButton) {
        if popover.isShown {
            popover.close()
        } else {
            NSApp.activate()
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
