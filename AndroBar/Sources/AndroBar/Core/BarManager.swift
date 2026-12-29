//
//  BarManager.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Owns the bar's window, decides when it's visible, and tracks app history for the back button.
final class BarManager {
    static let shared = BarManager()

    let viewModel = BarView.ViewModel()

    /// Whether the bar is on screen. False in blacklisted apps, or while the keyboard replaces it.
    var isActive: Bool {
        window != nil && !isBlacklistedAppInFront && !isKeyboardVisible
    }

    /// Whether an app should end above the bar, rather than fill the screen.
    func reservesSpace(in identifier: String?) -> Bool {
        guard let identifier else { return false }
        return !viewModel.isCollapsed && !behaviour.blacklistedApps.contains(identifier)
    }

    /// Whether SpringBoard's own windows should end above the bar.
    var reservesSpaceInSpringBoard: Bool {
        !viewModel.isCollapsed && !isBlacklistedAppInFront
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
            viewModel.adapt(to: .dark, opacity: 0.6)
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

// MARK: - Swipe to hide / show

extension BarManager {
    func collapse() {
        guard !viewModel.isCollapsed else { return }
        viewModel.isCollapsed = true
        AppLayoutManager.shared.updateForegroundApps()
        WindowLayoutManager.shared.updateWindows()
        HapticManager.playHaptic(.medium)
    }

    /// Shows the bar again if a bottom edge swipe started where the bar would be.
    func expandIfNeeded(for recogniser: UIPanGestureRecognizer) {
        guard viewModel.isCollapsed,
              let controller = window?.rootViewController as? BarViewController,
              controller.barFrame.contains(recogniser.location(in: recogniser.view))
        else { return }
        viewModel.isCollapsed = false
        AppLayoutManager.shared.updateForegroundApps()
        WindowLayoutManager.shared.updateWindows()
        HapticManager.playHaptic(.medium)
    }
}

// MARK: - History

extension BarManager {
    /// The app the back button should open: the previous app, or the last one used when on the home screen.
    func backIdentifier(isInApplication: Bool) -> String? {
        isInApplication ? previousIdentifier : currentIdentifier
    }
}
