//
//  AndroBar.swift
//  AndroBar
//

import AndroBarC
import UIKit

// MARK: - Tweak

@objc(AndroBarTweak)
@objcMembers
public final class AndroBarTweak: NSObject {

    /// Runs while the tweak is still being loaded. Don't use UIKit here, such as `UIDevice.current`: on iOS 15 it can
    /// deadlock SpringBoard, which leaves a black screen.
    public static func setup() {
        PreferenceManager.shared.loadSettings()
        guard PreferenceManager.shared.settings.isEnabled else { return }

        LifecycleHooks.activate()
        FloatingDockHooks.activate()
        WindowLayoutHooks.activate()
        AppLayoutHooks.activate()
        if #available(iOS 16.0, *) {
            AppSnapshotHooks.activate()
        } else {
            AppSnapshotHooks15.activate()
        }
        if #available(iOS 27.0, *) {
            AppSceneHooks27.activate()
            SpotlightKeyboardHooks.activate()
        } else {
            AppSceneHooks.activate()
        }
        HomeBarHooks.activate()
        GestureHooks.activate()
        SwitcherHooks.activate()
        StatusBarHooks.activate()
    }

    // MARK: Used by the Control Center toggle

    public static func isBarShown() -> Bool {
        BarManager.shared.isShown
    }

    public static func setBarShown(_ isShown: Bool) {
        BarManager.shared.setShown(isShown)
    }
}
