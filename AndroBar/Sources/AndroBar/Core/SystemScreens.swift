//
//  SystemScreens.swift
//  AndroBar
//

import AndroBarC

/// Closes SpringBoard's own screens for the back button.
///
/// These are the checks that iOS makes when Home is pressed, from
/// `-[SBHomeHardwareButtonActions performSinglePressUpActionsWithSourceType:]`. Banners and alerts are left out:
/// a notification shouldn't get in the way of going back, and alerts need an answer.
enum SystemScreens {

    /// Closes what's covering the app or Home Screen, if anything.
    /// - Returns: Whether something was, so nothing underneath should go back.
    static func closeFront() -> Bool {
        if SBAssistantController.isVisible() {
            SBAssistantController.sharedInstance()?.dismissAssistantViewInEverySceneIfNecessary()
            return true
        }
        if controlCenter?.handleMenuButtonTap() == true {
            return true
        }
        if let overlays = SBMainWorkspace.sharedInstance()?.transientOverlayPresentationManager(),
           overlays.hasActivePresentation() {
            // Some don't close, such as an incoming call. They still cover the app.
            _ = overlays.handleHomeButtonPress()
            return true
        }
        if let coverSheet = SBCoverSheetPresentationManager.sharedInstance(), coverSheet.isPresented() {
            coverSheet.setCoverSheetPresented(false, animated: true, withCompletion: nil)
            return true
        }
        if let switcher = ABSharedAppSwitcher(), switcher.isAnySwitcherVisible?() == true {
            _ = switcher.handleHomeButtonPress?()
            return true
        }
        return false
    }

    /// Closes what's open on the Home Screen. Only call this when there's no app in front.
    static func closeFrontOnHomeScreen() {
        guard let controller = SBIconController.sharedInstance() else { return }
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
        else { return }
        controller.handleHomeButtonTap()
    }

    /// It has no shared instance on iOS 18, and asking for one would crash SpringBoard.
    private static var controlCenter: SBControlCenterController? {
        guard SBControlCenterController.responds(to: #selector(SBControlCenterController.sharedInstance)) else { return nil }
        return SBControlCenterController.sharedInstance()
    }
}
