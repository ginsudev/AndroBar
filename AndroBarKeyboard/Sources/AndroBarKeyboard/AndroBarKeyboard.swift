//
//  AndroBarKeyboard.swift
//  AndroBarKeyboard
//

import Foundation

/// Loads into every app, because each one positions its own keyboard. Keep it small.
@objc(AndroBarKeyboardTweak)
@objcMembers
public final class AndroBarKeyboardTweak: NSObject {

    public static func setup() {
        KeyboardLayoutHooks.activate()
    }
}
