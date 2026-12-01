#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <sys/utsname.h>

#define kPrefsSuite @"com.yourname.liquidglassphysics"

static const void *kLGPAttachedKey = &kLGPAttachedKey;
static const void *kLGPGlintLayerKey = &kLGPGlintLayerKey;
static const void *kLGPTrafficLightsKey = &kLGPTrafficLightsKey;

#pragma mark - Device & Version Validation

static NSString *lgp_deviceModelIdentifier(void) {
    struct utsname systemInfo;
    uname(&systemInfo);
    return [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
}

static BOOL lgp_isSupportedTrafficLightDeviceAndOS(void) {
    NSOperatingSystemVersion os = [[NSProcessInfo processInfo] operatingSystemVersion];
    UIUserInterfaceIdiom idiom = [[UIDevice currentDevice] userInterfaceIdiom];

    // Check iPadOS 15.0 through 18.x
    if (idiom == UIUserInterfaceIdiomPad) {
        return (os.majorVersion >= 15 && os.majorVersion <= 18);
    }

    // Check iPhone iOS 16.7.10 through 16.7.20 on specific models
    if (idiom == UIUserInterfaceIdiomPhone) {
        BOOL validVersion = (os.majorVersion == 16 && os.minorVersion == 7 && os.patchVersion >= 10 && os.patchVersion  *colors = @[
            [UIColor colorWithRed:1.0 green:0.37 blue:0.34 alpha:1.0], // Close (Red)
            [UIColor colorWithRed:1.0 green:0.74 blue:0.18 alpha:1.0], // Minimize (Yellow)
            [UIColor colorWithRed:0.15 green:0.79 blue:0.25 alpha:1.0] // Maximize (Green)
        ];

        for (NSInteger i = 0; i < 3; i++) {
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
            btn.frame = CGRectMake(8.0 + i * (dotSize + spacing), 6.0, dotSize, dotSize);
            btn.backgroundColor = colors[i];
            btn.layer.cornerRadius = dotSize / 2.0;
            btn.tag = i;
            [btn addTarget:self action:@selector(dotTapped:) forControlEvents:UIControlEventTouchUpInside];
            [self addSubview:btn];
        }
    }
    return self;
}

- (void)dotTapped:(UIButton *)sender {
    UIWindow *win = self.window;
    if (!win) return;

    if (sender.tag == 0) {
        // Close / Minimize to home screen
        UIApplication *app = [UIApplication sharedApplication];
        if ([app respondsToSelector:@selector(suspend)]) {
            [app performSelector:@selector(suspend)];
        }
    } else if (sender.tag == 1) {
        // Shrink window scale preview
        [UIView animateWithDuration:0.35 usingSpringWithDamping:0.65 initialSpringVelocity:0.8 options:0 animations:^{
            win.transform = CGAffineTransformEqualToTransform(win.transform, CGAffineTransformIdentity)
                ? CGAffineTransformMakeScale(0.88, 0.88)
                : CGAffineTransformIdentity;
        } completion:nil];
    } else if (sender.tag == 2) {
        // Restore full scale
        [UIView animateWithDuration:0.35 usingSpringWithDamping:0.65 initialSpringVelocity:0.8 options:0 animations:^{
            win.transform = CGAffineTransformIdentity;
        } completion:nil];
    }
}

@end

#pragma mark - Hooks

%hook UIView
- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        [self lgp_attachPhysicsIfNeeded];
    }
}
%end

%hook UIVisualEffectView
- (void)layoutSubviews {
    %orig;
    [self lgp_attachPhysicsIfNeeded];
}
%end

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    if (!lgp_boolPref(@"enableTrafficLights", NO)) return;
Use code with caution.
if (!lgp_isSupportedTrafficLightDeviceAndOS()) return;
if (objc_getAssociatedObject(self, kLGPTrafficLightsKey)) return;
// Skip SpringBoard's own root window
if ([[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.apple.springboard"]) return;
NSInteger variant = lgp_intPref(@"trafficLightVariant", 1);
LGPTrafficLightsView *lights = [[LGPTrafficLightsView alloc] initWithVariant:variant];
CGFloat topInset = self.safeAreaInsets.top > 0 ? self.safeAreaInsets.top : 20.0;
lights.frame = CGRectMake(12.0, topInset + 4.0, lights.frame.size.width, lights.frame.size.height);
[self addSubview:lights];
objc_setAssociatedObject(self, kLGPTrafficLightsKey, lights, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
%end
