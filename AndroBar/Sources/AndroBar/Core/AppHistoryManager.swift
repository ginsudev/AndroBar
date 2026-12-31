//
//  AppHistoryManager.swift
//  AndroBar
//

import AndroBarC

/// Remembers the last two apps that were in front, for the back button.
final class AppHistoryManager {
    static let shared = AppHistoryManager()

    private var currentIdentifier: String?
    private var previousIdentifier: String?

    private init() { }

    /// - Parameter application: The app in front, or nil for the home screen, lock screen, etc.
    func frontApplicationDidChange(_ application: SBApplication?) {
        guard let identifier = application?.bundleIdentifier, identifier != currentIdentifier else { return }
        previousIdentifier = currentIdentifier
        currentIdentifier = identifier
    }

    /// The app that was used before the one in front, or the last one used when on the Home Screen.
    func lastIdentifier(before frontIdentifier: String?) -> String? {
        frontIdentifier == currentIdentifier ? previousIdentifier : currentIdentifier
    }
}
