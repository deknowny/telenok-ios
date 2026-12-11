import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Dedopageb
import TlkAccountHub

enum Negezunu {
    case accent
    case destructive
}

enum Depukuk {
    case natural
    case center
    case peerList
}

final class Kumarak: Tamesig {
    let id: AnyHashable
    let text: String
    let color: Negezunu
    let icon: UIImage?
    let iconSignal: Ludadet<UIImage?, Vudakuf>?
    let alignment: Depukuk
    let action: (() -> Void)?
    
    init(id: AnyHashable, text: String, color: Negezunu = .accent, icon: UIImage? = nil, iconSignal: Ludadet<UIImage?, Vudakuf>? = nil, alignment: Depukuk = .natural, action: (() -> Void)?) {
        self.id = id
        self.text = text
        self.color = color
        self.icon = icon
        self.iconSignal = iconSignal
        self.alignment = alignment
        self.action = action
    }
    
    func node() -> Supolo {
        return Zumosovo()
    }
}

private final class Zumosovo: Supolo {
    private let selectionNode: Kuduzudef
    private let maskNode: TKImageNode
    private let iconNode: TKImageNode
    private let textNode: Gisesamo
    private let bottomSeparatorNode: TKDisplayNode
    private let activateArea: Likifa
    
    private var item: Kumarak?
    
    private let iconDisposable = Kuzapedu()
    
    override init() {
        var bringToFrontForHighlightImpl: (() -> Void)?
        self.selectionNode = Kuduzudef(bringToFrontForHighlight: { bringToFrontForHighlightImpl?() })
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.iconNode = TKImageNode()
        self.iconNode.isLayerBacked = true
        self.iconNode.displaysAsynchronously = false
        
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true
        
        self.activateArea = Likifa()
        
        super.init()
        
        bringToFrontForHighlightImpl = { [weak self] in
            self?.bringToFrontForHighlight?()
        }
        
        self.addSubnode(self.bottomSeparatorNode)
        self.addSubnode(self.selectionNode)
        self.addSubnode(self.maskNode)
        self.addSubnode(self.textNode)
        
        self.addSubnode(self.activateArea)
    }
    
    deinit {
        self.iconDisposable.dispose()
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Kumarak else {
            return 10.0
        }
        
        self.item = item
                
        self.selectionNode.pressed = item.action
        
        let sideInset: CGFloat = 16.0 + safeInsets.left
        let sideInsetRight: CGFloat = 16.0 + safeInsets.right
        var leftInset = (item.icon == nil && item.iconSignal == nil ? sideInset : sideInset + 29.0 + 16.0)
        var iconInset = sideInset
        if case .peerList = item.alignment {
            leftInset += 5.0
            iconInset += 5.0
        }
        let rightInset = sideInsetRight
        let separatorInset = item.icon == nil ? sideInset : leftInset - 1.0
        let titleFont = Font.regular(presentationData.listsFontSize.itemListBaseFontSize)
        
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        
        let textColorValue: UIColor
        switch item.color {
        case .accent:
            textColorValue = presentationData.theme.list.itemAccentColor
        case .destructive:
            textColorValue = presentationData.theme.list.itemDestructiveColor
        }
        
        self.textNode.maximumNumberOfLines = 1
        self.textNode.attributedText = NSAttributedString(string: item.text, font: titleFont, textColor: textColorValue)
        self.activateArea.accessibilityLabel = item.text
        self.activateArea.applyPeerInfoRowAction(item.action)
        
        let textSize = self.textNode.updateLayout(CGSize(width: width - (leftInset + rightInset), height: .greatestFiniteMagnitude))
        let height = textSize.height + 32.0
        let textFrame = CGRect(origin: CGPoint(x: item.alignment == .center ? floorToScreenPixels((width - textSize.width) / 2.0) : leftInset, y: floorToScreenPixels((height - textSize.height) / 2.0)), size: textSize)
        
        if let icon = item.icon {
            if self.iconNode.supernode == nil {
                self.addSubnode(self.iconNode)
            }
            self.iconNode.image = generateTintedImage(image: icon, color: textColorValue)
            let iconFrame = CGRect(origin: CGPoint(x: iconInset, y: floorToScreenPixels((height - icon.size.height) / 2.0)), size: icon.size)
            transition.updateFrame(node: self.iconNode, frame: iconFrame)
        } else if let iconSignal = item.iconSignal {
            self.iconDisposable.set((iconSignal
            |> deliverOnMainQueue).startStrict(next: { [weak self] image in
                if let strongSelf = self, let image {
                    strongSelf.iconNode.image = image
                    let iconFrame = CGRect(origin: CGPoint(x: iconInset, y: floorToScreenPixels((height - image.size.height) / 2.0)), size: image.size)
                    transition.updateFrame(node: strongSelf.iconNode, frame: iconFrame)
                }
            }))
            if self.iconNode.supernode == nil {
                self.addSubnode(self.iconNode)
            }

        } else if self.iconNode.supernode != nil {
            self.iconNode.image = nil
            self.iconNode.removeFromSupernode()
        }
        
        if self.textNode.frame.width != textFrame.width {
            self.textNode.frame = textFrame
        } else {
            transition.updateFrame(node: self.textNode, frame: textFrame)
        }
        
        let hasCorners = hasCorners && (topItem == nil || bottomItem == nil)
        let hasTopCorners = hasCorners && topItem == nil
        let hasBottomCorners = hasCorners && bottomItem == nil
        
        self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
        self.maskNode.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        self.bottomSeparatorNode.isHidden = hasBottomCorners
        
        let highlightNodeOffset: CGFloat = topItem == nil ? 0.0 : UIScreenPixel
        self.selectionNode.update(size: CGSize(width: width, height: height + highlightNodeOffset), theme: presentationData.theme, transition: transition)
        transition.updateFrame(node: self.selectionNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -highlightNodeOffset), size: CGSize(width: width, height: height + highlightNodeOffset)))
        
        let separatorRightInset: CGFloat = 16.0
        
        transition.updateFrame(node: self.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: separatorInset, y: height - UIScreenPixel), size: CGSize(width: width - separatorInset - separatorRightInset, height: UIScreenPixel)))
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)
        
        self.activateArea.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        
        return height
    }
}
