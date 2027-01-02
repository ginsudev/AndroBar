//
//  AndroBarC.h
//  AndroBar
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// For classes that some versions of iOS don't have. Linking to one normally would stop the tweak loading there.
/// Only use them behind an `#available` check.
#define AB_WEAK_CLASS __attribute__((weak_import))

#pragma mark - Applications

@interface SBApplicationProcessState : NSObject
@property (nonatomic, readonly) int pid;
@property (nonatomic, readonly, getter=isRunning) BOOL running;
@end

@interface SBApplication : NSObject
@property (nonatomic, readonly, nullable) NSString *bundleIdentifier;
@property (nonatomic, readonly, nullable) SBApplicationProcessState *processState;
@property (nonatomic, readonly, getter=isClassic) BOOL classic;
@end

@interface SBApplicationController : NSObject
+ (nullable instancetype)sharedInstance;
- (nullable SBApplication *)applicationWithBundleIdentifier:(NSString *)identifier;
@end

@class SBSceneManager;
@class SBWindowScene;

@interface SpringBoard : UIApplication
- (void)_simulateHomeButtonPressWithCompletion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
- (nullable id)_accessibilityTopDisplay;
- (nullable SBApplication *)_accessibilityFrontMostApplication; // Until iOS 26
- (nullable SBWindowScene *)embeddedDisplayWindowScene; // iOS 16+
- (nullable SBSceneManager *)sceneManager; // iOS 27
@end

#pragma mark - App scenes

@interface UIApplicationSceneSettings : NSObject
@property (nonatomic, readonly, getter=isForeground) BOOL foreground;
@end

@interface UIMutableApplicationSceneSettings : UIApplicationSceneSettings
@property (nonatomic) CGRect frame;
@property (nonatomic) UIEdgeInsets safeAreaInsetsPortrait;
@property (nonatomic) CGFloat homeAffordanceOverlayAllowance;
@end

@interface FBScene : NSObject
@property (nonatomic, readonly) UIApplicationSceneSettings *settings;
- (void)updateSettingsWithBlock:(void (NS_NOESCAPE ^)(UIMutableApplicationSceneSettings *settings))block;
@end

/// The link in the status bar to whatever opened an app, such as "◀ Safari".
/// Implemented by `SBDeviceApplicationSceneStatusBarBreadcrumbProvider`. The methods vary between versions of iOS.
@protocol SBBreadcrumbProviding <NSObject>
@optional
- (BOOL)hasBreadcrumb;
- (BOOL)_hasPrimaryBreadcrumb; // iOS 16, where `hasBreadcrumb` includes the "open in app" link on the right
- (BOOL)activateBreadcrumbIfPossible;
@end

@interface SBDeviceApplicationSceneHandle : NSObject
@property (nonatomic, readonly, nullable) SBApplication *application;
@property (nonatomic, readonly, nullable) FBScene *sceneIfExists;
@property (nonatomic, readonly, nullable) id<SBBreadcrumbProviding> breadcrumbProvider;
@end

@interface SBSceneManager : NSObject
- (nullable NSSet *)externalForegroundApplicationSceneHandles;
@end

/// Until iOS 26.
AB_WEAK_CLASS @interface SBSceneManagerCoordinator : NSObject
+ (nullable SBSceneManager *)mainDisplaySceneManager;
@end

#pragma mark - Quick actions

@interface SBMediaController : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)togglePlayPauseForEventSource:(long long)source;
- (BOOL)changeTrack:(long long)track eventSource:(long long)source; // `track` is an `int` before iOS 27
@end

@interface SBHIconManager : NSObject
- (BOOL)hasOpenFolder;
- (BOOL)isEditing;
- (BOOL)isShowingModalInteraction;
- (BOOL)isFolderPageManagementUIVisible;
- (BOOL)isShowingPullDownSearchOrTransitioningToVisible;
/// The Today View page, on iPhone.
- (BOOL)isShowingLeadingCustomView;
@end

/// The Home Screen. iOS 18 added `SBHomeScreenController`, and iOS 26 removed these from `SBIconController`.
@protocol SBHomeScreenControlling <NSObject>
@property (nonatomic, readonly) SBHIconManager *iconManager;
- (void)presentTodayOverlayForIconManager:(SBHIconManager *)iconManager;
- (void)handleSpotlightPresentationFromViewController:(id)controller;
- (BOOL)areAnyIconViewContextMenusShowing;
- (BOOL)isTodayOverlayPresented;
- (BOOL)isTodayOverlaySpotlightVisible;
- (void)handleHomeButtonTap;
@optional
- (BOOL)isLibraryOverlayPresented; // iOS 15
- (BOOL)isMainDisplayLibraryViewVisible; // iOS 16+
@end

@interface SBIconController : NSObject <SBHomeScreenControlling>
+ (nullable instancetype)sharedInstance; // Gone by iOS 26
- (BOOL)presentLibraryAnimated:(BOOL)animated completion:(nullable void (^)(NSError *_Nullable error))completion NS_SWIFT_DISABLE_ASYNC; // iOS 15
@end

@interface SBControlCenterController : UIViewController
+ (nullable instancetype)sharedInstance; // Gone by iOS 18.4
- (void)presentAnimated:(BOOL)animated completion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
- (BOOL)handleMenuButtonTap;
@end

@interface SBOrientationLockManager : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)isUserLocked;
- (void)lock;
- (void)unlock;
@end

@protocol SBReachabilityToggling <NSObject>
- (void)toggleReachability;
@end

/// Until iOS 26.
AB_WEAK_CLASS @interface SBReachabilityManager : NSObject <SBReachabilityToggling>
+ (nullable instancetype)sharedInstance;
@end

@interface AXPISystemActionHelper : NSObject
+ (nullable instancetype)sharedInstance;
- (void)toggleAppSwitcher;
- (void)toggleAppLibrary;
@end

#pragma mark - Lock state

@interface SBPowerDownViewController : UIViewController
@end

@interface SBCoverSheetPresentationManager : NSObject
+ (nullable instancetype)sharedInstance; // Until iOS 26
- (BOOL)hasBeenDismissedSinceKeybagLock;
- (BOOL)isPresented;
- (void)setCoverSheetPresented:(BOOL)presented animated:(BOOL)animated withCompletion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
@end

#pragma mark - System screens

@interface SBAssistantController : NSObject
+ (nullable instancetype)sharedInstance;
+ (BOOL)isVisible; // Until iOS 26
- (BOOL)isVisible; // iOS 16+
- (void)dismissAssistantViewIfNecessary; // iOS 15
- (void)dismissAssistantViewInEverySceneIfNecessary; // iOS 16+
@end

/// Full-screen calls, Voice Control, and other screens that cover apps.
@interface SBTransientOverlayPresentationManager : NSObject
- (BOOL)hasActivePresentation;
- (BOOL)handleHomeButtonPress;
@end

@interface SBMainWorkspace : NSObject
+ (nullable instancetype)sharedInstance;
- (nullable SBTransientOverlayPresentationManager *)transientOverlayPresentationManager;
@end

@protocol SBAppSwitching <NSObject>
@optional
- (BOOL)isAnySwitcherVisible;
- (BOOL)handleHomeButtonPress;
@end

/// The app switcher, from iOS 16. It was called `SBMainSwitcherViewController` before.
AB_WEAK_CLASS @interface SBMainSwitcherControllerCoordinator : NSObject <SBAppSwitching>
+ (nullable instancetype)sharedInstance;
@end

#pragma mark - Home screen

@interface SBFloatingDockWindow : UIWindow
@end

/// The system home bar.
@interface SBHomeGrabberView : UIView
- (void)setHidden:(BOOL)hidden forReason:(NSString *)reason withAnimationSettings:(nullable id)settings;
@end

/// Shows Spotlight.
@interface SBSpotlightMultiplexingViewController : UIViewController
@property (nonatomic, readonly, nullable) UIView *inputUIView; // iOS 27. The keyboard, which comes from another process
@end

#pragma mark - Windows

/// Holds what used to be shared instances. From iOS 16.
AB_WEAK_CLASS @interface SBWindowScene : UIWindowScene
- (nullable id<SBHomeScreenControlling>)homeScreenController; // iOS 26+. Nil on iOS 18
- (nullable SBControlCenterController *)controlCenterController;
- (nullable SBCoverSheetPresentationManager *)coverSheetPresentationManager;
- (nullable id<SBReachabilityToggling>)reachabilityController; // iOS 27
@end

@interface SBFTouchPassThroughWindow : UIWindow
- (instancetype)initWithScreen:(UIScreen *)screen role:(nullable id)role debugName:(NSString *)debugName; // iOS 15
- (instancetype)initWithWindowScene:(UIWindowScene *)scene role:(nullable id)role debugName:(NSString *)debugName; // iOS 16+
@end

@interface SBFTouchPassThroughViewController : UIViewController
@end

@interface UIViewController (AndroBar)
- (BOOL)_canShowWhileLocked;
@end

@interface UIWindow (AndroBar)
- (void)_setSecure:(BOOL)secure;
@end

NS_ASSUME_NONNULL_END
