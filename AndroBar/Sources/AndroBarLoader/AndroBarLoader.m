//
//  AndroBarLoader.m
//  AndroBar
//

#import <AndroBarTweak.h>

__attribute__((constructor)) static void init() {
    [AndroBarTweak setup];
}
