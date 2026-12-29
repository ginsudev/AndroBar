//
//  HomeBarHooks.swift
//  AndroBar
//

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
}
