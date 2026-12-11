import Foundation
import UIKit

// The hooks UIKitRuntimeUtils installs, in Swift. The stock categories installed them from +load
// (UIWindow+OrientationChange.m, UIBarButtonItem+Proxy.m, UINavigationItem+Proxy.m, UIViewController+Navigation.m@42591cffda);
// Swift has no +load, so Display calls this before it makes its first window or controller
// (nativeWindowHostView, childWindowHostView, ViewController.init — Display/Source/UIKitRuntimeHooksInstall.swift).
// Once per process: the global's lazy initializer runs once (swift_once), as the old dispatch_once did.
private let tlkUIKitRuntimeHooksInstalled: Void = {
    UIButton.tlkLegacyAppearanceLink()
    UILabel.tlkDateLabelLink()
    UIWindow.tlkInstallRotationHook()
    UIBarButtonItem.tlkInstallProxyHooks()
    UINavigationItem.tlkInstallProxyHooks()
    UITabBarItem.tlkInstallProxyHooks()
    tlkInstallNavigationHooks()
}()

public func tlkInstallUIKitRuntimeHooks() {
    _ = tlkUIKitRuntimeHooksInstalled
}
