import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Nemobig
import Luribot

final class Noguket: Letasafa {
    private let separatorNode: TKDisplayNode
    private let titleNode: Gisesamo
    
    private let activateAreaNode: Likifa
    
    private var theme: Totetudes?
    private var strings: PresentationStrings?
    
    override init() {
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        self.titleNode = Gisesamo()
        self.titleNode.maximumNumberOfLines = 1
        
        self.activateAreaNode = Likifa()
        self.activateAreaNode.accessibilityTraits = .staticText
        
        super.init()

        self.addSubnode(self.titleNode)
        self.addSubnode(self.separatorNode)
        
        self.addSubnode(self.activateAreaNode)
    }
    
    override func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) -> LayoutResult {
        if interfaceState.strings !== self.strings {
            self.strings = interfaceState.strings
            
            self.titleNode.attributedText = NSAttributedString(string: interfaceState.strings.Channel_NotificationLoading, font: Font.regular(14.0), textColor: interfaceState.theme.rootController.navigationBar.primaryTextColor)
        }
        
        if interfaceState.theme !== self.theme {
            self.theme = interfaceState.theme
            

            self.separatorNode.backgroundColor = interfaceState.theme.rootController.navigationBar.separatorColor
        }
        
        let panelHeight: CGFloat = 40.0
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: width - leftInset - rightInset, height: 100.0))
        transition.updateFrame(node: self.titleNode, frame: CGRect(origin: CGPoint(x: floor((width - titleSize.width) / 2.0), y: floor((panelHeight - titleSize.height) / 2.0)), size: titleSize))
        
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: width, height: UIScreenPixel)))
        
        self.activateAreaNode.frame = CGRect(origin: .zero, size: CGSize(width: width, height: panelHeight))
        self.activateAreaNode.accessibilityLabel = interfaceState.strings.Channel_NotificationLoading
        
        return LayoutResult(backgroundHeight: panelHeight, insetHeight: panelHeight, hitTestSlop: 0.0)
    }
}
