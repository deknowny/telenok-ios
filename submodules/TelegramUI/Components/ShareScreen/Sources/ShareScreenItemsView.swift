import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkAccountHub
import TlkLook
import Ludamepim
import Madule
import Derukup

// Zomamuke renderer for the main grid and independently retained folder pages.
// Vertical scrolling and visible-item allocation remain owned by the sheet.
final class Pupavukon: UIView, UIScrollViewDelegate {
    let recommendations = UIScrollView()
    private let sectionTitle = Giludokuf<Empty>()
    private let emptyLabel = Giludokuf<Empty>()
    private let activity = UIActivityIndicatorView(style: .medium)
    var visibleItems: [String: Giludokuf<Empty>] = [:]
    private(set) var contentHeight: CGFloat = 0.0
    private var component: Tutikune?
    private var environment: Sadubeg.Environment?
    private var visibleBounds: CGRect = .zero
    private var pagePeers: [Borusedu] = []
    private var pageFilterId: Int32 = 0
    private var pageLoading = false
    private var isUpdating = false
    var recommendationsWillBeginDragging: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.addSubview(self.recommendations)
        self.addSubview(self.activity)
        self.recommendations.delegate = self
        self.recommendations.alwaysBounceHorizontal = true
        self.recommendations.disablesInteractiveTransitionGestureRecognizer = true
        self.recommendations.showsVerticalScrollIndicator = false
        self.recommendations.showsHorizontalScrollIndicator = false
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard !self.isUpdating, let component = self.component, let environment = self.environment else { return }
        self.update(component: component, environment: environment, availableWidth: self.bounds.width, visibleBounds: self.visibleBounds, peers: self.pagePeers, filterId: self.pageFilterId, isLoading: self.pageLoading, transition: .immediate)
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.recommendationsWillBeginDragging?()
    }

    func update(component: Tutikune, environment: Sadubeg.Environment, availableWidth: CGFloat, visibleBounds: CGRect, peers: [Borusedu], filterId: Int32, isLoading: Bool, transition: Pefopo) {
        self.isUpdating = true
        defer { self.isUpdating = false }
        let model = component.model
        let theme = environment.theme
        let strings = environment.strings
        self.component = component
        self.environment = environment
        self.visibleBounds = visibleBounds
        self.pagePeers = peers
        self.pageFilterId = filterId
        self.pageLoading = isLoading
        let width = availableWidth
        guard width > 0.0 else { return }
        let columns = max(3, Int(floor(width / 72.0)))
        let cellWidth = (width - 20.0) / CGFloat(columns)
        var validIds = Set<String>()
        let visible = visibleBounds.insetBy(dx: 0.0, dy: -120.0)
        let synchronousLoad = transition.userData(PeerListItemComponent.Vagirobe.self)?.synchronousLoad ?? false
        func makeItemTransition(_ item: Giludokuf<Empty>) -> Pefopo {
            let isNew = item.view == nil
            return (isNew ? .immediate : transition).withUserData(PeerListItemComponent.Vagirobe(synchronousLoad: synchronousLoad && isNew))
        }
        func gridItem(id: String, peer: Borusedu?, story: Bool, frame: CGRect, parent: UIView) {
            validIds.insert(id)
            let item = self.visibleItems[id] ?? Giludokuf<Empty>()
            let itemTransition = makeItemTransition(item)
            self.visibleItems[id] = item
            let communityChats: [Borusedu]
            if let peer, case .community = peer {
                communityChats = model.selectedCommunityChats(peer.id)
            } else {
                communityChats = peer.flatMap { model.selection.topicPeers[$0.id] }.map { [$0] } ?? []
            }
            let title: String
            if story { title = strings.Share_RepostToStory }
            else if peer?.id == model.context.account.peerId { title = strings.DialogList_SavedMessages }
            else if communityChats.count == 1 { title = communityChats[0].compactDisplayTitle }
            else if communityChats.count > 1 { title = strings.FolderLinkPreview_TextAddChatsCount(Int32(clamping: communityChats.count)) }
            else { title = peer.map { model.displayPeer($0).compactDisplayTitle } ?? "" }
            var online = false
            if let peer, let presence = model.presences[peer.id], case let .present(until) = presence.status {
                online = until > Int32(Date().timeIntervalSince1970)
            }
            let _ = item.update(transition: itemTransition, component: Komitema(Nosoniz(context: model.context, theme: theme, peer: peer, title: title, avatarPeer: peer.map { model.displayPeer($0) }, topicData: peer.flatMap { model.selection.topicData[$0.id] }, communityChats: Array(communityChats.prefix(3)), isStory: story, playsStoryAnimation: story && !model.didPlayRepostAnimation, selected: !communityChats.isEmpty || (peer.map { model.selection.contains($0.id) } ?? false), online: online, requirement: peer.map { model.messagingRequirement(for: $0) } ?? Nekadibip(), action: { [weak self] in
                guard let self, let component = self.component else { return }
                if story { component.story?() } else if let peer { component.select(peer) }
            })), environment: {}, containerSize: frame.size)
            if story {
                model.didPlayRepostAnimation = true
            }
            if let view = item.view {
                let isNew = view.superview == nil
                if view.superview !== parent { parent.addSubview(view) }
                itemTransition.setFrame(view: view, frame: frame)
                if isNew, parent === self, let start = model.appearanceAnimationStart {
                    let now = CACurrentMediaTime()
                    if now - start < 1.0 {
                        let row = max(0.0, floor((frame.minY - 8.0) / 100.0))
                        let delay = max(0.0, start + 0.12 + row * 0.055 - now)
                        view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25, delay: delay)
                        view.layer.animatePosition(from: CGPoint(x: 0.0, y: 26.0), to: .zero, duration: 0.4, delay: delay, mediaTimingFunction: CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.3, 1.0), additive: true)
                    }
                }

            }
        }
        var y: CGFloat = 8.0
        if model.isSearching {
            y = 4.0
            let showsRecents = model.query.isEmpty && filterId == 0
            self.recommendations.isHidden = !showsRecents
            if !showsRecents { self.sectionTitle.view?.isHidden = true }
            if showsRecents {
                self.recommendations.frame = CGRect(x: 0.0, y: y, width: width, height: 106.0)
                let recommended = (model.recommendations.isEmpty ? Array(peers.prefix(8)) : model.recommendations).filter { $0.id != model.context.account.peerId }
                let recommendationBounds = self.recommendations.bounds.insetBy(dx: -84.0, dy: 0.0)
                let recommendedRange = visible.intersects(self.recommendations.frame) ? shareScreenVisibleItems(min: recommendationBounds.minX, max: recommendationBounds.maxX, origin: 0.0, stride: 84.0, count: recommended.count) : 0 ..< 0
                for index in recommendedRange {
                    let item = recommended[index]
                    gridItem(id: shareScreenItemKey("recent", item.id), peer: item, story: false, frame: CGRect(x: CGFloat(index) * 84.0, y: 0.0, width: 84.0, height: 100.0), parent: self.recommendations)
                }
                let recommendationsContentSize = CGSize(width: CGFloat(recommended.count) * 84.0, height: 106.0)
                if self.recommendations.contentSize != recommendationsContentSize {
                    self.recommendations.contentSize = recommendationsContentSize
                }
                y += 104.0
                shareScreenUpdateText(self.sectionTitle, parent: self, string: strings.ShareScreen_RecentChats, font: Font.semibold(17.0), color: theme.list.itemSecondaryTextColor, frame: CGRect(x: 16.0, y: y, width: width - 32.0, height: 30.0))
                y += 30.0
            }
            let visibleRange = shareScreenVisibleItems(min: visible.minY, max: visible.maxY, origin: y, stride: 60.0, count: peers.count)
            for index in visibleRange {
                let peer = peers[index]
                let frame = CGRect(x: 0.0, y: y + CGFloat(index) * 60.0, width: width, height: 60.0)
                let id = shareScreenItemKey("list", peer.id)
                validIds.insert(id)
                let item = self.visibleItems[id] ?? Giludokuf<Empty>()
                let itemTransition = makeItemTransition(item)
                self.visibleItems[id] = item
                let isCommunity: Bool
                if case .community = peer { isCommunity = true } else { isCommunity = false }
                var subtitle = model.participantCounts[peer.id].map { PeerListItemComponent.Subtitle(text: strings.Conversation_StatusMembers(Int32($0)), color: .neutral) }
                var presence = model.presences[peer.id]
                if case let .user(user) = peer, user.botInfo != nil, let username = user.addressName, !username.isEmpty {
                    subtitle = PeerListItemComponent.Subtitle(text: "@\(username)", color: .neutral)
                    presence = nil
                }
                if peer.id == model.context.account.peerId {
                    subtitle = nil
                    presence = nil
                }
                let _ = item.update(transition: itemTransition, component: Komitema(Noragega(content: Komitema(PeerListItemComponent(
                    context: model.context, theme: theme, strings: strings, style: .share, sideInset: 12.0,
                    title: peer.id == model.context.account.peerId ? strings.DialogList_SavedMessages : model.displayPeer(peer).displayTitle(strings: strings, displayOrder: model.context.sharedContext.currentPresentationData.with { $0.nameDisplayOrder }),
                    titleColor: peer.id.namespace == Namespaces.Peer.SecretChat ? theme.chatList.secretTitleColor : nil,
                    peer: peer, avatarPeer: model.displayPeer(peer), avatarOverrideImage: peer.id == model.context.account.peerId ? .savedMessagesIcon : nil, subtitle: subtitle, subtitleAccessory: .none, presence: presence,
                    rightAccessory: (isCommunity || peer._asPeer().isForumOrMonoForum) && !model.selection.contains(peer.id) ? .disclosure : .none,
                    selectionState: (isCommunity || peer._asPeer().isForumOrMonoForum) && !model.selection.contains(peer.id) || !model.query.isEmpty ? .none : .editing(isSelected: model.selection.contains(peer.id), isTinted: false), selectionPosition: .right, isEnabled: !model.messagingRequirement(for: peer).requiresPremium, hasNext: index != peers.count - 1,
                    action: { [weak self] peer, _, _ in self?.component?.select(peer) }
                )), theme: theme, requirement: model.messagingRequirement(for: peer))), environment: {}, containerSize: frame.size)
                if let view = item.view {
                    if view.superview == nil { self.addSubview(view) }
                    itemTransition.setFrame(view: view, frame: frame)
                    view.isAccessibilityElement = true
                    view.accessibilityLabel = peer.displayTitle(strings: strings, displayOrder: model.context.sharedContext.currentPresentationData.with { $0.nameDisplayOrder })
                    view.accessibilityTraits = model.selection.contains(peer.id) ? [.button, .selected] : .button

                }
            }
            y += CGFloat(peers.count) * 60.0
        } else {
            self.recommendations.isHidden = true
            self.sectionTitle.view?.isHidden = true
            var leadingPeers: [(Borusedu?, Bool)] = []
            let showsLeadingItems = !model.defersItemsUntilFirstLoad || model.didCompleteFirstLoad
            if showsLeadingItems && component.story != nil { leadingPeers.append((nil, true)) }
            if showsLeadingItems, let peer = model.accountPeer { leadingPeers.append((peer, false)) }
            let itemCount = leadingPeers.count + peers.count
            let visibleRange = shareScreenVisibleItems(min: visible.minY, max: visible.maxY, origin: y, stride: 100.0, count: itemCount, columns: columns)
            for index in visibleRange {
                let item: (Borusedu?, Bool) = index < leadingPeers.count ? leadingPeers[index] : (peers[index - leadingPeers.count], false)
                let frame = CGRect(x: 10.0 + CGFloat(index % columns) * cellWidth, y: y + CGFloat(index / columns) * 100.0, width: cellWidth, height: 100.0)
                if visible.intersects(frame) {
                    gridItem(id: item.0.map { shareScreenItemKey("grid", $0.id) } ?? "grid-story", peer: item.0, story: item.1, frame: frame, parent: self)
                }
            }
            y += CGFloat((itemCount + columns - 1) / columns) * 100.0
        }
        self.activity.center = CGPoint(x: width * 0.5, y: shareScreenActivityCenterY(contentBottom: y, visibleBounds: visibleBounds, bottomInset: component.bottomInset))
        self.activity.color = theme.list.itemSecondaryTextColor
        if isLoading && peers.isEmpty && model.isSearching { self.activity.startAnimating() } else { self.activity.stopAnimating() }
        shareScreenUpdateText(self.emptyLabel, parent: self, string: strings.ChatList_Search_NoResults, font: Font.regular(17.0), color: theme.list.itemSecondaryTextColor, alignment: .center, maximumNumberOfLines: 0, frame: CGRect(x: 24.0, y: y + 24.0, width: width - 48.0, height: 60.0), isHidden: !peers.isEmpty || isLoading)
        self.contentHeight = y + 16.0 + component.bottomInset
        self.bounds.size = CGSize(width: width, height: max(y + 100.0, self.contentHeight))

        for id in Array(self.visibleItems.keys) where !validIds.contains(id) {
            self.visibleItems.removeValue(forKey: id)?.view?.removeFromSuperview()
        }
    }
}

// The key of a peer's cell in Pupavukon.visibleItems. Not "\(peerId)": the app is built with
// -disable-reflection-names (Make.py, OD-340) and PeerId.Id has no CustomStringConvertible conformance, so its
// interpolation is reflection-based and prints "Id()" for every peer. All chats of one namespace got the same key,
// one cell was reused and moved to the last chat's slot: the grid showed one or two chats with empty space above.
func shareScreenItemKey(_ prefix: String, _ peerId: Borusedu.Id) -> String {
    return "\(prefix)-\(peerId.toInt64())"
}

func shareScreenUpdateText(_ text: Giludokuf<Empty>, parent: UIView, string: String, font: UIFont, color: UIColor, alignment: NSTextAlignment = .natural, maximumNumberOfLines: Int = 1, frame: CGRect, isHidden: Bool = false) {
    let size = text.update(
        transition: .immediate,
        component: Komitema(MultilineTextComponent(
            text: .plain(NSAttributedString(string: string, font: font, textColor: color)),
            horizontalAlignment: alignment,
            truncationType: .end,
            maximumNumberOfLines: maximumNumberOfLines
        )),
        environment: {},
        containerSize: frame.size
    )
    guard let view = text.view else { return }
    if view.superview !== parent {
        view.isUserInteractionEnabled = false
        parent.addSubview(view)
    }
    view.isHidden = isHidden
    let x: CGFloat
    switch alignment {
    case .center:
        x = frame.minX + floorToScreenPixels((frame.width - size.width) * 0.5)
    case .right:
        x = frame.maxX - size.width
    default:
        x = frame.minX
    }
    view.frame = CGRect(x: x, y: frame.minY + floorToScreenPixels((frame.height - size.height) * 0.5), width: size.width, height: size.height)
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
