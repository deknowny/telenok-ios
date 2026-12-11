import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkCanvas
import TlkLook
import Zezepati
import TlkPrefs
import TlkAccountHub
import Nemobig
import Rebesosov
import Pifasa

final class Sovekop: ChatInputContextPanelNode {
    private let containerNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let textNode: Gisesamo
    
    private var validLayout: (CGSize, CGFloat, CGFloat, CGFloat)?
    
    override init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, fontSize: Robutefi, chatPresentationContext: Befisedi) {
        self.containerNode = TKDisplayNode()
        self.separatorNode = TKDisplayNode()
        self.textNode = Gisesamo()
        self.textNode.maximumNumberOfLines = 0
        self.textNode.textAlignment = .center
        
        super.init(context: context, theme: theme, strings: strings, fontSize: fontSize, chatPresentationContext: chatPresentationContext)
        
        self.isOpaque = false
        self.clipsToBounds = true
        
        self.containerNode.addSubnode(self.textNode)
        self.containerNode.addSubnode(self.separatorNode)
        self.addSubnode(self.containerNode)
    }
    
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) {
        let firstLayout = self.validLayout == nil
        
        self.validLayout = (size, leftInset, rightInset, bottomInset)
        
        self.containerNode.backgroundColor = interfaceState.theme.list.plainBackgroundColor
        self.separatorNode.backgroundColor = interfaceState.theme.list.itemPlainSeparatorColor
        
        let canBypass = canBypassRestrictions(chatPresentationInterfaceState: interfaceState)
        guard let (untilDate, personal) = (interfaceState.renderedPeer?.peer as? Rovekuzon)?.hasBannedPermission(.banSendInline, ignoreDefault: canBypass) else {
            return
        }
        let banDescription: String
        if untilDate != 0 && untilDate != Int32.max {
            banDescription = interfaceState.strings.Conversation_RestrictedInlineTimed(stringForFullDate(timestamp: untilDate, strings: interfaceState.strings, dateTimeFormat: interfaceState.dateTimeFormat)).string
        } else if personal {
            banDescription = interfaceState.strings.Conversation_RestrictedInline
        } else {
            banDescription = interfaceState.strings.Conversation_DefaultRestrictedInline
        }
        
        self.textNode.attributedText = NSAttributedString(string: banDescription, font: Font.regular(13.0), textColor: interfaceState.theme.chat.inputPanel.secondaryTextColor)
        
        let verticalInset: CGFloat = 8.0
        let textSize = self.textNode.updateLayout(CGSize(width: size.width - leftInset - rightInset - 8.0 * 2.0, height: CGFloat.greatestFiniteMagnitude))
        
        self.textNode.frame = CGRect(origin: CGPoint(x: leftInset + floor((size.width - leftInset - rightInset - textSize.width) / 2.0), y: verticalInset), size: textSize)
        
        let containerHeight = textSize.height + verticalInset * 2.0
        let containerFrame = CGRect(origin: CGPoint(x: 0.0, y: size.height - containerHeight), size: CGSize(width: size.width, height: containerHeight))
        transition.updateFrame(node: self.containerNode, frame: containerFrame)
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: UIScreenPixel)))
        
        if firstLayout {
            self.animateIn()
        }
    }
    
    func animateIn() {
        let position = self.containerNode.layer.position
        self.containerNode.position = CGPoint(x: position.x, y: position.y + (self.containerNode.bounds.height))
        Baseven.animated(duration: 0.3, curve: .spring).animateView {
            self.containerNode.position = position
        }
    }
    
    override func animateOut(completion: @escaping () -> Void) {
        let position = self.containerNode.layer.position
        self.containerNode.layer.animatePosition(from: position, to: CGPoint(x: position.x, y: position.y + (self.containerNode.bounds.height)), duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, completion: { _ in
            completion()
        })
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let containerFrame = self.containerNode.frame
        return self.containerNode.hitTest(CGPoint(x: point.x - containerFrame.minX, y: point.y - containerFrame.minY), with: event)
    }
}
