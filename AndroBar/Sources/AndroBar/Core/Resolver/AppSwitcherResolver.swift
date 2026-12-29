//
//  AppSwitcherResolver.swift
//  AndroBar
//

import AndroBarC
import Foundation

/// Finds the app switcher.
enum AppSwitcherResolver {
    static func resolve() -> SBAppSwitching? {
        if #available(iOS 16.0, *) {
            return SBMainSwitcherControllerCoordinator.sharedInstance()
        }
        // Newer SDKs don't have this class to link to.
        let switcher = (NSClassFromString("SBMainSwitcherViewController") as? NSObject.Type)?
            .perform(#selector(SBMainSwitcherControllerCoordinator.sharedInstance))?
            .takeUnretainedValue()
        return switcher.map { unsafeBitCast($0, to: SBAppSwitching.self) }
    }
}
