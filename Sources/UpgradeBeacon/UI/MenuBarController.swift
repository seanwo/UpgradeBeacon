import SwiftUI
import Combine

@MainActor
final class MenuBarController: NSObject {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private var observation: AnyCancellable?

    init(coordinator: RefreshCoordinator) {
        super.init()
        let view = MainView(coordinator: coordinator) { [weak self] in self?.popover.close() }
        let host = NSHostingController(rootView: view)
        host.sizingOptions = [.preferredContentSize]
        popover.behavior = .transient
        popover.animates = false
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize

        guard let button = item.button else { return }
        button.imagePosition = .imageLeading
        button.imageHugsTitle = true
        button.target = self
        button.action = #selector(togglePanel)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        update(TrackedDisplay(coordinator))
        observation = coordinator.objectWillChange.receive(on: RunLoop.main).sink { [weak self] in
            self?.update(TrackedDisplay(coordinator))
        }
    }

    private func update(_ display: TrackedDisplay) {
        guard let button = item.button else { return }
        let symbol = display.color == nil ? "circle" : "circle.fill"
        var configuration = NSImage.SymbolConfiguration(
            pointSize: button.font?.pointSize ?? NSFont.systemFontSize, weight: .semibold
        )
        if let color = display.color {
            configuration = configuration.applying(.init(paletteColors: [color]))
        }
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration)
        image?.isTemplate = display.color == nil
        button.image = image
        button.title = display.version
        button.setAccessibilityLabel("UpgradeBeacon, \(display.label), \(display.version)")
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
