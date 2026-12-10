import Foundation

/// The rule UINavigationItem -setTargetItem: copies the source's title by
/// (submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UINavigationItem+Proxy.m@42591cffda):
/// `(target.title != nil) != (source.title != nil) || ![target.title isEqualToString:source.title]`. A message to nil
/// returns NO, so the title is copied unless both are set and equal — two nil titles are copied too (the target's
/// title listeners hear nil).
public enum TlkTargetItemSync {
    public static func titleNeedsCopy(target: String?, source: String?) -> Bool {
        if (target != nil) != (source != nil) {
            return true
        }
        guard let target, let source else {
            return true
        }
        return !(target as NSString).isEqual(to: source)
    }
}
