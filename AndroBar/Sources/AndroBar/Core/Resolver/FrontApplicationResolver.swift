//
//  FrontApplicationResolver.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Finds the app in front, or nil on the Home Screen.
enum FrontApplicationResolver {
    static func resolve() -> SBApplication? {
        if #available(iOS 27.0, *) {
            let handle = SceneManagerResolver.resolve()?.externalForegroundApplicationSceneHandles()?.first
            return (handle as? SBDeviceApplicationSceneHandle)?.application
        }
        return (UIApplication.shared as? SpringBoard)?._accessibilityFrontMostApplication()
    }
}
