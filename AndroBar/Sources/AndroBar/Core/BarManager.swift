//
//  BarManager.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Owns the bar's window, decides when it's visible, and tracks app history for the back button.
final class BarManager {
    static let shared = BarManager()

    /// Whether the user has hidden the bar from Control Center.
    private var isCollapsed = false

    /// Whether the bar is on screen. False in blacklisted apps, or while the keyboard replaces it.
    var isActive: Bool {
        window != nil && !isBlacklistedAppInFront && !isKeyboardVisible
    }

    /// Whether an app should end above the bar, rather than fill the screen.
    func reservesSpace(in identifier: String?) -> Bool {
        guard let identifier else { return false }
        return !isCollapsed && !behaviour.blacklistedApps.contains(identifier)
    }

    /// Whether SpringBoard's own windows should end above the bar.
    var reservesSpaceInSpringBoard: Bool {
        !isCollapsed && !isBlacklistedAppInFront
    }

    private var window: BarWindow?
    private var isBlacklistedAppInFront = false
    private var isKeyboardVisible = false

    private var previousIdentifier: String?
    private var currentIdentifier: String?

    private var behaviour: Settings.Behaviour {
        PreferenceManager.shared.settings.behaviour
    }

    private init() { }
}

// MARK: - Lifecycle

extension BarManager {
    func start() {
        updateWindow()

        // The main scene may not be connected yet when SpringBoard finishes launching.
        observe(UIScene.willConnectNotification) { [weak self] in
            self?.updateWindow()
        }

        guard !behaviour.showOnKeyboard else { return }

        observe(UIResponder.keyboardWillShowNotification) { [weak self] in
            self?.isKeyboardVisible = true
            self?.updateWindow()
        }
        observe(UIResponder.keyboardWillHideNotification) { [weak self] in
            self?.isKeyboardVisible = false
            self?.updateWindow()
        }
    }

    /// - Parameter application: The app in front, or nil for the home screen, lock screen, etc.
    func frontApplicationDidChange(_ application: SBApplication?) {
        // The hide notification can be missed if an app closes with its keyboard open.
        isKeyboardVisible = false

        if let identifier = application?.bundleIdentifier {
            if identifier != currentIdentifier {
                previousIdentifier = currentIdentifier
                currentIdentifier = identifier
            }
            isBlacklistedAppInFront = behaviour.blacklistedApps.contains(identifier)
        } else {
            isBlacklistedAppInFront = false
        }

        updateWindow()
    }

    private func updateWindow() {
        if window == nil {
            window = .make()
        }
        window?.isHidden = !isActive
        WindowLayoutManager.shared.updateWindows()
    }

    private func observe(_ name: Notification.Name, handler: @escaping () -> Void) {
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
            handler()
        }
    }
}

// MARK: - Hide / show

extension BarManager {
    /// Whether the user has the bar showing. False if the tweak is turned off.
    var isShown: Bool {
        window != nil && !isCollapsed
    }

    func setShown(_ isShown: Bool) {
        guard let window, isShown == isCollapsed else { return }
        isCollapsed = !isShown
        (window.rootViewController as? BarViewController)?.isBarHidden = isCollapsed
        AppLayoutManager.shared.updateForegroundApps()
        WindowLayoutManager.shared.updateWindows()
    }
}

// MARK: - History

extension BarManager {
    /// The app the back button should open: the previous app, or the last one used when on the home screen.
    func backIdentifier(isInApplication: Bool) -> String? {
        isInApplication ? previousIdentifier : currentIdentifier
    }
}
