import SwiftUI

struct PanelSwitch: View {
    let title: String
    let explanation: String
    var isDisabled = false
    @Binding var isOn: Bool
    private var showingHelp = State(initialValue: false)

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 4) {
                Text(title).accessibilityHidden(true)
                Button {
                    showingHelp.wrappedValue.toggle()
                } label: {
                    Image(systemName: showingHelp.wrappedValue ? "info.circle.fill" : "info.circle")
                        .foregroundStyle(.secondary)
                        .frame(width: 18, height: 18)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(showingHelp.wrappedValue ? "" : explanation)
                .accessibilityLabel("Help for \(title)")
                .accessibilityValue(showingHelp.wrappedValue ? "Expanded" : "Collapsed")
                Spacer()
                Toggle(title, isOn: $isOn)
                    .labelsHidden()
                    .disabled(isDisabled)
                    .accessibilityHint(explanation)
            }
            if showingHelp.wrappedValue {
                Text(explanation)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSPopover.didCloseNotification)) { _ in
            showingHelp.wrappedValue = false
        }
    }
}
