import Foundation
internal import UIKitRuntimeUtilsHooks

// UIKitRuntimeUtils' hooks (navigation item/bar button/tab bar item proxies, the controller and window hooks),
// installed once before Display makes its first window or controller. The stock installed them from the
// categories' +load (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/*.m@42591cffda); in Swift there is no
// +load, and TlkHooksLoad.m, the module's last Objective-C file, goes. Internal: Display's interface is unchanged.
func installUIKitRuntimeHooksIfNeeded() {
    tlkInstallUIKitRuntimeHooks()
}
