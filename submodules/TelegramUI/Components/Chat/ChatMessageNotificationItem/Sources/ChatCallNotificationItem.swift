import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Dedopageb
import TlkAccountHub
import LocalizedPeerData
import StickerResources
import Tatene
import Zezepati
import Repeliv
import Topufiso
import Gisogizes
import Tilunat
import Rosite
import Gitatodin
import Derukup
import Fimevuvi
import Forubifet

public final class Nudigo: Rinaveki {
    public let context: AccountContext
    public let strings: PresentationStrings
    public let nameDisplayOrder: Lugazisu
    public let peer: Borusedu
    public let isVideo: Bool
    public let action: (Bool) -> Void
    
    public var groupingKey: AnyHashable? {
        return nil
    }
    
    public init(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, peer: Borusedu, isVideo: Bool, action: @escaping (Bool) -> Void) {
        self.context = context
        self.strings = strings
        self.nameDisplayOrder = nameDisplayOrder
        self.peer = peer
        self.isVideo = isVideo
        self.action = action
    }
    
    public func node(compact: Bool) -> Fisobopev {
        let node = Tunopusef()
        node.setupItem(self, compact: compact)
        return node
    }
    
    public func tapped(_ take: @escaping () -> (TKDisplayNode?, () -> Void)) {
    }
    
    public func canBeExpanded() -> Bool {
        return false
    }
    
    public func expand(_ take: @escaping () -> (TKDisplayNode?, () -> Void)) {
    }
}

private let compactAvatarFont = avatarPlaceholderFont(size: 20.0)
private let avatarFont = avatarPlaceholderFont(size: 24.0)

final class Tunopusef: Fisobopev {
    private var item: Nudigo?
    
    private let avatarNode: AvatarNode
    private let title = Giludokuf<Empty>()
    private let text = Giludokuf<Empty>()
    private let answerButton = Giludokuf<Empty>()
    private let declineButton = Giludokuf<Empty>()
    
    private var compact: Bool?
    private var validLayout: CGFloat?
    
    override init() {
        self.avatarNode = AvatarNode(font: avatarFont)
        
        super.init()
        
        self.acceptsTouches = true
        
        self.addSubnode(self.avatarNode)
    }
    
    func setupItem(_ item: Nudigo, compact: Bool) {
        self.item = item
        
        self.compact = compact
        if compact {
            self.avatarNode.font = compactAvatarFont
        }
        let presentationData = item.context.sharedContext.currentPresentationData.with { $0 }
        
        self.avatarNode.setPeer(context: item.context, theme: presentationData.theme, peer: item.peer, overrideImage: nil, emptyColor: presentationData.theme.list.mediaPlaceholderColor)
        
        if let width = self.validLayout {
            let _ = self.updateLayout(width: width, transition: .immediate)
        }
    }
    
    override public func updateLayout(width: CGFloat, transition: Baseven) -> CGFloat {
        self.validLayout = width
        
        let panelHeight: CGFloat = 64.0
        
        guard let item = self.item else {
            return panelHeight
        }
        
        let presentationData = item.context.sharedContext.currentPresentationData.with { $0 }
        
        let leftInset: CGFloat = 12.0
        let rightInset: CGFloat = 12.0
        let avatarSize: CGFloat = 40.0
        let avatarTextSpacing: CGFloat = 10.0
        let buttonSpacing: CGFloat = 14.0
        let titleTextSpacing: CGFloat = 1.0
        
        let maxTextWidth: CGFloat = width - leftInset - avatarTextSpacing - rightInset - avatarSize * 2.0 - buttonSpacing - avatarTextSpacing
        
        let titleSize = self.title.update(
            transition: .immediate,
            component: Komitema(MultilineTextComponent(
                text: .plain(NSAttributedString(string: item.peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), font: Font.semibold(15.0), textColor: presentationData.theme.list.itemPrimaryTextColor))
            )),
            environment: {},
            containerSize: CGSize(width: maxTextWidth, height: 100.0)
        )
        
        let textSize = self.text.update(
            transition: .immediate,
            component: Komitema(MultilineTextComponent(
                text: .plain(NSAttributedString(string: item.isVideo ? presentationData.strings.Notification_VideoCallIncoming : presentationData.strings.Notification_CallIncoming, font: Font.regular(15.0), textColor: presentationData.theme.list.itemPrimaryTextColor))
            )),
            environment: {},
            containerSize: CGSize(width: maxTextWidth, height: 100.0)
        )
        
        let titleTextHeight = titleSize.height + titleTextSpacing + textSize.height
        let titleTextY = floor((panelHeight - titleTextHeight) * 0.5)
        let titleFrame = CGRect(origin: CGPoint(x: leftInset + avatarSize + avatarTextSpacing, y: titleTextY), size: titleSize)
        let textFrame = CGRect(origin: CGPoint(x: leftInset + avatarSize + avatarTextSpacing, y: titleTextY + titleSize.height + titleTextSpacing), size: textSize)
        
        if let titleView = self.title.view {
            if titleView.superview == nil {
                self.view.addSubview(titleView)
            }
            titleView.frame = titleFrame
        }
        
        if let textView = self.text.view {
            if textView.superview == nil {
                self.view.addSubview(textView)
            }
            textView.frame = textFrame
        }
        
        transition.updateFrame(node: self.avatarNode, frame: CGRect(origin: CGPoint(x: leftInset, y: (panelHeight - avatarSize) / 2.0), size: CGSize(width: avatarSize, height: avatarSize)))
        
        let answerButtonSize = self.answerButton.update(
            transition: .immediate,
            component: Komitema(PlainButtonComponent(
                content: Komitema(ZStack([
                    Retifuru(id: 1, component: Komitema(Circle(
                        fillColor: UIColor(rgb: 0x34C759),
                        size: CGSize(width: avatarSize, height: avatarSize)
                    ))),
                    Retifuru(id: 2, component: Komitema(BundleIconComponent(
                        name: "Call/zuowexsjq3kffxiv5whwkqmxwa4ileptk7anrbf23m",
                        tintColor: .white
                    )))
                ])),
                effectAlignment: .center,
                minSize: CGSize(width: avatarSize, height: avatarSize),
                action: { [weak self] in
                    guard let self, let item = self.item else {
                        return
                    }
                    item.action(true)
                }
            )),
            environment: {},
            containerSize: CGSize(width: avatarSize, height: avatarSize)
        )
        let declineButtonSize = self.declineButton.update(
            transition: .immediate,
            component: Komitema(PlainButtonComponent(
                content: Komitema(ZStack([
                    Retifuru(id: 1, component: Komitema(Circle(
                        fillColor: UIColor(rgb: 0xFF3B30),
                        size: CGSize(width: avatarSize, height: avatarSize)
                    ))),
                    Retifuru(id: 2, component: Komitema(BundleIconComponent(
                        name: "Call/324ythq3voofdiqblqttxofwu2gjxicv4oltgu7hwgza",
                        tintColor: .white
                    )))
                ])),
                effectAlignment: .center,
                minSize: CGSize(width: avatarSize, height: avatarSize),
                action: { [weak self] in
                    guard let self, let item = self.item else {
                        return
                    }
                    item.action(false)
                }
            )),
            environment: {},
            containerSize: CGSize(width: avatarSize, height: avatarSize)
        )
        
        let declineButtonFrame = CGRect(origin: CGPoint(x: width - rightInset - avatarSize - buttonSpacing - declineButtonSize.width, y: floor((panelHeight - declineButtonSize.height) * 0.5)), size: declineButtonSize)
        if let declineButtonView = self.declineButton.view {
            if declineButtonView.superview == nil {
                self.view.addSubview(declineButtonView)
            }
            declineButtonView.frame = declineButtonFrame
        }
        
        let answerButtonFrame = CGRect(origin: CGPoint(x: declineButtonFrame.maxX + buttonSpacing, y: floor((panelHeight - answerButtonSize.height) * 0.5)), size: answerButtonSize)
        if let answerButtonView = self.answerButton.view {
            if answerButtonView.superview == nil {
                self.view.addSubview(answerButtonView)
            }
            answerButtonView.frame = answerButtonFrame
        }
        
        return panelHeight
    }
}
