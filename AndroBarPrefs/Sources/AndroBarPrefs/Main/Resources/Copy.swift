//
//  Copy.swift
//  AndroBarPrefs
//

import Foundation
import GSCore

enum Copy {
    static let appearance = "APPEARANCE".localize(bundle: .androBar)
    static let theme = "THEME".localize(bundle: .androBar)
    static let theming = "THEMING".localize(bundle: .androBar)
    static let themingDesc = "THEMING_DESC".localize(bundle: .androBar)
    static let barHeight = "BAR_HEIGHT".localize(bundle: .androBar)
    static let size = "SIZE".localize(bundle: .androBar)
    static let colouring = "COLOURING".localize(bundle: .androBar)
    static let colouringDesc = "COLOURING_DESC".localize(bundle: .androBar)
    static let bar = "BAR".localize(bundle: .androBar)
    static let back = "BACK".localize(bundle: .androBar)
    static let home = "HOME".localize(bundle: .androBar)
    static let switcher = "SWITCHER".localize(bundle: .androBar)
    static let leftAction = "LEFT_ACTION".localize(bundle: .androBar)
    static let rightAction = "RIGHT_ACTION".localize(bundle: .androBar)
    static let icons = "ICONS".localize(bundle: .androBar)
    static let noTinting = "NO_TINTING".localize(bundle: .androBar)
    static let noTintingDesc = "NO_TINTING_DESC".localize(bundle: .androBar)
    static let dotIcons = "DOT_ICONS".localize(bundle: .androBar)
    static let dotIconsDesc = "DOT_ICONS_DESC".localize(bundle: .androBar)
    static let behaviour = "BEHAVIOUR".localize(bundle: .androBar)
    static let buttons = "BUTTONS".localize(bundle: .androBar)
    static let buttonsDesc = "BUTTONS_DESC".localize(bundle: .androBar)
    static let actionButtons = "ACTION_BUTTONS".localize(bundle: .androBar)
    static let buttonOrdering = "BUTTON_ORDERING".localize(bundle: .androBar)
    static let buttonOrderingDesc = "BUTTON_ORDERING_DESC".localize(bundle: .androBar)
    static let gestures = "GESTURES".localize(bundle: .androBar)
    static let disableGestures = "DISABLE_GESTURES".localize(bundle: .androBar)
    static let disableGesturesDesc = "DISABLE_GESTURES_DESC".localize(bundle: .androBar)
    static let feedback = "FEEDBACK".localize(bundle: .androBar)
    static let hapticFeedback = "HAPTIC_FEEDBACK".localize(bundle: .androBar)
    static let none = "NONE".localize(bundle: .androBar)
    static let light = "LIGHT".localize(bundle: .androBar)
    static let soft = "SOFT".localize(bundle: .androBar)
    static let medium = "MEDIUM".localize(bundle: .androBar)
    static let heavy = "HEAVY".localize(bundle: .androBar)
    static let rigid = "RIGID".localize(bundle: .androBar)
    static let ripple = "RIPPLE".localize(bundle: .androBar)
    static let rippleDesc = "RIPPLE_DESC".localize(bundle: .androBar)
    static let blacklist = "BLACKLIST".localize(bundle: .androBar)
    static let blacklistDesc = "BLACKLIST_DESC".localize(bundle: .androBar)
    static let action = "ACTION".localize(bundle: .androBar)
    static let application = "APPLICATION".localize(bundle: .androBar)
    static let playPause = "PLAY_PAUSE".localize(bundle: .androBar)
    static let previousTrack = "PREVIOUS_TRACK".localize(bundle: .androBar)
    static let nextTrack = "NEXT_TRACK".localize(bundle: .androBar)
    static let appLibrary = "APP_LIBRARY".localize(bundle: .androBar)
    static let todayView = "TODAY_VIEW".localize(bundle: .androBar)
    static let spotlight = "SPOTLIGHT".localize(bundle: .androBar)
    static let controlCentre = "CONTROL_CENTRE".localize(bundle: .androBar)
    static let orientationLock = "ORIENTATION_LOCK".localize(bundle: .androBar)
    static let flashlight = "FLASHLIGHT".localize(bundle: .androBar)
    static let reachability = "REACHABILITY".localize(bundle: .androBar)
    static let openApplication = "OPEN_APPLICATION".localize(bundle: .androBar)

    static func customThemes(_ directory: String) -> String {
        .init(format: "CUSTOM_THEMES".localize(bundle: .androBar), directory)
    }
}
