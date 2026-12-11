#import <UIKit/UIKit.h>

typedef void (^UIBarButtonItemSetTitleListener)(NSString *);
typedef void (^UIBarButtonItemSetEnabledListener)(BOOL);

// Implemented in Swift (Swift/Hooks/UIBarButtonItemProxy.swift).
@interface UIBarButtonItem (Proxy)

/// The node a navigation bar shows in place of the item. Typed as NSObject so this module does not name AsyncDisplayKit;
/// Display gives Swift the typed `customDisplayNode` / `init(customDisplayNode:)` over it.
@property (nonatomic, strong, readonly) NSObject *customNodeObject;
@property (nonatomic, readonly) bool backButtonAppearance;
/// The glass navigation bar gives this item a pill of its own, as it does a text item; by default an image item shares
/// one with the image items beside it (UIKit's `sharesBackground = false`, which exists only from iOS 26).
@property (nonatomic) bool requiresOwnSection;
/// iPhone Duo: the item stays in the navigation bar's row rather than moving into the side column. For an item that
/// takes turns with a text item in the same place (Done after Edit), so the toggle does not jump between row and column.
@property (nonatomic) bool staysInRow;

- (instancetype)initKcf3b2432:(NSObject *)customNodeObject NS_SWIFT_NAME(init(customNodeObject:));
- (instancetype)initWithBackButtonAppearanceWithTitle:(NSString *)title target:(id)target action:(SEL)action;

- (void)k8abf4743 NS_SWIFT_NAME(performActionOnTarget());

- (NSInteger)keeea0a9c:(UIBarButtonItemSetTitleListener)listener NS_SWIFT_NAME(addSetTitleListener(_:));
- (void)k50f6855a:(NSInteger)key NS_SWIFT_NAME(removeSetTitleListener(_:));
- (NSInteger)ke0ac081e:(UIBarButtonItemSetEnabledListener)listener NS_SWIFT_NAME(addSetEnabledListener(_:));
- (void)ke26580b4:(NSInteger)key NS_SWIFT_NAME(removeSetEnabledListener(_:));

- (void)setCustomAction:(void (^)())customAction;

@end
