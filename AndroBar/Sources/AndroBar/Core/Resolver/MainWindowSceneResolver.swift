//
//  MainWindowSceneResolver.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Finds the scene that holds SpringBoard's controllers for the main display.
enum MainWindowSceneResolver {
    @available(iOS 16.0, *)
    static func resolve() -> SBWindowScene? {
        (UIApplication.shared as? SpringBoard)?.embeddedDisplayWindowScene()
    }
}
