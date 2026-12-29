//
//  AndroBarApps.swift
//  AndroBarApps
//

import Foundation

/// Loads into every app, for the things that only the app itself can do. Keep it small.
@objc(AndroBarAppsTweak)
@objcMembers
public final class AndroBarAppsTweak: NSObject {

    public static func setup() {
        KeyboardLayoutHooks.activate()

        // Extensions and background processes are never what the back button is for.
        if Bundle.main.bundlePath.hasSuffix(".app"), Bundle.main.bundleIdentifier != "com.apple.springboard" {
            BackRequestListener.shared.start()
        }
    }
}
