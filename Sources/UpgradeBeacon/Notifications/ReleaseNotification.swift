import Foundation
import UserNotifications

struct ReleaseNotification: Equatable {
    let title: String
    let body: String
    let reportURL: URL?

    #if DEBUG
    init(testReportURL: URL?) {
        title = "Test Notification"
        body = testReportURL == nil ? "Click to open Greenlight." : "Click to view Greenlight’s verdict for the tracked release."
        reportURL = testReportURL
    }
    #endif

    init(approved release: Release, installed: Version) {
        let kind = release.version.major > installed.major ? "upgrade" : "update"
        title = "macOS \(release.version) approved"
        body = "Greenlight now recommends this \(kind)."
        reportURL = release.reportURL
    }

    func request() -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        if let reportURL { content.userInfo = ["reportURL": reportURL.absoluteString] }
        return UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
    }

    static func destination(for content: UNNotificationContent) -> URL {
        let link = content.userInfo["reportURL"] as? String
        return link.flatMap(GreenlightParser.reportURL) ?? URL(string: "https://greenlightpush.com/")!
    }
}
