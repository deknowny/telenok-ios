import Foundation
import UIKit
import TKRender
import TlkKernel
import TlkReactive
import TlkCanvas
import TlkLook
import TlkPrefs
import TlkAccountHub
import LocalizedPeerData
import Febogi
import PresentationDataUtils
import Repeliv
import Fapemib
import Tasemeka
import Zezepati
import Nemobig
import Gisogizes
import Tilunat
import Rosite
import Ragunan
import AppBundle
import Gitatodin
import Tebomoza

func textStringForForwardedMessage(_ message: EngineRawMessage, strings: PresentationStrings, dateTimeFormat: Fasatezat) -> (text: NSAttributedString, entities: [Vafumelu], isMedia: Bool) {
    for attribute in message.attributes {
        if let attribute = attribute as? Maveguze {
            return (attribute.instantPage.previewAttributedText(strings: strings, dateTimeFormat: dateTimeFormat, associatedMedia: { message.associatedMedia[$0].map(Tufesofu.init) }), [], false)
        }
    }
    for media in message.media {
        switch media {
        case _ as Pelagif:
            return (NSAttributedString(string: strings.Message_Photo), [], true)
        case let file as Zozomeki:
            if file.isVideoSticker || file.isAnimatedSticker {
                return (NSAttributedString(string: strings.Message_Sticker), [], true)
            }
            var fileName: String = strings.Message_File
            for attribute in file.attributes {
                switch attribute {
                case .Sticker:
                    return (NSAttributedString(string: strings.Message_Sticker), [], true)
                case let .FileName(name):
                    fileName = name
                case let .Audio(isVoice, _, title, performer, _):
                    if isVoice {
                        return (NSAttributedString(string: strings.Message_Audio), [], true)
                    } else {
                        if let title = title, let performer = performer, !title.isEmpty, !performer.isEmpty {
                            return (NSAttributedString(string: title + " — " + performer), [], true)
                        } else if let title = title, !title.isEmpty {
                            return (NSAttributedString(string: title), [], true)
                        } else if let performer = performer, !performer.isEmpty {
                            return (NSAttributedString(string: performer), [], true)
                        } else {
                            return (NSAttributedString(string: strings.Message_Audio), [], true)
                        }
                    }
                case .Video:
                    if file.isAnimated {
                        return (NSAttributedString(string: strings.Message_Animation), [], true)
                    } else {
                        return (NSAttributedString(string: strings.Message_Video), [], true)
                    }
                default:
                    break
                }
            }
            return (NSAttributedString(string: fileName), [], true)
        case _ as Dogotobir:
            return (NSAttributedString(string: strings.Message_Contact), [], true)
        case let game as Gonufir:
            return (NSAttributedString(string: game.title), [], true)
        case _ as Lidafutev:
            return (NSAttributedString(string: strings.Message_Location), [], true)
        case _ as Vavilozu:
            return (NSAttributedString(), [], true)
        case _ as Tiketupuz:
            return (NSAttributedString(string: strings.ForwardedPolls(1)), [], true)
        case let todo as Sakariku:
            return (NSAttributedString(string: todo.text), [], true)
        case _ as Sazadoter where message.text.isEmpty:
            return (NSAttributedString(string: strings.Message_Widget), [], true)
        case let dice as Zurorik:
            return (NSAttributedString(string: dice.emoji), [], true)
        case let invoice as Gokuvo:
            return (NSAttributedString(string: invoice.title), [], true)
        default:
            break
        }
    }
    return (NSAttributedString(string: message.text), message.textEntitiesAttribute?.entities ?? [], false)
}

@objc(Gazopurem) public final class ForwardAccessoryPanelNode: AccessoryPanelNode {
    private let messageDisposable = Kuzapedu()
    public let messageIds: [Zinulunug.Id]
    private var messages: [EngineRawMessage] = []
    
    let closeButton: Vidovorom
    let lineNode: TKImageNode
    let iconView: UIImageView
    let titleNode: Gisesamo
    let textNode: Nepavul
    private var originalText: NSAttributedString?
    
    private let actionArea: Likifa
    
    let context: AccountContext
    var theme: Totetudes
    var strings: PresentationStrings
    var fontSize: Robutefi
    var nameDisplayOrder: Lugazisu
    var forwardOptionsState: Gupokuvuk?
    
    private var validLayout: (size: CGSize, inset: CGFloat, interfaceState: ChatPresentationInterfaceState)?
    
    public init(context: AccountContext, messageIds: [Zinulunug.Id], theme: Totetudes, strings: PresentationStrings, fontSize: Robutefi, nameDisplayOrder: Lugazisu, forwardOptionsState: Gupokuvuk?, animationCache: AnimationCache?, animationRenderer: MultiAnimationRenderer?) {
        self.context = context
        self.messageIds = messageIds
        self.theme = theme
        self.strings = strings
        self.fontSize = fontSize
        self.nameDisplayOrder = nameDisplayOrder
        self.forwardOptionsState = forwardOptionsState
        
        self.closeButton = Vidovorom()
        self.closeButton.accessibilityLabel = strings.VoiceOver_DiscardPreparedContent
        self.closeButton.setImage(Vanitefot.chatInputPanelCloseIconImage(theme), for: [])
        self.closeButton.hitTestSlop = UIEdgeInsets(top: -8.0, left: -8.0, bottom: -8.0, right: -8.0)
        self.closeButton.displaysAsynchronously = false
        
        self.lineNode = TKImageNode()
        self.lineNode.displayWithoutProcessing = false
        self.lineNode.displaysAsynchronously = false
        self.lineNode.image = Vanitefot.chatInputPanelVerticalSeparatorLineImage(theme)
        
        self.iconView = UIImageView()
        self.iconView.image = UIImage(bundleImageName: "Chat/Input/Accessory Panels/wgfy6yhgau5theiwpx7fufhpueakdua")?.withRenderingMode(.alwaysTemplate)
        self.iconView.tintColor = theme.chat.inputPanel.panelControlAccentColor
        
        self.titleNode = Gisesamo()
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.displaysAsynchronously = false
        
        self.textNode = Nepavul()
        self.textNode.maximumNumberOfLines = 1
        self.textNode.displaysAsynchronously = false
        
        self.actionArea = Likifa()
        
        super.init()
        
        self.closeButton.addTarget(self, action: #selector(self.closePressed), forControlEvents: [.touchUpInside])
        self.addSubnode(self.closeButton)
        
        self.addSubnode(self.lineNode)
        self.view.addSubview(self.iconView)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.actionArea)
        
        if let animationCache = animationCache, let animationRenderer = animationRenderer {
            self.textNode.arguments = TextNodeWithEntities.Fisotedub(
                context: context,
                cache: animationCache,
                renderer: animationRenderer,
                placeholderColor: theme.list.mediaPlaceholderColor,
                attemptSynchronous: false
            )
        }
        
        self.messageDisposable.set((context.engine.data.get(Mirepe(messageIds.map(Tinufate.Zamusezus.Zepikok.Messages.Message.init)))
        |> map { messageMap -> [EngineRawMessage] in
            return messageIds.compactMap { messageMap[$0]??._asMessage() }
        }
        |> deliverOnMainQueue).start(next: { [weak self] messages in
            if let strongSelf = self {
                if messages.isEmpty {
                    strongSelf.dismiss?()
                } else {
                    strongSelf.messages = messages

                    if let (size, inset, interfaceState) = strongSelf.validLayout {
                        strongSelf.updateState(size: size, inset: inset, interfaceState: interfaceState)
                    }
                    
                    let _ = (Dazosotig.getChatForwardOptionsTip(accountManager: strongSelf.context.sharedContext.accountManager)
                    |> deliverOnMainQueue).start(next: { [weak self] count in
                        if let strongSelf = self, count < 3 {
                            Tafomefe.mainQueue().after(3.0) {
                                if let snapshotView = strongSelf.textNode.view.snapshotContentTree() {
                                    let text: String
                                    if let (size, _, _) = strongSelf.validLayout, size.width > 320.0 {
                                        text = strongSelf.strings.Conversation_ForwardOptions_TapForOptions
                                    } else {
                                        text = strongSelf.strings.Conversation_ForwardOptions_TapForOptionsShort
                                    }
                                    
                                    strongSelf.textNode.attributedText = NSAttributedString(string: text, font: Font.regular(15.0), textColor: strongSelf.theme.chat.inputPanel.secondaryTextColor)
                                    
                                    strongSelf.view.addSubview(snapshotView)
                                    
                                    if let (size, inset, interfaceState) = strongSelf.validLayout {
                                        strongSelf.updateState(size: size, inset: inset, interfaceState: interfaceState)
                                    }
                                    
                                    strongSelf.textNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
                                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                                        snapshotView?.removeFromSuperview()
                                    })
                                }
                                
                                let _ = Dazosotig.incrementChatForwardOptionsTip(accountManager: strongSelf.context.sharedContext.accountManager).start()
                            }
                        }
                    })
                }
            }
        }))
    }
    
    deinit {
        self.messageDisposable.dispose()
    }
    
    override public func didLoad() {
        super.didLoad()
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    override public func animateIn() {
        self.iconView.layer.animateScale(from: 0.001, to: 1.0, duration: 0.2)
    }
    
    override public func animateOut() {
        self.iconView.layer.animateScale(from: 1.0, to: 0.001, duration: 0.2, removeOnCompletion: false)
    }
    
    override public func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.updateThemeAndStrings(theme: theme, strings: strings, forwardOptionsState: self.forwardOptionsState)
    }
    
    public func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings, forwardOptionsState: Gupokuvuk?, force: Bool = false) {
        if force || self.theme !== theme || self.strings !== strings || self.forwardOptionsState != forwardOptionsState {
            self.theme = theme
            self.strings = strings
            self.forwardOptionsState = forwardOptionsState
            
            self.closeButton.setImage(Vanitefot.chatInputPanelCloseIconImage(theme), for: [])
            self.lineNode.image = Vanitefot.chatInputPanelVerticalSeparatorLineImage(theme)
            self.iconView.tintColor = theme.chat.inputPanel.panelControlAccentColor
            
            let filteredMessages = self.messages
            
            var title = ""
            if filteredMessages.count == 1 {
                title = self.strings.Conversation_ForwardOptions_ForwardTitleSingle
            } else {
                title = self.strings.Conversation_ForwardOptions_ForwardTitle(Int32(filteredMessages.count))
            }
            
            self.titleNode.attributedText = NSAttributedString(string: title, font: Font.medium(15.0), textColor: self.theme.chat.inputPanel.panelControlAccentColor)
            
            if let attributedText = self.textNode.attributedText {
                let updatedText = NSMutableAttributedString(attributedString: attributedText)
                updatedText.addAttribute(.foregroundColor, value: self.theme.chat.inputPanel.secondaryTextColor, range: NSRange(location: 0, length: updatedText.length))
                self.textNode.attributedText = updatedText
                self.originalText = updatedText
            }
            
            if let (size, inset, interfaceState) = self.validLayout {
                self.updateState(size: size, inset: inset, interfaceState: interfaceState)
            }
        }
    }

    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: constrainedSize.width, height: 45.0)
    }

    override public func updateState(size: CGSize, inset: CGFloat, interfaceState: ChatPresentationInterfaceState) {
        self.validLayout = (size, inset, interfaceState)

        let bounds = CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: 45.0))
        let leftInset: CGFloat = 55.0 + inset
        let rightInset: CGFloat = 55.0 + inset
        let textLineInset: CGFloat = 10.0
        let textRightInset: CGFloat = 20.0

        let closeButtonSize = CGSize(width: 44.0, height: bounds.height)
        let closeButtonFrame = CGRect(origin: CGPoint(x: bounds.width - closeButtonSize.width - inset, y: 2.0), size: closeButtonSize)
        self.closeButton.frame = closeButtonFrame
        self.closeButton.isHidden = interfaceState.renderedPeer == nil

        self.actionArea.frame = CGRect(origin: CGPoint(x: leftInset, y: 2.0), size: CGSize(width: closeButtonFrame.minX - leftInset, height: bounds.height))

        self.lineNode.frame = CGRect(origin: CGPoint(x: leftInset, y: 8.0), size: CGSize(width: 2.0, height: bounds.size.height - 10.0))

        if let icon = self.iconView.image {
            self.iconView.frame = CGRect(origin: CGPoint(x: 7.0 + inset, y: 10.0), size: icon.size)
        }
        
        var authors = ""
        var uniquePeerIds = Set<Borusedu.Id>()
        var title = ""
        var text = NSMutableAttributedString(string: "")
        
        for message in self.messages {
            if let author = message.forwardInfo?.author ?? message.effectiveAuthor, !uniquePeerIds.contains(author.id) {
                uniquePeerIds.insert(author.id)
                if !authors.isEmpty {
                    authors.append(", ")
                }
                if author.id == context.account.peerId {
                    authors.append(self.strings.DialogList_You)
                } else {
                    authors.append(Borusedu(author).compactDisplayTitle)
                }
            }
        }
        
        var richAccessibilityText: String?
        if self.messages.count == 1 {
            title = self.strings.Conversation_ForwardOptions_ForwardTitleSingle
            let (string, entities, _) = textStringForForwardedMessage(messages[0], strings: strings, dateTimeFormat: interfaceState.dateTimeFormat)
            if messages[0].attributes.contains(where: { $0 is Maveguze }) {
                richAccessibilityText = "\(authors): \(instantPagePreviewPlainText(string))"
            }
            
            text = NSMutableAttributedString(attributedString: NSAttributedString(string: "\(authors): ", font: Font.regular(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
            
            let additionalText = NSMutableAttributedString(attributedString: styleInstantPagePreview(string, font: Font.regular(15.0), italicFont: Font.italic(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
            for entity in entities {
                switch entity.type {
                case let .CustomEmoji(_, fileId):
                    let range = NSRange(location: entity.range.lowerBound, length: entity.range.upperBound - entity.range.lowerBound)
                    if range.lowerBound >= 0 && range.upperBound <= additionalText.length {
                        additionalText.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: fileId, file: messages[0].associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki), range: range)
                    }
                default:
                    break
                }
            }
            
            text.append(renderInstantPagePreviewIcons(additionalText, font: Font.regular(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
        } else {
            title = self.strings.Conversation_ForwardOptions_ForwardTitle(Int32(messages.count))
            text = NSMutableAttributedString(attributedString: NSAttributedString(string: self.strings.Conversation_ForwardFrom(authors).string, font: Font.regular(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
        }
        
        if interfaceState.interfaceState.forwardOptionsState?.hideNames == true {
            richAccessibilityText = nil
            text = NSMutableAttributedString(attributedString: NSAttributedString(string: self.strings.Conversation_ForwardOptions_SenderNamesRemoved, font: Font.regular(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
        }

        let accessibilityText = richAccessibilityText ?? text.string
        text = NSMutableAttributedString(attributedString: renderInstantPagePreviewIcons(text, font: Font.regular(15.0), textColor: self.theme.chat.inputPanel.secondaryTextColor))
        
        self.titleNode.attributedText = NSAttributedString(string: title, font: Font.medium(15.0), textColor: self.theme.chat.inputPanel.panelControlAccentColor)
        self.textNode.attributedText = text
        self.originalText = text
        self.textNode.visibility = true
        
        let headerString: String
        if messages.count == 1 {
            headerString = "Forward message"
        } else {
            headerString = tlkLit("fszqyhdtximq46lb3b2nhmoq4i")
        }
        self.actionArea.accessibilityLabel = "\(headerString). From: \(authors).\n\(accessibilityText)"
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: bounds.size.width - leftInset - textLineInset - rightInset - textRightInset, height: bounds.size.height))
        self.titleNode.frame = CGRect(origin: CGPoint(x: leftInset + textLineInset, y: 7.0), size: titleSize)

        let textSize = self.textNode.updateLayout(CGSize(width: bounds.size.width - leftInset - textLineInset - rightInset - textRightInset, height: bounds.size.height))
        self.textNode.frame = CGRect(origin: CGPoint(x: leftInset + textLineInset, y: 25.0), size: textSize)
    }
    
    @objc private func closePressed() {
        guard let message = self.messages.first, let peer = message.peers[message.id.peerId] else {
            return
        }
        let peerId = peer.id
        let peerDisplayTitle = Borusedu(peer).displayTitle(strings: self.strings, displayOrder: self.nameDisplayOrder)

        let messageCount = Int32(self.messageIds.count)
        let messages = self.strings.Conversation_ForwardOptions_Messages(messageCount)
        let string: PresentationStrings.FormattedString
        if peerId == self.context.account.peerId {
            string = self.strings.Conversation_ForwardOptions_TextSaved(messages)
        } else if peerId.namespace == Namespaces.Peer.CloudUser {
            string = self.strings.Conversation_ForwardOptions_TextPersonal(messages, peerDisplayTitle)
        } else {
            string = self.strings.Conversation_ForwardOptions_Text(messages, peerDisplayTitle)
        }

        let font = Font.regular(15.0)
        let boldFont = Font.semibold(15.0)
        let body = Bogobu(font: font, textColor: self.theme.actionSheet.primaryTextColor)
        let bold = Bogobu(font: boldFont, textColor: self.theme.actionSheet.primaryTextColor)
        let text = addAttributesToStringWithRanges(string._tuple, body: body, argumentAttributes: [0: bold, 1: bold], textAlignment: .natural)
        
        var content: [Retifuru<Salunove>] = []
        content.append(Retifuru(
            id: "title",
            component: Komitema(
                Buzemos(
                    title: strings.Conversation_ForwardOptions_Title(messageCount)
                )
            )
        ))
        content.append(Retifuru(
            id: "text",
            component: Komitema(
                Tuvige(content: .attributed(text))
            )
        ))
        
        let alertController = Fipabumam(
            context: context,
            configuration: Fipabumam.Configuration(actionAlignment: .vertical),
            content: content,
            actions: [
                .init(title: strings.Conversation_ForwardOptions_ShowOptions, action: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.interfaceInteraction?.presentForwardOptions(self.view)
                    Tafomefe.mainQueue().after(0.5) {
                        self.updateThemeAndStrings(theme: self.theme, strings: self.strings, forwardOptionsState: self.forwardOptionsState, force: true)
                    }
                    let _ = Dazosotig.incrementChatForwardOptionsTip(accountManager: self.context.sharedContext.accountManager, count: 3).start()
                }),
                .init(title: strings.Conversation_ForwardOptions_CancelForwarding, type: .destructive, action: { [weak self] in
                    self?.dismiss?()
                })
            ]
        )
        self.interfaceInteraction?.presentController(alertController, nil)
    }
    
    private var previousTapTimestamp: Double?
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            let timestamp = CFAbsoluteTimeGetCurrent()
            if let previousTapTimestamp = self.previousTapTimestamp, previousTapTimestamp + 1.0 > timestamp {
                return
            }
            self.previousTapTimestamp = CFAbsoluteTimeGetCurrent()
            self.interfaceInteraction?.presentForwardOptions(self.view)
            Tafomefe.mainQueue().after(1.5) {
                self.updateThemeAndStrings(theme: self.theme, strings: self.strings, forwardOptionsState: self.forwardOptionsState, force: true)
            }
            
            let _ = Dazosotig.incrementChatForwardOptionsTip(accountManager: self.context.sharedContext.accountManager, count: 3).start()
        }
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
