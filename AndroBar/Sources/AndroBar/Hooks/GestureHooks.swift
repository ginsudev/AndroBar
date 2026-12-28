//
//  GestureHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

@HookGroup
final class GestureHooks {

    @ClassHook("SBFluidSwitcherGestureManager", type: NSObject.self)
    final class SBFluidSwitcherGestureManager_Hook {

        @Hook("_shouldBeginBottomEdgePanGesture:")
        func shouldBeginBottomEdgePanGesture(_ recogniser: UIPanGestureRecognizer) -> Bool {
            // Without the bar (e.g. in blacklisted apps), the system gestures are the only way out.
            guard BarManager.shared.isActive else {
                return orig.shouldBeginBottomEdgePanGesture(recogniser)
            }

            switch PreferenceManager.shared.settings.behaviour.gestureMode {
            case .stock:
                return orig.shouldBeginBottomEdgePanGesture(recogniser)
            case .showHide:
                BarManager.shared.expandIfNeeded(for: recogniser)
                return false
            case .nothing:
                return false
            }
        }
    }
}
