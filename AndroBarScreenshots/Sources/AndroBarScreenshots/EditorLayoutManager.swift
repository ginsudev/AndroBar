//
//  EditorLayoutManager.swift
//  AndroBarScreenshots
//

import notify
import UIKit

/// Shortens the screenshot editor so that it ends where the bar begins.
final class EditorLayoutManager {
    static let shared = EditorLayoutManager()

    /// The tallest bar that AndroBar's settings allow.
    private static let maximumBarHeight: CGFloat = 100

    private let windows = NSHashTable<UIWindow>.weakObjects()
    private var token = NOTIFY_TOKEN_INVALID

    private init() { }

    /// The space the bar takes up, or 0 while it's hidden. AndroBar publishes this from SpringBoard,
    /// because this app's sandbox may not let it read AndroBar's preferences.
    private var reservedHeight: CGFloat {
        var state: UInt64 = 0
        guard token != NOTIFY_TOKEN_INVALID, notify_get_state(token, &state) == NOTIFY_STATUS_OK else { return 0 }
        return min(CGFloat(state), Self.maximumBarHeight)
    }

    func start() {
        notify_register_dispatch("com.ginsu.androbar.reservedHeight", &token, .main) { [weak self] _ in
            self?.windows.allObjects.forEach { self?.update($0) }
        }
    }

    /// The size to use in place of the full screen. Other sizes, including landscape, are left alone.
    func size(replacing size: CGSize) -> CGSize {
        let screen = UIScreen.main.fixedCoordinateSpace.bounds.size
        guard size.width == screen.width, size.height >= screen.height - Self.maximumBarHeight else { return size }
        return CGSize(width: size.width, height: screen.height - reservedHeight)
    }

    func frame(for window: UIWindow, replacing frame: CGRect) -> CGRect {
        windows.add(window)
        return CGRect(origin: frame.origin, size: size(replacing: frame.size))
    }

    func update(_ window: UIWindow) {
        let newFrame = frame(for: window, replacing: window.frame)
        guard newFrame != window.frame else { return }
        window.frame = newFrame
    }
}
