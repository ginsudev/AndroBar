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
            // Without the bar's Home button, the system gestures are the only way out.
            guard PreferenceManager.shared.settings.behaviour.disableGestures,
                  BarManager.shared.isActive,
                  BarManager.shared.isShown
            else { return orig.shouldBeginBottomEdgePanGesture(recogniser) }
            return false
        }
    }
}
