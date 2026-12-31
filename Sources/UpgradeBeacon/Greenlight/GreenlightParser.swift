import Foundation

enum GreenlightParser {
    enum FeedError: Error {
        case invalidFeed, invalidItem, conflictingReleases
    }

    static func parse(_ data: Data) throws -> [Release] {
        guard let xml = String(data: data, encoding: .utf8),
              !xml.contains("<!DOCTYPE") else { throw FeedError.invalidFeed }
        let document = try XMLDocument(xmlString: xml, options: .nodeLoadExternalEntitiesNever)
        guard let root = document.rootElement(), root.name == "rss" else { throw FeedError.invalidFeed }
        let channels = root.elements(forName: "channel")
        guard channels.count == 1, let channel = channels.first else {
            throw FeedError.invalidFeed
        }

        var releases: [Version: Release] = [:]
        for item in channel.elements(forName: "item") {
            guard let release = try parseItem(item) else { continue }
            if let existing = releases[release.version], existing != release {
                throw FeedError.conflictingReleases
            }
            releases[release.version] = release
        }
        guard !releases.isEmpty else { throw FeedError.invalidFeed }
        return Array(releases.values)
    }

    private static func parseItem(_ item: XMLElement) throws -> Release? {
        func field(_ name: String) throws -> String {
            let elements = item.elements(forName: name)
            guard elements.count <= 1 else { throw FeedError.invalidItem }
            return elements.first?.stringValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }

        let title = try field("title")
        let guid = try field("guid")
        guard !title.isEmpty else { throw FeedError.invalidItem }
        guard title.contains("macOS") || guid.hasPrefix("macOS ") else { return nil }
        let prerelease = /(?i)\b(beta|rc|release candidate)\d*\b/
        if title.contains(prerelease) || guid.contains(prerelease) { return nil }

        guard let match = title.wholeMatch(of: /\[([^\]]+)\] macOS ([0-9.]+)(?: \([A-Za-z0-9]*\))?/),
              let version = Version(String(match.2)) else { throw FeedError.invalidItem }

        // The GUID changes with the verdict. Only the version identifies the release.
        let prefix = "macOS \(match.2)-"
        guard guid.hasPrefix(prefix) else { throw FeedError.invalidItem }
        let verdict: Verdict
        switch (match.1, guid.dropFirst(prefix.count)) {
        case ("Superseded", "superseded"): return nil
        case ("Deploy now", "green"): verdict = .approved
        default: verdict = .unknown
        }

        return Release(version: version, verdict: verdict, reportURL: reportURL(try field("link")))
    }

    private static func reportURL(_ link: String) -> URL? {
        guard let url = URL(string: link, encodingInvalidCharacters: false),
              url.scheme == "https", url.host == "greenlightpush.com",
              url.user == nil, url.password == nil, url.port == nil,
              url.path.hasPrefix("/releases/") else { return nil }
        return url
    }
}
