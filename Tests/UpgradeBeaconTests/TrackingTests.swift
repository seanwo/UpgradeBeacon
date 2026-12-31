import Foundation
import Testing
@testable import UpgradeBeacon

private func release(_ text: String, _ verdict: Verdict = .approved) -> Release {
    Release(version: Version(text)!, verdict: verdict, reportURL: nil)
}

@Test func versionsCompareNumerically() {
    #expect(Version("14.8.10")! > Version("14.8.9")!)
    #expect(Version("26.10")! > Version("26.9.9")!)
    #expect(Version("27.0") == Version("27.0.0"))
    let installed = OperatingSystemVersion(majorVersion: 27, minorVersion: 3, patchVersion: 0)
    #expect(Version(installed) == Version("27.3"))
    #expect(Version(installed).description == "27.3")
}

@Test(arguments: ["", "0.1", "27", ".1", "27.", "27..2", "27.0.1.1", "27.3 RC", "27.-1", "27.+1"])
func rejectsMalformedVersions(_ text: String) {
    #expect(Version(text) == nil)
}

@Test func switchOnlyChangesWhichRowIsTracked() {
    let majorUpgrade = release("27.3.1")
    let minorUpdate = release("26.7.5")
    let result = ReleaseEvaluator.evaluate([majorUpgrade, minorUpdate], installed: minorUpdate.version)
    #expect(result.majorUpgrade == .candidate(majorUpgrade))
    #expect(result.minorUpdate == .upToDate(minorUpdate))
    #expect(result.tracked(majorUpgrades: true) == result.majorUpgrade)
    #expect(result.tracked(majorUpgrades: false) == result.minorUpdate)
}

@Test func newestVersionsWinRegardlessOfVerdictOrFeedOrder() {
    let majorUpgrade = release("27.3.1", .pending)
    let minorUpdate = release("15.8.5", .hold)
    let rows = [majorUpgrade, release("26.7.5"), minorUpdate, release("15.8.4"), release("27.3")]
    let result = ReleaseEvaluator.evaluate(rows, installed: Version("15.8.3")!)
    #expect(result.majorUpgrade == .candidate(majorUpgrade))
    #expect(result.minorUpdate == .candidate(minorUpdate))
}

@Test func noMajorUpgradeFallsBackToMinorUpdate() {
    let minorUpdate = release("27.3.1")
    let result = ReleaseEvaluator.evaluate([minorUpdate], installed: Version("27.3")!)
    #expect(result.majorUpgrade == nil)
    #expect(result.tracked(majorUpgrades: true) == .candidate(minorUpdate))
}

@Test func unknownMajorUpgradeCannotFallBackToKnownMinorUpdate() {
    let minorUpdate = release("26.7.5")
    let result = ReleaseEvaluator.evaluate([release("27.0", .unknown), minorUpdate], installed: minorUpdate.version)
    #expect(result.tracked(majorUpgrades: true) == .unavailable)
    #expect(result.tracked(majorUpgrades: false) == .upToDate(minorUpdate))
}

@Test func missingAndOlderVersionsNeverProveCurrency() {
    let installed = Version("26.7.5")!
    let majorUpgrade = release("27.0")
    let result = ReleaseEvaluator.evaluate([majorUpgrade], installed: installed)
    #expect(result.minorUpdate == .unavailable)
    #expect(result.majorUpgrade == .candidate(majorUpgrade))
    for rows in [[], [release("26.7.4")], [release("15.8.5")]] {
        let evaluation = ReleaseEvaluator.evaluate(rows, installed: installed)
        #expect(evaluation.tracked(majorUpgrades: true) == .unavailable)
    }
}

@Test func preferencesPersistAndResetOncePerMajorIncrease() throws {
    let suite = UUID().uuidString
    let defaults = try #require(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set(false, forKey: "notifications")

    let first = TrackingPreferences(defaults: defaults)
    #expect(first.majorUpgrades)
    first.observeInstalledVersion(Version("15.8.4")!)
    first.majorUpgrades = false

    let restarted = TrackingPreferences(defaults: try #require(UserDefaults(suiteName: suite)))
    restarted.observeInstalledVersion(Version("15.8.5")!)
    #expect(!restarted.majorUpgrades)
    restarted.observeInstalledVersion(Version("26.0")!)
    #expect(restarted.majorUpgrades)
    restarted.majorUpgrades = false
    restarted.observeInstalledVersion(Version("26.0")!)
    #expect(!restarted.majorUpgrades)
    restarted.observeInstalledVersion(Version("27.0")!)
    #expect(restarted.majorUpgrades)
    #expect(defaults.object(forKey: "notifications") as? Bool == false)
}
