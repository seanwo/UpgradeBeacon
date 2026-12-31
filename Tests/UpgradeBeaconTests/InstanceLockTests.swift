import Foundation
import Testing
@testable import UpgradeBeacon

@Test func onlyOneInstanceCanHoldTheLockUntilItExits() throws {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: url) }

    do {
        let first = try InstanceLock(at: url)
        #expect(first != nil)
        let second = try withExtendedLifetime(first) { try InstanceLock(at: url) }
        #expect(second == nil)
    }
    let relaunched = try InstanceLock(at: url)
    #expect(relaunched != nil)
}
