//
//  WindowLayoutHooks.swift
//  AndroBar
//

import AndroBarC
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

    /// The blurred Home Screen behind the app switcher.
    @ClassHook("SBHomeScreenBackdropView", type: UIView.self)
    final class SBHomeScreenBackdropView_Hook {

        /// The blur is swapped for a picture of the whole screen, which would be squashed to fit the shortened window.
        /// That showed the unblurred part from behind the bar.
        @Hook("initWithFrame:materialRecipe:scaleAdjustment:")
        func initialise(_ frame: CGRect, materialRecipe: Int, scaleAdjustment: AnyObject?) -> AnyObject? {
            let view = orig.initialise(frame, materialRecipe: materialRecipe, scaleAdjustment: scaleAdjustment)
            for case let imageView as UIImageView in (view as? UIView)?.subviews ?? [] {
                imageView.contentMode = .top
            }
            return view
        }
    }
}

/// Puts the keyboard in the right place in Spotlight on iOS 27, where it comes from another process.
@HookGroup
final class SpotlightKeyboardHooks {

    @ClassHook("SBSpotlightMultiplexingViewController", type: SBSpotlightMultiplexingViewController.self)
    final class SBSpotlightMultiplexingViewController_Hook {

        /// This centres the keyboard in Spotlight, but it's always as tall as the screen, so it would be too high
        /// when Spotlight is shortened.
        @Hook("viewDidLayoutSubviews")
        func viewDidLayoutSubviews() {
            orig.viewDidLayoutSubviews()

            let screen = UIScreen.main.fixedCoordinateSpace.bounds
            guard let view = target.view, view.bounds.width == screen.width,
                  let keyboard = target.inputUIView, keyboard.superview == view
            else { return }
            keyboard.center.y = screen.midY
        }
    }
}
