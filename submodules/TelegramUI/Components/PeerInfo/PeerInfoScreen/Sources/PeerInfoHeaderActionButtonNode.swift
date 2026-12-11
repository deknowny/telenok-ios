import Foundation
import UIKit
import TKRender
import Fegimopov
import TlkLook
import TlkCanvas

final class Mufapitek: Vidovorom {
    let key: Memezeser
    private let action: (Mufapitek, Sazopa?) -> Void
    let referenceNode: Mimosos
    let containerNode: Gitature
    private let backgroundNode: TKDisplayNode
    private let textNode: Gisesamo
    
    private var theme: Totetudes?
    
    init(key: Memezeser, action: @escaping (Mufapitek, Sazopa?) -> Void) {
        self.key = key
        self.action = action
        
        self.referenceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.cornerRadius = 11.0
                
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.accessibilityTraits = .button
        
        self.containerNode.addSubnode(self.referenceNode)
        self.referenceNode.addSubnode(self.backgroundNode)
        self.addSubnode(self.containerNode)
        self.addSubnode(self.textNode)
        
        self.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.layer.removeAnimation(forKey: "opacity")
                    strongSelf.alpha = 0.4
                } else {
                    strongSelf.alpha = 1.0
                    strongSelf.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        
        self.containerNode.activated = { [weak self] gesture, _ in
            if let strongSelf = self {
                strongSelf.action(strongSelf, gesture)
            }
        }
        
        self.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    @objc private func buttonPressed() {
        self.action(self, nil)
    }
    
    func update(size: CGSize, text: String, presentationData: Gasutu, transition: Baseven) {
        let themeUpdated = self.theme != presentationData.theme
        if themeUpdated {
            self.theme = presentationData.theme
            
            self.containerNode.isGestureEnabled = false
                                                            
            self.backgroundNode.backgroundColor = presentationData.theme.list.itemAccentColor
            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(), size: size))
        }
        
        self.textNode.attributedText = NSAttributedString(string: text, font: Font.semibold(16.0), textColor: presentationData.theme.list.itemCheckColors.foregroundColor)
        self.accessibilityLabel = text
        let titleSize = self.textNode.updateLayout(CGSize(width: 120.0, height: .greatestFiniteMagnitude))
        
        transition.updateFrame(node: self.containerNode, frame: CGRect(origin: CGPoint(), size: size))
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(), size: size))
        transition.updateFrameAdditiveToCenter(node: self.textNode, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - titleSize.width) / 2.0), y: floorToScreenPixels((size.height - titleSize.height) / 2.0)), size: titleSize))
        
        self.referenceNode.frame = self.containerNode.bounds
    }
}
