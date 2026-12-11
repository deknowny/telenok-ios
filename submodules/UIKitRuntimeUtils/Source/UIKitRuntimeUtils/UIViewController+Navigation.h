// Implemented in Swift (Swift/Hooks: UIViewControllerNavigation.swift, LayerSpringOverride.swift, GlassOverrides.swift);
// this header stays the API.

#ifndef TLK_OBJC_NAME
#define TLK_OBJC_NAME(name) __attribute__((objc_runtime_name(name)))
#endif

#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

typedef NS_OPTIONS(NSUInteger, UIResponderDisableAutomaticKeyboardHandling) {
    UIResponderDisableAutomaticKeyboardHandlingForward = 1 << 0,
    UIResponderDisableAutomaticKeyboardHandlingBackward = 1 << 1
};

@interface UIViewController (Navigation)

- (void)k05b20e1e:(BOOL)value NS_SWIFT_NAME(setHintWillBePresentedInPreviewingContext(_:));
- (BOOL)k18eaedad NS_SWIFT_NAME(isPresentedInPreviewingContext());
- (void)keb484a14:(BOOL)ignoreAppearanceMethodInvocations NS_SWIFT_NAME(setIgnoreAppearanceMethodInvocations(_:));
- (BOOL)k9bf41989 NS_SWIFT_NAME(ignoreAppearanceMethodInvocations());
- (void)k626062ca:(UINavigationController * _Nullable)navigationControlller NS_SWIFT_NAME(navigation_setNavigationController(_:));
- (void)k30b6c4d6:(UIViewController * _Nullable)presentingViewController NS_SWIFT_NAME(navigation_setPresenting(_:));
- (void)k5acfbd10:(void (^_Nullable)())dismiss rootController:( UIViewController * _Nullable )rootController NS_SWIFT_NAME(navigation_setDismiss(_:rootController:));

@end

@interface UIApplication (Additions)

- (UIWindow * _Nullable)k3fbd276e NS_SWIFT_NAME(internalGetKeyboard());
- (UIWindow * _Nullable)kd23232f9:(UIWindowScene * _Nullable)scene NS_SWIFT_NAME(internalGetKeyboard(for:));

@end

TLK_OBJC_NAME("Toburube")
@interface CALayerSpringParametersOverrideParameters : NSObject

- (instancetype _Nonnull)init;

@end

TLK_OBJC_NAME("Sadorenef")
@interface CALayerSpringParametersOverrideParametersSpring : CALayerSpringParametersOverrideParameters

@property (nonatomic, readonly) CGFloat stiffness;
@property (nonatomic, readonly) CGFloat damping;
@property (nonatomic, readonly) double duration;

- (instancetype _Nonnull)initKb88937ff:(CGFloat)stiffness damping:(CGFloat)damping duration:(double)duration NS_SWIFT_NAME(init(stiffness:damping:duration:));

@end

TLK_OBJC_NAME("Mofuvo")
@interface CALayerSpringParametersOverrideParametersCustomCurve : CALayerSpringParametersOverrideParameters

@property (nonatomic, readonly) CGPoint cp1;
@property (nonatomic, readonly) CGPoint cp2;

- (instancetype _Nonnull)initKf816e9c0:(CGPoint)cp1 cp2:(CGPoint)cp2 NS_SWIFT_NAME(init(cp1:cp2:));

@end

TLK_OBJC_NAME("Sisatusuf")
@interface CALayerSpringParametersOverride : NSObject

@property (nonatomic, strong, readonly) CALayerSpringParametersOverrideParameters * _Nullable parameters;

- (instancetype _Nonnull)initWithParameters:(CALayerSpringParametersOverrideParameters * _Nullable)parameters;

@end

@interface CALayer (TelegramAddAnimation)

+ (void)k9dbcbb7a:(CALayerSpringParametersOverride * _Nonnull)springParametersOverride NS_SWIFT_NAME(push(_:));
+ (void)ka9e67497 NS_SWIFT_NAME(popSpringParametersOverride());

@end

@interface UIView (Navigation)

@property (nonatomic) bool disablesInteractiveTransitionGestureRecognizer;
@property (nonatomic) bool disablesInteractiveKeyboardGestureRecognizer;
@property (nonatomic) bool disablesInteractiveModalDismiss;
@property (nonatomic, copy) bool (^ _Nullable disablesInteractiveTransitionGestureRecognizerNow)();

@property (nonatomic) UIResponderDisableAutomaticKeyboardHandling disableAutomaticKeyboardHandling;

@property (nonatomic, copy) BOOL (^_Nullable interactiveTransitionGestureRecognizerTest)(CGPoint);

@end

void applyKeyboardAutocorrection(UITextView * _Nonnull textView);

@interface UIScrollView (FrameRateRangeOverride)

- (void)kc7b8f0f2 NS_SWIFT_NAME(fixScrollDisplayLink());

@end

/// Makes `view` the glass settings container for the glass backdrops below it (up to 10 levels down for the luma,
/// 12 for the blur): every luma UIKit reports is clamped to [lumaMin, lumaMax], and a blur radius above 0 replaces
/// the glass filter's own. Stored on the view itself; a view never set is no container.
void TlkGlassContainerSet(UIView * _Nonnull view, double lumaMin, double lumaMax, double blurRadius);
/// Applies `radius` to the glass filter of every backdrop layer in `layer`'s tree (12 levels deep).
void TlkGlassApplyBlurRadius(double radius, CALayer * _Nonnull layer);
/// Blur radius for glass inside UIKit's morph animation container (0: the filter's own).
double TlkGlassMorphBlurRadius(void);
void TlkGlassSetMorphBlurRadius(double radius);

/// Adds one hold on `domain` in the app-bound domain list; the returned block releases that hold.
dispatch_block_t _Nonnull TlkWebAllowDomain(NSString * _Nonnull domain);
/// Makes `store` re-read the app-bound domain list.
void TlkWebReloadAllowedDomains(WKWebsiteDataStore * _Nonnull store);
