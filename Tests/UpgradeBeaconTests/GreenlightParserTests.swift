import Foundation
import Testing
@testable import UpgradeBeacon

private func parse(_ items: String) throws -> [Release] {
    try GreenlightParser.parse(Data("<rss><channel>\(items)</channel></rss>".utf8))
}

private let approved = """
<item>
  <title><![CDATA[[Deploy now] macOS 26.7.5 (25G450)]]></title>
  <link>https://greenlightpush.com/releases/original.html?a=1&amp;b=2</link>
  <guid isPermaLink="false">macOS 26.7.5-green</guid>
</item>
"""

@Test func filtersOtherPlatformsAndIneligibleVersions() throws {
    let releases = try parse(approved + approved + """
    <item><title>[Deploy now] iOS 27.3.1 (24C6101)</title><guid>iOS 27.3.1-green</guid></item>
    <item><title>[Superseded] macOS 27.0 ()</title><guid>macOS 27.0-superseded</guid></item>
    <item><title>[Deploy now] macOS 28.0 beta 2 (27A1)</title><guid>macOS 28.0-green</guid></item>
    <item><title>[Deploy now] macOS 28.0 RC (27A2)</title><guid>macOS 28.0-green</guid></item>
    """)
    #expect(releases.count == 1)
    let release = try #require(releases.first)
    #expect(release.version == Version("26.7.5"))
    #expect(release.verdict == .approved)
    #expect(release.reportURL?.absoluteString == "https://greenlightpush.com/releases/original.html?a=1&b=2")
}

@Test func newerUnknownVerdictBlocksOlderApproval() throws {
    let releases = try parse(approved + """
    <item><title>[Unknown] macOS 26.8 ()</title><guid>macOS 26.8-new</guid></item>
    """)
    let result = ReleaseEvaluator.evaluate(releases, installed: Version("26.7")!)
    #expect(result.minorUpdate == .unavailable)
}

@Test func neverInfersVerdictFromTitleAlone() throws {
    let releases = try parse(approved.replacingOccurrences(of: "-green", with: "-other"))
    #expect(releases.first?.verdict == .unknown)
}

@Test func discardsUntrustedLinks() throws {
    let releases = try parse(approved.replacingOccurrences(of: "greenlightpush.com", with: "example.org"))
    #expect(releases.first?.reportURL == nil)
}

@Test func rejectsInvalidOrConflictingFeeds() {
    #expect(throws: (any Error).self) { try parse("") }
    #expect(throws: (any Error).self) { try parse(approved + "<item>") }
    #expect(throws: (any Error).self) { try parse(approved + "<item><title>macOS ?</title></item>") }
    #expect(throws: (any Error).self) { try parse(approved.replacingOccurrences(of: "5-green", with: "4-green")) }
    #expect(throws: (any Error).self) { try parse(approved + approved.replacingOccurrences(of: "-green", with: "-other")) }
    #expect(throws: (any Error).self) { try GreenlightParser.parse(Data("<html>Sign in</html>".utf8)) }
    #expect(throws: (any Error).self) { try GreenlightParser.parse(Data("<!DOCTYPE rss><rss/>".utf8)) }
}
