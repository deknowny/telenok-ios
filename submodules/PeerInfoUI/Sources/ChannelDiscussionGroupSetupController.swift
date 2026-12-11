import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Rinakufam
import Pusobo
import Getonen
import Vakozipi
import Lifurev
import Gitatodin
import Tebomoza
import Vukazubu
import Kesipinit

private final class Sezopitug {
    let context: AccountContext
    let createGroup: () -> Void
    let selectGroup: (Borusedu.Id) -> Void
    let unlinkGroup: () -> Void
    
    init(context: AccountContext, createGroup: @escaping () -> Void, selectGroup: @escaping (Borusedu.Id) -> Void, unlinkGroup: @escaping () -> Void) {
        self.context = context
        self.createGroup = createGroup
        self.selectGroup = selectGroup
        self.unlinkGroup = unlinkGroup
    }
}

private enum Safarabof: Int32 {
    case header
    case groups
    case unlink
}

private enum Nudusi: Hashable {
    case id(Int)
    case peer(Borusedu.Id)
}

private enum Norafored: Besuda {
    case header(Totetudes, PresentationStrings, String?, Bool, String)
    case create(Totetudes, String)
    case group(Int, Totetudes, PresentationStrings, Borusedu, Lugazisu)
    case groupsInfo(Totetudes, String)
    case unlink(Totetudes, String)
    
    var section: Int32 {
        switch self {
            case .header:
                return Safarabof.header.rawValue
            case .create, .group, .groupsInfo:
                return Safarabof.groups.rawValue
            case .unlink:
                return Safarabof.unlink.rawValue
        }
    }
    
    var stableId: Nudusi {
        switch self {
            case .header:
                return .id(0)
            case .create:
                return .id(1)
            case let .group(_, _, _, peer, _):
                return .peer(peer.id)
            case .groupsInfo:
                return .id(2)
            case .unlink:
                return .id(3)
        }
    }
    
    static func ==(lhs: Norafored, rhs: Norafored) -> Bool {
        switch lhs {
            case let .header(lhsTheme, lhsStrings, lhsTitle, lhsIsGroup, lhsLabel):
                if case let .header(rhsTheme, rhsStrings, rhsTitle, rhsIsGroup, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsTitle == rhsTitle, lhsIsGroup == rhsIsGroup, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .create(lhsTheme, lhsTitle):
                if case let .create(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
            case let .group(lhsIndex, lhsTheme, lhsStrings, lhsPeer, lhsNameOrder):
                if case let .group(rhsIndex, rhsTheme, rhsStrings, rhsPeer, rhsNameOrder) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsStrings == rhsStrings, lhsPeer == rhsPeer, lhsNameOrder == rhsNameOrder {
                    return true
                } else {
                    return false
                }
            case let .groupsInfo(lhsTheme, lhsTitle):
                if case let .groupsInfo(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
            case let .unlink(lhsTheme, lhsTitle):
                if case let .unlink(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
        }
    }
    
    private var sortIndex: Int {
        switch self {
            case .header:
                return 0
            case .create:
                return 1
            case let .group(index, _, _, _, _):
                return 10 + index
            case .groupsInfo:
                return 1000
            case .unlink:
                return 1001
        }
    }
    
    static func <(lhs: Norafored, rhs: Norafored) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Sezopitug
        switch self {
            case let .header(_, _, title, isGroup, _):
                let text: String
                if let title = title {
                    if isGroup {
                        text = presentationData.strings.Channel_CommentsGroup_HeaderGroupSet(title).string
                    } else {
                        text = presentationData.strings.Channel_CommentsGroup_HeaderSet(title).string
                    }
                } else {
                    text = presentationData.strings.Channel_CommentsGroup_Header
                }
                return ChatListFilterSettingsHeaderItem(context: arguments.context, theme: presentationData.theme, text: text, animation: .discussionGroupSetup, sectionId: self.section)
            case let .create(theme, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.plusIconImage(theme), title: text, sectionId: self.section, editing: false, action: {
                    arguments.createGroup()
                })
            case let .group(_, _, strings, peer, nameOrder):
                let text: String
            if case let .channel(peer) = peer, let addressName = peer.addressName, !addressName.isEmpty {
                    text = "@\(addressName)"
            } else if case let .channel(peer) = peer, case .broadcast = peer.info {
                    text = strings.Channel_DiscussionGroup_PrivateChannel
                } else {
                    text = strings.Channel_DiscussionGroup_PrivateGroup
                }
                return ItemListPeerItem(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: Fasatezat(), nameDisplayOrder: nameOrder, context: arguments.context, peer: peer, aliasHandling: .standard, nameStyle: .plain, presence: nil, text: .text(text, .secondary), label: .none, editing: Fukadev(editable: false, editing: false, revealed: false), revealOptions: nil, switchValue: nil, enabled: true, selectable: true, sectionId: self.section, action: {
                    arguments.selectGroup(peer.id)
                }, setPeerIdWithRevealedOptions: { _, _ in }, removePeer: { _ in })
            case let .groupsInfo(_, title):
                return Peludiku(presentationData: presentationData, text: .plain(title), sectionId: self.section)
            case let .unlink(_, title):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: title, kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.unlinkGroup()
                })
        }
    }
}

private func channelDiscussionGroupSetupControllerEntries(presentationData: Gasutu, peer: Borusedu?, linkedDiscussionPeer: Borusedu?, groups: [Borusedu]?) -> [Norafored] {
    guard case let .channel(peer) = peer else {
        return []
    }
    
    let canEditChannel = peer.hasPermission(.changeInfo)
    
    var entries: [Norafored] = []
    
    if let group = linkedDiscussionPeer {
        if case .group = peer.info {
            entries.append(.header(presentationData.theme, presentationData.strings, group.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), true, presentationData.strings.Channel_DiscussionGroup_HeaderLabel))
        } else {
            entries.append(.header(presentationData.theme, presentationData.strings, group.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), false, presentationData.strings.Channel_DiscussionGroup_HeaderLabel))
        }
        
        entries.append(.group(0, presentationData.theme, presentationData.strings, group, presentationData.nameDisplayOrder))
        entries.append(.groupsInfo(presentationData.theme, presentationData.strings.Channel_DiscussionGroup_Info))
        if canEditChannel {
            let unlinkText: String
            if case .group = peer.info {
                unlinkText = presentationData.strings.Channel_DiscussionGroup_UnlinkChannel
            } else {
                unlinkText = presentationData.strings.Channel_DiscussionGroup_UnlinkGroup
            }
            entries.append(.unlink(presentationData.theme, unlinkText))
        }
    } else if case .broadcast = peer.info, canEditChannel {
        if let groups = groups {
            entries.append(.header(presentationData.theme, presentationData.strings, nil, true, presentationData.strings.Channel_DiscussionGroup_HeaderLabel))
            
            entries.append(.create(presentationData.theme, presentationData.strings.Channel_DiscussionGroup_Create))
            var index = 0
            for group in groups {
                entries.append(.group(index, presentationData.theme, presentationData.strings, group, presentationData.nameDisplayOrder))
                index += 1
            }
            entries.append(.groupsInfo(presentationData.theme, presentationData.strings.Channel_DiscussionGroup_Info))
        }
    }
    
    return entries
}

private struct Fenedor: Equatable {
    var searching: Bool = false
}

public func channelDiscussionGroupSetupController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id) -> ViewController {
    let statePromise = Ketoni(Fenedor(), ignoreRepeated: true)
    let stateValue = Atomic(value: Fenedor())
    let updateState: ((Fenedor) -> Fenedor) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    let groupPeers = Promise<[Borusedu]?>()
    groupPeers.set(.single(nil)
    |> then(
        context.engine.peers.availableGroupsForChannelDiscussion()
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<[Borusedu]?, Vudakuf> in
            return .single(nil)
        }
    ))
    
    struct PeerData {
        var peer: Borusedu?
        var linkedDiscussionPeer: Borusedu?
        var hasLinkedDiscussionPeerValue: Bool
    }
    let peerView: Ludadet<PeerData, Vudakuf> = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Zukanar(id: peerId)
    )
    |> mapToSignal { peer, linkedDiscussionPeerId -> Ludadet<PeerData, Vudakuf> in
        var linkedDiscussionPeer: Ludadet<Borusedu?, Vudakuf>
        var hasLinkedDiscussionPeerValue: Bool = false
        if case let .known(linkedDiscussionPeerId) = linkedDiscussionPeerId {
            hasLinkedDiscussionPeerValue = true
            if let linkedDiscussionPeerIdValue = linkedDiscussionPeerId {
                linkedDiscussionPeer = context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: linkedDiscussionPeerIdValue)
                )
            } else {
                linkedDiscussionPeer = .single(nil)
            }
        } else {
            linkedDiscussionPeer = .single(nil)
        }
        
        return linkedDiscussionPeer
        |> map { linkedDiscussionPeer -> PeerData in
            return PeerData(
                peer: peer,
                linkedDiscussionPeer: linkedDiscussionPeer,
                hasLinkedDiscussionPeerValue: hasLinkedDiscussionPeerValue
            )
        }
    }
    
    var dismissImpl: (() -> Void)?
    var dismissInputImpl: (() -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var navigateToGroupImpl: ((Borusedu.Id) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let applyGroupDisposable = Kuzapedu()
    actionsDisposable.add(applyGroupDisposable)
    
    let arguments = Sezopitug(context: context, createGroup: {
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> deliverOnMainQueue).start(next: { peer in
            guard let peer = peer else {
                return
            }
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            pushControllerImpl?(context.sharedContext.makeCreateGroupController(context: context, peerIds: [], initialTitle: peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder) + " Chat", mode: .supergroup, completion: { groupId, dismiss in
                var applySignal = context.engine.peers.updateGroupDiscussionForChannel(channelId: peerId, groupId: groupId)
                var cancelImpl: (() -> Void)?
                let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                        cancelImpl?()
                    }))
                    presentControllerImpl?(controller, nil)
                    return Zelemefa { [weak controller] in
                        Tafomefe.mainQueue().async() {
                            controller?.dismiss()
                        }
                    }
                }
                |> runOn(Tafomefe.mainQueue())
                |> delay(0.15, queue: Tafomefe.mainQueue())
                let progressDisposable = progressSignal.start()
                
                applySignal = applySignal
                |> afterDisposed {
                    Tafomefe.mainQueue().async {
                        progressDisposable.dispose()
                    }
                }
                cancelImpl = {
                    applyGroupDisposable.set(nil)
                }
                
                applyGroupDisposable.set((applySignal
                |> deliverOnMainQueue).start(error: { _ in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                    dismiss()
                }, completed: {
                    dismiss()
                }))
            }))
        })
    }, selectGroup: { groupId in
        dismissInputImpl?()
        
        let _ = (context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Zukanar(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: groupId)
        )
        |> deliverOnMainQueue).start(next: { linkedDiscussionPeerId, channelPeer, groupPeer in
            guard let channelPeer = channelPeer, let groupPeer = groupPeer else {
                return
            }
            
            if case let .known(maybeLinkedDiscussionPeerId) = linkedDiscussionPeerId, maybeLinkedDiscussionPeerId == groupId {
                navigateToGroupImpl?(groupId)
                return
            }
            
            let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
            
            if case let .channel(channel) = groupPeer, channel.isForum {
                let text = presentationData.strings.PeerInfo_TopicsLimitedDiscussionGroups
                presentControllerImpl?(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_topics", scale: 0.066, colors: [:], title: nil, text: text, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                return
            }
            
            let groupTitle = groupPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
            let channelTitle = channelPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
            let text: PresentationStrings.FormattedString
            if case let .channel(channel) = channelPeer, let addressName = channel.addressName, !addressName.isEmpty {
                text = presentationData.strings.Channel_DiscussionGroup_PublicChannelLink(groupTitle, channelTitle)
            } else {
                text = presentationData.strings.Channel_DiscussionGroup_PrivateChannelLink(groupTitle, channelTitle)
            }
            let attributedText = NSMutableAttributedString(attributedString: NSAttributedString(string: text.string, font: Font.regular(15.0), textColor: presentationData.theme.actionSheet.primaryTextColor))
            for range in text.ranges {
                attributedText.addAttribute(.font, value: Font.semibold(15.0), range: range.range)
            }

            let content: [Retifuru<Salunove>] = [
                Retifuru(
                    id: "header",
                    component: Komitema(
                        AlertTransferHeaderComponent(
                            fromComponent: Retifuru(id: "channel", component: Komitema(
                                AvatarComponent(
                                    context: context,
                                    theme: presentationData.theme,
                                    peer: channelPeer
                                )
                            )),
                            toComponent: Retifuru(id: "group", component: Komitema(
                                AvatarComponent(
                                    context: context,
                                    theme: presentationData.theme,
                                    peer: groupPeer
                                )
                            )),
                            type: .overlap
                        )
                    )
                ),
                Retifuru(
                    id: "text",
                    component: Komitema(
                        Tuvige(content: .attributed(attributedText), alignment: .center)
                    )
                )
            ]
            let alertController = Fipabumam(configuration: Fipabumam.Configuration(actionAlignment: .vertical), content: content, actions: [
                .init(title: presentationData.strings.Channel_DiscussionGroup_LinkGroup, type: .default, action: {
                    var applySignal: Ludadet<Bool, Sonutu>
                    var updatedPeerId: Borusedu.Id? = nil
                    if case let .legacyGroup(legacyGroup) = groupPeer {
                        applySignal = context.engine.peers.convertGroupToSupergroup(peerId: legacyGroup.id)
                        |> mapError { error -> Sonutu in
                            switch error {
                            case .tooManyChannels:
                                return .tooManyChannels
                            default:
                                return .generic
                            }
                        }
                        |> deliverOnMainQueue
                        |> mapToSignal { resultPeerId -> Ludadet<Bool, Sonutu> in
                            updatedPeerId = resultPeerId
                            
                            return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: resultPeerId))
                            |> castError(Sonutu.self)
                            |> mapToSignal { groupPeer -> Ludadet<Bool, Sonutu> in
                                if let groupPeer = groupPeer {
                                    let _ = (groupPeers.get()
                                    |> take(1)
                                    |> deliverOnMainQueue).start(next: { groups in
                                        guard var groups = groups else {
                                            return
                                        }
                                        for i in 0 ..< groups.count {
                                            if groups[i].id == groupId {
                                                groups[i] = groupPeer
                                                break
                                            }
                                        }
                                        groupPeers.set(.single(groups))
                                    })
                                }
                                
                                return context.engine.peers.updateGroupDiscussionForChannel(channelId: peerId, groupId: resultPeerId)
                            }
                        }
                    } else {
                        applySignal = context.engine.peers.updateGroupDiscussionForChannel(channelId: peerId, groupId: groupId)
                    }
                    var cancelImpl: (() -> Void)?
                    let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                            cancelImpl?()
                        }))
                        presentControllerImpl?(controller, nil)
                        return Zelemefa { [weak controller] in
                            Tafomefe.mainQueue().async() {
                                controller?.dismiss()
                            }
                        }
                    }
                    |> runOn(Tafomefe.mainQueue())
                    |> delay(0.15, queue: Tafomefe.mainQueue())
                    let progressDisposable = progressSignal.start()
                    
                    applySignal = applySignal
                    |> afterDisposed {
                        Tafomefe.mainQueue().async {
                            progressDisposable.dispose()
                        }
                    }
                    cancelImpl = {
                        applyGroupDisposable.set(nil)
                    }
                    
                    applyGroupDisposable.set((applySignal
                    |> deliverOnMainQueue).start(error: { error in
                        switch error {
                            case .tooManyChannels:
                                pushControllerImpl?(oldChannelsController(context: context, intent: .upgrade))
                            case .generic, .hasNotPermissions:
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                
                                updateState { state in
                                    var state = state
                                    state.searching = false
                                    return state
                                }
                            case .groupHistoryIsCurrentlyPrivate:
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Channel_DiscussionGroup_MakeHistoryPublic, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.Channel_DiscussionGroup_MakeHistoryPublicProceed, action: {
                                    var applySignal: Ludadet<Bool, Sonutu> = context.engine.peers.updateChannelHistoryAvailabilitySettingsInteractively(peerId: updatedPeerId ?? groupId, historyAvailableForNewMembers: true)
                                    |> mapError { _ -> Sonutu in
                                        return .generic
                                    }
                                    |> mapToSignal { _ -> Ludadet<Bool, Sonutu> in
                                        return .complete()
                                    }
                                    |> then(
                                        context.engine.peers.updateGroupDiscussionForChannel(channelId: peerId, groupId: updatedPeerId ?? groupId)
                                    )
                                    var cancelImpl: (() -> Void)?
                                    let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                        let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                                            cancelImpl?()
                                        }))
                                        presentControllerImpl?(controller, nil)
                                        return Zelemefa { [weak controller] in
                                            Tafomefe.mainQueue().async() {
                                                controller?.dismiss()
                                            }
                                        }
                                    }
                                    |> runOn(Tafomefe.mainQueue())
                                    |> delay(0.15, queue: Tafomefe.mainQueue())
                                    let progressDisposable = progressSignal.start()
                                    
                                    applySignal = applySignal
                                    |> afterDisposed {
                                        Tafomefe.mainQueue().async {
                                            progressDisposable.dispose()
                                        }
                                    }
                                    cancelImpl = {
                                        applyGroupDisposable.set(nil)
                                    }
                                    
                                    applyGroupDisposable.set((applySignal
                                    |> deliverOnMainQueue).start(error: { _ in
                                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                        presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
                                        
                                        updateState { state in
                                            var state = state
                                            state.searching = false
                                            return state
                                        }
                                    }, completed: {
                                        updateState { state in
                                            var state = state
                                            state.searching = false
                                            return state
                                        }
                                    }))
                                })]), nil)
                        }
                    }, completed: {
                        updateState { state in
                            var state = state
                            state.searching = false
                            return state
                        }
                    }))
                }),
                .init(title: presentationData.strings.Common_Cancel)
            ], updatedPresentationData: updatedPresentationData ?? (initial: presentationData, signal: context.sharedContext.presentationData))
            presentControllerImpl?(alertController, nil)
        })
    }, unlinkGroup: {
        let _ = (context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Zukanar(id: peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
        )
        |> deliverOnMainQueue).start(next: { linkedDiscussionPeerId, peer in
            guard case let .channel(peer) = peer else {
                return
            }
            
            let applyPeerId: Borusedu.Id
            if case .broadcast = peer.info {
                applyPeerId = peerId
            } else if case let .known(maybeLinkedDiscussionPeerId) = linkedDiscussionPeerId, let linkedDiscussionPeerId = maybeLinkedDiscussionPeerId {
                applyPeerId = linkedDiscussionPeerId
            } else {
                return
            }
            
            var applySignal = context.engine.peers.updateGroupDiscussionForChannel(channelId: applyPeerId, groupId: nil)
            var cancelImpl: (() -> Void)?
            let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                    cancelImpl?()
                }))
                presentControllerImpl?(controller, nil)
                return Zelemefa { [weak controller] in
                    Tafomefe.mainQueue().async() {
                        controller?.dismiss()
                    }
                }
            }
            |> runOn(Tafomefe.mainQueue())
            |> delay(0.15, queue: Tafomefe.mainQueue())
            let progressDisposable = progressSignal.start()
            
            applySignal = applySignal
            |> afterDisposed {
                Tafomefe.mainQueue().async {
                    progressDisposable.dispose()
                }
            }
            cancelImpl = {
                applyGroupDisposable.set(nil)
            }
            
            applyGroupDisposable.set((applySignal
            |> deliverOnMainQueue).start(error: { _ in
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                presentControllerImpl?(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
            }, completed: {
                if case .group = peer.info {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .success)
                    presentControllerImpl?(controller, nil)
                    
                    dismissImpl?()
                }
            }))
        })
    })
    
    var wasEmpty: Bool?
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(queue: .mainQueue(), presentationData, statePromise.get(), peerView, groupPeers.get())
    |> deliverOnMainQueue
    |> map { presentationData, state, view, groups -> (Fileros, (Gurekega, Any)) in
        let title: String
        if case let .channel(peer) = view.peer, case .broadcast = peer.info {
            title = presentationData.strings.Channel_DiscussionGroup
        } else {
            title = presentationData.strings.Group_LinkedChannel
        }
        
        var crossfade = false
        var isEmptyState = false
        var displayGroupList = false
        if view.hasLinkedDiscussionPeerValue {
            let isEmpty: Bool
            isEmpty = view.linkedDiscussionPeer == nil
            
            if case let .channel(peer) = view.peer, case .broadcast = peer.info {
                if isEmpty {
                    if groups == nil {
                        isEmptyState = true
                    } else {
                        displayGroupList = true
                    }
                }
            }
        } else {
            isEmptyState = true
        }
        if let wasEmpty = wasEmpty, wasEmpty != isEmptyState {
            crossfade = true
        }
        wasEmpty = isEmptyState
        
        var emptyStateItem: Galabapes?
        if isEmptyState {
            emptyStateItem = Katupa(theme: presentationData.theme)
        }
        
        var rightNavigationButton: Makoru?
        var searchItem: Burezumet?
        if let groups = groups, groups.count >= 10, displayGroupList {
            if state.searching {
                searchItem = Gepibene(context: context, peers: groups, cancel: {
                    updateState { state in
                        var state = state
                        state.searching = false
                        return state
                    }
                }, dismissInput: {
                    dismissInputImpl?()
                }, openPeer: { peer in
                    arguments.selectGroup(peer.id)
                })
            } else {
                rightNavigationButton = Makoru(content: .icon(.search), style: .regular, enabled: true, action: {
                    updateState { state in
                        var state = state
                        state.searching = true
                        return state
                    }
                })
            }
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: channelDiscussionGroupSetupControllerEntries(presentationData: presentationData, peer: view.peer, linkedDiscussionPeer: view.linkedDiscussionPeer, groups: groups), style: .blocks, emptyStateItem: emptyStateItem, searchItem: searchItem, crossfadeState: crossfade, animateChanges: false)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    dismissImpl = { [weak controller] in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.filterController(controller, animated: true)
        }
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    presentControllerImpl = { [weak controller] c, a in
        controller?.present(c, in: .window(.root), with: a)
    }
    navigateToGroupImpl = { [weak controller] groupId in
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: groupId))
        |> deliverOnMainQueue).start(next: { peer in
            guard let peer = peer else {
                return
            }
            
            guard let navigationController = controller?.navigationController as? NavigationController else {
                return
            }
            context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), keepStack: .always))
        })
    }
    return controller
}
