import Foundation

struct ReleaseSnapshot: Codable, Equatable {
    let releases: [Release]
    let etag: String?
    let checkedAt: Date
}

struct ReleaseCache {
    let file: URL

    init(file: URL = URL.applicationSupportDirectory
        .appending(path: "com.seanwolabs.UpgradeBeacon/releases-v1.json")) {
        self.file = file
    }

    func load() -> ReleaseSnapshot? {
        guard let data = try? Data(contentsOf: file),
              let snapshot = try? JSONDecoder().decode(ReleaseSnapshot.self, from: data),
              !snapshot.releases.isEmpty,
              Set(snapshot.releases.map(\.version)).count == snapshot.releases.count,
              snapshot.releases.allSatisfy(Self.isValid) else { return nil }
        return snapshot
    }

    private static func isValid(_ release: Release) -> Bool {
        guard Version(release.version.description) == release.version else { return false }
        guard let url = release.reportURL else { return true }
        return GreenlightParser.reportURL(url.absoluteString) != nil
    }

    func save(_ snapshot: ReleaseSnapshot) throws {
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try JSONEncoder().encode(snapshot).write(to: file, options: .atomic)
    }
}
