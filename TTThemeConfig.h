#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

extern NSNotificationName const TTThemeDidChangeNotification;

typedef NS_ENUM(NSInteger, TTThemePreset) {
    TTThemePresetPixelBlue = 0,
    TTThemePresetPixelSage = 1,
    TTThemePresetPixelLavender = 2,
    TTThemePresetPixelTerracotta = 3,
    TTThemePresetPixelAMOLED = 4,
    TTThemePresetDefault = 5,
    TTThemePresetCustom = 6
};

@interface TTThemeConfig : NSObject

+ (instancetype)shared;

@property (nonatomic, assign) BOOL enabled;
@property (nonatomic, assign) TTThemePreset preset;

@property (nonatomic, strong) UIColor *accentColor;          // Material You Primary (пастельный акцент)
@property (nonatomic, strong) UIColor *onAccentColor;        // Material You On-Primary
@property (nonatomic, strong) UIColor *backgroundColor;      // Material You Surface
@property (nonatomic, strong) UIColor *surfaceColor;         // Material You Surface Container

// Визуальные настройки UI (Google Pixel / Material You)
@property (nonatomic, assign) BOOL pixelFloatingDock;        // Плавающая капсула таббара в стиле Pixel
@property (nonatomic, assign) BOOL glassTabBar;              // Полупрозрачный тональный blur
@property (nonatomic, assign) BOOL hideTabBarLabels;         // Минималистичный таббар без подписей
@property (nonatomic, assign) BOOL cleanFeedMode;            // Чистый режим ленты
@property (nonatomic, assign) CGFloat overlayOpacity;        // Прозрачность оверлея
@property (nonatomic, assign) CGFloat videoCornerRadius;     // Скругление видео (Pixel cards)
@property (nonatomic, assign) BOOL hideBottomGradient;       // Убрать нижний градиент
@property (nonatomic, assign) BOOL customProgressBar;        // Material You полоса прогресса
@property (nonatomic, assign) BOOL showFloatingButton;       // Material 3 FAB-кнопка настроек

- (void)applyPreset:(TTThemePreset)preset;
- (void)resetToDefaults;
- (void)notifyChange;

+ (NSString *)nameForPreset:(TTThemePreset)preset;
+ (UIColor *)colorFromHex:(nullable NSString *)hex fallback:(UIColor *)fallback;
+ (NSString *)hexFromColor:(UIColor *)color;

@end

NS_ASSUME_NONNULL_END
