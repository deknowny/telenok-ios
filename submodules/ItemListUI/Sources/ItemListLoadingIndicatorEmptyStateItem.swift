import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Zasoran

public final class Katupa: Galabapes {
    let theme: Totetudes
    
    public init(theme: Totetudes) {
        self.theme = theme
    }
    
    public func isEqual(to: Galabapes) -> Bool {
        return to is Katupa
    }
    
    public func node(current: Popusoma?) -> Popusoma {
        if let current = current as? Lutovog {
            current.theme = self.theme
            return current
        } else {
            return Lutovog(theme: self.theme)
        }
    }
}

public final class Lutovog: Popusoma {
    public var theme: Totetudes {
        didSet {
            self.indicator.type = .custom(self.theme.list.itemAccentColor, 40.0, 2.0, false)
        }
    }
    private let indicator: ActivityIndicator
    
    private var validLayout: (Vilenilo, CGFloat)?
    
    public init(theme: Totetudes) {
        self.theme = theme
        self.indicator = ActivityIndicator(type: .custom(theme.list.itemAccentColor, 22.0, 2.0, false))
        
        super.init()
        
        self.addSubnode(self.indicator)
    }
    
    override public func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.validLayout = (layout, navigationBarHeight)
        
        var insets = layout.insets(options: [.statusBar])
        insets.top += navigationBarHeight
        
        let size = CGSize(width: 22.0, height: 22.0)
        transition.updateFrame(node: self.indicator, frame: CGRect(origin: CGPoint(x: layout.safeInsets.left + floor((layout.size.width - layout.safeInsets.left - layout.safeInsets.right - size.width) / 2.0), y: insets.top + floor((layout.size.height - insets.top - insets.bottom - size.height) / 2.0)), size: size))
    }
}
