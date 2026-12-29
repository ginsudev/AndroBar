//
//  WindowLayoutManager.swift
//  AndroBar
//

import notify
import UIKit

/// Shortens SpringBoard's own windows so that they end where the bar begins.
///
/// The windows' contents lay themselves out to fit. The wallpaper and the app switcher stay full size.
final class WindowLayoutManager {
    static let shared = WindowLayoutManager()

    /// Names differ between iOS versions, so any that don't exist are skipped.
    private let classes: [AnyClass] = [
        "SBHomeScreenWindow",
        "SBControlCenterWindow",
        "SBAlertItemWindow",
        "SBOldAlertItemWindow",
        "SSScreenshotsWindow"
    ].compactMap(NSClassFromString)

    private let windows = NSHashTable<UIWindow>.weakObjects()

    private var token = NOTIFY_TOKEN_INVALID

    private init() { }

    func canResize(_ window: UIWindow) -> Bool {
        classes.contains { window.isKind(of: $0) }
    }

    /// The frame to use in place of the one SpringBoard asked for.
    func frame(for window: UIWindow, replacing frame: CGRect) -> CGRect {
        guard canResize(window) else { return frame }
        windows.add(window)

        // The bar stays at the bottom of the screen in portrait, so rotated windows are left alone.
        let screen = UIScreen.main.fixedCoordinateSpace.bounds
        let barHeight = PreferenceManager.shared.settings.appearance.barHeight
        guard frame.width == screen.width,
              frame.height == screen.height || frame.height == screen.height - barHeight
        else { return frame }

        var newFrame = screen
        newFrame.size.height -= BarManager.shared.reservesSpaceInSpringBoard ? barHeight : 0
        return newFrame
    }

    /// Resizes every window after the bar is hidden or shown.
    func updateWindows() {
        windows.allObjects.forEach(update)
        publishReservedHeight()
    }

    /// Tells AndroBarScreenshots how much space to leave, because the screenshot editor is a separate app.
    private func publishReservedHeight() {
        let name = "com.ginsu.androbar.reservedHeight"
        if token == NOTIFY_TOKEN_INVALID {
            notify_register_check(name, &token)
        }
        let barHeight = PreferenceManager.shared.settings.appearance.barHeight
        let height = BarManager.shared.reservesSpaceInSpringBoard ? UInt64(max(barHeight, 0).rounded()) : 0

        var current: UInt64 = 0
        notify_get_state(token, &current)
        guard height != current else { return }
        notify_set_state(token, height)
        notify_post(name)
    }

    func update(_ window: UIWindow) {
        let newFrame = frame(for: window, replacing: window.frame)
        guard newFrame != window.frame else { return }
        window.frame = newFrame
    }
}
