//
//  PreferenceStorage.swift
//  AndroBarPrefs
//

import Comet
import Foundation
import GSCore

final class PreferenceStorage: ObservableObject {
    /// Must match the path GSCore's `Ecosystem` reads, because Dodo gets the bar height from there.
    private static let registry: String = {
        let directory = "/var/mobile/Library/Preferences".rootify
        // Comet can't save if the directory is missing.
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        return directory + "/com.ginsu.androbar.plist"
    }()

    @Published(key: "isEnabled", registry: registry) var isEnabled = true

    // MARK: - Appearance
    @Published(key: "themeName", registry: registry) var themeName = "Samsung"
    @Published(key: "barHeight", registry: registry) var barHeight = 40.0
    @Published(key: "useOriginalImage", registry: registry) var useOriginalImage = false
    @Published(key: "dotIcons", registry: registry) var dotIcons = false

    // Colours
    @Published(key: "colouringStyle", registry: registry) var colouringStyle = 1
    @Published(key: "barColour", registry: registry) var barColour = "000000"
    @Published(key: "backColour", registry: registry) var backColour = "FFFFFF"
    @Published(key: "homeColour", registry: registry) var homeColour = "FFFFFF"
    @Published(key: "switcherColour", registry: registry) var switcherColour = "FFFFFF"
    @Published(key: "actionOneColour", registry: registry) var actionOneColour = "FFFFFF"
    @Published(key: "actionTwoColour", registry: registry) var actionTwoColour = "FFFFFF"

    // MARK: - Behaviour
    @Published(key: "hapticFeedback", registry: registry) var hapticFeedback = 1
    @Published(key: "useRipple", registry: registry) var useRipple = true
    @Published(key: "gestureMode", registry: registry) var gestureMode = 3
    @Published(key: "showOnKB", registry: registry) var showOnKeyboard = true
    @Published(key: "showOnLSCC", registry: registry) var showOnLockScreen = true
    @Published(key: "blacklistApps", registry: registry) var blacklistedApps: [String] = []

    // Buttons
    @Published(key: "buttonPositions", registry: registry) var buttonPositions = [
        "ActionOne",
        "Back",
        "Home",
        "Switcher",
        "ActionTwo"
    ]
    @Published(key: "actionTypeOne", registry: registry) var actionTypeOne = 1
    @Published(key: "actionTypeTwo", registry: registry) var actionTypeTwo = 3
    @Published(key: "appOne", registry: registry) var appOne = "com.apple.camera"
    @Published(key: "appTwo", registry: registry) var appTwo = "com.apple.Preferences"
}
