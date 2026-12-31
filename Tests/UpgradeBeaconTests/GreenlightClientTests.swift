import Foundation
import Testing
@testable import UpgradeBeacon

private let feed = Data("""
<rss><channel><item>
<title>[Deploy now] macOS 27.3.1 (26C91)</title>
<guid>macOS 27.3.1-green</guid>
<link>https://greenlightpush.com/releases/macos-27-3-1.html</link>
<description>Editorial text</description>
</item></channel></rss>
""".utf8)

private func response(_ status: Int, type: String = "application/rss+xml", tag: String? = nil,
                      url: URL = GreenlightClient.request(for: nil).url!) -> HTTPURLResponse {
    var fields = ["Content-Type": type]
    fields["ETag"] = tag
    return HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: fields)!
}

@Test func conditionalCheckRetainsReleasesAndUpdatesTimestamp() throws {
    let first = try GreenlightClient.validate(feed, response: response(200, tag: "\"test\""), previous: nil)
    let request = GreenlightClient.request(for: first)
    #expect(request.url?.absoluteString == "https://greenlightpush.com/feed.xml")
    #expect(request.value(forHTTPHeaderField: "If-None-Match") == "\"test\"")
    let old = ReleaseSnapshot(releases: first.releases, etag: first.etag, checkedAt: .distantPast)
    let unchanged = try GreenlightClient.validate(Data(), response: response(304), previous: old)
    #expect(unchanged.releases == old.releases)
    #expect(unchanged.etag == old.etag)
    #expect(unchanged.checkedAt > old.checkedAt)
    let replaced = try GreenlightClient.validate(feed, response: response(200), previous: unchanged)
    #expect(replaced.etag == nil)
    #expect(GreenlightClient.request(for: replaced).value(forHTTPHeaderField: "If-None-Match") == nil)
    #expect(throws: URLError.self) {
        try GreenlightClient.validate(Data(), response: response(304), previous: replaced)
    }
}

@Test func rejectsPortalsErrorsAndUnsolicitedNotModified() {
    for invalid in [response(304), response(302), response(429), response(503),
                    response(200, type: "text/html"), response(200, url: URL(string: "https://example.org/")!)] {
        #expect(throws: URLError.self) {
            try GreenlightClient.validate(feed, response: invalid, previous: nil)
        }
    }
    #expect(throws: (any Error).self) {
        try GreenlightClient.validate(Data("<html>Login</html>".utf8), response: response(200), previous: nil)
    }
}

@Test func cacheRoundTripsWithoutEditorialTextAndRejectsCorruption() throws {
    let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: directory) }
    let cache = ReleaseCache(file: directory.appending(path: "cache.json"))
    #expect(cache.load() == nil)
    let first = try GreenlightClient.validate(feed, response: response(200, tag: "\"a\""), previous: nil)
    try cache.save(first)
    #expect(cache.load() == first)
    let json = try String(contentsOf: cache.file, encoding: .utf8)
    #expect(!json.contains("Editorial text"))
    try json.replacingOccurrences(of: "greenlightpush.com", with: "example.org")
        .write(to: cache.file, atomically: true, encoding: .utf8)
    #expect(cache.load() == nil)
    try Data("broken".utf8).write(to: cache.file)
    #expect(cache.load() == nil)
}
