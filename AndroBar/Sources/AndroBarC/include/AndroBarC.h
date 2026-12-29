//
//  AndroBarC.h
//  AndroBar
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - Helpers

/// Reads an object ivar by name. Returns nil if the ivar is missing or isn't an object.
FOUNDATION_EXPORT id _Nullable ABObjectIvar(id _Nullable object, const char *name);

#pragma mark - Applications

@interface SBApplicationProcessState : NSObject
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

@interface SpringBoard : UIApplication
- (void)_simulateHomeButtonPressWithCompletion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
- (nullable id)_accessibilityTopDisplay;
- (nullable SBApplication *)_accessibilityFrontMostApplication;
@end

#pragma mark - Workspace

@interface SBDeviceApplicationSceneEntity : NSObject
- (instancetype)initWithApplicationForMainDisplay:(SBApplication *)application;
@end

@interface SBWorkspaceTransitionRequest : NSObject
@end

@interface SBMainWorkspace : NSObject
+ (nullable instancetype)sharedInstance;
- (nullable SBWorkspaceTransitionRequest *)createRequestForApplicationActivation:(SBDeviceApplicationSceneEntity *)entity options:(NSUInteger)options;
- (BOOL)executeTransitionRequest:(SBWorkspaceTransitionRequest *)request;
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

@interface SBDeviceApplicationSceneHandle : NSObject
@property (nonatomic, readonly, nullable) SBApplication *application;
@property (nonatomic, readonly, nullable) FBScene *sceneIfExists;
@end

#pragma mark - Quick actions

@interface SBMediaController : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)togglePlayPauseForEventSource:(long long)source;
- (BOOL)changeTrack:(int)track eventSource:(long long)source;
@end

@interface SBHIconManager : NSObject
@end

@interface SBIconController : NSObject
+ (nullable instancetype)sharedInstance;
@property (nonatomic, readonly) SBHIconManager *iconManager;
- (void)presentLibraryOverlayForIconManager:(SBHIconManager *)iconManager;
- (void)presentTodayOverlayForIconManager:(SBHIconManager *)iconManager;
- (void)handleSpotlightPresentationFromViewController:(id)controller;
@end

@interface SBControlCenterController : UIViewController
+ (nullable instancetype)sharedInstance;
- (void)presentAnimated:(BOOL)animated completion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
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

@interface CSCoverSheetViewController : UIViewController
@end

@interface SBCoverSheetPresentationManager : NSObject
+ (nullable instancetype)sharedInstance;
- (BOOL)hasBeenDismissedSinceKeybagLock;
@end

#pragma mark - Home screen

@interface SBFloatingDockWindow : UIWindow
@end

#pragma mark - Home bar

@interface MTLumaDodgePillSettings : NSObject
@property (nonatomic) CGFloat brightLumaThreshold;
@property (nonatomic) CGFloat darkLumaThreshold;
@end

@interface MTLumaDodgePillView : UIView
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
