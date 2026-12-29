//
//  AndroBarScreenshots.swift
//  AndroBarScreenshots
//

import Foundation

/// Loads into the app that draws the screenshot editor, which SpringBoard can't resize from outside.
@objc(AndroBarScreenshotsTweak)
@objcMembers
public final class AndroBarScreenshotsTweak: NSObject {

    public static func setup() {
        EditorLayoutManager.shared.start()
        EditorLayoutHooks.activate()
    }
}
