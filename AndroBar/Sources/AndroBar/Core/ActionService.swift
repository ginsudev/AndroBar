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
              SBCoverSheetPresentationManager.sharedInstance()?.hasBeenDismissedSinceKeybagLock() == true
        else { return }

        // These close with a Home press, even when an app is open underneath.
        guard !isSystemScreenOpen else {
            home()
            return
        }
        // There's nothing to go back to on the Home Screen.
        guard let processIdentifier = springBoard?._accessibilityFrontMostApplication()?.processState?.pid else { return }

        BackRequest.send(to: processIdentifier) { didUsePress in
            if !didUsePress { home() }
        }
    }

    /// Whether something of SpringBoard's is open on top of an app or the Home Screen.
    var isSystemScreenOpen: Bool {
        let iconController = sharedInstance(of: "SBIconController")
        let iconManager = iconController?.androBarObject("iconManager")
        return sharedInstance(of: "SBControlCenterController").isTrue("isPresented")
            || sharedInstance(of: "SBCoverSheetPresentationManager").isTrue("isPresented")
            || sharedInstance(of: "SBMainSwitcherControllerCoordinator").isTrue("isAnySwitcherVisible")
            || iconController.isTrue("isAnySearchVisibleOrTransitioning")
            || iconManager.isTrue("hasOpenFolder")
            || iconManager.isTrue("isEditing")
            || iconManager.isTrue("isOverlayTodayOrLibraryViewVisible")
            || iconManager.isTrue("isMainDisplayLibraryViewVisible")
    }

    /// Not every version of iOS has all of these, and calling one that's missing would crash SpringBoard.
    func sharedInstance(of className: String) -> NSObject? {
        (NSClassFromString(className) as? NSObject.Type).flatMap { type in
            let selector = Selector(("sharedInstance"))
            return type.responds(to: selector) ? type.perform(selector)?.takeUnretainedValue() as? NSObject : nil
        }
    }
}

private extension NSObjectProtocol {
    /// Calls a method that returns an object, if it exists.
    func androBarObject(_ name: String) -> NSObject? {
        let selector = Selector(name)
        guard responds(to: selector) else { return nil }
        return perform(selector)?.takeUnretainedValue() as? NSObject
    }
}

private extension Optional where Wrapped == NSObject {
    /// Reads a flag. False if it doesn't exist.
    func isTrue(_ name: String) -> Bool {
        guard let self, self.responds(to: Selector(name)) else { return false }
        return self.value(forKey: name) as? Bool == true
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
