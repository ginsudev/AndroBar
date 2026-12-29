//
//  ToggleReachabilityUseCase.swift
//  AndroBar
//

import AndroBarC

/// Pulls the screen down within reach, or puts it back.
struct ToggleReachabilityUseCase {
    func callAsFunction() {
        if #available(iOS 27.0, *) {
            // Nil if the device doesn't support it.
            MainWindowSceneResolver.resolve()?.reachabilityController()?.toggleReachability()
        } else {
            SBReachabilityManager.sharedInstance()?.toggleReachability()
        }
    }
}
