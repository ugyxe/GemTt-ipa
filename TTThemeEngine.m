#import "TTThemeEngine.h"
#import "TTThemeConfig.h"
#import "TTThemeSettingsViewController.h"
#import <QuartzCore/QuartzCore.h>

static const NSInteger kGlassViewTag = 904210;
static const NSInteger kFloatingButtonTag = 904211;

@interface TTThemeEngine ()
@property (nonatomic, weak) UIButton *floatingButton;
@property (nonatomic, assign) BOOL started;
@end

@implementation TTThemeEngine

+ (instancetype)shared {
    static TTThemeEngine *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[TTThemeEngine alloc] init];
    });
    return instance;
}

- (void)start {
    if (self.started) return;
    self.started = YES;

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleThemeChanged)
                                                 name:TTThemeDidChangeNotification
                                               object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleAppBecameActive)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self applyThemeToAllWindows];
        UIWindow *keyWindow = [self activeKeyWindow];
        if (keyWindow) {
            [self attachControlsToWindow:keyWindow];
        }
    });
}

- (void)handleThemeChanged {
    [self applyThemeToAllWindows];
    [self updateFloatingButtonAppearance];
}

- (void)handleAppBecameActive {
    UIWindow *keyWindow = [self activeKeyWindow];
    if (keyWindow) {
        [self attachControlsToWindow:keyWindow];
    }
    [self applyThemeToAllWindows];
}

#pragma mark - Window Lookup

- (nullable UIWindow *)activeKeyWindow {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (scene.activationState != UISceneActivationStateForegroundActive) continue;
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow) return window;
        }
        if (windowScene.windows.firstObject) {
            return windowScene.windows.firstObject;
        }
    }
    return nil;
}

- (NSArray<UIWindow *> *)allWindows {
    NSMutableArray<UIWindow *> *result = [NSMutableArray array];
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;
        [result addObjectsFromArray:windowScene.windows];
    }
    return result;
}

- (nullable UIViewController *)topMostViewController {
    UIWindow *window = [self activeKeyWindow];
    UIViewController *vc = window.rootViewController;
    while (vc.presentedViewController) {
        vc = vc.presentedViewController;
    }
    if ([vc isKindOfClass:[UINavigationController class]]) {
        return [(UINavigationController *)vc visibleViewController];
    }
    if ([vc isKindOfClass:[UITabBarController class]]) {
        return [(UITabBarController *)vc selectedViewController];
    }
    return vc;
}

#pragma mark - Global Styling

- (void)applyThemeToAllWindows {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    NSArray<UIWindow *> *windows = [self allWindows];

    if (cfg.enabled) {
        [[UISwitch appearance] setOnTintColor:cfg.accentColor];
        [[UISlider appearance] setMinimumTrackTintColor:cfg.accentColor];
        [[UIProgressView appearance] setProgressTintColor:cfg.accentColor];
    }

    for (UIWindow *window in windows) {
        if (cfg.enabled) {
            window.tintColor = cfg.accentColor;
            window.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
        } else {
            window.tintColor = nil;
            window.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        }
        [self traverseAndStyleView:window depth:0];
    }
}

- (void)traverseAndStyleView:(UIView *)view depth:(NSInteger)depth {
    if (!view || depth > 14) return;
    if (view.tag == kFloatingButtonTag || view.tag == kGlassViewTag) return;

    [self styleViewIfNeeded:view];

    for (UIView *subview in view.subviews) {
        [self traverseAndStyleView:subview depth:depth + 1];
    }
}

#pragma mark - View-Specific Styling

- (void)styleViewIfNeeded:(UIView *)view {
    if (!view) return;
    if (view.tag == kFloatingButtonTag || view.tag == kGlassViewTag) return;

    TTThemeConfig *cfg = [TTThemeConfig shared];
    NSString *className = NSStringFromClass([view class]);

    // Не трогаем наш собственный экран настроек
    if ([className hasPrefix:@"TTTheme"]) return;

    // 1. Нижняя панель (UITabBar / AWETabBar / TTKTabBar)
    if ([view isKindOfClass:[UITabBar class]] ||
        [className containsString:@"TabBar"]) {
        [self styleTabBarView:view config:cfg];
        return;
    }

    // 2. Оверлей ленты (кнопки лайков, описание, музыка)
    if ([className containsString:@"PlayInteraction"] ||
        [className containsString:@"FeedInteraction"] ||
        [className containsString:@"InteractionView"]) {
        if (!cfg.enabled) {
            view.alpha = 1.0;
        } else {
            view.alpha = cfg.cleanFeedMode ? 0.0 : cfg.overlayOpacity;
        }
        return;
    }

    // 3. Нижний затемняющий градиент поверх видео
    if ([className containsString:@"Gradient"] && [className containsString:@"AWE"]) {
        view.hidden = (cfg.enabled && cfg.hideBottomGradient);
        return;
    }

    // 4. Видеоплеер (скругление углов)
    if ([className containsString:@"PlayVideo"] ||
        [className containsString:@"VideoPlayer"] ||
        [className containsString:@"TTVideoEngine"]) {
        if (cfg.enabled && cfg.videoCornerRadius > 0.5) {
            view.layer.cornerRadius = cfg.videoCornerRadius;
            view.layer.cornerCurve = kCACornerCurveContinuous;
            view.clipsToBounds = YES;
        } else {
            view.layer.cornerRadius = 0.0;
        }
        return;
    }

    // 5. Полоса прогресса видео
    if ([view isKindOfClass:[UIProgressView class]]) {
        UIProgressView *pv = (UIProgressView *)view;
        if (cfg.enabled && cfg.customProgressBar) {
            pv.progressTintColor = cfg.accentColor;
        }
        return;
    }
    if ([className containsString:@"ProgressBar"] || [className containsString:@"SeekBar"]) {
        if (cfg.enabled && cfg.customProgressBar) {
            view.tintColor = cfg.accentColor;
        }
        return;
    }

    // 6. Навигационная панель
    if ([view isKindOfClass:[UINavigationBar class]]) {
        UINavigationBar *navBar = (UINavigationBar *)view;
        if (cfg.enabled) {
            navBar.tintColor = cfg.accentColor;
            navBar.barTintColor = cfg.backgroundColor;
        }
        return;
    }

    // 7. Комментарии и системные списки (OLED / кастомный фон)
    if ([className containsString:@"Comment"] &&
        ([className containsString:@"Container"] || [className containsString:@"Panel"])) {
        if (cfg.enabled) {
            view.backgroundColor = cfg.surfaceColor;
        }
        return;
    }

    if ([view isKindOfClass:[UITableView class]]) {
        if (cfg.enabled && view.backgroundColor && ![view.backgroundColor isEqual:[UIColor clearColor]]) {
            view.backgroundColor = cfg.backgroundColor;
        }
        return;
    }
}

- (void)styleTabBarView:(UIView *)tabBar config:(TTThemeConfig *)cfg {
    UIView *existingGlass = [tabBar viewWithTag:kGlassViewTag];

    if (!cfg.enabled) {
        [existingGlass removeFromSuperview];
        tabBar.layer.cornerRadius = 0.0;
        tabBar.layer.borderWidth = 0.0;
        [self setLabelsHidden:NO inView:tabBar];
        return;
    }

    tabBar.tintColor = cfg.accentColor;

    // Стиль Google Pixel Material You: тональная капсула (pill dock)
    if (cfg.pixelFloatingDock) {
        tabBar.layer.cornerRadius = 26.0;
        tabBar.layer.cornerCurve = kCACornerCurveContinuous;
        tabBar.layer.borderWidth = 1.0;
        tabBar.layer.borderColor = [cfg.accentColor colorWithAlphaComponent:0.18].CGColor;
        tabBar.clipsToBounds = YES;
    } else {
        tabBar.layer.cornerRadius = 0.0;
        tabBar.layer.borderWidth = 0.0;
    }

    if (cfg.glassTabBar) {
        tabBar.backgroundColor = [cfg.surfaceColor colorWithAlphaComponent:0.78];
        if (!existingGlass) {
            UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
            UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:blur];
            effectView.tag = kGlassViewTag;
            effectView.frame = tabBar.bounds;
            effectView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            effectView.userInteractionEnabled = NO;
            [tabBar insertSubview:effectView atIndex:0];
        } else {
            existingGlass.frame = tabBar.bounds;
        }
    } else {
        [existingGlass removeFromSuperview];
        tabBar.backgroundColor = cfg.surfaceColor;
    }

    [self setLabelsHidden:cfg.hideTabBarLabels inView:tabBar];
}

- (void)setLabelsHidden:(BOOL)hidden inView:(UIView *)view {
    for (UIView *sub in view.subviews) {
        if ([sub isKindOfClass:[UILabel class]]) {
            sub.hidden = hidden;
        } else {
            [self setLabelsHidden:hidden inView:sub];
        }
    }
}

#pragma mark - Floating Button & Gesture

- (void)attachControlsToWindow:(UIWindow *)window {
    if (!window) return;

    // 1. Жест: двойной тап тремя пальцами — всегда открывает меню настроек
    BOOL hasGesture = NO;
    for (UIGestureRecognizer *gr in window.gestureRecognizers) {
        if ([gr.name isEqualToString:@"TTThemeOpenMenuGesture"]) {
            hasGesture = YES;
            break;
        }
    }
    if (!hasGesture) {
        UITapGestureRecognizer *tripleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(presentSettingsMenu)];
        tripleTap.numberOfTouchesRequired = 3;
        tripleTap.numberOfTapsRequired = 2;
        tripleTap.cancelsTouchesInView = NO;
        tripleTap.name = @"TTThemeOpenMenuGesture";
        [window addGestureRecognizer:tripleTap];
    }

    // 2. Плавающая кнопка настроек в стиле Material 3 FAB (Google Pixel squircle)
    UIButton *btn = (UIButton *)[window viewWithTag:kFloatingButtonTag];
    if (!btn) {
        btn = [UIButton buttonWithType:UIButtonTypeCustom];
        btn.tag = kFloatingButtonTag;
        btn.frame = CGRectMake(window.bounds.size.width - 62, 124, 48, 48);
        btn.layer.cornerRadius = 16;
        btn.layer.cornerCurve = kCACornerCurveContinuous;
        btn.layer.masksToBounds = NO;
        btn.layer.borderWidth = 1.0;
        btn.layer.shadowColor = [UIColor blackColor].CGColor;
        btn.layer.shadowOpacity = 0.35;
        btn.layer.shadowRadius = 10.0;
        btn.layer.shadowOffset = CGSizeMake(0, 4);

        UIImageSymbolConfiguration *symCfg = [UIImageSymbolConfiguration configurationWithPointSize:19 weight:UIImageSymbolWeightMedium];
        UIImage *icon = [UIImage systemImageNamed:@"paintpalette.fill" withConfiguration:symCfg];
        [btn setImage:icon forState:UIControlStateNormal];

        [btn addTarget:self action:@selector(presentSettingsMenu) forControlEvents:UIControlEventTouchUpInside];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleFloatingPan:)];
        [btn addGestureRecognizer:pan];

        UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(handleFloatingLongPress:)];
        longPress.minimumPressDuration = 0.45;
        [btn addGestureRecognizer:longPress];

        [window addSubview:btn];
    }

    self.floatingButton = btn;
    [window bringSubviewToFront:btn];
    [self updateFloatingButtonAppearance];
}

- (void)updateFloatingButtonAppearance {
    UIButton *btn = self.floatingButton;
    if (!btn) return;

    TTThemeConfig *cfg = [TTThemeConfig shared];
    btn.hidden = !cfg.showFloatingButton;
    btn.backgroundColor = [cfg.surfaceColor colorWithAlphaComponent:0.92];
    btn.tintColor = cfg.enabled ? cfg.accentColor : [UIColor whiteColor];
    btn.layer.borderColor = [(cfg.enabled ? cfg.accentColor : [UIColor whiteColor]) colorWithAlphaComponent:0.35].CGColor;
}

- (void)handleFloatingPan:(UIPanGestureRecognizer *)pan {
    UIView *btn = pan.view;
    UIView *superview = btn.superview;
    if (!btn || !superview) return;

    CGPoint translation = [pan translationInView:superview];
    CGPoint center = CGPointMake(btn.center.x + translation.x, btn.center.y + translation.y);

    CGFloat margin = 26.0;
    center.x = MIN(MAX(center.x, margin), superview.bounds.size.width - margin);
    center.y = MIN(MAX(center.y, margin + 40.0), superview.bounds.size.height - margin - 40.0);

    btn.center = center;
    [pan setTranslation:CGPointZero inView:superview];
}

- (void)handleFloatingLongPress:(UILongPressGestureRecognizer *)lp {
    if (lp.state != UIGestureRecognizerStateBegan) return;

    // Долгое нажатие на кнопку мгновенно переключает «Чистый режим»
    TTThemeConfig *cfg = [TTThemeConfig shared];
    cfg.cleanFeedMode = !cfg.cleanFeedMode;

    UIImpactFeedbackGenerator *haptic = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [haptic impactOccurred];
}

#pragma mark - Settings Presentation

- (void)presentSettingsMenu {
    UIViewController *topVC = [self topMostViewController];
    if (!topVC) return;
    if ([topVC isKindOfClass:[TTThemeSettingsViewController class]]) return;

    TTThemeSettingsViewController *settingsVC = [[TTThemeSettingsViewController alloc] initWithStyle:UITableViewStyleInsetGrouped];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:settingsVC];
    nav.modalPresentationStyle = UIModalPresentationPageSheet;

    [topVC presentViewController:nav animated:YES completion:nil];
}

@end
