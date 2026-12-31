import SwiftUI

enum AppInfo {
    static let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String)
        .map { "v" + $0 } ?? "—"
    static let developer = URL(string: "https://seanwolabs.com/")!
    static let project = URL(string: "https://github.com/seanwo/UpgradeBeacon")!
    static let license = project.appending(path: "blob/main/LICENSE")
    static let releases = project.appending(path: "releases")
    static let issues = project.appending(path: "issues")
    static let privacy = project.appending(path: "blob/main/PRIVACY.md")
    static let greenlight = URL(string: "https://greenlightpush.com/about")!
}

struct AboutView: View {
    var body: some View {
        HStack(spacing: 12) {
            ProductLogo(size: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text("UpgradeBeacon").font(.title3.weight(.semibold))
                Text("Know when to upgrade macOS.").foregroundStyle(.secondary)
            }
        }
        Divider()
        Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 8) {
            GridRow {
                Text("Version").foregroundStyle(.secondary)
                Text(AppInfo.version).fontWeight(.semibold)
            }
            detail("Developer", "seanwo labs", AppInfo.developer)
            detail("License", "MIT with Commons Clause v1.0", AppInfo.license)
            detail("Powered by", "Greenlight", AppInfo.greenlight)
        }
        Divider()
        VStack(spacing: 2) {
            resource("Project Website", "globe", AppInfo.project)
            resource("Release History", "clock.arrow.circlepath", AppInfo.releases)
            resource("Report an Issue", "ladybug", AppInfo.issues)
            resource("Privacy Policy", "hand.raised", AppInfo.privacy)
        }
        Divider()
        VStack(alignment: .leading, spacing: 6) {
            Text("UpgradeBeacon is an independent project and is not affiliated with or endorsed by Greenlight or Apple.")
            Text("Greenlight provides deployment recommendations. Update availability and hardware compatibility are determined by Apple.")
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func detail(_ label: String, _ value: String, _ url: URL) -> some View {
        GridRow {
            Text(label).foregroundStyle(.secondary).fixedSize()
            externalLink(value, destination: url)
        }
    }

    private func resource(_ title: String, _ symbol: String, _ url: URL) -> some View {
        externalLink(title, destination: url, symbol: symbol)
            .padding(.vertical, 4)
    }

    private func externalLink(_ title: String, destination: URL, symbol: String? = nil) -> some View {
        Link(destination: destination) {
            HStack(spacing: 8) {
                if let symbol {
                    Image(systemName: symbol).frame(width: 16).accessibilityHidden(true)
                }
                Text(title).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "arrow.up.right").font(.caption).accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .help(destination.absoluteString)
    }
}
