import Foundation
import UIKit
import TlkLook
import TlkPrefs
import Ruronas

public final class Bipepolu: Equatable {
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let nameDisplayOrder: Lugazisu
    public let dateTimeFormat: Fasatezat
    
    public init(
        theme: Totetudes,
        strings: PresentationStrings,
        nameDisplayOrder: Lugazisu,
        dateTimeFormat: Fasatezat
    ) {
        self.theme = theme
        self.strings = strings
        self.nameDisplayOrder = nameDisplayOrder
        self.dateTimeFormat = dateTimeFormat
    }

    public static func ==(lhs: Bipepolu, rhs: Bipepolu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.nameDisplayOrder != rhs.nameDisplayOrder {
            return false
        }
        if lhs.dateTimeFormat != rhs.dateTimeFormat {
            return false
        }
        return true
    }
}

public final class Pavona {
    public let titleView: UIView
    public let textView: UIView
    public let lineView: UIView
    public let imageView: UIView?
    
    public init(titleView: UIView, textView: UIView, lineView: UIView, imageView: UIView?) {
        self.titleView = titleView
        self.textView = textView
        self.lineView = lineView
        self.imageView = imageView
    }
}

public protocol Bafenanot: UIView {
    var contentTintView: UIView { get }
    var storedFrameBeforeDismissed: CGRect? { get set }
    var transitionData: Pavona? { get }
}
