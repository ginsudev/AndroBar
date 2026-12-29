//
//  AndroBarC.h
//  AndroBar
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - Applications

@interface SBApplicationProcessState : NSObject
@property (nonatomic, readonly) int pid;
@end

@interface SBApplication : NSObject
@property (nonatomic, readonly, nullable) NSString *bundleIdentifier;
@property (nonatomic, readonly, nullable) SBApplicationProcessState *processState;
@property (nonatomic, readonly, getter=isClassic) BOOL classic;
@end

@interface SpringBoard : UIApplication
- (void)_simulateHomeButtonPressWithCompletion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
- (nullable id)_accessibilityTopDisplay;
- (nullable SBApplication *)_accessibilityFrontMostApplication;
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

@interface SBSceneManagerCoordinator : NSObject
+ (nullable SBSceneManager *)mainDisplaySceneManager;
@end

#pragma mark - Quick actions

@interface SBMediaController : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)togglePlayPauseForEventSource:(long long)source;
- (BOOL)changeTrack:(int)track eventSource:(long long)source;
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

@interface SBIconController : NSObject
+ (nullable instancetype)sharedInstance;
@property (nonatomic, readonly) SBHIconManager *iconManager;
- (void)presentLibraryOverlayForIconManager:(SBHIconManager *)iconManager;
- (void)presentTodayOverlayForIconManager:(SBHIconManager *)iconManager;
- (void)handleSpotlightPresentationFromViewController:(id)controller;
- (BOOL)areAnyIconViewContextMenusShowing;
- (BOOL)isMainDisplayLibraryViewVisible;
- (BOOL)isTodayOverlayPresented;
- (BOOL)isTodayOverlaySpotlightVisible;
- (void)handleHomeButtonTap;
@end

@interface SBControlCenterController : UIViewController
+ (nullable instancetype)sharedInstance;
- (void)presentAnimated:(BOOL)animated completion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
- (BOOL)handleMenuButtonTap;
@end

@interface SBOrientationLockManager : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)isUserLocked;
- (void)lock;
- (void)unlock;
@end

@interface SBReachabilityManager : NSObject
+ (nullable instancetype)sharedInstance;
- (void)toggleReachability;
@end

@interface AXPISystemActionHelper : NSObject
+ (nullable instancetype)sharedInstance;
- (void)toggleAppSwitcher;
@end

#pragma mark - Lock state

@interface SBPowerDownViewController : UIViewController
@end

@interface SBCoverSheetPresentationManager : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)hasBeenDismissedSinceKeybagLock;
- (BOOL)isPresented;
- (void)setCoverSheetPresented:(BOOL)presented animated:(BOOL)animated withCompletion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
@end

#pragma mark - System screens

@interface SBAssistantController : NSObject
+ (nullable instancetype)sharedInstance;
+ (BOOL)isVisible;
- (void)dismissAssistantViewInEverySceneIfNecessary;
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

/// The app switcher. Its class was renamed in iOS 16, and linking to one that's missing would stop the tweak loading.
FOUNDATION_EXPORT id<SBAppSwitching> _Nullable ABSharedAppSwitcher(void);

#pragma mark - Home screen

@interface SBFloatingDockWindow : UIWindow
@end

#pragma mark - Windows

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
