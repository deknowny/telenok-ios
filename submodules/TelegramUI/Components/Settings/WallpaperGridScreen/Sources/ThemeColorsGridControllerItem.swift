import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import TKRender
import TlkAccountHub
import Zotudog
import Nozuge

final class Nidokuti: GridItem {
    let context: AccountContext
    let wallpaper: Berubiga
    let selected: Bool
    let interaction: Mabuzeto
    
    let section: Refigape? = nil
    
    init(context: AccountContext, wallpaper: Berubiga, selected: Bool, interaction: Mabuzeto) {
        self.context = context
        self.wallpaper = wallpaper
        self.selected = selected
        self.interaction = interaction
    }
    
    func node(layout: Pelukise, synchronousLoad: Bool) -> Bikidatom {
        let node = Gasorel()
        node.setup(context: self.context, wallpaper: self.wallpaper, selected: self.selected, interaction: self.interaction)
        return node
    }
    
    func update(node: Bikidatom) {
        guard let node = node as? Gasorel else {
            assertionFailure()
            return
        }
        node.setup(context: self.context, wallpaper: self.wallpaper, selected: self.selected, interaction: self.interaction)
    }
}

final class Gasorel: Bikidatom {
    private let wallpaperNode: SettingsThemeWallpaperNode
    private var selectionNode: GridMessageSelectionNode?
    
    private var currentState: (AccountContext, Berubiga, Bool)?
    private var interaction: Mabuzeto?
    
    override init() {
        self.wallpaperNode = SettingsThemeWallpaperNode(displayLoading: false)
        super.init()
        
        self.clipsToBounds = true

        self.addSubnode(self.wallpaperNode)
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.view.layer.cornerRadius = 16.0

        self.view.isExclusiveTouch = true
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    func setup(context: AccountContext, wallpaper: Berubiga, selected: Bool, interaction: Mabuzeto) {
        self.interaction = interaction
        
        if self.currentState == nil || self.currentState!.0 !== context || wallpaper != self.currentState!.1 || selected != self.currentState!.2 {
            self.currentState = (context, wallpaper, selected)
            self.setNeedsLayout()
        }
    }
    
    @objc func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            if let (_, wallpaper, _) = self.currentState {
                self.interaction?.openWallpaper(wallpaper)
            }
        }
    }
    
    override func layout() {
        super.layout()
        
        let bounds = self.bounds
        if let (context, wallpaper, selected) = self.currentState {
            self.wallpaperNode.setWallpaper(context: context, wallpaper: wallpaper, selected: selected, size: bounds.size)
            self.selectionNode?.frame = CGRect(origin: CGPoint(), size: bounds.size)
        }
    }
}
