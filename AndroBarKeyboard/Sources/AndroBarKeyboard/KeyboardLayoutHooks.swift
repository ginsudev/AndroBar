//
//  KeyboardLayoutHooks.swift
//  AndroBarKeyboard
//

import CydiaSubstrate
import Shook
import UIKit

@HookGroup
final class KeyboardLayoutHooks {

    @ClassHook("UIWindow", type: UIWindow.self)
    final class UIWindow_Hook {

        @Hook("setFrame:")
        func setFrame(_ frame: CGRect) {
            orig.setFrame(KeyboardLayoutManager.shared.frame(for: target, replacing: frame))
        }

        /// Windows are created at full size without `setFrame:` being called.
        @Hook("setHidden:")
        func setHidden(_ isHidden: Bool) {
            orig.setHidden(isHidden)
            guard !isHidden else { return }
            KeyboardLayoutManager.shared.update(target)
        }
    }

    @ClassHook("_UIRemoteKeyboards", type: NSObject.self)
    final class UIRemoteKeyboards_Hook {

        /// How much of the app the keyboard covers, which decides the height that apps are told.
        @Hook("intersectionHeightForWindowScene:isLocalMinimumHeightOut:ignoreHorizontalOffset:")
        func intersectionHeight(
            for scene: AnyObject?,
            isLocalMinimumHeightOut: UnsafeMutableRawPointer?,
            ignoreHorizontalOffset: Bool
        ) -> CGFloat {
            let height = orig.intersectionHeight(
                for: scene,
                isLocalMinimumHeightOut: isLocalMinimumHeightOut,
                ignoreHorizontalOffset: ignoreHorizontalOffset
            )
            return KeyboardLayoutManager.shared.coveredHeight(replacing: height, keyboards: target)
        }
    }
}
