//
//  EditorLayoutHooks.swift
//  AndroBarScreenshots
//

import CydiaSubstrate
import Shook
import UIKit

@HookGroup
final class EditorLayoutHooks {

    @ClassHook("UIWindow", type: UIWindow.self)
    final class UIWindow_Hook {

        @Hook("setFrame:")
        func setFrame(_ frame: CGRect) {
            orig.setFrame(EditorLayoutManager.shared.frame(for: target, replacing: frame))
        }

        /// Windows are created at full size without `setFrame:` being called.
        @Hook("setHidden:")
        func setHidden(_ isHidden: Bool) {
            orig.setHidden(isHidden)
            guard !isHidden else { return }
            EditorLayoutManager.shared.update(target)
        }
    }

    @ClassHook("_UIViewServiceViewControllerOperator", type: UIViewController.self)
    final class ViewServiceOperator_Hook {

        /// Sizes the editor's window and view when SpringBoard shows it.
        @Hook("__setContentSize:boundingPath:")
        func setContentSize(_ size: CGSize, boundingPath path: AnyObject?) {
            orig.setContentSize(EditorLayoutManager.shared.size(replacing: size), boundingPath: path)
        }
    }
}
