// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "UpgradeBeacon",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "UpgradeBeacon", exclude: ["Resources/Info.plist"]),
        .testTarget(name: "UpgradeBeaconTests", dependencies: ["UpgradeBeacon"])
    ]
)
