//
//  AppLayoutHooks.swift
//  AndroBar
//

import AndroBarC
import CydiaSubstrate
import Shook
import UIKit

/// Finds the screenshots of shortened apps.
@HookGroup
final class AppLayoutHooks {

    @ClassHook("SBAppSwitcherSnapshotImageCache", type: NSObject.self)
    final class SBAppSwitcherSnapshotImageCache_Hook {

        @Hook("_loadSnapshotForRequest:withDisplayItem:inAppLayout:")
        func loadSnapshot(for request: AnyObject?, withDisplayItem item: AnyObject?, inAppLayout layout: AnyObject?) {
            AppLayoutManager.shared.isLoadingSwitcherSnapshot = true
            defer { AppLayoutManager.shared.isLoadingSwitcherSnapshot = false }
            orig.loadSnapshot(for: request, withDisplayItem: item, inAppLayout: layout)
        }
    }
}

/// Finds a shortened app's screenshot for its card in the app switcher, which looks for full size ones.
@HookGroup
final class AppSnapshotHooks {

    @ClassHook("SBApplication", type: SBApplication.self)
    final class SBApplication_Hook {

        @Hook("bestSnapshotWithImageName:sceneHandle:variantID:scale:referenceSize:requireExactSize:contentTypeMask:statusBarStateMask:launchingOrientation:contentOverridesContext:userInterfaceStyle:displayEdgeInfo:")
        func bestSnapshot(
            withImageName name: AnyObject?,
            sceneHandle: AnyObject?,
            variantID: AnyObject?,
            scale: CGFloat,
            referenceSize: CGSize,
            requireExactSize: Bool,
            contentTypeMask: UInt,
            statusBarStateMask: UInt,
            launchingOrientation: Int,
            contentOverridesContext: AnyObject?,
            userInterfaceStyle: Int,
            displayEdgeInfo: AnyObject?
        ) -> AnyObject? {
            AppLayoutManager.shared.snapshot(for: target, size: referenceSize) { size in
                orig.bestSnapshot(
                    withImageName: name,
                    sceneHandle: sceneHandle,
                    variantID: variantID,
                    scale: scale,
                    referenceSize: size,
                    requireExactSize: requireExactSize,
                    contentTypeMask: contentTypeMask,
                    statusBarStateMask: statusBarStateMask,
                    launchingOrientation: launchingOrientation,
                    contentOverridesContext: contentOverridesContext,
                    userInterfaceStyle: userInterfaceStyle,
                    displayEdgeInfo: displayEdgeInfo
                )
            }
        }
    }
}

/// Does the same on iOS 15, where the method has another name and always needs an exact size.
@HookGroup
final class AppSnapshotHooks15 {

    @ClassHook("SBApplication", type: SBApplication.self)
    final class SBApplication_Hook {

        @Hook("bestSnapshotWithImageName:sceneHandle:variantID:scale:size:contentTypeMask:statusBarStateMask:launchingOrientation:contentOverridesContext:userInterfaceStyle:displayEdgeInfo:")
        func bestSnapshot(
            withImageName name: AnyObject?,
            sceneHandle: AnyObject?,
            variantID: AnyObject?,
            scale: CGFloat,
            size: CGSize,
            contentTypeMask: UInt,
            statusBarStateMask: UInt,
            launchingOrientation: Int,
            contentOverridesContext: AnyObject?,
            userInterfaceStyle: Int,
            displayEdgeInfo: AnyObject?
        ) -> AnyObject? {
            AppLayoutManager.shared.snapshot(for: target, size: size) { size in
                orig.bestSnapshot(
                    withImageName: name,
                    sceneHandle: sceneHandle,
                    variantID: variantID,
                    scale: scale,
                    size: size,
                    contentTypeMask: contentTypeMask,
                    statusBarStateMask: statusBarStateMask,
                    launchingOrientation: launchingOrientation,
                    contentOverridesContext: contentOverridesContext,
                    userInterfaceStyle: userInterfaceStyle,
                    displayEdgeInfo: displayEdgeInfo
                )
            }
        }
    }
}

/// Resizes apps, up to iOS 26.
@HookGroup
final class AppSceneHooks {

    @ClassHook("SBDeviceApplicationSceneHandle", type: SBDeviceApplicationSceneHandle.self)
    final class SBDeviceApplicationSceneHandle_Hook {

        /// Called whenever an app opens, rotates or changes layout.
        @Hook("_modifyApplicationSceneSettings:fromRequestContext:entity:")
        func modifyApplicationSceneSettings(
            _ settings: UIMutableApplicationSceneSettings,
            fromRequestContext context: AnyObject?,
            entity workspaceEntity: AnyObject?
        ) {
            orig.modifyApplicationSceneSettings(settings, fromRequestContext: context, entity: workspaceEntity)
            AppLayoutManager.shared.layOut(settings, for: target)
        }
    }
}

/// Resizes apps on iOS 27, which renamed the method.
@HookGroup
final class AppSceneHooks27 {

    @ClassHook("SBDeviceApplicationSceneHandle", type: SBDeviceApplicationSceneHandle.self)
    final class SBDeviceApplicationSceneHandle_Hook {

        /// Called whenever an app opens, rotates or changes layout.
        @Hook("_modifyApplicationSceneAndSceneSettings:fromRequestContext:entity:")
        func modifyApplicationSceneSettings(
            _ settings: UIMutableApplicationSceneSettings,
            fromRequestContext context: AnyObject?,
            entity workspaceEntity: AnyObject?
        ) {
            orig.modifyApplicationSceneSettings(settings, fromRequestContext: context, entity: workspaceEntity)
            AppLayoutManager.shared.layOut(settings, for: target)
        }
    }
}
