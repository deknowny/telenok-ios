import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Refazatos
import TlkLook
import AppBundle
import Zutozu
import TlkAccountHub
import TlkKernel

final class Tisefi: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let accountPeer: Borusedu
    let message: Zinulunug
    let count: Int
    let action: (() -> Void)?
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        accountPeer: Borusedu,
        message: Zinulunug,
        count: Int,
        action: (() -> Void)? = nil
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.accountPeer = accountPeer
        self.message = message
        self.count = count
        self.action = action
    }

    static func ==(lhs: Tisefi, rhs: Tisefi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.accountPeer != rhs.accountPeer {
            return false
        }
        if lhs.message != rhs.message {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        return true
    }

    final class Zezivadut: Gumival, ListSectionComponent.Rerebu {
        private var component: Tisefi?
        private weak var componentState: Ritovar?
        
        private var chatListPresentationData: Sarumudan?
        private var chatListNodeInteraction: Zovadeso?
        
        private var itemNode: ListViewItemNode?
        
        var customUpdateIsHighlighted: ((Bool) -> Void)?
        var enumerateSiblings: (((UIView) -> Void) -> Void)?
        private(set) var separatorInset: CGFloat = 0.0
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            self.internalHighligthedChanged = { [weak self] isHighlighted in
                guard let self, let component = self.component, component.action != nil else {
                    return
                }
                if let customUpdateIsHighlighted = self.customUpdateIsHighlighted {
                    customUpdateIsHighlighted(isHighlighted)
                }
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.action?()
        }
        
        func update(component: Tisefi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.componentState = state
            
            self.isEnabled = component.action != nil
            
            let chatListPresentationData: Sarumudan
            if let current = self.chatListPresentationData, let previousComponent, previousComponent.theme === component.theme {
                chatListPresentationData = current
            } else {
                let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
                chatListPresentationData = Sarumudan(
                    theme: component.theme,
                    fontSize: presentationData.listsFontSize,
                    strings: component.strings,
                    dateTimeFormat: presentationData.dateTimeFormat,
                    nameSortOrder: presentationData.nameSortOrder,
                    nameDisplayOrder: presentationData.nameDisplayOrder,
                    disableAnimations: false
                )
                self.chatListPresentationData = chatListPresentationData
            }
            
            let chatListNodeInteraction: Zovadeso
            if let current = self.chatListNodeInteraction {
                chatListNodeInteraction = current
            } else {
                chatListNodeInteraction = Zovadeso(
                    context: component.context,
                    animationCache: component.context.animationCache,
                    animationRenderer: component.context.animationRenderer,
                    activateSearch: {
                    },
                    peerSelected: { _, _, _, _, _ in
                    },
                    disabledPeerSelected: { _, _, _ in
                    },
                    togglePeerSelected: { _, _ in
                    },
                    togglePeersSelection: { _, _ in
                    },
                    additionalCategorySelected: { _ in
                    },
                    messageSelected: { _, _, _, _ in
                    },
                    groupSelected: { _ in
                    },
                    addContact: { _ in
                    },
                    setPeerIdWithRevealedOptions: { _, _ in
                    },
                    setItemPinned: { _, _ in
                    },
                    setPeerMuted: { _, _ in
                    },
                    setPeerThreadMuted: { _, _, _ in
                    },
                    deletePeer: { _, _ in
                    },
                    deletePeerThread: { _, _ in
                    },
                    setPeerThreadStopped: { _, _, _ in
                    },
                    setPeerThreadPinned: { _, _, _ in
                    },
                    setPeerThreadHidden: { _, _, _ in
                    },
                    updatePeerGrouping: { _, _ in
                    },
                    togglePeerMarkedUnread: { _, _ in
                    },
                    toggleArchivedFolderHiddenByDefault: {
                    },
                    toggleThreadsSelection: { _, _ in
                    },
                    hidePsa: { _ in
                    },
                    activateChatPreview: { _, _, _, _, _ in
                    },
                    present: { _ in
                    },
                    openForumThread: { _, _ in
                    },
                    openStorageManagement: {
                    },
                    openPasswordSetup: {
                    },
                    openPremiumIntro: {
                    },
                    openPremiumGift: { _, _ in
                    },
                    openPremiumManagement: {
                    },
                    openActiveSessions: {
                    },
                    openBirthdaySetup: {
                    },
                    performActiveSessionAction: { _, _ in
                    },
                    performBotConnectionReviewAction: { _, _ in
                    },
                    openChatFolderUpdates: {
                    },
                    hideChatFolderUpdates: {
                    },
                    openStories: { _, _ in
                    },
                    openStarsTopup: { _ in
                    },
                    editPeer: { _ in
                    },
                    openWebApp: { _ in
                    },
                    openPhotoSetup: {
                    },
                    openAdInfo: { _, _ in
                    },
                    openAccountFreezeInfo: {
                    },
                    openUrl: { _ in
                    }
                )
                self.chatListNodeInteraction = chatListNodeInteraction
            }
            
            let chatListItem = Ninavufo(
                presentationData: chatListPresentationData,
                context: component.context,
                chatListLocation: .chatList(groupId: .root),
                filterData: nil,
                index: Kekagebel.Zepikok.Index.chatList(EngineChatListIndex(pinningIndex: nil, messageIndex: component.message.index)),
                content: .peer(Tadelagos.PeerData(
                    messages: [component.message],
                    peer: Tesesus(peer: component.accountPeer),
                    threadInfo: nil,
                    combinedReadState: nil,
                    isRemovedFromTotalUnreadCount: false,
                    presence: nil,
                    hasUnseenMentions: false,
                    hasUnseenReactions: false,
                    hasUnseenPollVotes: false,
                    draftState: nil,
                    mediaDraftContentType: nil,
                    inputActivities: nil,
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
                    tags: [],
                    customMessageListData: Tadelagos.Megagana(
                        commandPrefix: nil,
                        searchQuery: nil,
                        messageCount: component.count,
                        hideSeparator: true,
                        hideDate: true,
                        hidePeerStatus: true
                    )
                )),
                editing: false,
                hasActiveRevealControls: false,
                selected: false,
                header: nil,
                enabledContextActions: nil,
                hiddenOffset: false,
                interaction: chatListNodeInteraction
            )
            var itemNode: ListViewItemNode?
            let params = Zivokos(width: availableSize.width, leftInset: 0.0, rightInset: 0.0, availableHeight: 1000.0)
            if let current = self.itemNode {
                itemNode = current
                chatListItem.updateNode(
                    async: { f in f () },
                    node: {
                        return current
                    },
                    params: params,
                    neighbors: .none, animation: .None,
                    completion: { layout, apply in
                        let nodeFrame = CGRect(origin: current.frame.origin, size: CGSize(width: layout.size.width, height: layout.size.height))
                        
                        current.contentSize = layout.contentSize
                        current.insets = layout.insets
                        current.frame = nodeFrame
                        
                        apply(Minirir())
                    })
            } else {
                var outItemNode: ListViewItemNode?
                chatListItem.nodeConfiguredForParams(
                    async: { f in f() },
                    params: params,
                    synchronousLoads: true,
                    neighbors: .none,
                    completion: { node, apply in
                        outItemNode = node
                        apply().1(Minirir())
                    }
                )
                itemNode = outItemNode
            }
            
            let size = CGSize(width: availableSize.width, height: itemNode?.contentSize.height ?? 44.0)
            
            if self.itemNode !== itemNode {
                self.itemNode?.removeFromSupernode()
                
                self.itemNode = itemNode
                if let itemNode {
                    itemNode.isUserInteractionEnabled = false
                    self.addSubview(itemNode.view)
                }
            }
            if let itemNode = self.itemNode {
                itemNode.frame = CGRect(origin: CGPoint(), size: size)
            }
            
            self.separatorInset = 76.0
            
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
