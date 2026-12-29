//
//  WindowLayoutHooks.swift
//  AndroBar
//

import CydiaSubstrate
import Shook
import UIKit

/// Makes room for the bar on the home screen, in Control Centre, and below alerts and screenshot previews.
@HookGroup
final class WindowLayoutHooks {

    @ClassHook("UIWindow", type: UIWindow.self)
    final class UIWindow_Hook {

        @Hook("setFrame:")
        func setFrame(_ frame: CGRect) {
            orig.setFrame(WindowLayoutManager.shared.frame(for: target, replacing: frame))
        }

        /// Windows are created at full size without `setFrame:` being called.
        @Hook("setHidden:")
        func setHidden(_ isHidden: Bool) {
            orig.setHidden(isHidden)
            guard !isHidden else { return }
            WindowLayoutManager.shared.update(target)
        }

        /// Rotation may resize a window without calling `setFrame:`.
        @Hook("_rotateToBounds:withAnimator:transitionContext:")
        func rotate(to bounds: CGRect, withAnimator animator: AnyObject?, transitionContext context: AnyObject?) {
            orig.rotate(to: bounds, withAnimator: animator, transitionContext: context)
            WindowLayoutManager.shared.update(target)
        }
    }
}
