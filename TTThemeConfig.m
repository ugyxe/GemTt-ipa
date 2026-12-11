#import "TTThemeConfig.h"

NSNotificationName const TTThemeDidChangeNotification = @"TTThemeDidChangeNotification";

static NSString *const kPrefix = @"com.custom.tiktheme.pixel.";

static NSString *TTKey(NSString *name) {
    return [kPrefix stringByAppendingString:name];
}

@implementation TTThemeConfig

+ (instancetype)shared {
    static TTThemeConfig *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[TTThemeConfig alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self registerDefaults];
    }
    return self;
}

- (void)registerDefaults {
    // По умолчанию — Google Pixel Material You (Dynamic Blue)
    NSDictionary *defaults = @{
        TTKey(@"enabled"): @YES,
        TTKey(@"preset"): @(TTThemePresetPixelBlue),
        TTKey(@"accentHex"): @"#A8C7FA",
        TTKey(@"onAccentHex"): @"#062E6F",
        TTKey(@"backgroundHex"): @"#111318",
        TTKey(@"surfaceHex"): @"#1E2025",
        TTKey(@"pixelFloatingDock"): @YES,
        TTKey(@"glassTabBar"): @YES,
        TTKey(@"hideTabBarLabels"): @NO,
        TTKey(@"cleanFeedMode"): @NO,
        TTKey(@"overlayOpacity"): @(0.95),
        TTKey(@"videoCornerRadius"): @(22.0),
        TTKey(@"hideBottomGradient"): @YES,
        TTKey(@"customProgressBar"): @YES,
        TTKey(@"showFloatingButton"): @YES
    };
    [[NSUserDefaults standardUserDefaults] registerDefaults:defaults];
}

#pragma mark - Properties

- (BOOL)enabled {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"enabled")];
}

- (void)setEnabled:(BOOL)enabled {
    [[NSUserDefaults standardUserDefaults] setBool:enabled forKey:TTKey(@"enabled")];
    [self notifyChange];
}

- (TTThemePreset)preset {
    return (TTThemePreset)[[NSUserDefaults standardUserDefaults] integerForKey:TTKey(@"preset")];
}

- (void)setPreset:(TTThemePreset)preset {
    [[NSUserDefaults standardUserDefaults] setInteger:preset forKey:TTKey(@"preset")];
    [self notifyChange];
}

- (UIColor *)accentColor {
    NSString *hex = [[NSUserDefaults standardUserDefaults] stringForKey:TTKey(@"accentHex")];
    return [TTThemeConfig colorFromHex:hex fallback:[TTThemeConfig colorFromHex:@"#A8C7FA" fallback:[UIColor systemBlueColor]]];
}

- (void)setAccentColor:(UIColor *)accentColor {
    [[NSUserDefaults standardUserDefaults] setObject:[TTThemeConfig hexFromColor:accentColor] forKey:TTKey(@"accentHex")];
    [[NSUserDefaults standardUserDefaults] setInteger:TTThemePresetCustom forKey:TTKey(@"preset")];
    [self notifyChange];
}

- (UIColor *)onAccentColor {
    NSString *hex = [[NSUserDefaults standardUserDefaults] stringForKey:TTKey(@"onAccentHex")];
    return [TTThemeConfig colorFromHex:hex fallback:[UIColor blackColor]];
}

- (void)setOnAccentColor:(UIColor *)onAccentColor {
    [[NSUserDefaults standardUserDefaults] setObject:[TTThemeConfig hexFromColor:onAccentColor] forKey:TTKey(@"onAccentHex")];
    [self notifyChange];
}

- (UIColor *)backgroundColor {
    NSString *hex = [[NSUserDefaults standardUserDefaults] stringForKey:TTKey(@"backgroundHex")];
    return [TTThemeConfig colorFromHex:hex fallback:[UIColor blackColor]];
}

- (void)setBackgroundColor:(UIColor *)backgroundColor {
    [[NSUserDefaults standardUserDefaults] setObject:[TTThemeConfig hexFromColor:backgroundColor] forKey:TTKey(@"backgroundHex")];
    [[NSUserDefaults standardUserDefaults] setInteger:TTThemePresetCustom forKey:TTKey(@"preset")];
    [self notifyChange];
}

- (UIColor *)surfaceColor {
    NSString *hex = [[NSUserDefaults standardUserDefaults] stringForKey:TTKey(@"surfaceHex")];
    return [TTThemeConfig colorFromHex:hex fallback:[UIColor colorWithWhite:0.12 alpha:1.0]];
}

- (void)setSurfaceColor:(UIColor *)surfaceColor {
    [[NSUserDefaults standardUserDefaults] setObject:[TTThemeConfig hexFromColor:surfaceColor] forKey:TTKey(@"surfaceHex")];
    [self notifyChange];
}

- (BOOL)pixelFloatingDock {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"pixelFloatingDock")];
}

- (void)setPixelFloatingDock:(BOOL)pixelFloatingDock {
    [[NSUserDefaults standardUserDefaults] setBool:pixelFloatingDock forKey:TTKey(@"pixelFloatingDock")];
    [self notifyChange];
}

- (BOOL)glassTabBar {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"glassTabBar")];
}

- (void)setGlassTabBar:(BOOL)glassTabBar {
    [[NSUserDefaults standardUserDefaults] setBool:glassTabBar forKey:TTKey(@"glassTabBar")];
    [self notifyChange];
}

- (BOOL)hideTabBarLabels {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"hideTabBarLabels")];
}

- (void)setHideTabBarLabels:(BOOL)hideTabBarLabels {
    [[NSUserDefaults standardUserDefaults] setBool:hideTabBarLabels forKey:TTKey(@"hideTabBarLabels")];
    [self notifyChange];
}

- (BOOL)cleanFeedMode {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"cleanFeedMode")];
}

- (void)setCleanFeedMode:(BOOL)cleanFeedMode {
    [[NSUserDefaults standardUserDefaults] setBool:cleanFeedMode forKey:TTKey(@"cleanFeedMode")];
    [self notifyChange];
}

- (CGFloat)overlayOpacity {
    double val = [[NSUserDefaults standardUserDefaults] doubleForKey:TTKey(@"overlayOpacity")];
    if (val < 0.1) val = 0.1;
    if (val > 1.0) val = 1.0;
    return (CGFloat)val;
}

- (void)setOverlayOpacity:(CGFloat)overlayOpacity {
    CGFloat clamped = MIN(MAX(overlayOpacity, 0.1), 1.0);
    [[NSUserDefaults standardUserDefaults] setDouble:clamped forKey:TTKey(@"overlayOpacity")];
    [self notifyChange];
}

- (CGFloat)videoCornerRadius {
    double val = [[NSUserDefaults standardUserDefaults] doubleForKey:TTKey(@"videoCornerRadius")];
    if (val < 0.0) val = 0.0;
    if (val > 28.0) val = 28.0;
    return (CGFloat)val;
}

- (void)setVideoCornerRadius:(CGFloat)videoCornerRadius {
    CGFloat clamped = MIN(MAX(videoCornerRadius, 0.0), 28.0);
    [[NSUserDefaults standardUserDefaults] setDouble:clamped forKey:TTKey(@"videoCornerRadius")];
    [self notifyChange];
}

- (BOOL)hideBottomGradient {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"hideBottomGradient")];
}

- (void)setHideBottomGradient:(BOOL)hideBottomGradient {
    [[NSUserDefaults standardUserDefaults] setBool:hideBottomGradient forKey:TTKey(@"hideBottomGradient")];
    [self notifyChange];
}

- (BOOL)customProgressBar {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"customProgressBar")];
}

- (void)setCustomProgressBar:(BOOL)customProgressBar {
    [[NSUserDefaults standardUserDefaults] setBool:customProgressBar forKey:TTKey(@"customProgressBar")];
    [self notifyChange];
}

- (BOOL)showFloatingButton {
    return [[NSUserDefaults standardUserDefaults] boolForKey:TTKey(@"showFloatingButton")];
}

- (void)setShowFloatingButton:(BOOL)showFloatingButton {
    [[NSUserDefaults standardUserDefaults] setBool:showFloatingButton forKey:TTKey(@"showFloatingButton")];
    [self notifyChange];
}

#pragma mark - Presets (Google Pixel / Material You)

- (void)applyPreset:(TTThemePreset)preset {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    [ud setInteger:preset forKey:TTKey(@"preset")];

    switch (preset) {
        case TTThemePresetPixelBlue:
            [ud setObject:@"#A8C7FA" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#062E6F" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#111318" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#1E2025" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetPixelSage:
            [ud setObject:@"#A6D39A" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#12380E" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#111411" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#1D211C" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetPixelLavender:
            [ud setObject:@"#D0BCFF" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#381E72" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#141218" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#211F26" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetPixelTerracotta:
            [ud setObject:@"#FFB59D" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#5C1900" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#1A110F" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#271D1B" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetPixelAMOLED:
            [ud setObject:@"#A8C7FA" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#062E6F" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#000000" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#121418" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetDefault:
            [ud setObject:@"#FE2C55" forKey:TTKey(@"accentHex")];
            [ud setObject:@"#FFFFFF" forKey:TTKey(@"onAccentHex")];
            [ud setObject:@"#121212" forKey:TTKey(@"backgroundHex")];
            [ud setObject:@"#1E1E1E" forKey:TTKey(@"surfaceHex")];
            break;
        case TTThemePresetCustom:
            break;
    }

    [self notifyChange];
}

- (void)resetToDefaults {
    NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
    NSArray<NSString *> *keys = @[
        @"enabled", @"preset", @"accentHex", @"onAccentHex", @"backgroundHex", @"surfaceHex",
        @"pixelFloatingDock", @"glassTabBar", @"hideTabBarLabels", @"cleanFeedMode",
        @"overlayOpacity", @"videoCornerRadius", @"hideBottomGradient",
        @"customProgressBar", @"showFloatingButton"
    ];
    for (NSString *k in keys) {
        [ud removeObjectForKey:TTKey(k)];
    }
    [self registerDefaults];
    [self notifyChange];
}

- (void)notifyChange {
    dispatch_async(dispatch_get_main_queue(), ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:TTThemeDidChangeNotification object:nil];
    });
}

#pragma mark - Helpers

+ (NSString *)nameForPreset:(TTThemePreset)preset {
    switch (preset) {
        case TTThemePresetPixelBlue: return @"Pixel Dynamic Blue";
        case TTThemePresetPixelSage: return @"Pixel Monet Sage";
        case TTThemePresetPixelLavender: return @"Pixel Monet Lavender";
        case TTThemePresetPixelTerracotta: return @"Pixel Monet Terracotta";
        case TTThemePresetPixelAMOLED: return @"Pixel AMOLED";
        case TTThemePresetDefault: return @"Стандартная TikTok";
        case TTThemePresetCustom: return @"Своя палитра";
    }
}

+ (UIColor *)colorFromHex:(nullable NSString *)hex fallback:(UIColor *)fallback {
    if (!hex || hex.length < 6) return fallback;
    NSString *clean = [[hex stringByReplacingOccurrencesOfString:@"#" withString:@""] uppercaseString];
    if (clean.length != 6) return fallback;

    unsigned int rgb = 0;
    NSScanner *scanner = [NSScanner scannerWithString:clean];
    if (![scanner scanHexInt:&rgb]) return fallback;

    CGFloat r = ((rgb >> 16) & 0xFF) / 255.0;
    CGFloat g = ((rgb >> 8) & 0xFF) / 255.0;
    CGFloat b = (rgb & 0xFF) / 255.0;
    return [UIColor colorWithRed:r green:g blue:b alpha:1.0];
}

+ (NSString *)hexFromColor:(UIColor *)color {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    if (![color getRed:&r green:&g blue:&b alpha:&a]) {
        CGFloat white = 0;
        if ([color getWhite:&white alpha:&a]) {
            r = g = b = white;
        }
    }
    return [NSString stringWithFormat:@"#%02X%02X%02X",
            (int)round(r * 255.0),
            (int)round(g * 255.0),
            (int)round(b * 255.0)];
}

@end
