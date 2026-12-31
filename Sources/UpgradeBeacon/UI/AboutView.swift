import SwiftUI

enum AppInfo {
    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
    static let project = URL(string: "https://github.com/seanwo/UpgradeBeacon")!
    static let greenlight = URL(string: "https://greenlightpush.com/about")!
}

struct ProjectLink: View {
    var body: some View {
        Link("Project on GitHub ↗", destination: AppInfo.project)
    }
}

struct AboutView: View {
    let showPrivacy: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("UpgradeBeacon").font(.title3.weight(.semibold))
            Text("Know when to upgrade macOS.")
            Text("Version \(AppInfo.version)").font(.caption).foregroundStyle(.secondary)
        }
        Link("Powered by Greenlight ↗", destination: AppInfo.greenlight)
        Text("An independent seanwo labs project. Unaffiliated with Greenlight or Apple.")
        Text("Greenlight provides deployment recommendations. Update availability and hardware compatibility are determined by Apple.")
            .foregroundStyle(.secondary)
        Divider()
        HStack {
            Button("Privacy", action: showPrivacy).buttonStyle(.link)
            Spacer()
            ProjectLink()
        }
    }
}

struct PrivacyView: View {
    var body: some View {
        Text("UpgradeBeacon reads your macOS version on this Mac. Preferences, cached releases, and verdict history stay on this device.")
        Text("Release checks contact Greenlight directly. Greenlight can log standard request details, including your IP address.")
        Text("UpgradeBeacon has no analytics, ads, or accounts.")
        Link("privacy@seanwolabs.com", destination: URL(string: "mailto:privacy@seanwolabs.com")!)
    }
}
