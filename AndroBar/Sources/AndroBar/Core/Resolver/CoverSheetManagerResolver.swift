//
//  CoverSheetManagerResolver.swift
//  AndroBar
//

import AndroBarC

/// Finds what shows the Lock Screen and Notification Centre.
enum CoverSheetManagerResolver {
    static func resolve() -> SBCoverSheetPresentationManager? {
        if #available(iOS 27.0, *) {
            return MainWindowSceneResolver.resolve()?.coverSheetPresentationManager()
        }
        return SBCoverSheetPresentationManager.sharedInstance()
    }
}
