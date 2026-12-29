//
//  ActionService.swift
//  AndroBar
//

import AndroBarC
import AVFoundation
import GSCore
import UIKit

struct ActionService {
    private var springBoard: SpringBoard? {
        UIApplication.shared as? SpringBoard
    }

    private var isInApplication: Bool {
        springBoard?._accessibilityFrontMostApplication() != nil
    }

    func perform(_ action: Settings.ButtonAction, for item: Settings.BarItem) {
        switch action {
        case .none: break
        case .playPauseMusic: SBMediaController.sharedInstance()?.togglePlayPause(forEventSource: 0)
        case .previousTrack: SBMediaController.sharedInstance()?.changeTrack(-1, eventSource: 0)
        case .nextTrack: SBMediaController.sharedInstance()?.changeTrack(1, eventSource: 0)
        case .appLibrary: openAppLibrary()
        case .todayView: openTodayView()
        case .spotlight: openSpotlight()
        case .controlCentre: SBControlCenterController.sharedInstance()?.present(animated: true, completion: nil)
        case .toggleOrientationLock: toggleOrientationLock()
        case .toggleFlashlight: toggleFlashlight()
        case .toggleReachability: SBReachabilityManager.sharedInstance()?.toggleReachability()
        case .openApplication: openApplication(for: item)
        case .back: back()
        case .home: home()
        case .switcher: AXPISystemActionHelper.sharedInstance()?.toggleAppSwitcher()
        }
    }
}

// MARK: - Navigation

private extension ActionService {
    func home() {
        springBoard?._simulateHomeButtonPress(completion: nil)
    }

    func back() {
        let topDisplay = springBoard?._accessibilityTopDisplay()

        guard !(topDisplay is SBPowerDownViewController),
              SBCoverSheetPresentationManager.sharedInstance()?.hasBeenDismissedSinceKeybagLock() == true,
              !SystemScreens.closeFront()
        else { return }

        guard let application = springBoard?._accessibilityFrontMostApplication() else {
            SystemScreens.closeFrontOnHomeScreen()
            return
        }
        guard let processIdentifier = application.processState?.pid else { return }

        BackRequest.send(to: processIdentifier) { didUsePress in
            // The user may have left the app while it was replying.
            guard !didUsePress, springBoard?._accessibilityFrontMostApplication() === application else { return }
            if !returnToOpener(of: application) { home() }
        }
    }

    /// Follows the link in the status bar, such as "◀ Safari", to whatever opened this app.
    ///
    /// iOS keeps track of this, and forgets it once the user leaves the app another way.
    /// - Returns: False if nothing did, such as when it was opened from the Home Screen.
    func returnToOpener(of application: SBApplication) -> Bool {
        let handle = SBSceneManagerCoordinator.mainDisplaySceneManager()?
            .externalForegroundApplicationSceneHandles()?
            .lazy
            .compactMap { $0 as? SBDeviceApplicationSceneHandle }
            .first { $0.application === application }

        guard let provider = handle?.breadcrumbProvider,
              provider._hasPrimaryBreadcrumb?() ?? provider.hasBreadcrumb?() ?? false
        else { return false }
        return provider.activateBreadcrumbIfPossible?() != nil
    }
}

// MARK: - Quick actions

private extension ActionService {
    func openAppLibrary() {
        guard let controller = SBIconController.sharedInstance() else { return }
        home()
        controller.presentLibraryOverlay(for: controller.iconManager)
    }

    func openTodayView() {
        guard let controller = SBIconController.sharedInstance() else { return }
        controller.presentTodayOverlay(for: controller.iconManager)
    }

    func openSpotlight() {
        guard let controller = SBIconController.sharedInstance() else { return }

        guard isInApplication else {
            controller.handleSpotlightPresentation(fromViewController: controller.iconManager)
            return
        }

        // Wait for the app to close first.
        home()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            controller.handleSpotlightPresentation(fromViewController: controller.iconManager)
        }
    }

    func toggleOrientationLock() {
        guard let manager = SBOrientationLockManager.sharedInstance() else { return }
        manager.isUserLocked() ? manager.unlock() : manager.lock()
    }

    func toggleFlashlight() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.isTorchAvailable,
              device.isTorchModeSupported(.on),
              (try? device.lockForConfiguration()) != nil
        else { return }

        device.torchMode = device.isTorchActive ? .off : .on
        device.unlockForConfiguration()
    }

    func openApplication(for item: Settings.BarItem) {
        guard let identifier = PreferenceManager.shared.settings.buttons.apps[item] else { return }
        ApplicationService().open(app: .custom(identifier))
    }
}
