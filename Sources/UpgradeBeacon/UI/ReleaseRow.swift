import SwiftUI

struct ReleaseRow: View {
    let title: String
    let display: TrackedDisplay
    let tracking: Bool
    let close: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title).fontWeight(.medium)
                Spacer()
                if tracking {
                    Label("Tracking", systemImage: "checkmark")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Image(systemName: display.symbol)
                    .foregroundStyle(Color(nsColor: display.color ?? .secondaryLabelColor))
                    .accessibilityHidden(true)
                Text(display.version).monospacedDigit()
                Spacer()
                Text(display.label)
            }
            .accessibilityElement(children: .combine)
            if let url = display.release?.reportURL {
                Button("View Verdict ↗") {
                    if NSWorkspace.shared.open(url) { close() }
                }
                .buttonStyle(.link)
                .font(.callout)
                .help("View Greenlight’s deployment verdict")
                .accessibilityLabel("View Greenlight’s deployment verdict for macOS \(display.version)")
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.primary.opacity(tracking ? 0.065 : 0), in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .contain)
    }
}
