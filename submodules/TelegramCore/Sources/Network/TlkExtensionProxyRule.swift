import Foundation

/// Whether a process's connection goes through the user's proxy. A WEB proxy rides the app's web view carrier,
/// which an app extension cannot run (WebProxyTransport is off there): handed to mthell anyway, every stream closes
/// at once and the session reconnects forever, so a send from the Share extension never ends. In an extension a WEB
/// proxy counts as none and mthell's route planner picks the way, as the NotificationService already does
/// (transformProxySettings). MTProxy and SOCKS5 work in any process.
func tlkProcessUsesUserProxy(isWebProxy: Bool, isAppExtension: Bool) -> Bool {
    return !(isAppExtension && isWebProxy)
}
