import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import Refazatos
import TlkLook
import AppBundle
import TlkAccountHub
import TlkKernel
import Gisogizes
import Derukup
import Repeliv
import Sasevo

private final class Bupibufog: Zipupa {
    let contentNode = TKDisplayNode()
    let highlightedBackgroundNode = TKDisplayNode()
    var interactivelyOpened: (() -> Void)?
    var separatorAlphaUpdated: (() -> Void)?
    var optionSelected: ((Int32) -> Void)?

    init() {
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        self.clipsToBounds = true
        self.highlightedBackgroundNode.isUserInteractionEnabled = false
        self.highlightedBackgroundNode.alpha = 0.0
        self.addSubnode(self.contentNode)
    }

    func update(size: CGSize, options: [Budumu], highlightColor: UIColor) {
        self.frame = CGRect(origin: CGPoint(), size: size)
        self.contentNode.bounds = CGRect(origin: CGPoint(), size: size)
        self.contentNode.position = CGPoint(x: size.width / 2.0 + self.revealOffset, y: size.height / 2.0)
        self.highlightedBackgroundNode.backgroundColor = highlightColor
        self.updateRevealOptionsHighlightedBackgroundFrame(self.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(), size: size))
        self.updateRevealOptionsHighlightedBackgroundNode(self.highlightedBackgroundNode, isHighlighted: false, transition: .immediate, aboveNodes: [])
        self.updateLayout(size: size, leftInset: 0.0, rightInset: 0.0)
        self.setRevealOptions((left: [], right: options))
    }

    override func updateRevealOffset(offset: CGFloat, transition: Baseven) {
        self.contentNode.position = CGPoint(x: self.bounds.width / 2.0 + offset, y: self.bounds.height / 2.0)
    }

    override func revealOptionsActiveStateUpdated(isActive: Bool, transition: Baseven) {
        super.revealOptionsActiveStateUpdated(isActive: isActive, transition: transition)
        self.contentNode.isUserInteractionEnabled = !isActive
        self.contentNode.view.accessibilityElementsHidden = isActive
    }

    override func revealOptionsSeparatorAlphaUpdated() {
        super.revealOptionsSeparatorAlphaUpdated()
        self.separatorAlphaUpdated?()
    }

    override func revealOptionsInteractivelyOpened() {
        self.interactivelyOpened?()
    }

    override func revealOptionSelected(_ option: Budumu, animated: Bool) {
        self.setRevealOptionsOpened(false, animated: true)
        self.optionSelected?(option.key)
    }
}

private let businessLinkShareOptionKey: Int32 = 0
private let businessLinkDeleteOptionKey: Int32 = 1

final class Lukafok: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let link: Zubekino.Link
    let action: () -> Void
    let deleteAction: () -> Void
    let shareAction: () -> Void
    let contextAction: ((Pagemo, Sazopa) -> Void)?
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        link: Zubekino.Link,
        action: @escaping () -> Void,
        deleteAction: @escaping () -> Void,
        shareAction: @escaping () -> Void,
        contextAction: ((Pagemo, Sazopa) -> Void)?
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.link = link
        self.action = action
        self.deleteAction = deleteAction
        self.shareAction = shareAction
        self.contextAction = contextAction
    }

    static func ==(lhs: Lukafok, rhs: Lukafok) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.link != rhs.link {
            return false
        }
        return true
    }

    final class Zezivadut: UIView, ListSectionComponent.Rerebu, Lasegogot {
        private let contextSourceView: Varagusil
        private let extractedContainerView: Pagemo
        private let containerButton: Gumival
        private let revealNode: Bupibufog
        
        private let iconView = UIImageView()
        private let viewCount = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        private let text = TextNodeWithEntities()
        
        private var component: Lukafok?
        private weak var componentState: Ritovar?
        
        var customUpdateIsHighlighted: ((Bool) -> Void)?
        var enumerateSiblings: (((UIView) -> Void) -> Void)?
        private(set) var separatorInset: CGFloat = 0.0
        var revealOptionsSeparatorAlpha: CGFloat { self.revealNode.revealOptionsSeparatorAlpha }
        var revealOptionsSeparatorAlphaUpdated: (() -> Void)?
        
        private var isExtractedToContextMenu: Bool = false
        
        override init(frame: CGRect) {
            self.extractedContainerView = Pagemo()
            self.containerButton = Gumival()
            self.containerButton.layer.anchorPoint = CGPoint()
            self.containerButton.isExclusiveTouch = true
            
            self.revealNode = Bupibufog()
            self.contextSourceView = Varagusil()
            
            super.init(frame: frame)
            
            self.addSubview(self.revealNode.view)
            self.revealNode.contentNode.view.addSubview(self.contextSourceView)
            self.contextSourceView.addSubview(self.extractedContainerView)
            self.contextSourceView.targetViewForActivationProgress = self.extractedContainerView.contentView
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            self.containerButton.internalHighligthedChanged = { [weak self] isHighlighted in
                guard let self else {
                    return
                }
                if let customUpdateIsHighlighted = self.customUpdateIsHighlighted {
                    customUpdateIsHighlighted(isHighlighted)
                }
            }
            
            self.revealNode.interactivelyOpened = { [weak self] in
                guard let self else {
                    return
                }
                self.enumerateSiblings? { view in
                    (view as? Zezivadut)?.revealNode.setRevealOptionsOpened(false, animated: true)
                }
            }
            self.revealNode.separatorAlphaUpdated = { [weak self] in
                self?.revealOptionsSeparatorAlphaUpdated?()
            }
            self.revealNode.optionSelected = { [weak self] key in
                self?.performOption(key: key)
            }
            
            self.extractedContainerView.contentView.addSubview(self.containerButton)
            
            self.extractedContainerView.isExtractedToContextPreviewUpdated = { [weak self] value in
                guard let self, let component = self.component else {
                    return
                }
                self.containerButton.clipsToBounds = value
                self.containerButton.backgroundColor = value ? component.theme.list.itemBlocksBackgroundColor : nil
                self.containerButton.layer.cornerRadius = value ? 26.0 : 0.0
            }
            self.extractedContainerView.willUpdateIsExtractedToContextPreview = { [weak self] value, transition in
                guard let self else {
                    return
                }
                self.isExtractedToContextMenu = value
                if value {
                    self.revealNode.setRevealOptionsOpened(false, animated: false)
                }
                
                let mappedTransition: Pefopo
                if value {
                    mappedTransition = Pefopo(transition)
                } else {
                    mappedTransition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
                }
                self.componentState?.updated(transition: mappedTransition)
            }
            
            self.contextSourceView.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component else {
                    gesture.cancel()
                    return
                }
                component.contextAction?(self.extractedContainerView, gesture)
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.action()
        }
        
        private func performOption(key: Int32) {
            guard let component = self.component else {
                return
            }
            if key == businessLinkShareOptionKey {
                component.shareAction()
            } else if key == businessLinkDeleteOptionKey {
                component.deleteAction()
            }
        }
        
        func update(component: Lukafok, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            let _ = previousComponent
            
            self.component = component
            self.componentState = state
            
            let leftInset: CGFloat = 0.0
            let leftContentInset: CGFloat = 62.0
            var rightInset: CGFloat = 8.0
            let topInset: CGFloat = 9.0
            let bottomInset: CGFloat = 9.0
            let titleViewCountSpacing: CGFloat = 4.0
            let titleTextSpacing: CGFloat = 4.0
            
            var innerInsets = UIEdgeInsets()
            if self.isExtractedToContextMenu {
                rightInset += 2.0
                innerInsets.left += 2.0
                innerInsets.right += 2.0
            }
            
            let viewCountText: String
            if component.link.viewCount == 0 {
                viewCountText = component.strings.Business_Links_ItemNoClicks
            } else {
                viewCountText = component.strings.Business_Links_ItemClickCount(Int32(component.link.viewCount))
            }
            let viewCountSize = self.viewCount.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: viewCountText, font: Font.regular(14.0), textColor: component.theme.list.itemSecondaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            let viewCountFrame = CGRect(origin: CGPoint(x: availableSize.width - rightInset - innerInsets.left - viewCountSize.width, y: topInset + 2.0), size: viewCountSize)
            if let viewCountView = self.viewCount.view {
                if viewCountView.superview == nil {
                    viewCountView.isUserInteractionEnabled = false
                    viewCountView.layer.anchorPoint = CGPoint(x: 1.0, y: 0.0)
                    self.containerButton.addSubview(viewCountView)
                }
                transition.setPosition(view: viewCountView, position: CGPoint(x: viewCountFrame.maxX, y: viewCountFrame.minY))
                viewCountView.bounds = CGRect(origin: CGPoint(), size: viewCountFrame.size)
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.link.title ?? component.link.url, font: Font.regular(16.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - leftContentInset - rightInset - viewCountSize.width - titleViewCountSpacing, height: 100.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: leftInset + leftContentInset, y: topInset), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    titleView.layer.anchorPoint = CGPoint()
                    self.containerButton.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.origin)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            let asyncLayout = TextNodeWithEntities.asyncLayout(self.text)
            let filteredEntities = component.link.entities.filter { entity in
                switch entity.type {
                case .CustomEmoji:
                    return true
                default:
                    return false
                }
            }
            let textString = stringWithAppliedEntities(
                component.link.message.isEmpty ? component.strings.Business_Links_ItemNoText : component.link.message,
                entities: filteredEntities,
                baseColor: component.theme.list.itemSecondaryTextColor,
                linkColor: component.theme.list.itemSecondaryTextColor,
                baseQuoteTintColor: nil,
                baseQuoteSecondaryTintColor: nil,
                baseQuoteTertiaryTintColor: nil,
                codeBlockTitleColor: nil,
                codeBlockAccentColor: nil,
                codeBlockBackgroundColor: nil,
                baseFont: Font.regular(15.0),
                linkFont: Font.regular(15.0),
                boldFont: Font.semibold(15.0),
                italicFont: Font.italic(15.0),
                boldItalicFont: Font.semiboldItalic(15.0),
                fixedFont: Font.monospace(15.0),
                blockQuoteFont: Font.regular(15.0),
                underlineLinks: false,
                external: false,
                message: nil,
                entityFiles: [:],
                adjustQuoteFontSize: false,
                cachedMessageSyntaxHighlight: nil
            )
            let (textLayout, textApply) = asyncLayout(Lovapupid(attributedString: textString, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: availableSize.width - leftContentInset - leftInset - rightInset, height: 100.0)))
            let _ = textApply(TextNodeWithEntities.Fisotedub(
                context: component.context,
                cache: component.context.animationCache,
                renderer: component.context.animationRenderer,
                placeholderColor: component.theme.list.mediaPlaceholderColor,
                attemptSynchronous: true
            ))
            let textSize = textLayout.size
            let textFrame = CGRect(origin: CGPoint(x: leftInset + leftContentInset, y: titleFrame.maxY + titleTextSpacing), size: textLayout.size)
            if self.text.textNode.view.superview == nil {
                self.text.textNode.view.isUserInteractionEnabled = false
                self.containerButton.addSubview(self.text.textNode.view)
            }
            transition.setFrame(view: self.text.textNode.view, frame: textFrame)
            
            let size = CGSize(width: availableSize.width, height: topInset + titleSize.height + titleTextSpacing + textSize.height + bottomInset)
            
            self.iconView.image = Siruvuzek.sharedLinkIcon(component.theme)
            if let image = self.iconView.image {
                if self.iconView.superview == nil {
                    self.iconView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(self.iconView)
                }
                let iconFrame = CGRect(origin: CGPoint(x: leftInset + floor((leftContentInset - image.size.width) * 0.5), y: floor((size.height - image.size.height) * 0.5)), size: image.size)
                transition.setFrame(view: self.iconView, frame: iconFrame)
            }
            
            let shareColors = component.theme.list.itemDisclosureActions.accent
            let deleteColors = component.theme.list.itemDisclosureActions.destructive
            self.revealNode.update(
                size: size,
                options: [
                    Budumu(
                        key: businessLinkShareOptionKey,
                        title: component.strings.Business_Links_ItemActionShare,
                        icon: .none,
                        color: shareColors.fillColor,
                        iconColor: shareColors.foregroundColor,
                        textColor: shareColors.foregroundColor
                    ),
                    Budumu(
                        key: businessLinkDeleteOptionKey,
                        title: component.strings.Common_Delete,
                        icon: .none,
                        color: deleteColors.fillColor,
                        iconColor: deleteColors.foregroundColor,
                        textColor: deleteColors.foregroundColor,
                        isDestructive: true
                    )
                ],
                highlightColor: component.theme.list.itemHighlightedBackgroundColor
            )
            self.containerButton.accessibilityCustomActions = [
                UIAccessibilityCustomAction(name: component.strings.Business_Links_ItemActionShare, actionHandler: { [weak self] _ in
                    self?.performOption(key: businessLinkShareOptionKey)
                    return true
                }),
                UIAccessibilityCustomAction(name: component.strings.Common_Delete, actionHandler: { [weak self] _ in
                    self?.performOption(key: businessLinkDeleteOptionKey)
                    return true
                })
            ]
            
            let containerButtonFrame = CGRect(origin: CGPoint(x: innerInsets.left, y: innerInsets.top), size: CGSize(width: size.width - innerInsets.left - innerInsets.right, height: size.height - innerInsets.top - innerInsets.bottom))
            
            transition.setPosition(view: self.containerButton, position: containerButtonFrame.origin)
            transition.setBounds(view: self.containerButton, bounds: CGRect(origin: CGPoint(), size: containerButtonFrame.size))
            
            let resultBounds = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: self.contextSourceView, frame: resultBounds)
            transition.setFrame(view: self.extractedContainerView, frame: resultBounds)
            transition.setFrame(view: self.extractedContainerView.contentView, frame: resultBounds)
            self.extractedContainerView.contentRect = resultBounds
            
            self.separatorInset = leftContentInset
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
