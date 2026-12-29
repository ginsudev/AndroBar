//
//  LumaHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// The system home bar measures the brightness of what's behind it. Keep it alive but too small
/// to see, and use its readings to colour the bar.
@HookGroup
final class LumaHooks {

    @ClassHook("MTLumaDodgePillView", type: MTLumaDodgePillView.self)
    final class MTLumaDodgePillView_Hook {

        /// Apps end above the bar, so measure there rather than the empty space behind it.
        /// The transform is on the superview's layer because the home bar's own frame is often reset.
        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            let barHeight = PreferenceManager.shared.settings.appearance.barHeight
            target.superview?.layer.sublayerTransform = CATransform3DMakeTranslation(0, -barHeight, 0)
        }

        @Hook("backdropLayer:didChangeLuma:")
        func backdropLayer(_ layer: AnyObject?, didChangeLuma luma: CGFloat) {
            orig.backdropLayer(layer, didChangeLuma: luma)

            guard let settings = ABObjectIvar(target, "_settings") as? MTLumaDodgePillSettings else { return }

            if luma >= settings.brightLumaThreshold {
                BarManager.shared.viewModel.adapt(to: .light, opacity: 1)
            } else if luma <= settings.darkLumaThreshold {
                BarManager.shared.viewModel.adapt(to: .dark, opacity: 1)
            }
        }
    }

    @ClassHook("MTLumaDodgePillSettings", type: MTLumaDodgePillSettings.self)
    final class MTLumaDodgePillSettings_Hook {

        @Hook("setHeight:")
        func setHeight(_ height: CGFloat) {
            orig.setHeight(0.3)
        }

        @Hook("setMinWidth:")
        func setMinWidth(_ width: CGFloat) {
            orig.setMinWidth(0.3)
        }

        @Hook("setMaxWidth:")
        func setMaxWidth(_ width: CGFloat) {
            orig.setMaxWidth(0.3)
        }
    }

    /// Enables the home bar on devices with a home button, so that they get brightness readings too.
    @ClassHook("SBFHomeGrabberSettings", type: NSObject.self)
    final class SBFHomeGrabberSettings_Hook {

        @Hook("isEnabled")
        func isEnabled() -> Bool {
            true
        }
    }
}
