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
        let upgrade = sample("27.0")
        let coordinator = RefreshCoordinator(
            cache: ReleaseCache(file: URL(fileURLWithPath: "snapshot.json")),
            preferences: TrackingPreferences(defaults: defaults),
            readVersion: { installed },
            fetch: { _ in
                ReleaseSnapshot(releases: [upgrade, sample(installed.description)],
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
        try captureMenuBarExamples(upgrade: upgrade)
        try NotificationPreview.render(ReleaseNotification(approved: upgrade, installed: installed), scale: scale)
    }

    private static func sample(_ version: String, verdict: Verdict = .approved) -> Release {
        let slug = version.replacingOccurrences(of: ".", with: "-")
        return Release(version: Version(version)!, verdict: verdict,
                       reportURL: URL(string: "https://greenlightpush.com/releases/macos-\(slug).html"))
    }

    private static func captureMenuBarExamples(upgrade: Release) throws {
        let examples: [(String, ReleaseStatus, RefreshCoordinator.Freshness)] = [
            ("approved", .candidate(upgrade), .current),
            ("pending", .candidate(sample("27.0", verdict: .pending)), .current),
            ("hold", .candidate(sample("27.0", verdict: .hold)), .current),
            ("current", .upToDate(sample("26.7")), .current),
            ("cached", .candidate(upgrade), .unavailable),
            ("unavailable", .unavailable, .unavailable)
        ]
        for (name, status, freshness) in examples {
            let display = TrackedDisplay(status, freshness: freshness)
            let preview = HStack(spacing: 5) {
                Image(systemName: display.symbol)
                    .resizable()
                    .fontWeight(.semibold)
                    .foregroundStyle(display.color.map { Color(nsColor: $0) } ?? .primary)
                    .frame(width: 12, height: 12)
                Text(display.version)
                    .font(Font(NSFont.menuBarFont(ofSize: 13)))
                    .fixedSize()
                    .frame(width: 28)
            }
            .frame(width: 72, height: 26)
            for dark in [false, true] {
                let theme = dark ? ".dark" : ""
                try capture(preview, dark: dark, filename: "menu-\(name)\(theme).png", radius: 7)
            }
        }
    }

    private static func capture(_ panel: some View, dark: Bool, filename: String, radius: CGFloat = 12) throws {
        let frame = RoundedRectangle(cornerRadius: radius)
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
