//
//  BackNavigator.swift
//  AndroBarApps
//

import UIKit

/// Undoes the last step inside an app, like Android's back button. Each press does one thing.
///
/// It uses the same routes as the app's own controls, so that apps can still protect unsaved changes.
/// If it isn't clear that something is safe to close, it's left alone.
struct BackNavigator {
    enum Result {
        /// Something closed, or the app was asked to close it.
        case wentBack
        /// The app doesn't allow it, or it's in the middle of an animation. The press shouldn't do anything else.
        case blocked
        /// This is the app's first screen.
        case nothingToClose
    }

    let isKeyboardVisible: Bool

    func goBack() -> Result {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) else {
            // Something from the system is on top of the app, such as a permission alert.
            return scenes.contains { $0.activationState == .foregroundInactive } ? .blocked : .nothingToClose
        }
        guard let window = frontWindow(in: scene) else { return .nothingToClose }

        if let result = closeKeyboard(in: window) ?? closeMenu(in: scene) { return result }
        return window.rootViewController.map(goBack) ?? .nothingToClose
    }

    private func frontWindow(in scene: UIWindowScene) -> UIWindow? {
        let windows = scene.windows.filter { !$0.isHidden && $0.rootViewController != nil }
        return windows.first(where: \.isKeyWindow) ?? windows.last { $0.windowLevel == .normal }
    }
}

// MARK: - Keyboard and menus

private extension BackNavigator {
    func closeKeyboard(in window: UIWindow) -> Result? {
        guard isKeyboardVisible, UIResponder.androBarFirstResponder is UIKeyInput else { return nil }
        return window.endEditing(false) ? .wentBack : .blocked
    }

    func closeMenu(in scene: UIWindowScene) -> Result? {
        guard let menuClass = NSClassFromString("_UIContextMenuContainerView"),
              scene.windows.contains(where: { $0.firstSubview(maximumDepth: 3) { $0.isKind(of: menuClass) } != nil })
        else { return nil }

        // There's no way to ask which view the menu belongs to. The others ignore this.
        for window in scene.windows {
            window.forEachSubview { view in
                view.interactions.forEach { ($0 as? UIContextMenuInteraction)?.dismissMenu() }
            }
        }
        return .wentBack
    }
}

// MARK: - Screens

private extension BackNavigator {
    /// Tries what's on top first, then works back down to `controller`.
    func goBack(from controller: UIViewController) -> Result {
        if let presented = controller.presentedViewController, presented.presentingViewController === controller {
            guard !presented.isBeingPresented, !presented.isBeingDismissed else { return .blocked }
            let result = goBack(from: presented)
            return result == .nothingToClose ? close(presented) : result
        }

        for child in visibleChildren(of: controller) {
            let result = goBack(from: child)
            if result != .nothingToClose { return result }
        }

        if let navigationController = controller as? UINavigationController {
            return pop(navigationController)
        }
        if let tabBarController = controller as? UITabBarController {
            return selectFirstTab(of: tabBarController)
        }
        if controller is UISplitViewController {
            return .nothingToClose
        }
        return goBackInWebView(of: controller)
    }

    func visibleChildren(of controller: UIViewController) -> [UIViewController] {
        switch controller {
        case let controller as UINavigationController:
            return controller.topViewController.map { [$0] } ?? []
        case let controller as UITabBarController:
            return controller.selectedViewController.map { [$0] } ?? []
        default:
            guard let view = controller.viewIfLoaded else { return [] }
            // Skip small players and banners, which aren't the current screen.
            return controller.children.reversed().filter { $0.viewIfLoaded?.fills(atLeast: 0.25, of: view) == true }
        }
    }

    func goBackInWebView(of controller: UIViewController) -> Result {
        guard let webViewClass = NSClassFromString("WKWebView"), let view = controller.viewIfLoaded else {
            return .nothingToClose
        }
        let webView = view.firstSubview {
            $0.isKind(of: webViewClass) && $0.fills(atLeast: 0.5, of: view) && $0.androBarFlag("canGoBack")
        }
        return webView?.androBarPerform("goBack") == true ? .wentBack : .nothingToClose
    }
}

// MARK: - Navigation controllers

private extension BackNavigator {
    func pop(_ controller: UINavigationController) -> Result {
        guard controller.viewControllers.count > 1, let item = controller.topViewController?.navigationItem else {
            return .nothingToClose
        }
        guard controller.transitionCoordinator == nil else { return .blocked }

        guard !controller.isNavigationBarHidden, controller.navigationBar.alpha > 0.01 else {
            return allowsSwipe(controller) ? popDirectly(controller) : .blocked
        }

        let leftItems = item.allLeftItems
        let hasStandardButton = !item.hidesBackButton && (leftItems.isEmpty || item.leftItemsSupplementBackButton)
        if hasStandardButton {
            return pressBackButton(of: controller) ? .wentBack : popDirectly(controller)
        }

        // The app has replaced the back button, or taken it away.
        guard !leftItems.isEmpty else { return .blocked }
        if leftItems.count == 1, press(leftItems[0]) { return .wentBack }
        return allowsSwipe(controller) ? popDirectly(controller) : .blocked
    }

    /// Goes through the navigation bar, which lets the app step in, such as to ask about unsaved changes.
    func pressBackButton(of controller: UINavigationController) -> Bool {
        guard let contentViewClass = NSClassFromString("_UINavigationBarContentView") else { return false }
        return controller.navigationBar
            .firstSubview { $0.isKind(of: contentViewClass) }?
            .androBarPerform("__backButtonAction:") ?? false
    }

    func popDirectly(_ controller: UINavigationController) -> Result {
        controller.popViewController(animated: true) == nil ? .blocked : .wentBack
    }

    func allowsSwipe(_ controller: UINavigationController) -> Bool {
        guard let recogniser = controller.interactivePopGestureRecognizer, recogniser.isEnabled else { return false }
        // UIKit's own delegate says no whenever the back button is hidden, so only an app's answer means anything.
        guard let delegate = recogniser.delegate,
              Bundle(for: type(of: delegate)) != Bundle(for: UINavigationController.self)
        else { return true }
        return delegate.gestureRecognizerShouldBegin?(recogniser) ?? true
    }

    func press(_ item: UIBarButtonItem) -> Bool {
        guard item.isEnabled else { return false }
        if let control = item.customView as? UIControl {
            guard control.isEnabled else { return false }
            control.sendActions(for: .touchUpInside)
            return true
        }
        guard item.customView == nil, item.menu == nil else { return false }
        if let action = item.action {
            return UIApplication.shared.sendAction(action, to: item.target, from: item, for: nil)
        }
        return item.primaryAction != nil && item.androBarPerform("_triggerAction:")
    }
}

// MARK: - Tabs

private extension BackNavigator {
    /// Does what tapping the first tab does, including asking and telling the app about it.
    func selectFirstTab(of controller: UITabBarController) -> Result {
        #if compiler(>=6.0) // Needs the iOS 18 SDK.
        // Apps that use `UITab`, which includes SwiftUI from iOS 27, have no list of view controllers.
        if #available(iOS 18.0, *), controller.viewControllers == nil {
            return selectFirstUITab(of: controller)
        }
        #endif
        guard let first = controller.viewControllers?.first, controller.selectedViewController !== first,
              // Apps that draw their own tab bar hide this one, and theirs wouldn't notice the change.
              controller.tabBar.fills(atLeast: 0.01, of: controller.view)
        else { return .nothingToClose }
        guard controller.transitionCoordinator == nil else { return .blocked }

        let delegate = controller.delegate
        guard first.tabBarItem.isEnabled, delegate?.tabBarController?(controller, shouldSelect: first) ?? true else {
            return .blocked
        }
        controller.selectedViewController = first
        delegate?.tabBarController?(controller, didSelect: first)
        return .wentBack
    }

    #if compiler(>=6.0)
    @available(iOS 18.0, *)
    func selectFirstUITab(of controller: UITabBarController) -> Result {
        let previous = controller.selectedTab
        guard let first = controller.tabs.first(where: { !$0.isHidden }), previous !== first,
              controller.tabBar.fills(atLeast: 0.01, of: controller.view)
        else { return .nothingToClose }
        guard controller.transitionCoordinator == nil else { return .blocked }

        let delegate = controller.delegate
        if #available(iOS 18.4, *), !first.isEnabled { return .blocked }
        guard delegate?.tabBarController?(controller, shouldSelectTab: first) ?? true else { return .blocked }
        controller.selectedTab = first
        delegate?.tabBarController?(controller, didSelectTab: first, previousTab: previous)
        return .wentBack
    }
    #endif
}

// MARK: - Alerts and sheets

private extension BackNavigator {
    func close(_ controller: UIViewController) -> Result {
        if let alert = controller as? UIAlertController {
            return cancel(alert)
        }
        if let searchController = controller as? UISearchController {
            searchController.isActive = false
            return .wentBack
        }
        switch controller.presentationController {
        case let presentation as UISheetPresentationController:
            return closeSheet(controller, presentation)
        case let presentation as UIPopoverPresentationController:
            return closeSheet(controller, presentation)
        default:
            return closeFullScreen(controller)
        }
    }

    /// Alerts without a cancel button need an answer, and it isn't up to us to pick one.
    func cancel(_ alert: UIAlertController) -> Result {
        guard let action = alert.actions.first(where: { $0.style == .cancel && $0.isEnabled }) else { return .blocked }
        return alert.androBarPerform("_dismissWithAction:", with: action) ? .wentBack : .blocked
    }

    /// Does what swiping the sheet down or tapping outside a popover does, including telling the app about it.
    func closeSheet(_ controller: UIViewController, _ presentation: UIPresentationController) -> Result {
        let delegate = presentation.delegate
        let top = (controller as? UINavigationController)?.topViewController
        guard !controller.isModalInPresentation, top?.isModalInPresentation != true,
              delegate?.presentationControllerShouldDismiss?(presentation) ?? true
        else {
            delegate?.presentationControllerDidAttemptToDismiss?(presentation)
            return .blocked
        }

        delegate?.presentationControllerWillDismiss?(presentation)
        controller.presentingViewController?.dismiss(animated: true) {
            delegate?.presentationControllerDidDismiss?(presentation)
        }
        return .wentBack
    }

    /// These can't be swiped away, so only close them if there's a clear way to. It could be a login screen.
    func closeFullScreen(_ controller: UIViewController) -> Result {
        if let safariClass = NSClassFromString("SFSafariViewController"), controller.isKind(of: safariClass) {
            let selector = Selector(("safariViewControllerDidFinish:"))
            let delegate = controller.responds(to: Selector(("delegate"))) ? controller.value(forKey: "delegate") as? NSObject : nil
            controller.presentingViewController?.dismiss(animated: true) {
                guard let delegate, delegate.responds(to: selector) else { return }
                delegate.perform(selector, with: controller)
            }
            return .wentBack
        }

        let item = ((controller as? UINavigationController)?.topViewController ?? controller).navigationItem
        let buttons = (item.leftBarButtonItems ?? []) + (item.rightBarButtonItems ?? [])
        if let button = buttons.first(where: \.isCancelOrClose), press(button) { return .wentBack }

        // Apps can support VoiceOver's escape gesture, which means the same thing.
        return controller.accessibilityPerformEscape() ? .wentBack : .blocked
    }
}

private extension UINavigationItem {
    var allLeftItems: [UIBarButtonItem] {
        let items = leftBarButtonItems ?? []
        // SwiftUI's toolbars only use these.
        guard items.isEmpty, #available(iOS 16.0, *) else { return items }
        return leadingItemGroups.flatMap(\.barButtonItems)
    }
}

private extension UIBarButtonItem {
    var isCancelOrClose: Bool {
        guard responds(to: Selector(("systemItem"))), let rawValue = value(forKey: "systemItem") as? Int else { return false }
        return rawValue == SystemItem.cancel.rawValue || rawValue == SystemItem.close.rawValue
    }
}
