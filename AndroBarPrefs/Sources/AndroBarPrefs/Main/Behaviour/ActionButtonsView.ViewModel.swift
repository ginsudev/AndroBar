//
//  ActionButtonsView.ViewModel.swift
//  AndroBarPrefs
//

import Foundation

extension ActionButtonsView {
    /// Raw values match `Settings.ButtonAction` in the tweak.
    enum Action: Int, CaseIterable {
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

        var title: String {
            switch self {
            case .none: return Copy.none
            case .playPauseMusic: return Copy.playPause
            case .previousTrack: return Copy.previousTrack
            case .nextTrack: return Copy.nextTrack
            case .appLibrary: return Copy.appLibrary
            case .todayView: return Copy.todayView
            case .spotlight: return Copy.spotlight
            case .controlCentre: return Copy.controlCentre
            case .toggleOrientationLock: return Copy.orientationLock
            case .toggleFlashlight: return Copy.flashlight
            case .toggleReachability: return Copy.reachability
            case .openApplication: return Copy.openApplication
            }
        }
    }
}
