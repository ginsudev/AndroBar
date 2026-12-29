//
//  BarManager.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Owns the bar's window and decides when it's visible.
final class BarManager {
    static let shared = BarManager()

    /// Whether the user has hidden the bar from Control Center.
    private var isCollapsed = false

    /// Whether the bar is on screen. False in blacklisted apps.
    var isActive: Bool {
        window != nil && !isBlacklistedAppInFront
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
    }

    /// - Parameter application: The app in front, or nil for the home screen, lock screen, etc.
    func frontApplicationDidChange(_ application: SBApplication?) {
        isBlacklistedAppInFront = application?.bundleIdentifier.map(behaviour.blacklistedApps.contains) ?? false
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
