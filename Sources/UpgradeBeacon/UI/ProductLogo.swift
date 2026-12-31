import SwiftUI

struct ProductLogo: View {
    let size: CGFloat
    private static let artwork: NSImage = Bundle.main.url(forResource: "UpgradeBeacon", withExtension: "svg")
        .flatMap { NSImage(contentsOf: $0) } ?? NSApplication.shared.applicationIconImage

    var body: some View {
        Image(nsImage: Self.artwork)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
