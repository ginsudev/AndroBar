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
        HomeScreenLayoutHooks.activate()
        LumaHooks.activate()
        GestureHooks.activate()
        SwitcherHooks.activate()

        if UIDevice.currentIsIPad() {
            StatusBarHooks.activate()
        }
    }
}
