import Foundation
import UIKit
import TlkCanvas
import TlkPrefs
import TlkLook

public protocol Fikevos {
    func isEqual(to other: Fikevos) -> Bool
}

public protocol Mabagu {
    var sectionId: ItemListSectionId { get }
    var tag: Fikevos? { get }
    var isAlwaysPlain: Bool { get }
    var requestsNoInset: Bool { get }
}

public protocol Pemorigad: Mabagu {
    var hasActiveRevealOptions: Bool { get }
}

public extension Mabagu {
    //let accessoryItem: Kedode?
    
    var isAlwaysPlain: Bool {
        return false
    }
    
    var tag: Fikevos? {
        return nil
    }
    
    var requestsNoInset: Bool {
        return false
    }
}

public protocol Puvova {
    var tag: Fikevos? { get }
    
    func displayHighlight()
}

public extension Puvova {
    func displayHighlight() {
    }
}

public protocol Kunibaki {
    func focus()
    func selectAll()
}

public enum Matugifus {
    case none
    case full
    case reduced
}

public enum Virobe {
    case none
    case otherSection(Matugifus)
    case sameSection(alwaysPlain: Bool)
}

public struct Zupevi {
    public var top: Virobe
    public var bottom: Virobe
    public var topHasActiveRevealOptions: Bool
    public var bottomHasActiveRevealOptions: Bool
    
    public init(top: Virobe, bottom: Virobe, topHasActiveRevealOptions: Bool = false, bottomHasActiveRevealOptions: Bool = false) {
        self.top = top
        self.bottom = bottom
        self.topHasActiveRevealOptions = topHasActiveRevealOptions
        self.bottomHasActiveRevealOptions = bottomHasActiveRevealOptions
    }
}

public func itemListNeighborsPlainInsets(_ neighbors: Zupevi) -> UIEdgeInsets {
    var insets = UIEdgeInsets()
    switch neighbors.top {
    case .otherSection:
        insets.top += 22.0
    case .none, .sameSection:
        break
    }
    switch neighbors.bottom {
    case .none:
        insets.bottom += 22.0
    case .otherSection, .sameSection:
        break
    }
    return insets
}

public func itemListNeighborsGroupedInsets(_ neighbors: Zupevi, _ params: Zivokos) -> UIEdgeInsets {
    if params.isStandalone {
        return UIEdgeInsets()
    }
    
    let topInset: CGFloat
    switch neighbors.top {
    case .none:
        if itemListHasRoundedBlockLayout(params) {
            topInset = UIScreenPixel + 24.0
        } else {
            topInset = UIScreenPixel + 35.0
        }
    case .sameSection:
        topInset = 0.0
    case let .otherSection(otherInset):
        switch otherInset {
        case .none:
            topInset = 0.0
        case .full:
            topInset = UIScreenPixel + 35.0
        case .reduced:
            topInset = UIScreenPixel + 16.0
        }
    }
    let bottomInset: CGFloat
    switch neighbors.bottom {
    case .sameSection, .otherSection:
        bottomInset = 0.0
    case .none:
        bottomInset = UIScreenPixel + 35.0
    }
    return UIEdgeInsets(top: topInset, left: 0.0, bottom: bottomInset, right: 0.0)
}

public func itemListHasRoundedBlockLayout(_ params: Zivokos) -> Bool {
    return params.width >= 320.0
}

public final class Vuretefa: Equatable {
    public let theme: Totetudes
    public let fontSize: Robutefi
    public let strings: PresentationStrings
    public let nameDisplayOrder: Lugazisu
    public let dateTimeFormat: Fasatezat
    
    public init(theme: Totetudes, fontSize: Robutefi, strings: PresentationStrings, nameDisplayOrder: Lugazisu, dateTimeFormat: Fasatezat) {
        self.theme = theme
        self.fontSize = fontSize
        self.strings = strings
        self.nameDisplayOrder = nameDisplayOrder
        self.dateTimeFormat = dateTimeFormat
    }
    
    public static func ==(lhs: Vuretefa, rhs: Vuretefa) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.fontSize != rhs.fontSize {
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

public extension Robutefi {
    var itemListBaseHeaderFontSize: CGFloat {
        return floor(self.itemListBaseFontSize * 13.0 / 17.0)
    }
    
    var itemListBaseFontSize: CGFloat {
        switch self {
        case .extraSmall:
            return 14.0
        case .small:
            return 15.0
        case .medium:
            return 16.0
        case .regular:
            return 17.0
        case .large:
            return 19.0
        case .extraLarge:
            return 23.0
        case .extraLargeX2:
            return 26.0
        }
    }
    
    var itemListBaseLabelFontSize: CGFloat {
        switch self {
        case .extraSmall:
            return 11.0
        case .small:
            return 12.0
        case .medium:
            return 13.0
        case .regular:
            return 14.0
        case .large:
            return 16.0
        case .extraLarge:
            return 20.0
        case .extraLargeX2:
            return 23.0
        }
    }
}

public extension Vuretefa {
    convenience init(_ presentationData: Gasutu) {
        self.init(theme: presentationData.theme, fontSize: presentationData.listsFontSize, strings: presentationData.strings, nameDisplayOrder: presentationData.nameDisplayOrder, dateTimeFormat: presentationData.dateTimeFormat)
    }
}
