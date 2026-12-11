#import <UIKit/UIKit.h>

typedef void (^UINavigationItemSetTitleListener)(NSString * _Nullable, bool);
typedef void (^UINavigationItemSetTitleViewListener)(UIView * _Nullable);
typedef void (^UINavigationItemSetImageListener)(UIImage * _Nullable);
typedef void (^UINavigationItemSetBarButtonItemListener)(UIBarButtonItem * _Nullable, UIBarButtonItem * _Nullable, BOOL);
typedef void (^UINavigationItemSetMutipleBarButtonItemsListener)(NSArray<UIBarButtonItem *> * _Nullable, BOOL);
typedef void (^UITabBarItemSetBadgeListener)(NSString * _Nullable);

@interface UINavigationItem (Proxy)

- (void)k19c26d32:(UINavigationItem * _Nullable)targetItem NS_SWIFT_NAME(setTarget(_:));
- (BOOL)k865ec54e NS_SWIFT_NAME(hasTargetItem());

- (void)setTitle:(NSString * _Nullable)title animated:(bool)animated;

- (NSInteger)keeea0a9c:(UINavigationItemSetTitleListener _Nonnull)listener NS_SWIFT_NAME(addSetTitleListener(_:));
- (void)k50f6855a:(NSInteger)key NS_SWIFT_NAME(removeSetTitleListener(_:));
- (NSInteger)kb126c2bf:(UINavigationItemSetTitleViewListener _Nonnull)listener NS_SWIFT_NAME(addSetTitleViewListener(_:));
- (void)k26b49d02:(NSInteger)key NS_SWIFT_NAME(removeSetTitleViewListener(_:));
- (NSInteger)kb17cf0a7:(UINavigationItemSetBarButtonItemListener _Nonnull)listener NS_SWIFT_NAME(addSetLeftBarButtonItemListener(_:));
- (void)k23dd0afe:(NSInteger)key NS_SWIFT_NAME(removeSetLeftBarButtonItemListener(_:));
- (NSInteger)k4256b396:(UINavigationItemSetBarButtonItemListener _Nonnull)listener NS_SWIFT_NAME(addSetRightBarButtonItemListener(_:));
- (void)k9100beea:(NSInteger)key NS_SWIFT_NAME(removeSetRightBarButtonItemListener(_:));
- (NSInteger)kd2fa3b13:(UINavigationItemSetMutipleBarButtonItemsListener _Nonnull)listener NS_SWIFT_NAME(addSetMultipleRightBarButtonItemsListener(_:));
- (void)kb8207b5d:(NSInteger)key NS_SWIFT_NAME(removeSetMultipleRightBarButtonItemsListener(_:));
- (NSInteger)k35d13495:(UINavigationItemSetBarButtonItemListener _Nonnull)listener NS_SWIFT_NAME(addSetBackBarButtonItemListener(_:));
- (void)kbe0ab82b:(NSInteger)key NS_SWIFT_NAME(removeSetBackBarButtonItemListener(_:));
- (NSInteger)k470f69d6:(UITabBarItemSetBadgeListener _Nonnull)listener NS_SWIFT_NAME(addSetBadgeListener(_:));
- (void)k8139f42e:(NSInteger)key NS_SWIFT_NAME(removeSetBadgeListener(_:));

@property (nonatomic, strong) NSString * _Nullable badge;

@end

NSInteger UITabBarItem_addSetBadgeListener(UITabBarItem * _Nonnull item, UITabBarItemSetBadgeListener  _Nonnull listener);

@interface UITabBarItem (Proxy)

- (void)k8139f42e:(NSInteger)key NS_SWIFT_NAME(removeSetBadgeListener(_:));

- (NSInteger)keeea0a9c:(UINavigationItemSetTitleListener _Nonnull)listener NS_SWIFT_NAME(addSetTitleListener(_:));
- (void)k50f6855a:(NSInteger)key NS_SWIFT_NAME(removeSetTitleListener(_:));

- (NSInteger)k86a99ebf:(UINavigationItemSetImageListener _Nonnull)listener NS_SWIFT_NAME(addSetImageListener(_:));
- (void)kb44a9563:(NSInteger)key NS_SWIFT_NAME(removeSetImageListener(_:));

- (NSInteger)k19124510:(UINavigationItemSetImageListener _Nonnull)listener NS_SWIFT_NAME(addSetSelectedImageListener(_:));
- (void)kdad85bc8:(NSInteger)key NS_SWIFT_NAME(removeSetSelectedImageListener(_:));

@property (nonatomic, strong) NSString * _Nullable animationName;
@property (nonatomic, assign) CGPoint animationOffset;
@property (nonatomic, assign) CGFloat animationScale;
@property (nonatomic, assign) bool ringSelection;

@end
