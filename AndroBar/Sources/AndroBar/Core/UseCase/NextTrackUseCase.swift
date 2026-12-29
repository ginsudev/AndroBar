//
//  NextTrackUseCase.swift
//  AndroBar
//

import AndroBarC

/// Goes to the next track.
struct NextTrackUseCase {
    func callAsFunction() {
        SBMediaController.sharedInstance()?.changeTrack(1, eventSource: 0)
    }
}
