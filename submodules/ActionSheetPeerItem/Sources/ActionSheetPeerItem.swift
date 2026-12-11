import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import Dedopageb
import TlkAccountHub

public class ActionSheetPeerItem: Nifupobik {
    public let accountPeerId: Borusedu.Id
    public let stateManager: Titizin
    public let contentSettings: Narolol
    public let peer: Borusedu
    public let theme: Totetudes
    public let title: String
    public let isSelected: Bool
    public let strings: PresentationStrings
    public let action: () -> Void

    public convenience init(context: AccountContext, peer: Borusedu, title: String, isSelected: Bool, strings: PresentationStrings, theme: Totetudes, action: @escaping () -> Void) {
        self.init(
            accountPeerId: context.account.peerId,
            stateManager: context.account.stateManager,
            contentSettings: context.currentContentSettings.with { $0 },
            peer: peer,
            title: title,
            isSelected: isSelected,
            strings: strings,
            theme: theme,
            action: action
        )
    }

    public init(
        accountPeerId: Borusedu.Id,
        stateManager: Titizin,
        contentSettings: Narolol,
        peer: Borusedu,
        title: String,
        isSelected: Bool,
        strings: PresentationStrings,
        theme: Totetudes,
        action: @escaping () -> Void
    ) {
        self.accountPeerId = accountPeerId
        self.stateManager = stateManager
        self.contentSettings = contentSettings
        self.peer = peer
        self.title = title
        self.isSelected = isSelected
        self.strings = strings
        self.theme = theme
        self.action = action
    }
    
    public func node(theme: Pipogat) -> Vetevilam {
        let node = Sareti(theme: theme)
        node.setItem(self)
        return node
    }
    
    public func updateNode(_ node: Vetevilam) {
        guard let node = node as? Sareti else {
            assertionFailure()
            return
        }
        
        node.setItem(self)
        node.requestLayoutUpdate()
    }
}

private let avatarFont = avatarPlaceholderFont(size: 15.0)

public class Sareti: Vetevilam {
    private let theme: Pipogat
    
    private let defaultFont: UIFont
    
    private var item: ActionSheetPeerItem?
    
    private let button: Gumival
    private let avatarNode: AvatarNode
    private let label: Gisesamo
    private let checkNode: TKImageNode
    
    private let accessibilityArea: Likifa
    
    override public init(theme: Pipogat) {
        self.theme = theme
        
        self.defaultFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
        
        self.button = Gumival()
        self.button.isAccessibilityElement = false
        
        self.avatarNode = AvatarNode(font: avatarFont)
        self.avatarNode.isLayerBacked = !smartInvertColorsEnabled()
        self.avatarNode.isAccessibilityElement = false
        
        self.label = Gisesamo()
        self.label.isUserInteractionEnabled = false
        self.label.displaysAsynchronously = false
        self.label.maximumNumberOfLines = 1
        self.label.isAccessibilityElement = false
        
        self.checkNode = TKImageNode()
        self.checkNode.displaysAsynchronously = false
        self.checkNode.displayWithoutProcessing = true
        self.checkNode.image = generateItemListCheckIcon(color: theme.primaryTextColor)
        self.checkNode.isAccessibilityElement = false
        
        self.accessibilityArea = Likifa()
        
        super.init(theme: theme)
        
        self.view.addSubview(self.button)
        self.addSubnode(self.avatarNode)
        self.addSubnode(self.label)
        self.addSubnode(self.checkNode)
        self.addSubnode(self.accessibilityArea)
        
        self.button.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.backgroundNode.backgroundColor = strongSelf.theme.itemHighlightedBackgroundColor
                } else {
                    UIView.animate(withDuration: 0.3, animations: {
                        strongSelf.backgroundNode.backgroundColor = strongSelf.theme.itemBackgroundColor
                    })
                }
            }
        }
        
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
        
        self.accessibilityArea.activate = { [weak self] in
            self?.buttonPressed()
            return true
        }
    }
    
    func setItem(_ item: ActionSheetPeerItem) {
        self.item = item
        
        let defaultFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
        
        let textColor: UIColor = self.theme.primaryTextColor
        self.label.attributedText = NSAttributedString(string: item.title, font: defaultFont, textColor: textColor)
        
        self.avatarNode.setPeer(accountPeerId: item.accountPeerId, postbox: item.stateManager.postbox, network: item.stateManager.network, contentSettings: item.contentSettings, theme: item.theme, peer: item.peer)
        
        self.checkNode.isHidden = !item.isSelected
        
        var accessibilityTraits: UIAccessibilityTraits = [.button]
        if item.isSelected {
            accessibilityTraits.insert(.selected)
        }
        self.accessibilityArea.accessibilityTraits = accessibilityTraits
        self.accessibilityArea.accessibilityLabel = item.title
    }
    
    public override func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let size = CGSize(width: constrainedSize.width, height: 57.0)
        
        self.button.frame = CGRect(origin: CGPoint(), size: size)
        
        let avatarInset: CGFloat = 42.0
        let avatarSize: CGFloat = 32.0
        
        self.avatarNode.frame = CGRect(origin: CGPoint(x: 16.0, y: floor((size.height - avatarSize) / 2.0)), size: CGSize(width: avatarSize, height: avatarSize))
        
        let labelSize = self.label.updateLayout(CGSize(width: max(1.0, size.width - avatarInset - 16.0 - 16.0 - 30.0), height: size.height))
        self.label.frame = CGRect(origin: CGPoint(x: 16.0 + avatarInset, y: floorToScreenPixels((size.height - labelSize.height) / 2.0)), size: labelSize)
        
        if let image = self.checkNode.image {
            self.checkNode.frame = CGRect(origin: CGPoint(x: size.width - image.size.width - 16.0, y: floor((size.height - image.size.height) / 2.0)), size: image.size)
        }
        
        self.accessibilityArea.frame = CGRect(origin: CGPoint(), size: size)
        
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
    

    @objc private func buttonPressed() {
        if let item = self.item {
            item.action()
        }
    }
}

