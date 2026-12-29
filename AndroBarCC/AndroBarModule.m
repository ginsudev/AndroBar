//
//  AndroBarModule.m
//  AndroBarCC
//

#import "AndroBarModule.h"

/// The parts of the tweak's `AndroBarTweak` class that the toggle uses.
@protocol AndroBarVisibility <NSObject>
+ (BOOL)isBarShown;
+ (void)setBarShown:(BOOL)isShown;
@end

@implementation AndroBarModule

/// Looked up by name, as the tweak may not be loaded. Nil makes the toggle stay off.
- (Class<AndroBarVisibility>)tweak {
    Class tweak = NSClassFromString(@"AndroBarTweak");
    return [tweak respondsToSelector:@selector(setBarShown:)] ? tweak : nil;
}

- (UIImage *)iconGlyph {
    return [UIImage imageNamed:@"Icon" inBundle:[NSBundle bundleForClass:[self class]] compatibleWithTraitCollection:nil];
}

- (UIColor *)selectedColor {
    return [UIColor systemGreenColor];
}

- (BOOL)isSelected {
    return [[self tweak] isBarShown];
}

- (void)setSelected:(BOOL)selected {
    [[self tweak] setBarShown:selected];
    [self refreshState];
}

@end
