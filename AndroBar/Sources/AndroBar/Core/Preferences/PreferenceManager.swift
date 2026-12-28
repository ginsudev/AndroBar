//
//  PreferenceManager.swift
//  AndroBar
//

import Comet
import GSCore
import UIKit

final class PreferenceManager {
    static let shared = PreferenceManager()

    /// Must match the path GSCore's `Ecosystem` reads, because Dodo gets the bar height from there.
    private static let path = "/var/mobile/Library/Preferences/com.ginsu.androbar.plist".rootify

    private(set) var settings = Settings(withDictionary: [:])

    private init() { }

    func loadSettings() {
        settings = .init(withDictionary: URL(fileURLWithPath: Self.path).plistDict())
    }
}

struct Settings {
    let isEnabled: Bool
    let appearance: Appearance
    let behaviour: Behaviour
    let buttons: Buttons

    init(withDictionary dict: [String: Any]) {
        func value<T>(_ key: String, _ defaultValue: T) -> T {
            dict[key] as? T ?? defaultValue
        }

        func color(_ key: String, _ defaultValue: String) -> UIColor {
            UIColor(cometHex: value(key, defaultValue))
        }

        isEnabled = value("isEnabled", true)

        appearance = .init(
            colouringStyle: ColouringStyle(rawValue: value("colouringStyle", 1)) ?? .smart,
            barHeight: value("barHeight", 40.0),
            barColour: color("barColour", "000000"),
            themeName: value("themeName", "Samsung"),
            useOriginalImage: value("useOriginalImage", false),
            dotIcons: value("dotIcons", false)
        )

        behaviour = .init(
            gestureMode: GestureMode(rawValue: value("gestureMode", 3)) ?? .nothing,
            hapticStyle: HapticStyle(rawValue: value("hapticFeedback", 1)) ?? .none,
            useRipple: value("useRipple", true),
            showOnKeyboard: value("showOnKB", true),
            showOnLockScreen: value("showOnLSCC", true),
            blacklistedApps: Set(value("blacklistApps", [String]()))
        )

        let actionOne = ButtonAction(rawValue: value("actionTypeOne", 1)) ?? .playPauseMusic
        let actionTwo = ButtonAction(rawValue: value("actionTypeTwo", 3)) ?? .nextTrack

        buttons = .init(
            positions: BarItem.sanitised(value("buttonPositions", [String]())),
            actions: [
                .actionOne: actionOne,
                .back: .back,
                .home: .home,
                .switcher: .switcher,
                .actionTwo: actionTwo
            ],
            apps: [
                .actionOne: value("appOne", "com.apple.camera"),
                .actionTwo: value("appTwo", "com.apple.Preferences")
            ],
            colours: [
                .actionOne: color("actionOneColour", "FFFFFF"),
                .back: color("backColour", "FFFFFF"),
                .home: color("homeColour", "FFFFFF"),
                .switcher: color("switcherColour", "FFFFFF"),
                .actionTwo: color("actionTwoColour", "FFFFFF")
            ]
        )
    }
}
