//
//  Settings+Types.swift
//  AndroBar
//

import GSCore
import UIKit

extension Settings {
    struct Appearance {
        let barHeight: Double
        let barColour: UIColor
        let themeName: String
        let useOriginalImage: Bool
        let dotIcons: Bool

        var themePath: String {
            "/Library/Application Support/AndroBar/Themes/\(themeName)/".rootify
        }
    }

    struct Behaviour {
        let backStyle: BackStyle
        /// Whether to turn off the swipes from the bottom edge that replace the Home button.
        let disableGestures: Bool
        let hapticStyle: HapticStyle
        let useRipple: Bool
        let blacklistedApps: Set<String>
    }

    struct Buttons {
        let positions: [BarItem]
        let actions: [BarItem: ButtonAction]
        let apps: [BarItem: String]
        let colours: [BarItem: UIColor]
    }

    /// How the back button behaves.
    enum BackStyle: Int {
        /// Goes back a step inside the app, then to the app that opened it, then Home.
        case android = 0
        /// Goes back a step inside the app, then to the last app used.
        case hybrid = 1
        /// Goes to the last app used, without going back inside apps.
        case lastApp = 2
    }

    enum HapticStyle: Int {
        case none = 1
        case light = 2
        case soft = 3
        case medium = 4
        case heavy = 5
        case rigid = 6

        var feedbackStyle: UIImpactFeedbackGenerator.FeedbackStyle? {
            switch self {
            case .none: return nil
            case .light: return .light
            case .soft: return .soft
            case .medium: return .medium
            case .heavy: return .heavy
            case .rigid: return .rigid
            }
        }
    }

    enum BarItem: String, CaseIterable, Identifiable {
        case actionOne = "ActionOne"
        case back = "Back"
        case home = "Home"
        case switcher = "Switcher"
        case actionTwo = "ActionTwo"

        var id: Self { self }

        /// File name of the item's image inside a theme. Only navigation items are themed.
        var themeImageName: String? {
            switch self {
            case .back: return "back.png"
            case .home: return "home.png"
            case .switcher: return "switcher.png"
            case .actionOne, .actionTwo: return nil
            }
        }

        /// Drops unknown and duplicate items, then appends any that are missing.
        static func sanitised(_ rawValues: [String]) -> [BarItem] {
            var items: [BarItem] = []
            for item in rawValues.compactMap(BarItem.init(rawValue:)) + allCases where !items.contains(item) {
                items.append(item)
            }
            return items
        }
    }

    enum ButtonAction: Int {
        case none = 0
        case playPauseMusic = 1
        case previousTrack = 2
        case nextTrack = 3
        case appLibrary = 4
        case todayView = 5
        case spotlight = 6
        case controlCentre = 7
        case toggleOrientationLock = 8
        case toggleFlashlight = 9
        case toggleReachability = 10
        case openApplication = 11
        // Navigation
        case back = 100
        case home = 101
        case switcher = 102

        var systemImageName: String? {
            switch self {
            case .playPauseMusic: return "playpause.fill"
            case .previousTrack: return "backward.fill"
            case .nextTrack: return "forward.fill"
            case .appLibrary: return "square.grid.2x2.fill"
            case .todayView: return "list.bullet.below.rectangle"
            case .spotlight: return "magnifyingglass"
            case .controlCentre: return "square.grid.3x3.fill"
            case .toggleOrientationLock: return "lock.fill"
            case .toggleFlashlight: return "flashlight.on.fill"
            case .toggleReachability: return "menubar.arrow.down.rectangle"
            case .none, .openApplication, .back, .home, .switcher: return nil
            }
        }
    }
}
