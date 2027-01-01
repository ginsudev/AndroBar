//
//  StatusBarHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// iPad only. Stops the status bar running under the bar in landscape.
@HookGroup
final class StatusBarHooks {

    @ClassHook("_UIStatusBar", type: UIView.self)
    final class UIStatusBar_Hook {

        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            guard UIDevice.current.userInterfaceIdiom == .pad else { return }
            let screen = UIScreen.main.bounds
            guard screen.width > screen.height else { return }
            target.frame.size.width = screen.width - PreferenceManager.shared.settings.appearance.barHeight
        }
    }
}
