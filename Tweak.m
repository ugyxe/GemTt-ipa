#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "TTThemeEngine.h"

static void TTSwizzleInstanceMethod(Class cls, SEL originalSel, SEL swizzledSel) {
    Method originalMethod = class_getInstanceMethod(cls, originalSel);
    Method swizzledMethod = class_getInstanceMethod(cls, swizzledSel);
    if (!originalMethod || !swizzledMethod) return;

    BOOL didAdd = class_addMethod(cls,
                                  originalSel,
                                  method_getImplementation(swizzledMethod),
                                  method_getTypeEncoding(swizzledMethod));
    if (didAdd) {
        class_replaceMethod(cls,
                            swizzledSel,
                            method_getImplementation(originalMethod),
                            method_getTypeEncoding(originalMethod));
    } else {
        method_exchangeImplementations(originalMethod, swizzledMethod);
    }
}

@implementation UIView (TTThemeHooks)

- (void)tt_didMoveToWindow {
    [self tt_didMoveToWindow];
    if (self.window) {
        [[TTThemeEngine shared] styleViewIfNeeded:self];
    }
}

@end

@implementation UIWindow (TTThemeHooks)

- (void)tt_makeKeyAndVisible {
    [self tt_makeKeyAndVisible];
    [[TTThemeEngine shared] attachControlsToWindow:self];
}

@end

__attribute__((constructor))
static void TTThemeInit(void) {
    @autoreleasepool {
        TTSwizzleInstanceMethod([UIView class], @selector(didMoveToWindow), @selector(tt_didMoveToWindow));
        TTSwizzleInstanceMethod([UIWindow class], @selector(makeKeyAndVisible), @selector(tt_makeKeyAndVisible));

        [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidFinishLaunchingNotification
                                                          object:nil
                                                           queue:[NSOperationQueue mainQueue]
                                                      usingBlock:^(NSNotification * _Nonnull note) {
            [[TTThemeEngine shared] start];
        }];
    }
}
