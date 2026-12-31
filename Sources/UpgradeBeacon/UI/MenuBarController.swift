import SwiftUI
import Combine

@MainActor
final class MenuBarController: NSObject, NSPopoverDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private let preferences = MenuBarPreferences()
    private let navigation = PanelNavigation()
    private var observation: AnyCancellable?

    init(coordinator: RefreshCoordinator, notifications: NotificationService, login: LoginItemService) {
        super.init()
        let itemName = "UpgradeBeacon"
        item.autosaveName = itemName
        let view = MainView(coordinator: coordinator, preferences: preferences, navigation: navigation) { [weak self] in
            self?.popover.close()
        }
        let host = NSHostingController(rootView: view.environmentObject(notifications).environmentObject(login))
        host.sizingOptions = [.preferredContentSize]
        popover.delegate = self
        popover.behavior = .transient
        popover.animates = false
        popover.contentViewController = host
        popover.contentSize = host.view.fittingSize

        guard let button = item.button else { return }
        button.setAccessibilityIdentifier(itemName)
        button.setAccessibilityLabel(itemName)
        button.imageHugsTitle = true
        button.target = self
        button.action = #selector(togglePanel)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        update(TrackedDisplay(coordinator))
        observation = coordinator.objectWillChange
            .merge(with: preferences.objectWillChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.update(TrackedDisplay(coordinator)) }
    }

    private func update(_ display: TrackedDisplay) {
        guard let button = item.button else { return }
        var configuration = NSImage.SymbolConfiguration(
            pointSize: button.font?.pointSize ?? NSFont.systemFontSize, weight: .semibold
        )
        if let color = display.color {
            configuration = configuration.applying(.init(paletteColors: [color]))
        }
        let image = NSImage(systemSymbolName: display.symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration)
        image?.isTemplate = display.color == nil
        button.image = image
        button.title = preferences.showVersion ? display.version : ""
        button.imagePosition = preferences.showVersion ? .imageLeading : .imageOnly
        button.setAccessibilityValue(display.accessibilityValue)
    }

    func popoverDidClose(_ notification: Notification) {
        navigation.page = .releases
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
