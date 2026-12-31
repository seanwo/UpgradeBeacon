import Foundation

struct GreenlightClient {
    private static let feed = URL(string: "https://greenlightpush.com/feed.xml")!
    private let session: URLSession

    init() {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.urlCache = nil
        configuration.httpCookieStorage = nil
        configuration.urlCredentialStorage = nil
        configuration.timeoutIntervalForResource = 30
        session = URLSession(configuration: configuration)
    }

    func fetch(_ previous: ReleaseSnapshot?) async throws -> ReleaseSnapshot {
        let request = Self.request(for: previous)
        let (data, response) = try await session.data(for: request, delegate: NoRedirects())
        return try Self.validate(data, response: response, previous: previous)
    }

    static func request(for previous: ReleaseSnapshot?) -> URLRequest {
        var request = URLRequest(url: feed, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue(previous?.etag, forHTTPHeaderField: "If-None-Match")
        return request
    }

    static func validate(_ data: Data, response: URLResponse,
                         previous: ReleaseSnapshot?) throws -> ReleaseSnapshot {
        guard let http = response as? HTTPURLResponse, http.url == feed else {
            throw URLError(.badServerResponse)
        }
        let etag = http.value(forHTTPHeaderField: "ETag")
        switch http.statusCode {
        case 304:
            guard let previous, let validator = previous.etag, !validator.isEmpty,
                  !previous.releases.isEmpty else { throw URLError(.badServerResponse) }
            return ReleaseSnapshot(releases: previous.releases, etag: etag ?? validator, checkedAt: Date())
        case 200:
            guard ["application/rss+xml", "application/xml", "text/xml"].contains(http.mimeType),
                  data.count <= 2_000_000 else { throw URLError(.badServerResponse) }
            return try ReleaseSnapshot(releases: GreenlightParser.parse(data), etag: etag, checkedAt: Date())
        default:
            throw URLError(.badServerResponse)
        }
    }
}

private final class NoRedirects: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping @Sendable (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}
