//
//  HomeScreenControllerResolver.swift
//  AndroBar
//

import AndroBarC

/// Finds the controller for the Home Screen, Today View and App Library.
enum HomeScreenControllerResolver {
    static func resolve() -> SBHomeScreenControlling? {
        // The scene has this on iOS 18 too, but it's nil there.
        if #available(iOS 26.0, *) {
            return MainWindowSceneResolver.resolve()?.homeScreenController()
        }
        return SBIconController.sharedInstance()
    }
}
