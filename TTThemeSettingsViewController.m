#import "TTThemeSettingsViewController.h"
#import "TTThemeConfig.h"

typedef NS_ENUM(NSInteger, TTColorPickTarget) {
    TTColorPickTargetNone = 0,
    TTColorPickTargetAccent = 1,
    TTColorPickTargetBackground = 2
};

@interface TTThemeSettingsViewController () <UIColorPickerViewControllerDelegate>
@property (nonatomic, assign) TTColorPickTarget colorPickTarget;
@end

@implementation TTThemeSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.title = @"TikTheme • Pixel";
    self.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;
    self.navigationController.navigationBar.prefersLargeTitles = YES;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Готово"
                                                                              style:UIBarButtonItemStyleDone
                                                                             target:self
                                                                             action:@selector(closeTapped)];
    [self applyLocalTheme];
}

- (void)applyLocalTheme {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    self.navigationController.navigationBar.tintColor = cfg.accentColor;
    self.view.tintColor = cfg.accentColor;
    self.tableView.backgroundColor = cfg.backgroundColor;
    self.tableView.separatorColor = [cfg.accentColor colorWithAlphaComponent:0.12];
}

- (void)closeTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Table Data Source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0: return 2; // Главное
        case 1: return 3; // Material You палитра
        case 2: return 6; // Визуальные переключатели Pixel
        case 3: return 2; // Слайдеры
        case 4: return 1; // Сброс
        default: return 0;
    }
}

- (nullable NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    switch (section) {
        case 0: return @"Основные настройки";
        case 1: return @"Material You • Палитра Pixel";
        case 2: return @"Интерфейс Google Pixel";
        case 3: return @"Прозрачность и скругление";
        default: return nil;
    }
}

- (nullable NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    if (section == 0) {
        return @"Подсказка: двойной тап тремя пальцами в любом месте открывает это меню, даже если FAB-кнопка скрыта.";
    }
    if (section == 2) {
        return @"Долгое нажатие на плавающую FAB-кнопку мгновенно переключает «Чистый режим ленты».";
    }
    return nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    TTThemeConfig *cfg = [TTThemeConfig shared];

    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            return [self switchCellWithTitle:@"Включить стиль Google Pixel"
                                          isOn:cfg.enabled
                                           tag:100];
        } else {
            return [self switchCellWithTitle:@"Плавающая FAB-кнопка"
                                          isOn:cfg.showFloatingButton
                                           tag:101];
        }
    }

    if (indexPath.section == 1) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.backgroundColor = cfg.surfaceColor;
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;

        if (indexPath.row == 0) {
            cell.textLabel.text = @"Палитра Monet";
            cell.detailTextLabel.text = [TTThemeConfig nameForPreset:cfg.preset];
            cell.detailTextLabel.textColor = cfg.accentColor;
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Акцентный цвет (Primary)";
            cell.detailTextLabel.text = [TTThemeConfig hexFromColor:cfg.accentColor];
            cell.accessoryView = [self colorDotViewWithColor:cfg.accentColor];
        } else {
            cell.textLabel.text = @"Цвет поверхности (Surface)";
            cell.detailTextLabel.text = [TTThemeConfig hexFromColor:cfg.backgroundColor];
            cell.accessoryView = [self colorDotViewWithColor:cfg.backgroundColor];
        }
        return cell;
    }

    if (indexPath.section == 2) {
        switch (indexPath.row) {
            case 0:
                return [self switchCellWithTitle:@"Капсульный док Pixel (Pill Dock)" isOn:cfg.pixelFloatingDock tag:205];
            case 1:
                return [self switchCellWithTitle:@"Тональное стекло панели" isOn:cfg.glassTabBar tag:200];
            case 2:
                return [self switchCellWithTitle:@"Скрыть подписи в нижней панели" isOn:cfg.hideTabBarLabels tag:201];
            case 3:
                return [self switchCellWithTitle:@"Чистый режим ленты" isOn:cfg.cleanFeedMode tag:202];
            case 4:
                return [self switchCellWithTitle:@"Убрать нижний градиент видео" isOn:cfg.hideBottomGradient tag:203];
            default:
                return [self switchCellWithTitle:@"Material You полоса прогресса" isOn:cfg.customProgressBar tag:204];
        }
    }

    if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            NSString *title = [NSString stringWithFormat:@"Прозрачность оверлея: %d%%", (int)round(cfg.overlayOpacity * 100)];
            return [self sliderCellWithTitle:title
                                       value:cfg.overlayOpacity
                                         min:0.10
                                         max:1.00
                                         tag:300];
        } else {
            NSString *title = [NSString stringWithFormat:@"Скругление карточек видео: %.0f pt", cfg.videoCornerRadius];
            return [self sliderCellWithTitle:title
                                       value:cfg.videoCornerRadius
                                         min:0.0
                                         max:28.0
                                         tag:301];
        }
    }

    UITableViewCell *resetCell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    resetCell.backgroundColor = cfg.surfaceColor;
    resetCell.textLabel.text = @"Сбросить настройки Pixel";
    resetCell.textLabel.textColor = [UIColor systemRedColor];
    resetCell.textLabel.textAlignment = NSTextAlignmentCenter;
    return resetCell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 3) {
        return 76.0;
    }
    return UITableViewAutomaticDimension;
}

#pragma mark - Cell Builders

- (UITableViewCell *)switchCellWithTitle:(NSString *)title isOn:(BOOL)isOn tag:(NSInteger)tag {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = cfg.surfaceColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.text = title;

    UISwitch *sw = [[UISwitch alloc] init];
    sw.on = isOn;
    sw.tag = tag;
    sw.onTintColor = cfg.accentColor;
    [sw addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
    cell.accessoryView = sw;
    return cell;
}

- (UITableViewCell *)sliderCellWithTitle:(NSString *)title
                                   value:(float)value
                                     min:(float)min
                                     max:(float)max
                                     tag:(NSInteger)tag {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = cfg.surfaceColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UILabel *label = [[UILabel alloc] init];
    label.text = title;
    label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    label.tag = tag + 1000;
    label.translatesAutoresizingMaskIntoConstraints = NO;

    UISlider *slider = [[UISlider alloc] init];
    slider.minimumValue = min;
    slider.maximumValue = max;
    slider.value = value;
    slider.tag = tag;
    slider.minimumTrackTintColor = cfg.accentColor;
    slider.translatesAutoresizingMaskIntoConstraints = NO;
    [slider addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];

    [cell.contentView addSubview:label];
    [cell.contentView addSubview:slider];

    [NSLayoutConstraint activateConstraints:@[
        [label.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
        [label.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [label.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],

        [slider.topAnchor constraintEqualToAnchor:label.bottomAnchor constant:6],
        [slider.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [slider.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
        [slider.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10]
    ]];

    return cell;
}

- (UIView *)colorDotViewWithColor:(UIColor *)color {
    UIView *dot = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 26, 26)];
    dot.backgroundColor = color;
    dot.layer.cornerRadius = 13;
    dot.layer.borderWidth = 1.5;
    dot.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.35].CGColor;
    return dot;
}

#pragma mark - Actions

- (void)switchChanged:(UISwitch *)sender {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    switch (sender.tag) {
        case 100: cfg.enabled = sender.isOn; break;
        case 101: cfg.showFloatingButton = sender.isOn; break;
        case 200: cfg.glassTabBar = sender.isOn; break;
        case 201: cfg.hideTabBarLabels = sender.isOn; break;
        case 202: cfg.cleanFeedMode = sender.isOn; break;
        case 203: cfg.hideBottomGradient = sender.isOn; break;
        case 204: cfg.customProgressBar = sender.isOn; break;
        case 205: cfg.pixelFloatingDock = sender.isOn; break;
        default: break;
    }
}

- (void)sliderChanged:(UISlider *)sender {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    UILabel *label = [sender.superview viewWithTag:sender.tag + 1000];

    if (sender.tag == 300) {
        cfg.overlayOpacity = sender.value;
        label.text = [NSString stringWithFormat:@"Прозрачность оверлея: %d%%", (int)round(sender.value * 100)];
    } else if (sender.tag == 301) {
        cfg.videoCornerRadius = roundf(sender.value);
        label.text = [NSString stringWithFormat:@"Скругление карточек видео: %.0f pt", roundf(sender.value)];
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];

    if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            [self presentPresetPicker];
        } else if (indexPath.row == 1) {
            [self presentColorPickerForTarget:TTColorPickTargetAccent initialColor:[TTThemeConfig shared].accentColor];
        } else if (indexPath.row == 2) {
            [self presentColorPickerForTarget:TTColorPickTargetBackground initialColor:[TTThemeConfig shared].backgroundColor];
        }
        return;
    }

    if (indexPath.section == 4) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Сбросить настройки Pixel?"
                                                                       message:@"Все параметры вернутся к стандартной палитре Pixel Dynamic Blue."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Сбросить"
                                                  style:UIAlertActionStyleDestructive
                                                handler:^(UIAlertAction * _Nonnull action) {
            [[TTThemeConfig shared] resetToDefaults];
            [self applyLocalTheme];
            [self.tableView reloadData];
        }]];
        [self presentViewController:alert animated:YES completion:nil];
    }
}

- (void)presentPresetPicker {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Палитра Google Pixel (Material You)"
                                                                   message:nil
                                                            preferredStyle:UIAlertControllerStyleActionSheet];

    NSArray<NSNumber *> *presets = @[
        @(TTThemePresetPixelBlue),
        @(TTThemePresetPixelSage),
        @(TTThemePresetPixelLavender),
        @(TTThemePresetPixelTerracotta),
        @(TTThemePresetPixelAMOLED),
        @(TTThemePresetDefault)
    ];

    for (NSNumber *num in presets) {
        TTThemePreset preset = (TTThemePreset)num.integerValue;
        NSString *title = [TTThemeConfig nameForPreset:preset];
        [sheet addAction:[UIAlertAction actionWithTitle:title
                                                  style:UIAlertActionStyleDefault
                                                handler:^(UIAlertAction * _Nonnull action) {
            [[TTThemeConfig shared] applyPreset:preset];
            [self applyLocalTheme];
            [self.tableView reloadData];
        }]];
    }

    [sheet addAction:[UIAlertAction actionWithTitle:@"Отмена" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)presentColorPickerForTarget:(TTColorPickTarget)target initialColor:(UIColor *)color {
    self.colorPickTarget = target;
    UIColorPickerViewController *picker = [[UIColorPickerViewController alloc] init];
    picker.delegate = self;
    picker.selectedColor = color;
    picker.supportsAlpha = NO;
    [self presentViewController:picker animated:YES completion:nil];
}

#pragma mark - UIColorPickerViewControllerDelegate

- (void)colorPickerViewControllerDidSelectColor:(UIColorPickerViewController *)viewController {
    TTThemeConfig *cfg = [TTThemeConfig shared];
    if (self.colorPickTarget == TTColorPickTargetAccent) {
        cfg.accentColor = viewController.selectedColor;
    } else if (self.colorPickTarget == TTColorPickTargetBackground) {
        cfg.backgroundColor = viewController.selectedColor;
    }
    [self applyLocalTheme];
    [self.tableView reloadData];
}

@end
