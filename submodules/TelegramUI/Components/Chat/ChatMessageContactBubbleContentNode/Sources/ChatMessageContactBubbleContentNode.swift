import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Dedopageb
import TlkAccountHub
import Vavutale
import Zegisoper
import Pinoriden
import Saforifod
import Sumotuvit
import Rebesosov
import Simivi

private let avatarFont = avatarPlaceholderFont(size: 16.0)

private let titleFont = Font.semibold(14.0)
private let textFont = Font.regular(14.0)

@objc(Murumape) public class ChatMessageContactBubbleContentNode: ChatMessageBubbleContentNode {
    private var backgroundView: MessageInlineBlockBackgroundView?
    private var actionButtonSeparator: Pevomuga?
    
    private let avatarNode: AvatarNode
    private let dateAndStatusNode: ChatMessageDateAndStatusNode
    private let titleNode: Vefamed
    private let textNode: Vefamed
    
    private var contact: Dogotobir?
    private var contactInfo : String?
    
    private let addButtonNode: ChatMessageAttachedContentButtonNode
    private let messageButtonNode: ChatMessageAttachedContentButtonNode
    
    required public init() {
        self.avatarNode = AvatarNode(font: avatarFont)
        self.dateAndStatusNode = ChatMessageDateAndStatusNode()
        self.titleNode = Vefamed()
        self.textNode = Vefamed()
        self.addButtonNode = ChatMessageAttachedContentButtonNode()
        self.messageButtonNode = ChatMessageAttachedContentButtonNode()
        
        super.init()
        
        self.addSubnode(self.avatarNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.addButtonNode)
        self.addSubnode(self.messageButtonNode)
        
        self.addButtonNode.addTarget(self, action: #selector(self.addButtonPressed), forControlEvents: .touchUpInside)
        self.messageButtonNode.addTarget(self, action: #selector(self.messageButtonPressed), forControlEvents: .touchUpInside)
        
        self.dateAndStatusNode.reactionSelected = { [weak self] _, value, sourceView in
            guard let strongSelf = self, let item = strongSelf.item else {
                return
            }
            item.controllerInteraction.updateMessageReaction(item.topMessage, .reaction(value), false, sourceView)
        }
        
        self.dateAndStatusNode.openReactionPreview = { [weak self] gesture, sourceView, value in
            guard let strongSelf = self, let item = strongSelf.item else {
                gesture?.cancel()
                return
            }
            
            item.controllerInteraction.openMessageReactionContextMenu(item.topMessage, sourceView, gesture, value)
        }
    }
    
    override public func accessibilityActivate() -> Bool {
        self.addButtonPressed()
        return true
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func didLoad() {
        super.didLoad()
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.contactTap(_:)))
        self.view.addGestureRecognizer(tapRecognizer)
    }
    
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, CGSize?, CGFloat, (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let statusLayout = self.dateAndStatusNode.asyncLayout()
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeTextLayout = Vefamed.asyncLayout(self.textNode)
        let makeMessageButtonLayout = ChatMessageAttachedContentButtonNode.asyncLayout(self.messageButtonNode)
        let makeAddButtonLayout = ChatMessageAttachedContentButtonNode.asyncLayout(self.addButtonNode)
        
        let previousContact = self.contact
        let previousContactInfo = self.contactInfo
        
        return { [weak self] item, layoutConstants, _, _, constrainedSize, _ in
            var selectedContact: Dogotobir?
            for media in item.message.media {
                if let media = media as? Dogotobir {
                    selectedContact = media;
                }
            }
            
            var incoming = item.message.effectivelyIncoming(item.context.account.peerId)
            if let subject = item.associatedData.subject, case let .messageOptions(_, _, info) = subject, case .forward = info {
                incoming = false
            }
            
            
            var contactPeer: Borusedu?
            if let peerId = selectedContact?.peerId, let peer = item.message.peers[peerId] {
                contactPeer = Borusedu(peer)
            }
            
            let nameColors: Valired.Colors?
            switch contactPeer?.nameColor {
            case let .preset(nameColor):
                nameColors = item.context.peerNameColors.get(nameColor, dark: item.presentationData.theme.theme.overallDarkAppearance)
            case let .collectible(collectibleColor):
                nameColors = collectibleColor.peerNameColors(dark: item.presentationData.theme.theme.overallDarkAppearance)
            default:
                nameColors = nil
            }
            
            let messageTheme = incoming ? item.presentationData.theme.theme.chat.message.incoming : item.presentationData.theme.theme.chat.message.outgoing
            let mainColor: UIColor
            var secondaryColor: UIColor?
            var tertiaryColor: UIColor?
            if !incoming {
                mainColor = messageTheme.accentTextColor
                if let _ = nameColors?.secondary {
                    secondaryColor = .clear
                }
                if let _ = nameColors?.tertiary {
                    tertiaryColor = .clear
                }
            } else {
                var authorNameColor: UIColor?
                authorNameColor = nameColors?.main
                secondaryColor = nameColors?.secondary
                tertiaryColor = nameColors?.tertiary
                
                if let authorNameColor {
                    mainColor = authorNameColor
                } else {
                    mainColor = messageTheme.accentTextColor
                }
            }
            
            var titleString: NSAttributedString?
            var textString: NSAttributedString?
            var updatedContactInfo: String?
            
            var canMessage = false
            var canAdd = false
            
            var displayName: String = ""
            if let selectedContact = selectedContact {
                if !selectedContact.firstName.isEmpty && !selectedContact.lastName.isEmpty {
                    displayName = "\(selectedContact.firstName) \(selectedContact.lastName)"
                } else if !selectedContact.firstName.isEmpty {
                    displayName = selectedContact.firstName
                } else {
                    displayName = selectedContact.lastName
                }
                if displayName.isEmpty {
                    displayName = item.presentationData.strings.Message_Contact
                }
                
                if selectedContact.peerId != nil {
                    canMessage = true
                }
                
                let info: String
                if let previousContact = previousContact, previousContact.isEqual(to: selectedContact), let contactInfo = previousContactInfo {
                    info = contactInfo
                } else {
                    if let vCard = selectedContact.vCardData, let vCardData = vCard.data(using: .utf8), let contactData = Bosubavu(vcard: vCardData) {
                        if displayName.isEmpty && !contactData.organization.isEmpty {
                            displayName = contactData.organization
                        }
                        
                        let infoLineLimit = 5
                        var infoComponents: [String] = []
                        if !contactData.basicData.phoneNumbers.isEmpty {
                            for phone in contactData.basicData.phoneNumbers {
                                if infoComponents.count < infoLineLimit {
                                    infoComponents.append(formatPhoneNumber(context: item.context, number: phone.value))
                                }
                            }
                        } else {
                             infoComponents.append(formatPhoneNumber(context: item.context, number: selectedContact.phoneNumber))
                        }
                        if infoComponents.count < infoLineLimit {
                            for email in contactData.emailAddresses {
                                if infoComponents.count < infoLineLimit {
                                    infoComponents.append(email.value)
                                }
                            }
                        }
                        if infoComponents.count < infoLineLimit {
                            if !contactData.organization.isEmpty && displayName != contactData.organization {
                                infoComponents.append(contactData.organization)
                            }
                        }
                        info = infoComponents.joined(separator: "\n")
                    } else {
                        info = formatPhoneNumber(context: item.context, number: selectedContact.phoneNumber)
                    }
                }
                
                canAdd = !item.associatedData.deviceContactsNumbers.contains(selectedContact.phoneNumber)
                    
                updatedContactInfo = info
                
                titleString = NSAttributedString(string: displayName, font: titleFont, textColor: mainColor)
                textString = NSAttributedString(string: info, font: textFont, textColor: messageTheme.primaryTextColor)
            } else {
                updatedContactInfo = nil
            }
            
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: false, headerSpacing: 0.0, hidesBackground: .never, forceFullCorners: false, forceAlignment: .none)
            
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, position in
                let avatarSize = CGSize(width: 40.0, height: 40.0)
                
                let sideInsets = layoutConstants.text.bubbleInsets.right * 2.0
                
                // Without bubbles the name and number stand in the block's own padding, past its accent line and the avatar.
                let bubblelessTextInsets: (leading: CGFloat, trailing: CGFloat)? = item.bubbleStyle == .bubbleless ? chatMessageBubblelessContactTextInsets(lineWidth: 3.0, avatarWidth: avatarSize.width) : nil
                let maxTextWidth: CGFloat
                if let bubblelessTextInsets {
                    maxTextWidth = max(1.0, constrainedSize.width - bubblelessTextInsets.leading - bubblelessTextInsets.trailing)
                } else {
                    maxTextWidth = max(1.0, constrainedSize.width - avatarSize.width - 7.0 - sideInsets)
                }
                let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: titleString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: maxTextWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
                let (textLayout, textApply) = makeTextLayout(Lovapupid(attributedString: textString, backgroundColor: nil, maximumNumberOfLines: 5, truncationType: .end, constrainedSize: CGSize(width: maxTextWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
                
                var edited = false
                if item.attributes.updatingMedia != nil {
                    edited = true
                }
                var viewCount: Int?
                var dateReplies = 0
                var starsCount: Int64?
                var dateReactionsAndPeers = mergedMessageReactionsAndPeers(accountPeerId: item.context.account.peerId, accountPeer: item.associatedData.accountPeer, message: item.message)
                if item.message.isRestricted(platform: "ios", contentSettings: item.context.currentContentSettings.with { $0 }) {
                    dateReactionsAndPeers = ([], [])
                }
                for attribute in item.message.attributes {
                    if let attribute = attribute as? Gupofod {
                        edited = !attribute.isHidden
                    } else if let attribute = attribute as? Fenutur {
                        viewCount = attribute.count
                    } else if let attribute = attribute as? Palika, case .peer = item.chatLocation {
                        if let channel = item.message.peers[item.message.id.peerId] as? Rovekuzon, case .group = channel.info {
                            dateReplies = Int(attribute.count)
                        }
                    } else if let attribute = attribute as? Turulegir, item.message.id.peerId.namespace == Namespaces.Peer.CloudChannel {
                        starsCount = attribute.stars.value
                    }
                }
                
                let dateText = stringForMessageTimestampStatus(context: item.context, message: Zinulunug(item.message), dateTimeFormat: item.presentationData.dateTimeFormat, nameDisplayOrder: item.presentationData.nameDisplayOrder, strings: item.presentationData.strings, associatedData: item.associatedData)
                
                let statusType: ChatMessageDateAndStatusType?
                if case .customChatContents = item.associatedData.subject {
                    statusType = nil
                } else if item.message.timestamp == 0 {
                    statusType = nil
                } else {
                    switch position {
                    case .linear(_, .None), .linear(_, .Neighbour(true, _, _)):
                        if incoming {
                            statusType = item.bubbleStyle.hidesIncomingStatus ? nil : .BubbleIncoming
                        } else {
                            if item.message.flags.contains(.Failed) {
                                statusType = .BubbleOutgoing(.Failed)
                            } else if (item.message.flags.isSending && !item.message.isSentOrAcknowledged) || item.attributes.updatingMedia != nil {
                                statusType = .BubbleOutgoing(.Sending)
                            } else {
                                statusType = .BubbleOutgoing(.Sent(read: item.read))
                            }
                        }
                    default:
                        statusType = nil
                    }
                }
                
                var statusSuggestedWidthAndContinue: (CGFloat, (CGFloat) -> (CGSize, (Zinidemif) -> Void))?
                let messageEffect = item.message.messageEffect(availableMessageEffects: item.associatedData.availableMessageEffects)
                if let statusType = statusType {
                    var isReplyThread = false
                    if case .replyThread = item.chatLocation {
                        isReplyThread = true
                    }
                    
                    statusSuggestedWidthAndContinue = statusLayout(ChatMessageDateAndStatusNode.Fisotedub(
                        context: item.context,
                        presentationData: item.presentationData,
                        edited: edited,
                        impressionCount: viewCount,
                        dateText: dateText,
                        type: statusType,
                        layoutInput: .trailingContent(contentWidth: 1000.0, reactionSettings: shouldDisplayInlineDateReactions(message: Zinulunug(item.message), isPremium: item.associatedData.isPremium, forceInline: item.associatedData.forceInlineReactions) ? ChatMessageDateAndStatusNode.Zalada(displayInline: true, preferAdditionalInset: false) : nil),
                        constrainedSize: CGSize(width: constrainedSize.width - sideInsets, height: .greatestFiniteMagnitude),
                        availableReactions: item.associatedData.availableReactions,
                        savedMessageTags: item.associatedData.savedMessageTags,
                        reactions: dateReactionsAndPeers.reactions,
                        reactionPeers: dateReactionsAndPeers.peers,
                        displayAllReactionPeers: item.message.id.peerId.namespace == Namespaces.Peer.CloudUser,
                        areReactionsTags: item.topMessage.areReactionsTags(accountPeerId: item.context.account.peerId),
                        areStarReactionsEnabled: item.associatedData.areStarReactionsEnabled,
                        messageEffect: messageEffect,
                        replyCount: dateReplies,
                        starsCount: starsCount,
                        isPinned: item.message.tags.contains(.pinned) && !item.associatedData.isInPinnedListMode && isReplyThread,
                        hasAutoremove: item.message.isSelfExpiring,
                        canViewReactionList: canViewMessageReactionList(message: Zinulunug(item.topMessage)),
                        animationCache: item.controllerInteraction.presentationContext.animationCache,
                        animationRenderer: item.controllerInteraction.presentationContext.animationRenderer
                    ))
                }
                
                let avatarPlaceholderColor: UIColor
                if incoming {
                    avatarPlaceholderColor = item.presentationData.theme.theme.chat.message.incoming.mediaPlaceholderColor
                } else {
                    avatarPlaceholderColor = item.presentationData.theme.theme.chat.message.outgoing.mediaPlaceholderColor
                }
                
                let (messageButtonWidth, messageContinueLayout) = makeMessageButtonLayout(constrainedSize.width, 10.0, nil, false, item.presentationData.strings.Conversation_ContactMessage.uppercased(), mainColor, false, false)
                
                let addTitle: String
                if !canMessage && !canAdd  {
                    addTitle = item.presentationData.strings.Conversation_ViewContactDetails
                } else {
                    if canMessage {
                        addTitle = item.presentationData.strings.Conversation_ContactAddContact
                    } else {
                        addTitle = item.presentationData.strings.Conversation_ContactAddContactLong
                    }
                }
                let (addButtonWidth, addContinueLayout) = makeAddButtonLayout(constrainedSize.width, 10.0, nil, false, addTitle.uppercased(), mainColor, false, false)
                
                
                let showAddButton = !(!canAdd && canMessage)
                let showMessageButton = canMessage
                let buttonCount = (showAddButton ? 1 : 0) + (showMessageButton ? 1 : 0)
                
                let maxButtonWidth = max(messageButtonWidth, addButtonWidth)
                var maxContentWidth: CGFloat = avatarSize.width + 7.0
                if let statusSuggestedWidthAndContinue = statusSuggestedWidthAndContinue {
                    maxContentWidth = max(maxContentWidth, statusSuggestedWidthAndContinue.0)
                }
                if let bubblelessTextInsets {
                    maxContentWidth = max(maxContentWidth, bubblelessTextInsets.leading + max(titleLayout.size.width, textLayout.size.width) + bubblelessTextInsets.trailing)
                } else {
                    maxContentWidth = max(maxContentWidth, 7.0 + avatarSize.width + 7.0 + titleLayout.size.width + 7.0)
                    maxContentWidth = max(maxContentWidth, 7.0 + avatarSize.width + 7.0 + textLayout.size.width + 7.0)
                }
                maxContentWidth = max(maxContentWidth, maxButtonWidth * CGFloat(buttonCount))
                maxContentWidth = max(maxContentWidth, 220.0)
                
                let contentWidth = maxContentWidth + layoutConstants.text.bubbleInsets.right * 2.0
                
                return (contentWidth, { [weak self] boundingWidth in
                    let baseAvatarFrame = CGRect(origin: CGPoint(x: layoutConstants.text.bubbleInsets.right, y: layoutConstants.text.bubbleInsets.top), size: avatarSize)
                    
                    let lineWidth: CGFloat = 3.0
                    
                    var buttonCount = 1
                    if canMessage && canAdd {
                        buttonCount += 1
                    }
                    var buttonWidth = floor((boundingWidth - layoutConstants.text.bubbleInsets.right * 2.0 - lineWidth))
                    if buttonCount > 1 {
                        buttonWidth /= CGFloat(buttonCount)
                    }
                    
                    let (messageButtonSize, messageButtonApply) = messageContinueLayout(buttonWidth, 33.0)
                    let (addButtonSize, addButtonApply) = addContinueLayout(buttonWidth, 33.0)
                  
                    let buttonSpacing: CGFloat = 4.0
                    
                    let statusSizeAndApply = statusSuggestedWidthAndContinue?.1(boundingWidth - sideInsets)
                    
                    var layoutSize = CGSize(width: contentWidth, height: 64.0 + textLayout.size.height + addButtonSize.height + buttonSpacing)
                    if let statusSizeAndApply = statusSizeAndApply {
                        layoutSize.height += statusSizeAndApply.0.height - 4.0
                    }
                    var messageButtonFrame = CGRect(origin: CGPoint(x: layoutConstants.text.bubbleInsets.right + lineWidth, y: layoutSize.height - 24.0 - messageButtonSize.height), size: messageButtonSize)
                    var addButtonFrame = CGRect(origin: CGPoint(x: layoutConstants.text.bubbleInsets.right + lineWidth + (canMessage ? buttonWidth : 0.0), y: layoutSize.height - 24.0 - addButtonSize.height), size: addButtonSize)
                    var avatarFrame = baseAvatarFrame.offsetBy(dx: 9.0, dy: 14.0)
                    
                    var bubblelessLayout: Kogetel?
                    if item.bubbleStyle == .bubbleless {
                        let layout = contactBubblelessLayout(position: position, lineWidth: lineWidth, avatarSize: avatarSize, textHeight: textLayout.size.height, boundingWidth: boundingWidth)
                        bubblelessLayout = layout
                        avatarFrame = layout.avatar
                        messageButtonFrame.origin.y = layout.separator.minY + floorToScreenPixels((layout.buttonsHeight - messageButtonFrame.height) * 0.5)
                        addButtonFrame.origin.y = layout.separator.minY + floorToScreenPixels((layout.buttonsHeight - addButtonFrame.height) * 0.5)
                        layoutSize.height = layout.background.maxY + chatMessageBubblelessBlockGap * 0.5
                    }
                    
                    var customLetters: [String] = []
                    if let selectedContact = selectedContact, selectedContact.peerId == nil {
                        let firstName = selectedContact.firstName
                        let lastName = selectedContact.lastName
                        if !firstName.isEmpty && !lastName.isEmpty {
                            customLetters = [String(firstName[..<firstName.index(after: firstName.startIndex)]).uppercased(), String(lastName[..<lastName.index(after: lastName.startIndex)]).uppercased()]
                        } else if !firstName.isEmpty {
                            customLetters = [String(firstName[..<firstName.index(after: firstName.startIndex)]).uppercased()]
                        } else if !lastName.isEmpty {
                            customLetters = [String(lastName[..<lastName.index(after: lastName.startIndex)]).uppercased()]
                        } else if !displayName.isEmpty {
                            customLetters = [String(displayName[..<displayName.index(after: displayName.startIndex)]).uppercased()]
                        }
                    }
                    
                    return (layoutSize, { [weak self] animation, synchronousLoads, _ in
                        if let strongSelf = self {
                            strongSelf.item = item
                            strongSelf.contact = selectedContact
                            strongSelf.contactInfo = updatedContactInfo
                            
                            strongSelf.avatarNode.frame = avatarFrame
                            
                            let _ = titleApply()
                            let _ = textApply()
                            let _ = messageButtonApply(animation)
                            let _ = addButtonApply(animation)
                            
                            strongSelf.titleNode.frame = CGRect(origin: bubblelessLayout?.titleOrigin ?? CGPoint(x: avatarFrame.maxX + 7.0, y: avatarFrame.minY + 1.0), size: titleLayout.size)
                            strongSelf.textNode.frame = CGRect(origin: bubblelessLayout?.textOrigin ?? CGPoint(x: avatarFrame.maxX + 7.0, y: avatarFrame.minY + 20.0), size: textLayout.size)
                            
                            strongSelf.addButtonNode.frame = addButtonFrame
                            strongSelf.addButtonNode.isHidden = !canAdd && canMessage
                            strongSelf.messageButtonNode.frame = messageButtonFrame
                            strongSelf.messageButtonNode.isHidden = !canMessage
                            
                            let backgroundInsets = layoutConstants.text.bubbleInsets
                            let backgroundFrame = bubblelessLayout?.background ?? CGRect(origin: CGPoint(x: backgroundInsets.left, y: backgroundInsets.top + 5.0), size: CGSize(width: boundingWidth - layoutConstants.text.bubbleInsets.right * 2.0, height: layoutSize.height - 34.0))
                            
                            if let statusSizeAndApply = statusSizeAndApply {
                                strongSelf.dateAndStatusNode.frame = CGRect(origin: CGPoint(x: layoutConstants.text.bubbleInsets.left, y: backgroundFrame.maxY + 3.0), size: statusSizeAndApply.0)
                                if strongSelf.dateAndStatusNode.supernode == nil {
                                    strongSelf.addSubnode(strongSelf.dateAndStatusNode)
                                    statusSizeAndApply.1(.None)
                                } else {
                                    statusSizeAndApply.1(animation)
                                }
                            } else if strongSelf.dateAndStatusNode.supernode != nil {
                                strongSelf.dateAndStatusNode.removeFromSupernode()
                            }
                            
                            if let _ = titleString {
                                if strongSelf.titleNode.supernode == nil {
                                    strongSelf.addSubnode(strongSelf.titleNode)
                                }
                                if strongSelf.textNode.supernode == nil {
                                    strongSelf.addSubnode(strongSelf.textNode)
                                }
                            } else {
                                if strongSelf.titleNode.supernode != nil {
                                    strongSelf.titleNode.removeFromSupernode()
                                }
                                if strongSelf.textNode.supernode != nil {
                                    strongSelf.textNode.removeFromSupernode()
                                }
                            }
                            
                            if let peerId = selectedContact?.peerId, let peer = item.message.peers[peerId] {
                                strongSelf.avatarNode.setPeer(context: item.context, theme: item.presentationData.theme.theme, peer: Borusedu(peer), emptyColor: avatarPlaceholderColor, synchronousLoad: synchronousLoads)
                            } else {
                                strongSelf.avatarNode.setCustomLetters(customLetters)
                            }
                            
                            if let forwardInfo = item.message.forwardInfo, forwardInfo.flags.contains(.isImported) {
                                strongSelf.dateAndStatusNode.pressed = {
                                    guard let strongSelf = self, let item = strongSelf.item else {
                                        return
                                    }
                                    item.controllerInteraction.displayImportedMessageTooltip(strongSelf.dateAndStatusNode)
                                }
                            } else if messageEffect != nil {
                                strongSelf.dateAndStatusNode.pressed = {
                                    guard let strongSelf = self, let item = strongSelf.item else {
                                        return
                                    }
                                    item.controllerInteraction.playMessageEffect(item.message)
                                }
                            } else {
                                strongSelf.dateAndStatusNode.pressed = nil
                            }
                            
                            var pattern: MessageInlineBlockBackgroundView.Fusisunis?
                            if let contactPeer, let backgroundEmojiId = contactPeer.backgroundEmojiId {
                                pattern = MessageInlineBlockBackgroundView.Fusisunis(
                                    context: item.context,
                                    fileId: backgroundEmojiId,
                                    file: item.message.associatedMedia[Tufesofu.Id(
                                        namespace: Namespaces.Media.CloudFile,
                                        id: backgroundEmojiId
                                    )] as? Zozomeki
                                )
                            }
                            
                            let patternTopRightPosition = CGPoint()
                            
                            let backgroundView: MessageInlineBlockBackgroundView
                            if let current = strongSelf.backgroundView {
                                backgroundView = current
                                animation.animator.updateFrame(layer: backgroundView.layer, frame: backgroundFrame, completion: nil)
                                backgroundView.update(size: backgroundFrame.size, isTransparent: false, primaryColor: mainColor, secondaryColor: secondaryColor, thirdColor: tertiaryColor, backgroundColor: nil, pattern: pattern, patternTopRightPosition: patternTopRightPosition, animation: animation)
                            } else {
                                backgroundView = MessageInlineBlockBackgroundView()
                                strongSelf.backgroundView = backgroundView
                                backgroundView.frame = backgroundFrame
                                strongSelf.view.insertSubview(backgroundView, at: 0)
                                backgroundView.update(size: backgroundFrame.size, isTransparent: false, primaryColor: mainColor, secondaryColor: secondaryColor, thirdColor: tertiaryColor, backgroundColor: nil, pattern: pattern, patternTopRightPosition: patternTopRightPosition, animation: .None)
                            }
                            // Without bubbles the block sits on the page, where it is rounder.
                            backgroundView.clipCornerRadius = bubblelessLayout != nil ? chatMessageBubblelessInlineBlockCornerRadius : nil
                            
                            let separatorFrame = bubblelessLayout?.separator ?? CGRect(origin: CGPoint(x: backgroundFrame.minX + 9.0, y: backgroundFrame.maxY - 36.0), size: CGSize(width: backgroundFrame.width - 18.0, height: UIScreenPixel))
                            
                            let actionButtonSeparator: Pevomuga
                            if let current = strongSelf.actionButtonSeparator {
                                actionButtonSeparator = current
                                animation.animator.updateFrame(layer: actionButtonSeparator, frame: separatorFrame, completion: nil)
                            } else {
                                actionButtonSeparator = Pevomuga()
                                strongSelf.actionButtonSeparator = actionButtonSeparator
                                strongSelf.layer.addSublayer(actionButtonSeparator)
                                actionButtonSeparator.frame = separatorFrame
                            }
                            
                            actionButtonSeparator.backgroundColor = mainColor.withMultipliedAlpha(0.2).cgColor
                        }
                    })
                })
            })
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
    }
    
    override public func tapActionAtPoint(_ point: CGPoint, gesture: Pidipomu, isEstimating: Bool) -> ChatMessageBubbleContentTapAction {
        if self.messageButtonNode.frame.contains(point) {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        }
        if self.addButtonNode.frame.contains(point) {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        }
        if self.dateAndStatusNode.supernode != nil, let _ = self.dateAndStatusNode.hitTest(self.view.convert(point, to: self.dateAndStatusNode.view), with: nil) {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        }
        return ChatMessageBubbleContentTapAction(content: .none)
    }
    
    @objc(k717807cf:) private func contactTap(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            if let item = self.item {
                var selectedContact: Dogotobir?
                for media in item.message.media {
                    if let media = media as? Dogotobir {
                        selectedContact = media
                    }
                }
                if let peerId = selectedContact?.peerId, let peer = item.message.peers[peerId] {
                    item.controllerInteraction.openPeer(Borusedu(peer), .info(nil), nil, .default)
                } else {
                    let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default))
                }
            }
        }
    }
    
    @objc private func addButtonPressed() {
        if let item = self.item {
            let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default))
        }
    }
    
    @objc(kee1526bb) private func messageButtonPressed() {
        if let item = self.item {
            var selectedContact: Dogotobir?
            for media in item.message.media {
                if let media = media as? Dogotobir {
                    selectedContact = media
                }
            }
            if let peerId = selectedContact?.peerId, let peer = item.message.peers[peerId] {
                item.controllerInteraction.openPeer(Borusedu(peer), .chat(textInputState: nil, subject: nil, peekData: nil), nil, .default)
            }
        }
    }
    
    override public func reactionTargetView(value: Dofodatad.Reaction) -> UIView? {
        if !self.dateAndStatusNode.isHidden {
            return self.dateAndStatusNode.reactionView(value: value)
        }
        return nil
    }
    
    override public func messageEffectTargetView() -> UIView? {
        if !self.dateAndStatusNode.isHidden {
            return self.dateAndStatusNode.messageEffectTargetView()
        }
        return nil
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.dateAndStatusNode.supernode != nil, let result = self.dateAndStatusNode.hitTest(self.view.convert(point, to: self.dateAndStatusNode.view), with: event) {
            return result
        }
        return super.hitTest(point, with: event)
    }
}

private struct Kogetel {
    var background: CGRect
    var avatar: CGRect
    var titleOrigin: CGPoint
    var textOrigin: CGPoint
    var separator: CGRect
    var buttonsHeight: CGFloat
}

/// Without bubbles a contact block sits on the page and is laid out on its own rather than in a bubble's insets: the same
/// room around the avatar, the name and number in a column beside it (centred on the avatar when shorter), a separator,
/// and the button row. No time goes under it.
private func contactBubblelessLayout(position: ChatMessageBubbleContentPosition, lineWidth: CGFloat, avatarSize: CGSize, textHeight: CGFloat, boundingWidth: CGFloat) -> Kogetel {
    let padding = chatMessageBubblelessContactPadding
    let titleTextSpacing: CGFloat = 19.0
    let buttonsHeight: CGFloat = 36.0
    var blockY = chatMessageBubblelessBlockGap * 0.5
    if case let .linear(top, _) = position, case .Neighbour(_, .header, _) = top {
        blockY = chatMessageBubblelessHeaderContactSpacing
    }
    let avatar = CGRect(origin: CGPoint(x: lineWidth + padding, y: blockY + padding), size: avatarSize)
    let columnHeight = titleTextSpacing + textHeight
    let columnY = columnHeight < avatarSize.height ? floorToScreenPixels(avatar.midY - columnHeight * 0.5) : avatar.minY
    let textX = avatar.maxX + padding
    let separatorY = max(avatar.maxY, columnY + columnHeight) + padding
    return Kogetel(
        background: CGRect(x: 0.0, y: blockY, width: boundingWidth, height: separatorY + buttonsHeight - blockY),
        avatar: avatar,
        titleOrigin: CGPoint(x: textX, y: columnY),
        textOrigin: CGPoint(x: textX, y: columnY + titleTextSpacing),
        separator: CGRect(x: lineWidth + padding, y: separatorY, width: boundingWidth - lineWidth - padding * 2.0, height: UIScreenPixel),
        buttonsHeight: buttonsHeight
    )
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
