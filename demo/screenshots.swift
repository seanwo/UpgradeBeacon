import SwiftUI
import ServiceManagement
import UserNotifications

/// Offline fixtures for the actual release UI. The shell script supplies a disposable working directory.
@main @MainActor
enum Screenshots {
    private static let scale: CGFloat = 2

    static func main() async throws {
        let app = NSApplication.shared
        app.setActivationPolicy(.prohibited)
        app.finishLaunching()
        let suite = "UpgradeBeacon-Screenshots-" + UUID().uuidString
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let installed = Version("26.7")!
        let coordinator = RefreshCoordinator(
            cache: ReleaseCache(file: URL(fileURLWithPath: "snapshot.json")),
            preferences: TrackingPreferences(defaults: defaults),
            readVersion: { installed },
            fetch: { _ in
                ReleaseSnapshot(releases: [sample("27.0"), sample(installed.description)],
                                etag: nil, checkedAt: Date().addingTimeInterval(-42))
            })
        await coordinator.refresh()?.value
        let notifications = NotificationService(defaults: defaults, readAuthorization: { .authorized },
                                                askPermission: { false }, deliver: { _ in })
        await notifications.refresh()
        let login = LoginItemService(defaults: defaults, readStatus: { .notRegistered },
                                     register: {}, unregister: {})
        let preferences = MenuBarPreferences(defaults: defaults)
        for (page, name) in [(PanelPage.releases, "main"), (.settings, "settings")] {
            let navigation = PanelNavigation()
            navigation.page = page
            let panel = MainView(coordinator: coordinator, preferences: preferences, navigation: navigation, close: {})
                .environmentObject(notifications)
                .environmentObject(login)
            try capture(panel, dark: false, filename: name + ".screenshot.png")
            try capture(panel, dark: true, filename: name + ".dark.screenshot.png")
        }
    }

    private static func sample(_ version: String) -> Release {
        let slug = version.replacingOccurrences(of: ".", with: "-")
        return Release(version: Version(version)!, verdict: .approved,
                       reportURL: URL(string: "https://greenlightpush.com/releases/macos-\(slug).html"))
    }

    private static func capture(_ panel: some View, dark: Bool, filename: String) throws {
        let frame = RoundedRectangle(cornerRadius: 12)
        let view = NSHostingView(rootView: panel
            .background(Color(nsColor: .windowBackgroundColor))
            .clipShape(frame)
            .overlay(frame.strokeBorder(Color.primary.opacity(0.32), lineWidth: 1))
            // Keep any extra height from the hosting view below the visible panel.
            .frame(maxHeight: .infinity, alignment: .top)
            .environment(\.displayScale, scale)
            .environment(\.colorScheme, dark ? .dark : .light)
            .environment(\.controlActiveState, .active)
            .environment(\.locale, Locale(identifier: "en_US")))
        view.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        view.wantsLayer = true
        view.setFrameSize(view.fittingSize)
        view.layoutSubtreeIfNeeded()
        let size = view.bounds.size
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale),
            pixelsHigh: Int(size.height * scale), bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
        else { throw CocoaError(.fileWriteUnknown) }
        bitmap.size = size
        guard let layer = view.layer else {
            throw CocoaError(.fileWriteUnknown)
        }
        prepareForCapture(layer)
        view.cacheDisplay(in: view.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try png.write(to: URL(fileURLWithPath: filename))
    }

    private static func prepareForCapture(_ layer: CALayer) {
        // Redraw text at Retina scale without clearing pre-rendered images.
        if layer.contents == nil {
            layer.contentsScale = scale
            layer.setNeedsDisplay()
            layer.displayIfNeeded()
        }
        layer.sublayers?.forEach { prepareForCapture($0) }
    }
}
