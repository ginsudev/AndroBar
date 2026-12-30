//
//  LastApplicationResolver.swift
//  AndroBar
//

import AndroBarC

/// Finds the app that was used before the one in front, or the last one used when on the Home Screen.
///
/// Nil if it isn't running any more, such as when the user has closed it in the app switcher.
enum LastApplicationResolver {
    static func resolve() -> SBApplication? {
        let frontIdentifier = FrontApplicationResolver.resolve()?.bundleIdentifier
        guard let identifier = AppHistoryManager.shared.lastIdentifier(before: frontIdentifier),
              let application = SBApplicationController.sharedInstance()?.application(withBundleIdentifier: identifier),
              application.processState?.isRunning == true
        else { return nil }
        return application
    }
}
