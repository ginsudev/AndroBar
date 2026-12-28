//
//  HomeScreenLayoutHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import GSCore
import Shook
import UIKit

/// Moves the bottom of the home screen up to make room for the bar.
@HookGroup
final class HomeScreenLayoutHooks {
    private static var barHeight: CGFloat {
        PreferenceManager.shared.settings.appearance.barHeight
    }

    @ClassHook("SBDockView", type: SBDockView.self)
    final class SBDockView_Hook {

        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            target.frame.origin.y = UIScreen.main.bounds.height - target.frame.height - HomeScreenLayoutHooks.barHeight
        }
    }

    @ClassHook("SBIconListPageControl", type: SBIconListPageControl.self)
    final class SBIconListPageControl_Hook {
        private static let isDockSearchInstalled = Ecosystem.isInstalled(tweak: .dockSearch)

        @Hook("didMoveToWindow")
        func didMoveToWindow() {
            orig.didMoveToWindow()
            // DockSearch positions the page dots itself.
            guard target.delegate is SBRootFolderView, !Self.isDockSearchInstalled else { return }
            target.transform = CGAffineTransform(translationX: 0, y: -HomeScreenLayoutHooks.barHeight)
            target._setCustomVerticalPadding(5)
        }
    }

    @ClassHook("SBFloatingDockWindow", type: SBFloatingDockWindow.self)
    final class SBFloatingDockWindow_Hook {

        @Hook("layoutSubviews")
        func layoutSubviews() {
            orig.layoutSubviews()
            let screen = UIScreen.main.bounds
            if screen.height > screen.width {
                target.frame.size = CGSize(width: screen.width, height: screen.height - HomeScreenLayoutHooks.barHeight)
            }
            target.center = CGPoint(x: screen.midX, y: screen.midY)
        }
    }
}
