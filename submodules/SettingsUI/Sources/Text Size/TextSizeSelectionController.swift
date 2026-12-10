import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TKRender
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Zutozu
import Nopile
import Sasevo
import Vivuzo
import Gireda
import Tilunat
import Rosite

public enum Masama: Fikevos, Equatable {
    case useSystem

    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Masama, self == other {
            return true
        } else {
            return false
        }
    }
}

private func generateMaskImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 1.0, height: 80.0), opaque: false, rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        let gradientColors = [color.withAlphaComponent(0.0).cgColor, color.cgColor, color.cgColor] as CFArray
        
        var locations: [CGFloat] = [0.0, 0.75, 1.0]
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: &locations)!
        
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: 80.0), options: CGGradientDrawingOptions())
    })
}

private final class Mivisefoz: TKDisplayNode, TKScrollViewDelegate {
    private let context: AccountContext
    private let focusOnItemTag: Masama?
    
    private var presentationThemeSettings: Zagusuk
    private var presentationData: Gasutu
    
    private let animationCache: AnimationCache
    private let animationRenderer: MultiAnimationRenderer
    
    private let referenceTimestamp: Int32
    
    private let scrollNode: TKScrollNode
    private let pageControlBackgroundNode: TKDisplayNode
    private let pageControlNode: Nomeguz
    
    private let chatListBackgroundNode: TKDisplayNode
    private var chatNodes: [ListViewItemNode]?
    private let maskNode: TKImageNode
    private let maskFillNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let chatBackgroundNode: WallpaperBackgroundNode
    private let messagesContainerNode: TKDisplayNode
    private var dateHeaderNode: Satema?
    private var messageNodes: [ListViewItemNode]?
    private let toolbarNode: Tusupeve
    
    private var validLayout: (Vilenilo, CGFloat)?
    
    init(context: AccountContext, presentationThemeSettings: Zagusuk, focusOnItemTag: Masama?, dismiss: @escaping () -> Void, apply: @escaping (Bool, Robutefi, Robutefi, Bool) -> Void) {
        self.context = context
        self.focusOnItemTag = focusOnItemTag
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationThemeSettings = presentationThemeSettings
        
        self.animationCache = context.animationCache
        self.animationRenderer = context.animationRenderer
        
        let calendar = Calendar(identifier: .gregorian)
        var components = calendar.dateComponents(Set([.era, .year, .month, .day, .hour, .minute, .second]), from: Date())
        components.hour = 13
        components.minute = 0
        components.second = 0
        self.referenceTimestamp = Int32(calendar.date(from: components)?.timeIntervalSince1970 ?? 0.0)
        
        self.scrollNode = TKScrollNode()
        
        self.pageControlBackgroundNode = TKDisplayNode()
        self.pageControlBackgroundNode.backgroundColor = UIColor(rgb: 0x000000, alpha: 0.3)
        self.pageControlBackgroundNode.cornerRadius = 10.5
        
        self.pageControlNode = Nomeguz(dotSpacing: 7.0, dotColor: .white, inactiveDotColor: UIColor.white.withAlphaComponent(0.4))
    
        self.chatListBackgroundNode = TKDisplayNode()
        self.chatBackgroundNode = createWallpaperBackgroundNode(context: context, forChatDisplay: false)
        self.chatBackgroundNode.displaysAsynchronously = false
        
        self.messagesContainerNode = TKDisplayNode()
        self.messagesContainerNode.clipsToBounds = true
        self.messagesContainerNode.transform = CATransform3DMakeScale(1.0, -1.0, 1.0)
        
        self.chatBackgroundNode.update(wallpaper: self.presentationData.chatWallpaper, animated: false)
        self.chatBackgroundNode.updateBubbleTheme(bubbleTheme: self.presentationData.theme, bubbleCorners: self.presentationData.chatBubbleCorners)
                        
        // Decided once for the screen, so that picking Default does not take the choice away under the finger.
        let showsFontChoice = showsBubbleFreeModeSetting(isBubbleFreeModeAvailable: isBubbleFreeModeAvailable(appConfiguration: context.currentAppConfiguration.with { $0 }), isInUse: presentationThemeSettings.chatBubbleSettings.serifMessageFont)
        self.toolbarNode = Tusupeve(presentationThemeSettings: self.presentationThemeSettings, presentationData: self.presentationData, showsFontChoice: showsFontChoice, focusOnItemTag: focusOnItemTag)
                
        self.maskNode = TKImageNode()
        self.maskNode.displaysAsynchronously = false
        self.maskNode.displayWithoutProcessing = true
        self.maskNode.contentMode = .scaleToFill
        
        self.maskFillNode = TKDisplayNode()
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.backgroundColor = self.presentationData.theme.rootController.tabBar.separatorColor
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        
        self.chatListBackgroundNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.maskNode.image = generateMaskImage(color: self.presentationData.theme.chatList.backgroundColor)
        self.maskFillNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.pageControlNode.isUserInteractionEnabled = false
        self.pageControlNode.pagesCount = 2
        // VoiceOver: the chat and chat-list previews (sample messages on the wallpaper) and their page dots only
        // illustrate the chosen size; the slider and buttons are the screen.
        self.scrollNode.accessibilityElementsHidden = true
        self.pageControlNode.accessibilityElementsHidden = true
        self.pageControlBackgroundNode.accessibilityElementsHidden = true
        
        self.addSubnode(self.scrollNode)
        self.chatListBackgroundNode.addSubnode(self.maskNode)
        self.chatListBackgroundNode.addSubnode(self.maskFillNode)
        self.addSubnode(self.pageControlBackgroundNode)
        self.addSubnode(self.pageControlNode)
        self.addSubnode(self.toolbarNode)
        
        self.scrollNode.addSubnode(self.chatListBackgroundNode)
        self.scrollNode.addSubnode(self.chatBackgroundNode)
        self.scrollNode.addSubnode(self.messagesContainerNode)
        
        self.addSubnode(self.separatorNode)
        
        self.toolbarNode.cancel = {
            dismiss()
        }
        var dismissed = false
        self.toolbarNode.done = { [weak self] in
            guard let strongSelf = self else {
                return
            }
            if !dismissed {
                dismissed = true
                apply(strongSelf.presentationThemeSettings.useSystemFont, strongSelf.presentationThemeSettings.fontSize, strongSelf.presentationThemeSettings.listsFontSize, strongSelf.presentationThemeSettings.chatBubbleSettings.serifMessageFont)
            }
        }
        self.toolbarNode.updateUseSystemFont = { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            strongSelf.presentationThemeSettings.useSystemFont = value
            strongSelf.updatePresentationThemeSettings(strongSelf.presentationThemeSettings)
        }
        self.toolbarNode.updateSerifMessageFont = { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            strongSelf.presentationThemeSettings.chatBubbleSettings.serifMessageFont = value
            strongSelf.updatePresentationThemeSettings(strongSelf.presentationThemeSettings)
        }
        self.toolbarNode.updateCustomFontSize = { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            switch strongSelf.toolbarNode.customMode {
            case .chat:
                strongSelf.presentationThemeSettings.fontSize = value
            case .list:
                strongSelf.presentationThemeSettings.listsFontSize = value
            }
            strongSelf.updatePresentationThemeSettings(strongSelf.presentationThemeSettings)
        }
          
        let _ = (chatServiceBackgroundColor(wallpaper: self.presentationData.chatWallpaper, mediaBox: context.account.postbox.mediaBox)
        |> deliverOnMainQueue).start(next: { [weak self] serviceColor in
            self?.pageControlBackgroundNode.backgroundColor = serviceColor
        })
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.scrollNode.view.disablesInteractiveTransitionGestureRecognizer = true
        self.scrollNode.view.showsHorizontalScrollIndicator = false
        self.scrollNode.view.isPagingEnabled = true
        self.scrollNode.view.delegate = self.wrappedScrollViewDelegate
        self.scrollNode.view.scrollsToTop = false
        self.pageControlNode.setPage(0.0)
    }
    
    func updateFontSize() {
        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let bounds = scrollView.bounds
        if !bounds.width.isZero {
            self.pageControlNode.setPage(scrollView.contentOffset.x / bounds.width)
            let pageIndex = Int(round(scrollView.contentOffset.x / bounds.width))
            let customMode: Mazonoto = pageIndex >= 1 ? .list : .chat
            if customMode != self.toolbarNode.customMode {
                self.toolbarNode.setCustomMode(customMode)
                if let (layout, navigationBarHeight) = self.validLayout {
                    self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                    self.recursivelyEnsureDisplaySynchronously(true)
                }
            }
        }
    }
    
    func animateIn(completion: (() -> Void)? = nil) {
        if let (layout, _) = self.validLayout, case .compact = layout.metrics.widthClass {
            self.layer.animatePosition(from: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), to: self.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring)
        }
    }
    
    func animateOut(completion: (() -> Void)? = nil) {
        if let (layout, _) = self.validLayout, case .compact = layout.metrics.widthClass {
            self.layer.animatePosition(from: self.layer.position, to: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { _ in
                completion?()
            })
        } else {
            completion?()
        }
    }
    
    private func updateChatsLayout(layout: Vilenilo, topInset: CGFloat, transition: Baseven) {
        var items: [Ninavufo] = []
        
        let interaction = Zovadeso(context: self.context, animationCache: self.animationCache, animationRenderer: self.animationRenderer, activateSearch: {}, peerSelected: { _, _, _, _, _ in }, disabledPeerSelected: { _, _, _ in }, togglePeerSelected: { _, _ in }, togglePeersSelection: { _, _ in }, additionalCategorySelected: { _ in
        }, messageSelected: { _, _, _, _ in}, groupSelected: { _ in }, addContact: { _ in }, setPeerIdWithRevealedOptions: { _, _ in }, setItemPinned: { _, _ in }, setPeerMuted: { _, _ in }, setPeerThreadMuted: { _, _, _ in }, deletePeer: { _, _ in }, deletePeerThread: { _, _ in }, setPeerThreadStopped: { _, _, _ in }, setPeerThreadPinned: { _, _, _ in }, setPeerThreadHidden: { _, _, _ in }, updatePeerGrouping: { _, _ in }, togglePeerMarkedUnread: { _, _ in}, toggleArchivedFolderHiddenByDefault: {}, toggleThreadsSelection: { _, _ in }, hidePsa: { _ in
        }, activateChatPreview: { _, _, _, gesture, _ in
            gesture?.cancel()
        }, present: { _ in }, openForumThread: { _, _ in }, openStorageManagement: {}, openPasswordSetup: {}, openPremiumIntro: {}, openPremiumGift: { _, _ in }, openPremiumManagement: {}, openActiveSessions: {
        }, openBirthdaySetup: {
        }, performActiveSessionAction: { _, _ in
        }, performBotConnectionReviewAction: { _, _ in
        }, openChatFolderUpdates: {}, hideChatFolderUpdates: {
        }, openStories: { _, _ in
        }, openStarsTopup: { _ in
        }, editPeer: { _ in
        }, openWebApp: { _ in
        }, openPhotoSetup: {
        }, openAdInfo: { _, _ in
        }, openAccountFreezeInfo: {
        }, openUrl: { _ in
        })

        let chatListPresentationData = Sarumudan(theme: self.presentationData.theme, fontSize: self.presentationData.listsFontSize, strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, nameSortOrder: self.presentationData.nameSortOrder, nameDisplayOrder: self.presentationData.nameDisplayOrder, disableAnimations: true)

        func makeChatListItem(
            peer: Borusedu,
            author: Borusedu,
            timestamp: Int32,
            text: String,
            isPinned: Bool = false,
            presenceTimestamp: Int32? = nil,
            hasInputActivity: Bool = false,
            unreadCount: Int32 = 0
        ) -> Ninavufo {
            return Ninavufo(
                presentationData: chatListPresentationData,
                context: self.context,
                chatListLocation: .chatList(groupId: .root),
                filterData: nil,
                index: .chatList(EngineChatListIndex(pinningIndex: isPinned ? 0 : nil, messageIndex: Zinulunug.Index(id: Zinulunug.Id(peerId: peer.id, namespace: Namespaces.Message.Cloud, id: 0), timestamp: timestamp))),
                content: .peer(Tadelagos.PeerData(
                    messages: [
                        Zinulunug(
                            stableId: 0,
                            stableVersion: 0,
                            id: Zinulunug.Id(peerId: peer.id, namespace: Namespaces.Message.Cloud, id: 0),
                            globallyUniqueId: nil,
                            groupingKey: nil,
                            groupInfo: nil,
                            threadId: nil,
                            timestamp: timestamp,
                            flags: author.id == peer.id ? [.Incoming] : [],
                            tags: [],
                            globalTags: [],
                            localTags: [],
                            customTags: [],
                            forwardInfo: nil,
                            author: author,
                            text: text,
                            attributes: [],
                            media: [],
                            peers: [:],
                            associatedMessages: [:],
                            associatedMessageIds: [],
                            associatedMedia: [:],
                            associatedThreadInfo: nil,
                            associatedStories: [:]
                        )
                    ],
                    peer: Tesesus(peer: peer),
                    threadInfo: nil,
                    combinedReadState: Rugaki(incomingReadId: 1000, outgoingReadId: 1000, count: unreadCount, markedUnread: false),
                    isRemovedFromTotalUnreadCount: false,
                    presence: presenceTimestamp.flatMap { presenceTimestamp in
                        Borusedu.Rinoka(status: .present(until: presenceTimestamp + 1000), lastActivity: presenceTimestamp)
                    },
                    hasUnseenMentions: false,
                    hasUnseenReactions: false,
                    hasUnseenPollVotes: false,
                    draftState: nil,
                    mediaDraftContentType: nil,
                    inputActivities: hasInputActivity ? [(author, .typingText)] : [],
                    promoInfo: nil,
                    ignoreUnreadBadge: false,
                    displayAsMessage: false,
                    hasFailedMessages: false,
                    forumTopicData: nil,
                    topForumTopicItems: [],
                    autoremoveTimeout: nil,
                    storyState: nil,
                    requiresPremiumForMessaging: false,
                    displayAsTopicList: false,
                    tags: []
                )),
                editing: false,
                hasActiveRevealControls: false,
                selected: false,
                header: nil,
                enabledContextActions: nil,
                hiddenOffset: false,
                interaction: interaction
            )
        }

        let selfPeer: Borusedu = .user(Veponis(id: self.context.account.peerId, accessHash: nil, firstName: nil, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
        let peer1: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1)), accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_ChatList_1_Name, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
        let peer2: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(2)), accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_ChatList_2_Name, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
        let peer3: Borusedu = .channel(Rovekuzon(id: Borusedu.Id(namespace: Namespaces.Peer.CloudChannel, id: Borusedu.Id.Id._internalFromInt64Value(3)), accessHash: nil, title: self.presentationData.strings.Appearance_ThemePreview_ChatList_3_Name, username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .group(.init(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil))
        let peer3Author: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(4)), accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_ChatList_3_AuthorName, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
        let peer4: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(4)), accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_ChatList_4_Name, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
        let peer5: Borusedu = .channel(Rovekuzon(id: Borusedu.Id(namespace: Namespaces.Peer.CloudChannel, id: Borusedu.Id.Id._internalFromInt64Value(5)), accessHash: nil, title: self.presentationData.strings.Appearance_ThemePreview_ChatList_5_Name, username: nil, photo: [], creationDate: 0, version: 0, participationStatus: .member, info: .broadcast(.init(flags: [])), flags: [], restrictionInfo: nil, adminRights: nil, bannedRights: nil, defaultBannedRights: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, emojiStatus: nil, approximateBoostLevel: nil, subscriptionUntilDate: nil, verificationIconFileId: nil, sendPaidMessageStars: nil, linkedMonoforumId: nil))
        let peer6: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.SecretChat, id: Borusedu.Id.Id._internalFromInt64Value(5)), accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_ChatList_6_Name, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))

        let timestamp = self.referenceTimestamp

        let timestamp1 = timestamp + 120
        items.append(makeChatListItem(
            peer: peer1,
            author: selfPeer,
            timestamp: timestamp1,
            text: self.presentationData.strings.Appearance_ThemePreview_ChatList_1_Text,
            isPinned: true
        ))

        let presenceTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970 + 60 * 60)
        let timestamp2 = timestamp + 3660
        items.append(makeChatListItem(
            peer: peer2,
            author: peer2,
            timestamp: timestamp2,
            text: "",
            presenceTimestamp: presenceTimestamp,
            hasInputActivity: true
        ))

        let timestamp3 = timestamp + 3200
        items.append(makeChatListItem(
            peer: peer3,
            author: peer3Author,
            timestamp: timestamp3,
            text: self.presentationData.strings.Appearance_ThemePreview_ChatList_3_Text
        ))

        let timestamp4 = timestamp + 3000
        items.append(makeChatListItem(
            peer: peer4,
            author: peer4,
            timestamp: timestamp4,
            text: self.presentationData.strings.Appearance_ThemePreview_ChatList_4_Text
        ))

        let timestamp5 = timestamp + 1000
        items.append(makeChatListItem(
            peer: peer5,
            author: peer5,
            timestamp: timestamp5,
            text: self.presentationData.strings.Appearance_ThemePreview_ChatList_5_Text
        ))

        items.append(makeChatListItem(
            peer: peer6,
            author: peer6,
            timestamp: timestamp - 360,
            text: self.presentationData.strings.Appearance_ThemePreview_ChatList_6_Text,
            unreadCount: 1
        ))
        
        let width: CGFloat
        if case .regular = layout.metrics.widthClass {
            width = layout.size.width / 2.0
        } else {
            width = layout.size.width
        }
        
        let params = Zivokos(width: width, leftInset: layout.safeInsets.left, rightInset: layout.safeInsets.right, availableHeight: layout.size.height)
        if let chatNodes = self.chatNodes {
            for i in 0 ..< items.count {
                let itemNode = chatNodes[i]
                items[i].updateNode(async: { $0() }, node: {
                    return itemNode
                }, params: params, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), animation: .None, completion: { (layout, apply) in
                    let nodeFrame = CGRect(origin: itemNode.frame.origin, size: CGSize(width: width, height: layout.size.height))
                    
                    itemNode.contentSize = layout.contentSize
                    itemNode.insets = layout.insets
                    itemNode.frame = nodeFrame
                    itemNode.isUserInteractionEnabled = false
                    
                    apply(Minirir())
                })
            }
        } else {
            var chatNodes: [ListViewItemNode] = []
            for i in 0 ..< items.count {
                var itemNode: ListViewItemNode?
                items[i].nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), completion: { node, apply in
                    itemNode = node
                    apply().1(Minirir())
                })
                itemNode!.isUserInteractionEnabled = false
                chatNodes.append(itemNode!)
                if self.maskNode.supernode != nil {
                    self.chatListBackgroundNode.insertSubnode(itemNode!, belowSubnode: self.maskNode)
                } else {
                    self.chatListBackgroundNode.addSubnode(itemNode!)
                }
            }
            self.chatNodes = chatNodes
        }
        
        if let chatNodes = self.chatNodes {
            var topOffset: CGFloat = topInset
            for itemNode in chatNodes {
                transition.updateFrame(node: itemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: topOffset), size: itemNode.frame.size))
                topOffset += itemNode.frame.height
            }
        }
    }
    
    private func updateMessagesLayout(layout: Vilenilo, bottomInset: CGFloat, transition: Baseven) {
        let headerItem = self.context.sharedContext.makeChatMessageDateHeaderItem(context: self.context, timestamp:  self.referenceTimestamp, theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder)
        
        var items: [Bonepigeg] = []
        let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))
        let otherPeerId = self.context.account.peerId
        var peers = EngineSimpleDictionary<Borusedu.Id, EngineRawPeer>()
        var messages = EngineSimpleDictionary<Zinulunug.Id, EngineRawMessage>()
        peers[peerId] = Veponis(id: peerId, accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_Chat_2_ReplyName, lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: .preset(.blue), backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
        peers[otherPeerId] = Veponis(id: otherPeerId, accessHash: nil, firstName: self.presentationData.strings.Appearance_ThemePreview_Chat_2_ReplyName, lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: .preset(.blue), backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
        
        let replyMessageId = Zinulunug.Id(peerId: peerId, namespace: 0, id: 3)
        messages[replyMessageId] = EngineRawMessage(stableId: 3, stableVersion: 0, id: replyMessageId, globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66000, flags: [], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[otherPeerId], text: self.presentationData.strings.Appearance_ThemePreview_Chat_1_Text, attributes: [], media: [], peers: peers, associatedMessages: EngineSimpleDictionary(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        
        let message1 = EngineRawMessage(stableId: 4, stableVersion: 0, id: Zinulunug.Id(peerId: otherPeerId, namespace: 0, id: 4), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66003, flags: [], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[otherPeerId], text: self.presentationData.strings.Appearance_ThemePreview_Chat_3_Text, attributes: [], media: [], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message1)], theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.chatBackgroundNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        
        let message2 = EngineRawMessage(stableId: 3, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: 0, id: 3), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66002, flags: [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[peerId], text: self.presentationData.strings.Appearance_ThemePreview_Chat_2_Text, attributes: [Mozulivam(messageId: replyMessageId, threadMessageId: nil, quote: nil, isQuote: false, innerSubject: nil)], media: [], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message2)], theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.chatBackgroundNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        
        let waveformBase64 = tlkLit("5tcbhr4z4zqcbr6446aiit23cyqhne6ykotlqsjbjzalfugqhzhlnhdu4uaxlush43i6wmmdnhzbrqz3hfyx4rs6pcnaw5donuievog4ecjeflqp5nfpbqvpkcianxrsbtymipryhomkjivzpfr6pmfcf4rnoam6odocyrahrima37dat4qcyomhzfib762ogbgv2sypfgdhn7goiiyu7c5iyodf6m2b7enk5vdormcalhmldh5cupg3lrcee7zcsszsixh3xp2h6w6yek3uwfl5zqke7aqyf6kazgcymwjafrfi5wd6b2ao7zwihyszqmxdokonv6prbzskp2zavjxavlvqudndvkhalela5nz5fklhflcnp3jo7nlqgh456wk5wbws2k6fnsoud6lvyf773t5ct2avnflssqh2iohfs")
        let voiceAttributes: [Pesogul] = [.Audio(isVoice: true, duration: 23, title: nil, performer: nil, waveform: Data(base64Encoded: waveformBase64)!)]
        let voiceMedia = Zozomeki(fileId: Tufesofu.Id(namespace: 0, id: 0), partialReference: nil, resource: Noduvudu(fileId: 0), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "audio/ogg", size: 0, attributes: voiceAttributes, alternativeRepresentations: [])
        
        let message3 = EngineRawMessage(stableId: 1, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: 0, id: 1), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66001, flags: [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[peerId], text: "", attributes: [], media: [voiceMedia], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message3)], theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: FileMediaResourceStatus(mediaStatus: .playbackStatus(.paused), fetchStatus: .Local), tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.chatBackgroundNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        
        let message4 = EngineRawMessage(stableId: 2, stableVersion: 0, id: Zinulunug.Id(peerId: otherPeerId, namespace: 0, id: 2), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66001, flags: [], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[otherPeerId], text: self.presentationData.strings.Appearance_ThemePreview_Chat_1_Text, attributes: [], media: [], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message4)], theme: self.presentationData.theme, strings: self.presentationData.strings, wallpaper: self.presentationData.chatWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.chatBackgroundNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        
        let width: CGFloat
        if case .regular = layout.metrics.widthClass {
            width = layout.size.width / 2.0
        } else {
            width = layout.size.width
        }
        
        let params = Zivokos(width: width, leftInset: layout.safeInsets.left, rightInset: layout.safeInsets.right, availableHeight: layout.size.height)
        if let messageNodes = self.messageNodes {
            for i in 0 ..< items.count {
                let itemNode = messageNodes[i]
                items[i].updateNode(async: { $0() }, node: {
                    return itemNode
                }, params: params, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), animation: .None, completion: { (layout, apply) in
                    let nodeFrame = CGRect(origin: itemNode.frame.origin, size: CGSize(width: width, height: layout.size.height))
                    
                    itemNode.contentSize = layout.contentSize
                    itemNode.insets = layout.insets
                    itemNode.frame = nodeFrame
                    itemNode.isUserInteractionEnabled = false
                    
                    apply(Minirir())
                })
            }
        } else {
            var messageNodes: [ListViewItemNode] = []
            for i in 0 ..< items.count {
                var itemNode: ListViewItemNode?
                items[i].nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), completion: { node, apply in
                    itemNode = node
                    apply().1(Minirir())
                })
                itemNode!.subnodeTransform = CATransform3DMakeScale(-1.0, 1.0, 1.0)
                itemNode!.isUserInteractionEnabled = false
                messageNodes.append(itemNode!)
                self.messagesContainerNode.addSubnode(itemNode!)
            }
            self.messageNodes = messageNodes
        }
        
        var bottomOffset: CGFloat = 9.0 + bottomInset
        if let messageNodes = self.messageNodes {
            for itemNode in messageNodes {
                transition.updateFrame(node: itemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: bottomOffset), size: itemNode.frame.size))
                bottomOffset += itemNode.frame.height
                itemNode.updateFrame(itemNode.frame, within: layout.size)
            }
        }
        
        let dateHeaderNode: Satema
        if let currentDateHeaderNode = self.dateHeaderNode {
            dateHeaderNode = currentDateHeaderNode
            headerItem.updateNode(dateHeaderNode, previous: nil, next: headerItem)
        } else {
            dateHeaderNode = headerItem.node(synchronousLoad: true)
            dateHeaderNode.subnodeTransform = CATransform3DMakeScale(-1.0, 1.0, 1.0)
            self.messagesContainerNode.addSubnode(dateHeaderNode)
            self.dateHeaderNode = dateHeaderNode
        }
        
        transition.updateFrame(node: dateHeaderNode, frame: CGRect(origin: CGPoint(x: 0.0, y: bottomOffset), size: CGSize(width: layout.size.width, height: headerItem.height)))
        dateHeaderNode.updateLayout(size: self.messagesContainerNode.frame.size, leftInset: layout.safeInsets.left, rightInset: layout.safeInsets.right, transition: .immediate)
    }
    
    func updatePresentationThemeSettings(_ presentationThemeSettings: Zagusuk) {
        let fontSize: Robutefi
        let listsFontSize: Robutefi
        if presentationThemeSettings.useSystemFont {
            let pointSize = UIFont.preferredFont(forTextStyle: .body).pointSize
            fontSize = Robutefi(systemFontSize: pointSize)
            listsFontSize = fontSize
        } else {
            fontSize = presentationThemeSettings.fontSize
            listsFontSize = presentationThemeSettings.listsFontSize
        }
        self.presentationData = self.presentationData.withFontSizes(chatFontSize: fontSize, listsFontSize: listsFontSize)
        var chatBubbleCorners = self.presentationData.chatBubbleCorners
        chatBubbleCorners.serifMessageText = presentationThemeSettings.chatBubbleSettings.serifMessageFont
        self.presentationData = self.presentationData.withChatBubbleCorners(chatBubbleCorners)
        self.toolbarNode.updatePresentationData(presentationData: self.presentationData)
        self.toolbarNode.updatePresentationThemeSettings(presentationThemeSettings: self.presentationThemeSettings)
        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
            self.recursivelyEnsureDisplaySynchronously(true)
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.validLayout = (layout, navigationBarHeight)
        
        let bounds = CGRect(origin: CGPoint(), size: layout.size)
        self.scrollNode.frame = bounds
        
        let toolbarHeight = self.toolbarNode.updateLayout(width: layout.size.width, bottomInset: layout.intrinsicInsets.bottom, layout: layout, transition: transition)
        
        self.chatListBackgroundNode.frame = CGRect(x: bounds.width, y: 0.0, width: bounds.width, height: bounds.height)
        var chatFrame = CGRect(x: 0.0, y: 0.0, width: bounds.width, height: bounds.height)
        
        let bottomInset: CGFloat
        if case .regular = layout.metrics.widthClass {
            self.chatListBackgroundNode.frame = CGRect(x: 0.0, y: 0.0, width: bounds.width / 2.0, height: bounds.height)
            chatFrame = CGRect(x: bounds.width / 2.0, y: 0.0, width: bounds.width / 2.0, height: bounds.height)
            self.scrollNode.view.contentSize = CGSize(width: bounds.width, height: bounds.height)
            
            self.pageControlNode.isHidden = true
            self.pageControlBackgroundNode.isHidden = true
            self.separatorNode.isHidden = false
            
            self.separatorNode.frame = CGRect(x: bounds.width / 2.0, y: 0.0, width: UIScreenPixel, height: bounds.height - toolbarHeight)
            
            bottomInset = 0.0
        } else {
            self.chatListBackgroundNode.frame = CGRect(x: bounds.width, y: 0.0, width: bounds.width, height: bounds.height)
            chatFrame = CGRect(x: 0.0, y: 0.0, width: bounds.width, height: bounds.height)
            self.scrollNode.view.contentSize = CGSize(width: bounds.width * 2.0, height: bounds.height)
            
            self.pageControlNode.isHidden = false
            self.pageControlBackgroundNode.isHidden = false
            self.separatorNode.isHidden = true
            
            bottomInset = 37.0
        }
        
        self.chatBackgroundNode.frame = chatFrame
        self.chatBackgroundNode.updateLayout(size: chatFrame.size, displayMode: .aspectFill, transition: transition)
        self.messagesContainerNode.frame = chatFrame
        
        transition.updateFrame(node: self.toolbarNode, frame: CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - toolbarHeight), size: CGSize(width: layout.size.width, height: toolbarHeight + layout.intrinsicInsets.bottom)))
        
        self.updateChatsLayout(layout: layout, topInset: navigationBarHeight, transition: transition)
        self.updateMessagesLayout(layout: layout, bottomInset: toolbarHeight + bottomInset, transition: transition)
        
        let pageControlSize = self.pageControlNode.measure(CGSize(width: bounds.width, height: 100.0))
        let pageControlFrame = CGRect(origin: CGPoint(x: layout.safeInsets.left + floor((bounds.width - layout.safeInsets.left - layout.safeInsets.right - pageControlSize.width) / 2.0), y: layout.size.height - toolbarHeight - 28.0), size: pageControlSize)
        self.pageControlNode.frame = pageControlFrame
        self.pageControlBackgroundNode.frame = CGRect(x: pageControlFrame.minX - 7.0, y: pageControlFrame.minY - 7.0, width: pageControlFrame.width + 14.0, height: 21.0)
        
        transition.updateFrame(node: self.maskNode, frame: CGRect(x: 0.0, y: layout.size.height - toolbarHeight - 80.0, width: bounds.width, height: 80.0))
        transition.updateFrame(node: self.maskFillNode, frame: CGRect(x: 0.0, y: layout.size.height - toolbarHeight, width: bounds.width, height: toolbarHeight))
    }
}

final class Lerekoz: ViewController {
    private let context: AccountContext
    private let focusOnItemTag: Masama?
    
    private var controllerNode: Mivisefoz {
        return self.displayNode as! Mivisefoz
    }
        
    private var didPlayPresentationAnimation = false
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private var presentationThemeSettings: Zagusuk
    private var presentationThemeSettingsDisposable: Zinetu?
    
    private var disposable: Zinetu?
    private var applyDisposable = Kuzapedu()

    public init(context: AccountContext, presentationThemeSettings: Zagusuk, focusOnItemTag: Masama? = nil) {
        self.context = context
        self.focusOnItemTag = focusOnItemTag
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationThemeSettings = presentationThemeSettings
        
        super.init(navigationBarPresentationData: Zitaralav(presentationTheme: self.presentationData.theme, presentationStrings: self.presentationData.strings))
        self._hasGlassStyle = true
        
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true
        self.navigationPresentation = .modal
        
        self.navigationItem.title = self.presentationData.strings.Appearance_TextSize_Title
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.presentationData = presentationData
            }
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.presentationThemeSettingsDisposable?.dispose()
        self.disposable?.dispose()
        self.applyDisposable.dispose()
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let presentationArguments = self.presentationArguments as? Fefirob, !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            if case .modalSheet = presentationArguments.presentationAnimation {
                self.controllerNode.animateIn()
            }
        }
    }
    
    override public func loadDisplayNode() {
        super.loadDisplayNode()
        
        self.displayNode = Mivisefoz(context: self.context, presentationThemeSettings: self.presentationThemeSettings, focusOnItemTag: self.focusOnItemTag, dismiss: { [weak self] in
            if let strongSelf = self {
                strongSelf.dismiss()
            }
        }, apply: { [weak self] useSystemFont, fontSize, listsFontSize, serifMessageFont in
            if let strongSelf = self {
                strongSelf.apply(useSystemFont: useSystemFont, fontSize: fontSize, listsFontSize: listsFontSize, serifMessageFont: serifMessageFont)
            }
        })
        self.displayNodeDidLoad()
    }
    
    private func apply(useSystemFont: Bool, fontSize: Robutefi, listsFontSize: Robutefi, serifMessageFont: Bool) {
        let _ = (updatePresentationThemeSettingsInteractively(accountManager: self.context.sharedContext.accountManager, { current in
            var current = current
            current.useSystemFont = useSystemFont
            current.fontSize = fontSize
            current.listsFontSize = listsFontSize
            current.chatBubbleSettings.serifMessageFont = serifMessageFont
            return current
        })
        |> deliverOnMainQueue).start(completed: { [weak self] in
            self?.dismiss()
        })
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
}

private enum Mazonoto {
    case list
    case chat
}

/// One of the two faces message text can be set in, shown as "Aa" in that face.
private final class Fopipo: TKDisplayNode {
    private let backgroundNode = TKDisplayNode()
    private let sampleNode = Gisesamo()
    private let titleNode = Gisesamo()
    private let buttonNode = Vidovorom()
    
    var pressed: (() -> Void)?
    
    override init() {
        super.init()
        
        self.backgroundNode.cornerRadius = 20.0
        self.backgroundNode.isUserInteractionEnabled = false
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.sampleNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.buttonNode)
        
        self.buttonNode.accessibilityTraits = [.button]
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.backgroundNode.layer.removeAnimation(forKey: "opacity")
                self.backgroundNode.alpha = 0.6
            } else {
                self.backgroundNode.alpha = 1.0
                self.backgroundNode.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
            }
        }
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    @objc private func buttonPressed() {
        self.pressed?()
    }
    
    func update(size: CGSize, sampleFont: UIFont, title: String, isSelected: Bool, theme: Totetudes) {
        self.backgroundNode.frame = CGRect(origin: CGPoint(), size: size)
        self.backgroundNode.backgroundColor = theme.list.itemBlocksBackgroundColor
        self.backgroundNode.borderWidth = isSelected ? 2.0 : 0.0
        self.backgroundNode.borderColor = theme.list.itemAccentColor.cgColor
        
        self.sampleNode.attributedText = NSAttributedString(string: "Aa", font: sampleFont, textColor: theme.list.itemPrimaryTextColor)
        self.titleNode.attributedText = NSAttributedString(string: title, font: Font.regular(13.0), textColor: isSelected ? theme.list.itemAccentColor : theme.list.itemSecondaryTextColor)
        let sampleSize = self.sampleNode.updateLayout(size)
        let titleSize = self.titleNode.updateLayout(size)
        let spacing: CGFloat = 2.0
        let originY = floor((size.height - sampleSize.height - spacing - titleSize.height) * 0.5)
        self.sampleNode.frame = CGRect(origin: CGPoint(x: floor((size.width - sampleSize.width) * 0.5), y: originY), size: sampleSize)
        self.titleNode.frame = CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) * 0.5), y: originY + sampleSize.height + spacing), size: titleSize)
        self.buttonNode.frame = CGRect(origin: CGPoint(), size: size)
        self.buttonNode.accessibilityLabel = title
        self.buttonNode.accessibilityTraits = isSelected ? [.button, .selected] : [.button]
    }
}

private final class Tusupeve: TKDisplayNode {
    private var presentationThemeSettings: Zagusuk
    private var presentationData: Gasutu
    
    // The face message text is set in, above the size.
    private let showsFontChoice: Bool
    private let defaultFontNode = Fopipo()
    private let serifFontNode = Fopipo()
    private let sectionNode = TKDisplayNode()
    private let buttonsNode: Neluro
    
    private var switchItemNode: Bagezova
    private var fontSizeItemNode: Givepi
    
    private(set) var customMode: Mazonoto = .chat
    
    var cancel: (() -> Void)?
    var done: (() -> Void)?
    
    var updateUseSystemFont: ((Bool) -> Void)?
    var updateCustomFontSize: ((Robutefi) -> Void)?
    var updateSerifMessageFont: ((Bool) -> Void)?
    
    init(presentationThemeSettings: Zagusuk, presentationData: Gasutu, showsFontChoice: Bool, focusOnItemTag: Masama?) {
        self.presentationThemeSettings = presentationThemeSettings
        self.presentationData = presentationData
        self.showsFontChoice = showsFontChoice

        self.switchItemNode = Bagezova(type: .regular)
        self.fontSizeItemNode = Givepi()
        
        self.buttonsNode = Neluro(theme: presentationData.theme, strings: presentationData.strings, cancelButtonType: .cancel, doneButtonType: .set)
        
        super.init()
        
        self.sectionNode.clipsToBounds = true
        self.sectionNode.cornerRadius = 26.0
        if #available(iOS 13.0, *) {
            self.sectionNode.layer.cornerCurve = .continuous
        }
        
        if self.showsFontChoice {
            self.addSubnode(self.defaultFontNode)
            self.addSubnode(self.serifFontNode)
        }
        self.addSubnode(self.sectionNode)
        self.sectionNode.addSubnode(self.switchItemNode)
        self.sectionNode.addSubnode(self.fontSizeItemNode)
        self.addSubnode(self.buttonsNode)
        
        self.updatePresentationData(presentationData: self.presentationData)
        
        self.buttonsNode.cancel = { [weak self] in
            self?.cancelPressed()
        }
        self.buttonsNode.done = { [weak self] _ in
            self?.donePressed()
        }
        self.defaultFontNode.pressed = { [weak self] in
            self?.updateSerifMessageFont?(false)
        }
        self.serifFontNode.pressed = { [weak self] in
            self?.updateSerifMessageFont?(true)
        }
        
        if focusOnItemTag == .useSystem {
            self.switchItemNode.displayHighlight()
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self.view || result === self.buttonsNode.view {
            return nil
        }
        return result
    }
    
    func setDoneEnabled(_ enabled: Bool) {
        self.buttonsNode.setDoneEnabled(enabled)
    }
    
    func setCustomMode(_ customMode: Mazonoto) {
        self.customMode = customMode
    }
    
    func updatePresentationData(presentationData: Gasutu) {
        self.sectionNode.backgroundColor = presentationData.theme.list.itemBlocksBackgroundColor
        self.buttonsNode.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
    }
    
    func updatePresentationThemeSettings(presentationThemeSettings: Zagusuk) {
        self.presentationThemeSettings = presentationThemeSettings
    }
    
    func updateLayout(width: CGFloat, bottomInset: CGFloat, layout: Vilenilo, transition: Baseven) -> CGFloat {
        let sideInset: CGFloat = 16.0
        let buttonsSpacing: CGFloat = 12.0
        let buttonsHeight: CGFloat = 52.0
        let sectionLeftInset = max(layout.intrinsicInsets.left, layout.safeInsets.left) + sideInset
        let sectionRightInset = max(layout.intrinsicInsets.right, layout.safeInsets.right) + sideInset
        let sectionWidth = max(1.0, width - sectionLeftInset - sectionRightInset)
        
        var sectionOriginY: CGFloat = 0.0
        if self.showsFontChoice {
            let theme = self.presentationData.theme
            let strings = self.presentationData.strings
            let optionSpacing: CGFloat = 12.0
            let optionSize = CGSize(width: floor((sectionWidth - optionSpacing) * 0.5), height: 84.0)
            let serifMessageFont = self.presentationThemeSettings.chatBubbleSettings.serifMessageFont
            self.defaultFontNode.update(size: optionSize, sampleFont: Font.regular(28.0), title: strings.Appearance_TextSize_FontDefault, isSelected: !serifMessageFont, theme: theme)
            self.serifFontNode.update(size: optionSize, sampleFont: Font.with(size: 28.0, design: .serif), title: strings.Appearance_TextSize_FontSerif, isSelected: serifMessageFont, theme: theme)
            transition.updateFrame(node: self.defaultFontNode, frame: CGRect(origin: CGPoint(x: sectionLeftInset, y: 0.0), size: optionSize))
            transition.updateFrame(node: self.serifFontNode, frame: CGRect(origin: CGPoint(x: sectionLeftInset + sectionWidth - optionSize.width, y: 0.0), size: optionSize))
            sectionOriginY = optionSize.height + buttonsSpacing
        }

        var sectionHeight: CGFloat = 0.0
        
        let switchItem = Mukamo(presentationData: Vuretefa(self.presentationData), systemStyle: .glass, title: self.presentationData.strings.Appearance_TextSize_UseSystem, value: self.presentationThemeSettings.useSystemFont, disableLeadingInset: true, noCorners: true, sectionId: 0, style: .blocks, updated: { [weak self] value in
            self?.updateUseSystemFont?(value)
        })
        let fontSizeItem = Sefanetan(theme: self.presentationData.theme, fontSize: self.customMode == .chat ? self.presentationThemeSettings.fontSize : self.presentationThemeSettings.listsFontSize, enabled: !self.presentationThemeSettings.useSystemFont, disableLeadingInset: true, disableDecorations: true, force: true, sectionId: 0, updated: { [weak self] value in
            self?.updateCustomFontSize?(value)
        }, accessibilityLabel: self.presentationData.strings.Appearance_TextSize_Title)
        
        switchItem.updateNode(async: { f in
            f()
        }, node: {
            return self.switchItemNode
        }, params: Zivokos(width: sectionWidth, leftInset: 0.0, rightInset: 0.0, availableHeight: 1000.0), neighbors: Nelemafi(previous: fontSizeItem.neighborDescriptor, next: fontSizeItem.neighborDescriptor), animation: .None, completion: { layout, apply in
            self.switchItemNode.contentSize = layout.contentSize
            self.switchItemNode.insets = layout.insets
            transition.updateFrame(node: self.switchItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: sectionHeight), size: layout.contentSize))
            sectionHeight += layout.contentSize.height
            apply(Minirir())
        })
        
        fontSizeItem.updateNode(async: { f in
            f()
        }, node: {
            return self.fontSizeItemNode
        }, params: Zivokos(width: sectionWidth, leftInset: 0.0, rightInset: 0.0, availableHeight: 1000.0), neighbors: Nelemafi(previous: switchItem.neighborDescriptor, next: nil), animation: .None, completion: { layout, apply in
            self.fontSizeItemNode.contentSize = layout.contentSize
            self.fontSizeItemNode.insets = layout.insets
            transition.updateFrame(node: self.fontSizeItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: sectionHeight), size: layout.contentSize))
            sectionHeight += layout.contentSize.height
            apply(Minirir())
        })
        
        transition.updateFrame(node: self.sectionNode, frame: CGRect(origin: CGPoint(x: sectionLeftInset, y: sectionOriginY), size: CGSize(width: sectionWidth, height: sectionHeight)))
        
        let buttonsFrame = CGRect(origin: CGPoint(x: 0.0, y: sectionOriginY + sectionHeight + buttonsSpacing), size: CGSize(width: width, height: buttonsHeight))
        transition.updateFrame(node: self.buttonsNode, frame: buttonsFrame)
        self.buttonsNode.updateLayout(size: buttonsFrame.size, layout: layout, transition: transition)
        
        return buttonsFrame.maxY + (bottomInset.isZero ? sideInset : bottomInset)
    }
    
    private func cancelPressed() {
        self.cancel?()
    }
    
    private func donePressed() {
        self.done?()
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
