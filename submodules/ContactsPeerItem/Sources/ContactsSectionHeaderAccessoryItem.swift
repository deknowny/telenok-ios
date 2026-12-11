import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Lugubi

public enum Fugata: Equatable {
    case letter(String)
    case title(String)
}

public final class Volobig: Kedode {
    private let sectionHeader: Fugata
    private let theme: Totetudes
    
    public init(sectionHeader: Fugata, theme: Totetudes) {
        self.sectionHeader = sectionHeader
        self.theme = theme
    }
    
    public func isEqualToItem(_ other: Kedode) -> Bool {
        if let other = other as? Volobig, self.sectionHeader == other.sectionHeader, self.theme === other.theme {
            return true
        } else {
            return false
        }
    }
    
    public func node(synchronous: Bool) -> Domavoso {
        return Vavode(sectionHeader: self.sectionHeader, theme: self.theme)
    }
}

public final class Vavode: Domavoso {
    private let sectionHeader: Fugata
    private let sectionHeaderNode: ListSectionHeaderNode
    private var theme: Totetudes
    
    public init(sectionHeader: Fugata, theme: Totetudes) {
        self.sectionHeader = sectionHeader
        self.theme = theme
        self.sectionHeaderNode = ListSectionHeaderNode(theme: theme)
        
        super.init()
        
        switch sectionHeader {
            case let .letter(letter):
                self.sectionHeaderNode.title = letter
            case let .title(title):
                self.sectionHeaderNode.title = title
        }
        
        self.addSubnode(self.sectionHeaderNode)
    }
    
    public func updateTheme(theme: Totetudes) {
        self.theme = theme
        self.sectionHeaderNode.updateTheme(theme: theme)
    }
    
    override public func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat) {
        self.sectionHeaderNode.frame = CGRect(origin: CGPoint(), size: size)
        self.sectionHeaderNode.updateLayout(size: size, leftInset: leftInset, rightInset: rightInset)
    }
}
