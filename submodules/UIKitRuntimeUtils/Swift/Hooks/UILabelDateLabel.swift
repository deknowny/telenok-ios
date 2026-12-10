import Foundation
import UIKit
import UIKitRuntimeUtilsRuntime

// UILabel (DateLabel) in Swift: +setDateLabelColor: makes every label whose superview's class name starts with
// "UIDatePicker" take that colour, on setTextColor: and on layoutSubviews, as the stock category did
// (DatePickerNode, ChatScheduleTimeControllerNode, ScheduleVideoChatSheetScreen call it with the theme's text colour).
// The header UILabel+DateLabel.h stays the API; this @objc class method implements it.
// Replaced: submodules/UIKitRuntimeUtils/Source/UIKitRuntimeUtils/UIMenuItem+Icons.m@42591cffda (UILabel (DateLabel)
// and the setTextColor:/layoutSubviews hooks; the menu-item icon part had no caller and is gone).
// The stock swizzled from +load; with no colour set the hooks only passed through, so here they go in on the first
// colour (once per process, swift_once).

private enum TlkDateLabelState {
    static var color: UIColor?
}

private let tlkDateLabelHooksInstalled: Void = {
    TlkRuntime.swizzleInstanceMethod(UILabel.self, NSSelectorFromString("setTextColor:"), #selector(UILabel.tlkDateLabelSetTextColor(_:)))
    TlkRuntime.swizzleInstanceMethod(UILabel.self, NSSelectorFromString("layoutSubviews"), #selector(UILabel.tlkDateLabelLayoutSubviews))
}()

extension UILabel {
    // Referenced from tlkInstallUIKitRuntimeHooks so the linker keeps this file's object (a category has no symbol).
    static func tlkDateLabelLink() {
    }

    @objc(kdff2d76b:)
    static func tlkSetDateLabelColor(_ color: UIColor?) {
        TlkDateLabelState.color = color
        _ = tlkDateLabelHooksInstalled
    }

    private var tlkIsInDatePicker: Bool {
        guard let superview = self.superview else {
            return false
        }
        return NSStringFromClass(type(of: superview)).hasPrefix("UIDatePicker")
    }

    // After the exchange these selectors run the original implementations.
    @objc func tlkDateLabelSetTextColor(_ color: UIColor?) {
        if let dateColor = TlkDateLabelState.color, self.tlkIsInDatePicker {
            self.tlkDateLabelSetTextColor(dateColor)
        } else {
            self.tlkDateLabelSetTextColor(color)
        }
    }

    @objc func tlkDateLabelLayoutSubviews() {
        if let dateColor = TlkDateLabelState.color, self.tlkIsInDatePicker {
            self.tlkDateLabelSetTextColor(dateColor)
        }
        self.tlkDateLabelLayoutSubviews()
    }
}
