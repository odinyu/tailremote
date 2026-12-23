import Darwin
import Foundation

/// Locks the macOS console session when the last remote-control session ends.
enum PlatformScreenLock {
    static let autoLockDefaultsKey = "autoLockOnSessionEnd"

    private typealias LockFunction = @convention(c) () -> Void

    private static let lockFunction: LockFunction? = {
        let path = "/System/Library/PrivateFrameworks/login.framework/login"
        guard let handle = dlopen(path, RTLD_LAZY) else { return nil }
        guard let symbol = dlsym(handle, "SACLockScreenImmediate") else { return nil }
        return unsafeBitCast(symbol, to: LockFunction.self)
    }()

    /// Whether the screen should be locked after the last active viewer disconnects.
    /// Defaults to enabled when the preference has never been written.
    static var autoLockOnDisconnect: Bool {
        get {
            let defaults = UserDefaults.standard
            guard defaults.object(forKey: autoLockDefaultsKey) != nil else { return true }
            return defaults.bool(forKey: autoLockDefaultsKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: autoLockDefaultsKey)
        }
    }

    static var isAvailable: Bool {
        lockFunction != nil
    }

    @discardableResult
    static func lockIfEnabled() -> Bool {
        guard autoLockOnDisconnect else { return false }
        return lock()
    }

    @discardableResult
    static func lock() -> Bool {
        guard let lockFunction else {
            NSLog("TailRemote: lock screen API unavailable")
            return false
        }
        lockFunction()
        return true
    }
}
