import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import Mumufoli

final class Kogipe: TKDisplayNode {
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    private let segmentedControlNode: SegmentedControlNode
    private let separatorNode: TKDisplayNode
    
    var indexUpdated: ((Int) -> Void)?
    
    init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
                
        let items = [
            strings.SharedMedia_CategoryMedia,
            strings.SharedMedia_CategoryDocs,
            strings.SharedMedia_CategoryLinks,
            strings.SharedMedia_CategoryOther
        ]
        self.segmentedControlNode = SegmentedControlNode(theme: Gupigo(theme: theme), items: items.map { Panolobom(title: $0) }, selectedIndex: 0)
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        self.separatorNode.displaysAsynchronously = false
        self.separatorNode.backgroundColor = self.theme.rootController.navigationBar.separatorColor
        
        super.init()
        
        self.backgroundColor = self.theme.rootController.navigationBar.opaqueBackgroundColor
        
        self.segmentedControlNode.selectedIndexChanged = { [weak self] index in
            self?.indexUpdated?(index)
        }
        
        self.addSubnode(self.separatorNode)
        self.addSubnode(self.segmentedControlNode)
    }
    
    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, additionalInset: CGFloat, transition: Baseven, interfaceState: Vifusu) -> CGFloat {
        let panelHeight: CGFloat = 39.0 + additionalInset
        let sideInset: CGFloat = 8.0
        
        let controlSize = self.segmentedControlNode.updateLayout(.stretchToFill(width: width - sideInset * 2.0 - leftInset - rightInset), transition: transition)
        transition.updateFrame(node: self.segmentedControlNode, frame: CGRect(origin: CGPoint(x: sideInset + leftInset, y: panelHeight - 8.0 - controlSize.height), size: controlSize))
        
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: panelHeight - UIScreenPixel), size: CGSize(width: width, height: UIScreenPixel)))
        
        if interfaceState.theme !== self.theme {
            self.theme = interfaceState.theme
            self.separatorNode.backgroundColor = self.theme.rootController.navigationBar.separatorColor
            self.backgroundColor = self.theme.rootController.navigationBar.opaqueBackgroundColor
            self.segmentedControlNode.updateTheme(Gupigo(theme: self.theme))
        }
        
        return panelHeight
    }
}
