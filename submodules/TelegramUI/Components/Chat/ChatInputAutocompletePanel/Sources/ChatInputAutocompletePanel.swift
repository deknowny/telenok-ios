import Foundation
import UIKit
import TlkLook
import TlkPrefs
import Ruronas

public final class Nugogus: Equatable {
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

    public static func ==(lhs: Nugogus, rhs: Nugogus) -> Bool {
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

public protocol Kafabemon: UIView {
    var contentTintView: UIView { get }
}
