import AppKit
import Testing
@testable import UpgradeBeacon

@Test func trackingMarkerFollowsSelectedRelease() {
    let installed = Version("26.7.5")!
    let minorUpdate = Release(version: installed, verdict: .approved, reportURL: nil)
    let majorUpgrade = Release(version: Version("27.3.1")!, verdict: .pending, reportURL: nil)
    let both = ReleaseEvaluator.evaluate([minorUpdate, majorUpgrade], installed: installed)
    #expect(both.tracksMajorUpgrade(majorUpgrades: true))
    #expect(!both.tracksMajorUpgrade(majorUpgrades: false))
    let current = ReleaseEvaluator.evaluate([minorUpdate], installed: installed)
    #expect(!current.tracksMajorUpgrade(majorUpgrades: true))
    #expect(current.tracked(majorUpgrades: true) == .upToDate(minorUpdate))
}

@Test func releaseRowsPreserveLinksAndMarkPastVerdicts() {
    let report = URL(string: "https://greenlightpush.com/releases/macos-27-3-1.html")!
    for (verdict, label, color) in [(Verdict.approved, "Approved", NSColor.systemGreen),
                                    (.pending, "Pending", .systemYellow),
                                    (.hold, "Not recommended", .systemRed)] {
        let release = Release(version: Version("27.3.1")!, verdict: verdict, reportURL: report)
        let live = TrackedDisplay(.candidate(release), freshness: .current)
        #expect(live.label == label)
        #expect(live.color == color)
        #expect(live.symbol == "circle.fill")
        #expect(live.accessibilityValue == "\(label), macOS 27.3.1")
        for state in [RefreshCoordinator.Freshness.checking, .unavailable] {
            let stale = TrackedDisplay(.candidate(release), freshness: state)
            #expect(stale.label == "Was " + label.lowercased())
            #expect(stale.accessibilityValue == "\(stale.label), macOS 27.3.1")
            #expect(stale.symbol == "circle")
            #expect(stale.color == nil)
            #expect(stale.release?.reportURL == report)
        }
    }
}

@Test func unavailableRowHasNoLinkOrVersion() {
    let row = TrackedDisplay(.unavailable, freshness: .unavailable)
    #expect(row.version == "—")
    #expect(row.accessibilityValue == "Release data unavailable")
    #expect(row.release == nil)
    #expect(row.color == nil)
}

@MainActor @Test func menuBarVersionDefaultsOnAndPersists() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let preferences = MenuBarPreferences(defaults: defaults)
    #expect(preferences.showVersion)
    preferences.showVersion = false
    let reopened = MenuBarPreferences(defaults: defaults)
    #expect(!reopened.showVersion)
    reopened.showVersion = true
    #expect(MenuBarPreferences(defaults: defaults).showVersion)
}

@Test func backNavigationReturnsThroughSettings() {
    #expect(PanelPage.privacy.previous == .about)
    #expect(PanelPage.about.previous == .settings)
    #expect(PanelPage.settings.previous == .releases)
    #expect(PanelPage.releases.previous == nil)
}
