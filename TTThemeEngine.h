#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TTThemeEngine : NSObject

+ (instancetype)shared;

- (void)start;
- (void)applyThemeToAllWindows;
- (void)styleViewIfNeeded:(UIView *)view;
- (void)attachControlsToWindow:(UIWindow *)window;
- (void)presentSettingsMenu;

@end

NS_ASSUME_NONNULL_END
