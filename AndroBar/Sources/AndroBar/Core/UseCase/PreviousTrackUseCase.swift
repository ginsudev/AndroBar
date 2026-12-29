//
//  PreviousTrackUseCase.swift
//  AndroBar
//

import AndroBarC

/// Goes to the previous track.
struct PreviousTrackUseCase {
    func callAsFunction() {
        SBMediaController.sharedInstance()?.changeTrack(-1, eventSource: 0)
    }
}
