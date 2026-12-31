import Foundation
import Combine

@MainActor
final class MenuBarPreferences: ObservableObject {
    private let defaults: UserDefaults
    private let key = "showVersionInMenuBar"

    @Published var showVersion: Bool {
        didSet { defaults.set(showVersion, forKey: key) }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        showVersion = defaults.object(forKey: key) as? Bool ?? true
    }
}
