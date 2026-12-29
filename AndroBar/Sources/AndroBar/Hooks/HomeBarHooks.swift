//
//  HomeBarHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// Hides the system home bar, which would otherwise show on top of AndroBar.
@HookGroup
final class HomeBarHooks {

    @ClassHook("SBFHomeGrabberSettings", type: NSObject.self)
    final class SBFHomeGrabberSettings_Hook {

        @Hook("isEnabled")
        func isEnabled() -> Bool {
            false
        }
    }

    /// Before iOS 26, the one in Spotlight ignores the setting above.
    @ClassHook("SBHomeGrabberView", type: SBHomeGrabberView.self)
    final class SBHomeGrabberView_Hook {

        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            guard !target.isHidden else { return }
            target.setHidden(true, forReason: "AndroBar", withAnimationSettings: nil)
        }
    }
}
