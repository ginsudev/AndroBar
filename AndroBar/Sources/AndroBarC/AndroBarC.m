//
//  AndroBarC.m
//  AndroBar
//

#import <AndroBarC.h>

id<SBAppSwitching> ABSharedAppSwitcher(void) {
    Class switcher = NSClassFromString(@"SBMainSwitcherControllerCoordinator") // iOS 16+
        ?: NSClassFromString(@"SBMainSwitcherViewController"); // iOS 15
    return [switcher respondsToSelector:@selector(sharedInstance)] ? [switcher sharedInstance] : nil;
}
