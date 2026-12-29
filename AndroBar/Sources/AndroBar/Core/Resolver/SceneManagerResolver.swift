//
//  SceneManagerResolver.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Finds what keeps track of the apps on the main display.
enum SceneManagerResolver {
    static func resolve() -> SBSceneManager? {
        if #available(iOS 27.0, *) {
            return (UIApplication.shared as? SpringBoard)?.sceneManager()
        }
        return SBSceneManagerCoordinator.mainDisplaySceneManager()
    }
}
