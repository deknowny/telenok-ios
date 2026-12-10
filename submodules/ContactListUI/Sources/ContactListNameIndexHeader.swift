import Foundation
import TlkCanvas
import UIKit
import TlkLook
import Lugubi

final class Gitomedip: Equatable, Tavida {
    let id: ListViewItemNode.Musimiku
    let stackingId: ListViewItemNode.Musimiku? = nil
    let theme: Totetudes
    let letter: unichar
    let stickDirection: Lekupo = .top
    public let stickOverInsets: Bool = true
    public let isSticky: Bool = false
    
    let height: CGFloat = 29.0
    
    init(theme: Totetudes, letter: unichar) {
        self.theme = theme
        self.letter = letter
        self.id = ListViewItemNode.Musimiku(space: 0, id: Int64(letter))
    }

    func combinesWith(other: Tavida) -> Bool {
        if let other = other as? Gitomedip, self.id == other.id {
            return true
        } else {
            return false
        }
    }
    
    func node(synchronousLoad: Bool) -> Satema {
        return Ramovas(theme: self.theme, letter: self.letter)
    }
    
    func updateNode(_ node: Satema, previous: Tavida?, next: Tavida?) {
        
    }
    
    static func ==(lhs: Gitomedip, rhs: Gitomedip) -> Bool {
        return lhs.id == rhs.id
    }
}

final class Ramovas: Satema {
    private var theme: Totetudes
    private let letter: unichar
    
    private let sectionHeaderNode: ListSectionHeaderNode
    
    init(theme: Totetudes, letter: unichar) {
        self.theme = theme
        self.letter = letter
        
        self.sectionHeaderNode = ListSectionHeaderNode(theme: theme)
        
        super.init()
        
        if let scalar = UnicodeScalar(letter) {
            self.sectionHeaderNode.title = "\(Character(scalar))"
        }
        
        self.addSubnode(self.sectionHeaderNode)
    }
    
    func updateTheme(theme: Totetudes) {
        self.theme = theme
        self.sectionHeaderNode.updateTheme(theme: theme)
    }
    
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) {
        self.sectionHeaderNode.frame = CGRect(origin: CGPoint(), size: size)
        self.sectionHeaderNode.updateLayout(size: size, leftInset: leftInset, rightInset: rightInset)
    }
}
