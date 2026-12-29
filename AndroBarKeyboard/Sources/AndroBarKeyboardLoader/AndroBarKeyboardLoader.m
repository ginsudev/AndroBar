//
//  AndroBarKeyboardLoader.m
//  AndroBarKeyboard
//

#import <AndroBarKeyboardTweak.h>

__attribute__((constructor)) static void init() {
    [AndroBarKeyboardTweak setup];
}
