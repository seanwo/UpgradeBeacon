import Darwin
import Foundation

/// Launch Services normally reuses the app. Also guard direct or simultaneous launches.
final class InstanceLock {
    private let descriptor: Int32

    init?(at url: URL) throws {
        descriptor = open(url.path, O_CREAT | O_RDWR | O_EXLOCK | O_NONBLOCK | O_CLOEXEC | O_NOFOLLOW, 0o600)
        if descriptor == -1 {
            let error = errno
            if error == EWOULDBLOCK { return nil }
            throw POSIXError(POSIXErrorCode(rawValue: error) ?? .EIO)
        }
    }

    deinit {
        close(descriptor)
    }
}
