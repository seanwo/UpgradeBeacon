import SwiftUI

struct SoftwareUpdateButton: View {
    private static let destination = URL(string: "x-apple.systempreferences:com.apple.Software-Update-Settings.extension")!
    let close: () -> Void
    private var showDirections = State(initialValue: false)

    var body: some View {
        Button {
            if NSWorkspace.shared.open(Self.destination) {
                close()
            } else {
                showDirections.wrappedValue = true
            }
        } label: {
            Image(systemName: "macwindow").frame(width: 20, height: 20)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Open macOS Software Update")
        .help("Open macOS Software Update")
        .alert("Couldn’t open Software Update", isPresented: showDirections.projectedValue) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Open System Settings → General → Software Update.")
        }
    }
}
