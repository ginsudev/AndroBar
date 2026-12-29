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

    public static func setup() {
        PreferenceManager.shared.loadSettings()
        guard PreferenceManager.shared.settings.isEnabled else { return }

        LifecycleHooks.activate()
        FloatingDockHooks.activate()
        WindowLayoutHooks.activate()
        AppLayoutHooks.activate()
        HomeBarHooks.activate()
        GestureHooks.activate()
        SwitcherHooks.activate()

        if UIDevice.current.userInterfaceIdiom == .pad {
            StatusBarHooks.activate()
        }
    }
}
