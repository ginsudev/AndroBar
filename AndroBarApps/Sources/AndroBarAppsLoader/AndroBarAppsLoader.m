//
//  AndroBarAppsLoader.m
//  AndroBarApps
//

#import <AndroBarAppsTweak.h>

__attribute__((constructor)) static void init() {
    [AndroBarAppsTweak setup];
}
