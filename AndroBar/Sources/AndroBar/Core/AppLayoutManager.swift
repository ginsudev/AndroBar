//
//  AppLayoutManager.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Shortens apps so that they end where the bar begins, instead of running underneath it.
///
/// SpringBoard decides how big each app's scene is, and UIKit resizes the app's windows to match,
/// so nothing needs to run inside the app.
final class AppLayoutManager {
    static let shared = AppLayoutManager()

    /// The geometry SpringBoard asked for, so that it can be put back when the bar is hidden.
    fileprivate final class StockGeometry {
        let frame: CGRect
        let bottomInset: CGFloat
        let homeAffordanceAllowance: CGFloat

        init(_ settings: UIMutableApplicationSceneSettings) {
            frame = settings.frame
            bottomInset = settings.safeAreaInsetsPortrait.bottom
            homeAffordanceAllowance = settings.homeAffordanceOverlayAllowance
        }
    }

    /// Whether SpringBoard is loading an app's card for the app switcher. Only used on the main thread.
    var isLoadingSwitcherSnapshot = false

    private let stockGeometry = NSMapTable<SBDeviceApplicationSceneHandle, StockGeometry>.weakToStrongObjects()

    private var barHeight: CGFloat {
        PreferenceManager.shared.settings.appearance.barHeight
    }

    private init() { }

    /// Call with settings that SpringBoard has just filled in, before they're sent to the app.
    func layOut(_ settings: UIMutableApplicationSceneSettings, for handle: SBDeviceApplicationSceneHandle) {
        guard canResize(handle, frame: settings.frame) else {
            stockGeometry.removeObject(forKey: handle)
            return
        }
        let stock = StockGeometry(settings)
        stockGeometry.setObject(stock, forKey: handle)
        apply(stock, to: settings, for: handle)
    }

    /// The size of a shortened app's saved screenshots, or nil if the app isn't shortened.
    /// - Parameter size: The full screen size that SpringBoard is looking for, in either orientation.
    func snapshotSize(for application: SBApplication, replacing size: CGSize) -> CGSize? {
        let screen = UIScreen.main.fixedCoordinateSpace.bounds.size
        guard !application.isClassic, BarManager.shared.reservesSpace(in: application.bundleIdentifier) else { return nil }

        switch size {
        case screen: return CGSize(width: size.width, height: size.height - barHeight)
        case CGSize(width: screen.height, height: screen.width): return CGSize(width: size.width - barHeight, height: size.height)
        default: return nil
        }
    }

    /// Finds an app's screenshot, trying the shortened size first if it's for the app switcher.
    ///
    /// SpringBoard also looks for screenshots when opening apps, but crashes if it's given another size there.
    /// - Parameter find: Looks for a screenshot of a size.
    func snapshot(for application: SBApplication, size: CGSize, find: (CGSize) -> AnyObject?) -> AnyObject? {
        // Launch images and older screenshots are still full size.
        if isLoadingSwitcherSnapshot,
           let shortenedSize = snapshotSize(for: application, replacing: size),
           let shortened = find(shortenedSize) {
            return shortened
        }
        return find(size)
    }

    /// Resizes the apps on screen after the bar is hidden or shown. Others are resized when they next open.
    func updateForegroundApps() {
        for case let handle as SBDeviceApplicationSceneHandle in stockGeometry.keyEnumerator().allObjects {
            guard let stock = stockGeometry.object(forKey: handle),
                  let scene = handle.sceneIfExists,
                  scene.settings.isForeground
            else { continue }
            scene.updateSettings { [weak self] settings in
                self?.apply(stock, to: settings, for: handle)
            }
        }
    }
}

private extension AppLayoutManager {
    func apply(
        _ stock: StockGeometry,
        to settings: UIMutableApplicationSceneSettings,
        for handle: SBDeviceApplicationSceneHandle
    ) {
        let makesRoom = BarManager.shared.reservesSpace(in: handle.application?.bundleIdentifier)

        // Scene frames are always in portrait, like the bar, so its space is at the bottom in every orientation.
        var frame = stock.frame
        frame.size.height -= makesRoom ? barHeight : 0
        settings.frame = frame

        // The app no longer reaches the home bar, so it doesn't need to avoid it.
        var insets = settings.safeAreaInsetsPortrait
        insets.bottom = makesRoom ? 0 : stock.bottomInset
        settings.safeAreaInsetsPortrait = insets
        settings.homeAffordanceOverlayAllowance = makesRoom ? 0 : stock.homeAffordanceAllowance
    }

    func canResize(_ handle: SBDeviceApplicationSceneHandle, frame: CGRect) -> Bool {
        // Letterboxed apps ignore the scene's frame.
        guard let application = handle.application, !application.isClassic else { return false }
        // Leave Split View, Slide Over and Stage Manager alone.
        return frame.size == UIScreen.main.fixedCoordinateSpace.bounds.size
    }
}
