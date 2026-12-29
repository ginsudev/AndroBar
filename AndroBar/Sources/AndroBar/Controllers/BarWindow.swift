//
//  BarWindow.swift
//  AndroBar
//

import AndroBarC
import UIKit

final class BarWindow: SBFTouchPassThroughWindow {

    /// Returns nil on iOS 16+ if the main screen's scene isn't connected yet.
    static func make() -> BarWindow? {
        let window: BarWindow

        if #available(iOS 16.0, *) {
            let scene = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first { $0.screen == UIScreen.main }
            guard let scene else { return nil }
            window = BarWindow(windowScene: scene, role: nil, debugName: "AndroBar")
        } else {
            window = BarWindow(screen: .main, role: nil, debugName: "AndroBar")
        }

        window.configure()
        return window
    }

    private func configure() {
        // Allow this window to show while the device is locked.
        _setSecure(true)
        // Stay above the Lock Screen, Control Centre and keyboards.
        // `.statusBar + n` fails to link with the iOS 26 SDK, so add to the raw value.
        windowLevel = UIWindow.Level(rawValue: UIWindow.Level.statusBar.rawValue + 9_999_999)
        rootViewController = BarViewController()
    }
}
