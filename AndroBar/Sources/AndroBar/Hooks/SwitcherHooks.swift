//
//  SwitcherHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// Hides app suggestions in the app switcher, which would sit behind the bar.
@HookGroup
final class SwitcherHooks {

    @ClassHook("SBSwitcherAppSuggestionViewController", type: UIViewController.self)
    final class SBSwitcherAppSuggestionViewController_Hook {

        @Hook("showSuggestions")
        func showSuggestions() -> Bool {
            false
        }

        @Hook("setShowSuggestions:")
        func setShowSuggestions(_ show: Bool) {
            orig.setShowSuggestions(false)
        }
    }
}
