//
//  ControlCentreControllerResolver.swift
//  AndroBar
//

import AndroBarC

/// Finds the controller for Control Centre.
enum ControlCentreControllerResolver {
    static func resolve() -> SBControlCenterController? {
        if #available(iOS 18.0, *) {
            return MainWindowSceneResolver.resolve()?.controlCenterController()
        }
        return SBControlCenterController.sharedInstance()
    }
}
