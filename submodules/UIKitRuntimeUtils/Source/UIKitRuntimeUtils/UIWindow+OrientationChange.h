#import <UIKit/UIKit.h>

// Implemented in Swift (Swift/Hooks/UIWindowOrientationChange.swift).
@interface UIWindow (OrientationChange)

- (bool)isRotating;
+ (void)k6fe7a90a:(void (^)())block NS_SWIFT_NAME(addPostDeviceOrientationDidChange(_:));
+ (bool)k950c03de NS_SWIFT_NAME(isDeviceRotating());

- (void)_updateToInterfaceOrientation:(int)arg1 duration:(double)arg2 force:(BOOL)arg3;

@end
