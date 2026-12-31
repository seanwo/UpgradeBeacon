import Foundation

struct TrackingPreferences {
    private let defaults: UserDefaults
    private let trackingKey = "majorUpgrades"
    private let installedKey = "lastInstalledMajor"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var majorUpgrades: Bool {
        get { defaults.object(forKey: trackingKey) as? Bool ?? true }
        nonmutating set { defaults.set(newValue, forKey: trackingKey) }
    }

    func observeInstalledVersion(_ version: Version) {
        let previous = defaults.integer(forKey: installedKey)
        guard previous != version.major else { return }
        if previous > 0 && version.major > previous {
            majorUpgrades = true
        }
        defaults.set(version.major, forKey: installedKey)
    }
}
