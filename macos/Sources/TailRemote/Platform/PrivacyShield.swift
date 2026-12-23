import AppKit
import CoreGraphics

/// Blanks every local display while remote sessions are active.
///
/// The overlay is ordered above the menu bar, marked `sharingType = .none`, and
/// its window numbers are excluded from `SCContentFilter`, so the local screen
/// goes dark without hiding the desktop from the viewer.
@MainActor
final class PrivacyShield: NSObject {
    static let shared = PrivacyShield()
    static let didChangeNotification = Notification.Name("TailRemotePrivacyShieldDidChange")

    private static let defaultsKey = "privacyShieldEnabled"

    private var windows: [NSWindow] = []
    private var sessionCount = 0
    private var enabled = UserDefaults.standard.bool(forKey: PrivacyShield.defaultsKey)

    private override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    var isEnabled: Bool { enabled }
    var isShowing: Bool { !windows.isEmpty }

    /// Window numbers for `SCContentFilter(display:excludingWindows:)`.
    var excludedWindowNumbers: Set<CGWindowID> {
        Set(windows.map { CGWindowID($0.windowNumber) })
    }

    func setEnabled(_ value: Bool) {
        guard value != enabled else { return }
        enabled = value
        UserDefaults.standard.set(value, forKey: Self.defaultsKey)
        syncWindows()
    }

    func setSessionCount(_ count: Int) {
        guard count != sessionCount else { return }
        sessionCount = count
        syncWindows()
    }

    @objc private func screenParametersChanged() {
        syncWindows()
    }

    private func syncWindows() {
        let before = Set(windows.map { CGWindowID($0.windowNumber) })
        defer {
            let after = Set(windows.map { CGWindowID($0.windowNumber) })
            if before != after {
                NotificationCenter.default.post(name: Self.didChangeNotification, object: nil)
            }
        }
        guard enabled, sessionCount > 0 else {
            hideAll()
            return
        }
        let screens = NSScreen.screens
        if screens.count != windows.count {
            hideAll()
            windows = screens.map { makeWindow(on: $0) }
            return
        }
        for (window, screen) in zip(windows, screens) {
            if window.frame != screen.frame {
                window.setFrame(screen.frame, display: true)
            }
            window.orderFrontRegardless()
        }
    }

    private func makeWindow(on screen: NSScreen) -> NSWindow {
        let window = OverlayWindow(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = .screenSaver
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        window.isOpaque = true
        window.backgroundColor = .black
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.isMovable = false
        window.isReleasedWhenClosed = false
        window.sharingType = .none
        window.title = "TailRemote Privacy Shield"
        window.orderFrontRegardless()
        return window
    }

    private func hideAll() {
        for window in windows {
            window.orderOut(nil)
        }
        windows.removeAll()
    }

    private final class OverlayWindow: NSWindow {
        override var canBecomeKey: Bool { false }
        override var canBecomeMain: Bool { false }
    }
}