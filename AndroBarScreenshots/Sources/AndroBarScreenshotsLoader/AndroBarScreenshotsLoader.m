//
//  AndroBarScreenshotsLoader.m
//  AndroBarScreenshots
//

#import <AndroBarScreenshotsTweak.h>

__attribute__((constructor)) static void init() {
    [AndroBarScreenshotsTweak setup];
}
