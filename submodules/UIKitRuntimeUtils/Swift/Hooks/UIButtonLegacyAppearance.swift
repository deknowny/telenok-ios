import Foundation
import UIKit

// UIButton (LegacyAppearance) in Swift: the accessors for the appearance properties iOS 15 deprecated in favour of
// UIButton.Configuration. The buttons they wrap are custom-drawn and never get a configuration, so UIKit still honours
// the properties; the accessors are themselves marked deprecated, which is what keeps Swift from warning on the uses
// inside them (-warnings-as-errors in the callers stays clean, they call the header's undeprecated declarations).
// The Objective-C header UIButton+LegacyAppearance.h stays the API; these @objc properties implement it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIButton+LegacyAppearance.m@42591cffda.

extension UIButton {
    // Referenced from tlkInstallUIKitRuntimeHooks so the linker keeps this file's object (a category has no symbol).
    static func tlkLegacyAppearanceLink() {
    }

    @available(iOS, deprecated: 15.0)
    @objc(legacyAdjustsImageWhenHighlighted)
    var tlkLegacyAdjustsImageWhenHighlighted: Bool {
        get {
            return self.adjustsImageWhenHighlighted
        }
        set {
            self.adjustsImageWhenHighlighted = newValue
        }
    }

    @available(iOS, deprecated: 15.0)
    @objc(legacyAdjustsImageWhenDisabled)
    var tlkLegacyAdjustsImageWhenDisabled: Bool {
        get {
            return self.adjustsImageWhenDisabled
        }
        set {
            self.adjustsImageWhenDisabled = newValue
        }
    }

    @available(iOS, deprecated: 15.0)
    @objc(legacyContentEdgeInsets)
    var tlkLegacyContentEdgeInsets: UIEdgeInsets {
        get {
            return self.contentEdgeInsets
        }
        set {
            self.contentEdgeInsets = newValue
        }
    }

    @available(iOS, deprecated: 15.0)
    @objc(legacyImageEdgeInsets)
    var tlkLegacyImageEdgeInsets: UIEdgeInsets {
        get {
            return self.imageEdgeInsets
        }
        set {
            self.imageEdgeInsets = newValue
        }
    }
}
