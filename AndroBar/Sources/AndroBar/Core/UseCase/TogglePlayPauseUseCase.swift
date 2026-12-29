//
//  TogglePlayPauseUseCase.swift
//  AndroBar
//

import AndroBarC

/// Plays or pauses the current media.
struct TogglePlayPauseUseCase {
    func callAsFunction() {
        SBMediaController.sharedInstance()?.togglePlayPause(forEventSource: 0)
    }
}
