//
//  FloatingDockHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// Moves the iPad's floating dock up to make room for the bar.
@HookGroup
final class FloatingDockHooks {
    private static var barHeight: CGFloat {
        PreferenceManager.shared.settings.appearance.barHeight
    }

    @ClassHook("SBFloatingDockWindow", type: SBFloatingDockWindow.self)
    final class SBFloatingDockWindow_Hook {

        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            let screen = UIScreen.main.bounds
            if screen.height > screen.width {
                target.frame.size = CGSize(width: screen.width, height: screen.height - FloatingDockHooks.barHeight)
            }
            target.center = CGPoint(x: screen.midX, y: screen.midY)
        }
    }
}
