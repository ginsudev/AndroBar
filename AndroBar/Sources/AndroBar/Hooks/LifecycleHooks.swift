//
//  LifecycleHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

@HookGroup
final class LifecycleHooks {

    @ClassHook("SpringBoard", type: SpringBoard.self)
    final class SpringBoard_Hook {

        @Hook("applicationDidFinishLaunching:")
        func applicationDidFinishLaunching(_ application: AnyObject?) {
            orig.applicationDidFinishLaunching(application)
            BarManager.shared.start()
        }

        /// The display is only an `SBApplication` when an app is in front.
        @Hook("frontDisplayDidChange:")
        func frontDisplayDidChange(_ display: AnyObject?) {
            orig.frontDisplayDidChange(display)
            let application = display as? SBApplication
            AppHistoryManager.shared.frontApplicationDidChange(application)
            BarManager.shared.frontApplicationDidChange(application)
        }
    }
}
