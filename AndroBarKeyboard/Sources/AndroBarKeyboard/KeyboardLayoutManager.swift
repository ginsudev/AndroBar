//
//  KeyboardLayoutManager.swift
//  AndroBarKeyboard
//

import notify
import UIKit

/// Shortens the windows that hold the keyboard, so that it sits on top of the bar.
///
/// UIKit makes these windows as tall as the screen even when the app is shorter. It works out the keyboard's
/// position from them, so apps are told the right position too.
final class KeyboardLayoutManager {
    static let shared = KeyboardLayoutManager()

    /// The tallest bar that AndroBar's settings allow.
    private static let maximumBarHeight: CGFloat = 100

    /// `UIRemoteKeyboardWindow`, which holds the keyboard, is a subclass of this.
    private let windowClass: AnyClass? = NSClassFromString("UITextEffectsWindow")
    private let windows = NSHashTable<UIWindow>.weakObjects()
    private var token = NOTIFY_TOKEN_INVALID

    private init() { }

    /// The space the bar takes up, or 0 while it's hidden. AndroBar publishes this from SpringBoard.
    private var reservedHeight: CGFloat {
        var state: UInt64 = 0
        guard token != NOTIFY_TOKEN_INVALID, notify_get_state(token, &state) == NOTIFY_STATUS_OK else { return 0 }
        return min(CGFloat(state), Self.maximumBarHeight)
    }

    func canResize(_ window: UIWindow) -> Bool {
        windowClass.map(window.isKind) ?? false
    }

    /// The frame to use in place of the one UIKit asked for. Other sizes, including landscape, are left alone.
    func frame(for window: UIWindow, replacing frame: CGRect) -> CGRect {
        guard canResize(window) else { return frame }
        windows.add(window)
        observeBarIfNeeded()

        let screen = UIScreen.main.fixedCoordinateSpace.bounds.size
        guard frame.width == screen.width,
              frame.height >= screen.height - Self.maximumBarHeight
        else { return frame }

        var newFrame = frame
        newFrame.size.height = screen.height - reservedHeight
        return newFrame
    }

    func update(_ window: UIWindow) {
        let newFrame = frame(for: window, replacing: window.frame)
        guard newFrame != window.frame else { return }
        window.frame = newFrame
    }

    /// UIKit measures from the bottom of the screen, so it leaves out the part of the keyboard that would be
    /// under the bar. Put that back, without going over the keyboard's full height.
    func coveredHeight(replacing height: CGFloat, keyboards: NSObject) -> CGFloat {
        observeBarIfNeeded()
        guard height > 0, let fullHeight = keyboardHeight(from: keyboards), fullHeight > height else { return height }
        return min(height + reservedHeight, fullHeight)
    }

    private func keyboardHeight(from keyboards: NSObject) -> CGFloat? {
        guard keyboards.responds(to: Selector(("currentState"))),
              let state = keyboards.value(forKey: "currentState") as? NSObject,
              state.responds(to: Selector(("keyboardPosition"))),
              let position = state.value(forKey: "keyboardPosition") as? CGRect
        else { return nil }
        return position.height
    }

    /// Waits for the first keyboard, so that apps without one do no extra work.
    private func observeBarIfNeeded() {
        guard token == NOTIFY_TOKEN_INVALID else { return }
        notify_register_dispatch("com.ginsu.androbar.reservedHeight", &token, .main) { [weak self] _ in
            self?.windows.allObjects.forEach { self?.update($0) }
        }
    }
}
