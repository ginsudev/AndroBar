//
//  BackUseCase.swift
//  AndroBar
//

import AndroBarC
import GSCore
import UIKit

/// Goes back one step, in the style that the user picked. See `Settings.BackStyle`.
struct BackUseCase {
    private let style = PreferenceManager.shared.settings.behaviour.backStyle

    func callAsFunction() {
        let springBoard = UIApplication.shared as? SpringBoard
        let topDisplay = springBoard?._accessibilityTopDisplay()

        guard !(topDisplay is SBPowerDownViewController),
              CoverSheetManagerResolver.resolve()?.hasBeenDismissedSinceKeybagLock() == true,
              !closeFrontScreen()
        else { return }

        guard let application = FrontApplicationResolver.resolve() else {
            if !closeHomeScreenOverlay(), style != .android {
                openLastApplication()
            }
            return
        }
        guard style != .lastApp else {
            leave(application)
            return
        }
        guard let processIdentifier = application.processState?.pid else { return }

        BackRequest.send(to: processIdentifier) { didUsePress in
            // The user may have left the app while it was replying.
            guard !didUsePress, FrontApplicationResolver.resolve() === application else { return }
            leave(application)
        }
    }
}

private extension BackUseCase {
    /// Closes what's covering the app or Home Screen, such as Control Centre or the app switcher.
    ///
    /// These are the checks that iOS makes when Home is pressed, from
    /// `-[SBHomeHardwareButtonActions performSinglePressUpActionsWithSourceType:]`. Banners and alerts are left out:
    /// a notification shouldn't get in the way of going back, and alerts need an answer.
    /// - Returns: Whether something was, so nothing underneath should go back.
    func closeFrontScreen() -> Bool {
        if isAssistantVisible() {
            SBAssistantController.sharedInstance()?.dismissAssistantViewInEverySceneIfNecessary()
            return true
        }
        if ControlCentreControllerResolver.resolve()?.handleMenuButtonTap() == true {
            return true
        }
        if let overlays = SBMainWorkspace.sharedInstance()?.transientOverlayPresentationManager(),
           overlays.hasActivePresentation() {
            // Some don't close, such as an incoming call. They still cover the app.
            _ = overlays.handleHomeButtonPress()
            return true
        }
        if let coverSheet = CoverSheetManagerResolver.resolve(), coverSheet.isPresented() {
            coverSheet.setCoverSheetPresented(false, animated: true, withCompletion: nil)
            return true
        }
        if let switcher = AppSwitcherResolver.resolve(), switcher.isAnySwitcherVisible?() == true {
            _ = switcher.handleHomeButtonPress?()
            return true
        }
        return false
    }

    /// Closes what's open on the Home Screen, such as a folder or Spotlight. Only call this when there's no app in front.
    /// - Returns: Whether something was.
    func closeHomeScreenOverlay() -> Bool {
        guard let controller = HomeScreenControllerResolver.resolve() else { return false }
        let manager = controller.iconManager

        // With nothing open, this would go to the first page.
        guard controller.areAnyIconViewContextMenusShowing()
                || manager.hasOpenFolder()
                || manager.isShowingModalInteraction()
                || manager.isFolderPageManagementUIVisible()
                || manager.isEditing()
                || manager.isShowingPullDownSearchOrTransitioningToVisible()
                || manager.isShowingLeadingCustomView()
                || controller.isMainDisplayLibraryViewVisible()
                || controller.isTodayOverlaySpotlightVisible()
                || controller.isTodayOverlayPresented()
        else { return false }
        controller.handleHomeButtonTap()
        return true
    }

    /// Goes to another app, or Home if there isn't one to go to.
    func leave(_ application: SBApplication) {
        let didOpenApplication = style == .android ? returnToOpener(from: application) : openLastApplication()
        if !didOpenApplication {
            (UIApplication.shared as? SpringBoard)?._simulateHomeButtonPress(completion: nil)
        }
    }

    /// Opens the app that was used before this one, or the last one used when on the Home Screen.
    /// - Returns: False if there isn't one, or it's no longer running.
    @discardableResult
    func openLastApplication() -> Bool {
        guard let identifier = LastApplicationResolver.resolve()?.bundleIdentifier else { return false }
        ApplicationService().open(app: .custom(identifier))
        return true
    }

    /// Follows the link in the status bar, such as "◀ Safari", to whatever opened an app.
    ///
    /// iOS keeps track of this, and forgets it once the user leaves the app another way.
    /// - Returns: False if nothing did, such as when it was opened from the Home Screen.
    func returnToOpener(from application: SBApplication) -> Bool {
        let handle = SceneManagerResolver.resolve()?
            .externalForegroundApplicationSceneHandles()?
            .lazy
            .compactMap { $0 as? SBDeviceApplicationSceneHandle }
            .first { $0.application === application }

        guard let provider = handle?.breadcrumbProvider,
              provider._hasPrimaryBreadcrumb?() ?? provider.hasBreadcrumb?() ?? false
        else { return false }
        return provider.activateBreadcrumbIfPossible?() != nil
    }

    /// Whether Siri is on screen.
    func isAssistantVisible() -> Bool {
        if #available(iOS 27.0, *) {
            return SBAssistantController.sharedInstance()?.isVisible() ?? false
        }
        return SBAssistantController.isVisible()
    }
}
