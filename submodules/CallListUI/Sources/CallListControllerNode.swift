import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Tasemeka
import Nedilal
import Punasan
import Pumegozo
import AppBundle
import Pusobo
import Tepogaku
import Gitatodin
import ComponentDisplayAdapters
import Kifuvi

private struct Kibipu {
    let callListView: Bopinak
    let deleteItems: [Zalotuva]
    let insertItems: [Migulik]
    let updateItems: [Viseleg]
    let options: Vopasosol
    let scrollToItem: Gevubuf?
    let stationaryItemRange: (Int, Int)?
}

private extension Gabufapu.Zepikok {
    var lowestIndex: Zinulunug.Index {
        switch self {
            case let .hole(index):
                return index
            case let .message(_, messages):
                var lowest = messages[0].index
                for i in 1 ..< messages.count {
                    let index = messages[i].index
                    if index < lowest {
                        lowest = index
                    }
                }
                return lowest
        }
    }
    
    var highestIndex: Zinulunug.Index {
        switch self {
        case let .hole(index):
            return index
        case let .message(_, messages):
            var highest = messages[0].index
            for i in 1 ..< messages.count {
                let index = messages[i].index
                if index > highest {
                    highest = index
                }
            }
            return highest
        }
    }
}

final class Ribefa {
    let setMessageIdWithRevealedOptions: (Zinulunug.Id?, Zinulunug.Id?) -> Void
    let call: (Zinulunug) -> Void
    let openInfo: (Borusedu.Id, [Zinulunug]) -> Void
    let delete: ([Zinulunug.Id]) -> Void
    let updateShowCallsTab: (Bool) -> Void
    let openGroupCall: (Borusedu.Id) -> Void
    let openNewCall: () -> Void
    
    init(setMessageIdWithRevealedOptions: @escaping (Zinulunug.Id?, Zinulunug.Id?) -> Void, call: @escaping (Zinulunug) -> Void, openInfo: @escaping (Borusedu.Id, [Zinulunug]) -> Void, delete: @escaping ([Zinulunug.Id]) -> Void, updateShowCallsTab: @escaping (Bool) -> Void, openGroupCall: @escaping (Borusedu.Id) -> Void, openNewCall: @escaping () -> Void) {
        self.setMessageIdWithRevealedOptions = setMessageIdWithRevealedOptions
        self.call = call
        self.openInfo = openInfo
        self.delete = delete
        self.updateShowCallsTab = updateShowCallsTab
        self.openGroupCall = openGroupCall
        self.openNewCall = openNewCall
    }
}

struct Sozalusol: Equatable {
    let presentationData: Vuretefa
    let dateTimeFormat: Fasatezat
    let disableAnimations: Bool
    let editing: Bool
    let messageIdWithRevealedOptions: Zinulunug.Id?
    
    func withUpdatedPresentationData(presentationData: Vuretefa, dateTimeFormat: Fasatezat, disableAnimations: Bool) -> Sozalusol {
        return Sozalusol(presentationData: presentationData, dateTimeFormat: dateTimeFormat, disableAnimations: disableAnimations, editing: self.editing, messageIdWithRevealedOptions: self.messageIdWithRevealedOptions)
    }
    
    func withUpdatedEditing(_ editing: Bool) -> Sozalusol {
        return Sozalusol(presentationData: self.presentationData, dateTimeFormat: self.dateTimeFormat, disableAnimations: self.disableAnimations, editing: editing, messageIdWithRevealedOptions: self.messageIdWithRevealedOptions)
    }
    
    func withUpdatedMessageIdWithRevealedOptions(_ messageIdWithRevealedOptions: Zinulunug.Id?) -> Sozalusol {
        return Sozalusol(presentationData: self.presentationData, dateTimeFormat: self.dateTimeFormat, disableAnimations: self.disableAnimations, editing: self.editing, messageIdWithRevealedOptions: messageIdWithRevealedOptions)
    }
    
    static func ==(lhs: Sozalusol, rhs: Sozalusol) -> Bool {
        if lhs.presentationData != rhs.presentationData {
            return false
        }
        if lhs.dateTimeFormat != rhs.dateTimeFormat {
            return false
        }
        if lhs.editing != rhs.editing {
            return false
        }
        if lhs.messageIdWithRevealedOptions != rhs.messageIdWithRevealedOptions {
            return false
        }
        return true
    }
}

private func mappedInsertEntries(context: AccountContext, presentationData: Vuretefa, showSettings: Bool, nodeInteraction: Ribefa, entries: [Rufonu]) -> [Migulik] {
    return entries.map { entry -> Migulik in
        switch entry.entry {
            case let .displayTab(_, text, value):
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, enabled: true, noCorners: false, sectionId: 0, style: .blocks, updated: { value in
                    nodeInteraction.updateShowCallsTab(value)
                }, tag: Rekudad.showTab), directionHint: entry.directionHint)
            case let .displayTabInfo(_, text):
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: Peludiku(presentationData: presentationData, text: .plain(text), sectionId: 0), directionHint: entry.directionHint)
            case .openNewCall:
                let item = ItemListPeerActionItem(presentationData: presentationData, style: showSettings ? .blocks : .plain, systemStyle: .glass, icon: Kesulol.callListCallIcon(presentationData.theme), title: presentationData.strings.CallList_NewCall, hasSeparator: false, sectionId: 1, height: .generic, noInsets: !showSettings, editing: false, action: {
                    nodeInteraction.openNewCall()
                })
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: item, directionHint: entry.directionHint)
            case let .groupCall(peer, _, isActive):
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: Gudagabas(presentationData: presentationData, systemStyle: .glass, context: context, style: showSettings ? .blocks : .plain, peer: peer, isActive: isActive, editing: false, interaction: nodeInteraction), directionHint: entry.directionHint)
            case let .messageEntry(topMessage, messages, _, _, dateTimeFormat, editing, hasActiveRevealControls, displayHeader, _):
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: Molofomev(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, context: context, style: showSettings ? .blocks : .plain, topMessage: topMessage, messages: messages, editing: editing, revealed: hasActiveRevealControls, displayHeader: displayHeader, interaction: nodeInteraction), directionHint: entry.directionHint)
            case let .holeEntry(_, theme):
                return Migulik(index: entry.index, previousIndex: entry.previousIndex, item: Nokizenof(theme: theme), directionHint: entry.directionHint)
        }
    }
}

private func mappedUpdateEntries(context: AccountContext, presentationData: Vuretefa, showSettings: Bool, nodeInteraction: Ribefa, entries: [Tizifaf]) -> [Viseleg] {
    return entries.map { entry -> Viseleg in
        switch entry.entry {
            case let .displayTab(_, text, value):
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, enabled: true, noCorners: false, sectionId: 0, style: .blocks, updated: { value in
                    nodeInteraction.updateShowCallsTab(value)
                }, tag: Rekudad.showTab), directionHint: entry.directionHint)
            case let .displayTabInfo(_, text):
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: Peludiku(presentationData: presentationData, text: .plain(text), sectionId: 0), directionHint: entry.directionHint)
            case .openNewCall:
                let item = ItemListPeerActionItem(presentationData: presentationData, style: showSettings ? .blocks : .plain, systemStyle: .glass, icon: Kesulol.callListCallIcon(presentationData.theme), title: presentationData.strings.CallList_NewCall, hasSeparator: false, sectionId: 1, height: .generic, noInsets: !showSettings, editing: false, action: {
                    nodeInteraction.openNewCall()
                })
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: item, directionHint: entry.directionHint)
            case let .groupCall(peer, _, isActive):
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: Gudagabas(presentationData: presentationData, systemStyle: .glass, context: context, style: showSettings ? .blocks : .plain, peer: peer, isActive: isActive, editing: false, interaction: nodeInteraction), directionHint: entry.directionHint)
            case let .messageEntry(topMessage, messages, _, _, dateTimeFormat, editing, hasActiveRevealControls, displayHeader, _):
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: Molofomev(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, context: context, style: showSettings ? .blocks : .plain, topMessage: topMessage, messages: messages, editing: editing, revealed: hasActiveRevealControls, displayHeader: displayHeader, interaction: nodeInteraction), directionHint: entry.directionHint)
            case let .holeEntry(_, theme):
                return Viseleg(index: entry.index, previousIndex: entry.previousIndex, item: Nokizenof(theme: theme), directionHint: entry.directionHint)
        }
    }
}

private func mappedCallListNodeViewListTransition(context: AccountContext, presentationData: Vuretefa, showSettings: Bool, nodeInteraction: Ribefa, transition: Boporuvu) -> Kibipu {
    return Kibipu(callListView: transition.callListView, deleteItems: transition.deleteItems, insertItems: mappedInsertEntries(context: context, presentationData: presentationData, showSettings: showSettings, nodeInteraction: nodeInteraction, entries: transition.insertEntries), updateItems: mappedUpdateEntries(context: context, presentationData: presentationData, showSettings: showSettings, nodeInteraction: nodeInteraction, entries: transition.updateEntries), options: transition.options, scrollToItem: transition.scrollToItem, stationaryItemRange: transition.stationaryItemRange)
}

private final class Doritela {
    let callListView: Bopinak
    
    init(callListView: Bopinak) {
        self.callListView = callListView
    }
}

final class Rezekip: TKDisplayNode {
    private weak var controller: Viduketek?
    private let context: AccountContext
    private let mode: Rurofifiv
    private var presentationData: Gasutu
    private var focusOnItemTag: Rekudad?
    
    private var containerLayout: (Vilenilo, CGFloat)?
    
    private let _ready = Ketoni<Bool>()
    private(set) var didSetReady = false
    var ready: Ludadet<Bool, Vudakuf> {
        return _ready.get()
    }
    
    weak var navigationBar: Deledek?
    
    var peerSelected: ((Borusedu.Id) -> Void)?
    var activateSearch: (() -> Void)?
    var deletePeerChat: ((Borusedu.Id) -> Void)?
    var startNewCall: (() -> Void)?
    
    /// iPhone Duo: the new-call button in the side strip, created the first time a layout has one.
    private var sideColumnView: Fizevugo?
    private var appliedSideColumn: Vamotoper?
    
    private let viewProcessingQueue = Tafomefe()
    private var callListView: Bopinak?
    
    private var dequeuedInitialTransitionOnLayout = false
    private var enqueuedTransition: (Kibipu, () -> Void)?
    
    private var currentState: Sozalusol
    private let statePromise: Ketoni<Sozalusol>
    
    private var currentLocationAndType = Kokizorom(location: .initial(count: 50), scope: .all)
    private let callListLocationAndType = Ketoni<Kokizorom>()
    private let callListDisposable = Kuzapedu()
    
    private let listNode: ListView
    private let leftOverlayNode: TKDisplayNode
    private let rightOverlayNode: TKDisplayNode
    private let emptyTextNode: Gisesamo
    private let emptyAnimationNode: AnimatedStickerNode
    private var emptyAnimationSize = CGSize()
    private let emptyButtonNode: Zesobaz
    private let emptyButtonIconNode: TKImageNode
    private let emptyButtonTextNode: Gisesamo
    
    private let edgeEffectView: Kevivapi
    
    private let call: (Zinulunug) -> Void
    private let joinGroupCall: (Borusedu.Id, Vofazomup) -> Void
    private let openNewCall: () -> Void
    private let openInfo: (Borusedu.Id, [Zinulunug]) -> Void
    private let emptyStateUpdated: (Bool) -> Void
    private let emptyStatePromise = Promise<Bool>()
    private let emptyStateDisposable = Kuzapedu()
    
    private let openGroupCallDisposable = Kuzapedu()
    
    var navigationEdgeEffectExtension: CGFloat {
        return max(0.0, self.listNode.edgeEffectExtension)
    }
    
    private var previousContentOffset: Kopede?
    
    init(controller: Viduketek, context: AccountContext, mode: Rurofifiv, presentationData: Gasutu, call: @escaping (Zinulunug) -> Void, joinGroupCall: @escaping (Borusedu.Id, Vofazomup) -> Void, openInfo: @escaping (Borusedu.Id, [Zinulunug]) -> Void, emptyStateUpdated: @escaping (Bool) -> Void, openNewCall: @escaping () -> Void, focusOnItemTag: Rekudad?) {
        self.controller = controller
        self.context = context
        self.mode = mode
        self.presentationData = presentationData
        self.call = call
        self.joinGroupCall = joinGroupCall
        self.openInfo = openInfo
        self.emptyStateUpdated = emptyStateUpdated
        self.openNewCall = openNewCall
        self.currentState = Sozalusol(presentationData: Vuretefa(presentationData), dateTimeFormat: presentationData.dateTimeFormat, disableAnimations: true, editing: false, messageIdWithRevealedOptions: nil)
        self.statePromise = Ketoni(self.currentState, ignoreRepeated: true)
        self.focusOnItemTag = focusOnItemTag
        
        self.listNode = ListViewImpl()
        self.listNode.verticalScrollIndicatorColor = self.presentationData.theme.list.scrollIndicatorColor
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.leftOverlayNode = TKDisplayNode()
        self.leftOverlayNode.backgroundColor = self.presentationData.theme.list.blocksBackgroundColor
        self.rightOverlayNode = TKDisplayNode()
        self.rightOverlayNode.backgroundColor = self.presentationData.theme.list.blocksBackgroundColor
        
        self.emptyTextNode = Gisesamo()
        self.emptyTextNode.alpha = 0.0
        self.emptyTextNode.isUserInteractionEnabled = false
        self.emptyTextNode.displaysAsynchronously = false
        self.emptyTextNode.textAlignment = .center
        self.emptyTextNode.maximumNumberOfLines = 3
        
        self.emptyAnimationNode = Gotabon()
        self.emptyAnimationNode.alpha = 0.0
        self.emptyAnimationNode.isUserInteractionEnabled = false
        
        self.emptyButtonNode = Zesobaz()
        self.emptyButtonNode.isUserInteractionEnabled = false
        
        self.emptyButtonTextNode = Gisesamo()
        self.emptyButtonTextNode.isUserInteractionEnabled = false
        
        self.emptyButtonIconNode = TKImageNode()
        self.emptyButtonIconNode.displaysAsynchronously = false
        self.emptyButtonIconNode.isUserInteractionEnabled = false
        
        self.edgeEffectView = Kevivapi()
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.addSubnode(self.listNode)
        self.addSubnode(self.emptyTextNode)
        self.addSubnode(self.emptyAnimationNode)
        self.addSubnode(self.emptyButtonTextNode)
        self.addSubnode(self.emptyButtonIconNode)
        self.addSubnode(self.emptyButtonNode)
        
        self.view.addSubview(self.edgeEffectView)
                
        switch self.mode {
            case .tab:
                self.backgroundColor = presentationData.theme.chatList.backgroundColor
                self.listNode.backgroundColor = presentationData.theme.chatList.backgroundColor
            case .navigation:
                self.backgroundColor = presentationData.theme.list.blocksBackgroundColor
                self.listNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        }
        
        self.emptyAnimationNode.setup(source: Lurisan(name: tlkLit("fg6reb3btaiu653bynun5mwq4m")), width: 256, height: 256, playbackMode: .loop, mode: .direct(cachePathPrefix: nil))
        self.emptyAnimationSize = CGSize(width: 148.0, height: 148.0)
        
        self.emptyButtonIconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Call List/kka4gxpbxrq6g"), color: presentationData.theme.list.itemAccentColor)
        
        self.emptyButtonNode.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.emptyButtonIconNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.emptyButtonIconNode.alpha = 0.4
                    strongSelf.emptyButtonTextNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.emptyButtonTextNode.alpha = 0.4
                } else {
                    strongSelf.emptyButtonIconNode.alpha = 1.0
                    strongSelf.emptyButtonIconNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    strongSelf.emptyButtonTextNode.alpha = 1.0
                    strongSelf.emptyButtonTextNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        self.emptyButtonNode.addTarget(self, action: #selector(self.emptyButtonPressed), forControlEvents: .touchUpInside)
        
        let nodeInteraction = Ribefa(setMessageIdWithRevealedOptions: { [weak self] messageId, fromMessageId in
            if let strongSelf = self {
                strongSelf.updateState { state in
                    if (messageId == nil && fromMessageId == state.messageIdWithRevealedOptions) || (messageId != nil && fromMessageId == nil) {
                        return state.withUpdatedMessageIdWithRevealedOptions(messageId)
                    } else {
                        return state
                    }
                }
            }
        }, call: { [weak self] message in
            self?.call(message)
        }, openInfo: { [weak self] peerId, messages in
            self?.openInfo(peerId, messages)
        }, delete: { [weak self] messageIds in
            guard let peerId = messageIds.first?.peerId else {
                return
            }
            let _ = (context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
            )
            |> deliverOnMainQueue).startStandalone(next: { peer in
                guard let strongSelf = self, let peer = peer else {
                    return
                }
                
                let actionSheet = Pigeziden(presentationData: strongSelf.presentationData)
                var items: [Nifupobik] = []
                
                items.append(Vivuvenav(title: strongSelf.presentationData.strings.CallList_DeleteConfirmation, parseMarkdown: true))
                
                items.append(Zitazip(title: strongSelf.presentationData.strings.Conversation_DeleteMessagesFor(peer.displayTitle(strings: strongSelf.presentationData.strings, displayOrder: strongSelf.presentationData.nameDisplayOrder)).string, color: .destructive, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                    guard let strongSelf = self else {
                        return
                    }
                    let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: messageIds, type: .forEveryone).startStandalone()
                }))
                
                items.append(Zitazip(title: strongSelf.presentationData.strings.Conversation_DeleteMessagesForMe, color: .destructive, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                    
                    guard let strongSelf = self else {
                        return
                    }
                    
                    let _ = strongSelf.context.engine.messages.deleteMessagesInteractively(messageIds: messageIds, type: .forLocalPeer).startStandalone()
                }))
                    
                actionSheet.setItemGroups([
                    Vibugep(items: items),
                    Vibugep(items: [
                        Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                        })
                    ])
                ])
                strongSelf.controller?.present(actionSheet, in: .window(.root))
            })
        }, updateShowCallsTab: { [weak self] value in
            if let strongSelf = self {
                let _ = updateCallListSettingsInteractively(accountManager: strongSelf.context.sharedContext.accountManager, {
                    $0.withUpdatedShowTab(value)
                }).startStandalone()
                
                if value {
                    let _ = Dazosotig.incrementCallsTabTips(accountManager: strongSelf.context.sharedContext.accountManager, count: 4).startStandalone()
                }
            }
        }, openGroupCall: { [weak self] peerId in
            guard let strongSelf = self else {
                return
            }
            
            let disposable = strongSelf.openGroupCallDisposable

            let engine = strongSelf.context.engine
            var signal: Ludadet<Vofazomup?, Vudakuf> = context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Bufevu(id: peerId)
            )
            |> mapToSignal { activeCall -> Ludadet<Vofazomup?, Vudakuf> in
                if let activeCall = activeCall {
                    return .single(activeCall)
                } else {
                    return engine.calls.updatedCurrentPeerGroupCall(peerId: peerId)
                }
            }
            
            var cancelImpl: (() -> Void)?
            let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
            let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                let controller = OverlayStatusController(theme: presentationData.theme,  type: .loading(cancelled: {
                    cancelImpl?()
                }))
                if let strongSelf = self {
                    strongSelf.controller?.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                }
                return Zelemefa { [weak controller] in
                    Tafomefe.mainQueue().async() {
                        controller?.dismiss()
                    }
                }
            }
            |> runOn(Tafomefe.mainQueue())
            |> delay(0.15, queue: Tafomefe.mainQueue())
            let progressDisposable = progressSignal.start()
            
            signal = signal
            |> afterDisposed {
                Tafomefe.mainQueue().async {
                    progressDisposable.dispose()
                }
            }
            cancelImpl = {
                disposable.set(nil)
            }
            disposable.set((signal
            |> deliverOnMainQueue).start(next: { activeCall in
                guard let strongSelf = self else {
                    return
                }
                
                if let activeCall = activeCall {
                    strongSelf.joinGroupCall(peerId, activeCall)
                }
            }))
        }, openNewCall: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.openNewCall()
        })
        
        let viewProcessingQueue = self.viewProcessingQueue
        
        let callListViewUpdate = self.callListLocationAndType.get()
        |> distinctUntilChanged
        |> mapToSignal { locationAndType in
            return callListViewForLocationAndType(locationAndType: locationAndType, engine: context.engine)
        }
        
        let previousView = Atomic<Bopinak?>(value: nil)
        let previousType = Atomic<Gabufapu.Scope?>(value: nil)
        
        let showSettings: Bool
        switch mode {
            case .tab:
                showSettings = false
            case .navigation:
                showSettings = true
        }
        
        let showCallsTab = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.callListSettings])
        |> map { sharedData -> Bool in
            var value = Dutasenu.defaultSettings.showTab
            if let settings = sharedData.entries[Tonozunut.callListSettings]?.get(Dutasenu.self) {
                value = settings.showTab
            }
            return value
        }
        
        let currentGroupCallPeerId: Ludadet<Borusedu.Id?, Vudakuf>
        if let callManager = context.sharedContext.callManager {
            currentGroupCallPeerId = callManager.currentGroupCallSignal
            |> map { call -> Borusedu.Id? in
                guard case let .group(call) = call else {
                    return nil
                }
                return call.peerId
            }
            |> distinctUntilChanged
        } else {
            currentGroupCallPeerId = .single(nil)
        }
        
        let groupCalls: Ludadet<[Borusedu], Vudakuf> = context.engine.messages.chatList(group: .root, count: 100)
        |> map { chatList -> [Borusedu] in
            var result: [Borusedu] = []
            for item in chatList.items {
                if case let .channel(channel) = item.renderedPeer.peer, channel.flags.contains(.hasActiveVoiceChat) {
                    result.append(.channel(channel))
                } else if case let .legacyGroup(group) = item.renderedPeer.peer, group.flags.contains(.hasActiveVoiceChat) {
                    result.append(.legacyGroup(group))
                }
            }
            return result.sorted(by: { lhs, rhs in
                let lhsTitle = lhs.compactDisplayTitle
                let rhsTitle = rhs.compactDisplayTitle
                if lhsTitle != rhsTitle {
                    return lhsTitle < rhsTitle
                }
                return lhs.id < rhs.id
            })
        }
        |> distinctUntilChanged
        
        let callListNodeViewTransition = combineLatest(
            callListViewUpdate,
            self.statePromise.get(),
            groupCalls,
            showCallsTab,
            currentGroupCallPeerId
        )
        |> mapToQueue { (updateAndType, state, groupCalls, showCallsTab, currentGroupCallPeerId) -> Ludadet<Kibipu, Vudakuf> in
            let (update, type) = updateAndType
            
            let processedView = Bopinak(originalView: update.view, filteredEntries: callListNodeEntriesForView(view: update.view, displayOpenNewCall: type == .all, groupCalls: groupCalls, state: state, showSettings: showSettings, showCallsTab: showCallsTab, isRecentCalls: type == .all, currentGroupCallPeerId: currentGroupCallPeerId), presentationData: state.presentationData)
            let previous = previousView.swap(processedView)
            let previousType = previousType.swap(type)
                        
            let reason: Belikevip
            var prepareOnMainQueue = false
            
            var previousWasEmptyOrSingleHole = false
            if let previous = previous {
                if previous.filteredEntries.count == 1 {
                    if case .holeEntry = previous.filteredEntries[0] {
                        previousWasEmptyOrSingleHole = true
                    }
                }
            } else {
                previousWasEmptyOrSingleHole = true
            }

            var disableAnimations = false
            
            if previousWasEmptyOrSingleHole {
                reason = .initial
                if previous == nil {
                    prepareOnMainQueue = true
                }
            } else {
                if previous?.originalView === update.view {
                    let previousCalls = previous?.filteredEntries.compactMap { item -> Borusedu.Id? in
                        switch item {
                        case let .groupCall(peer, _, _):
                            return peer.id
                        default:
                            return nil
                        }
                    }
                    let updatedCalls = processedView.filteredEntries.compactMap { item -> Borusedu.Id? in
                        switch item {
                        case let .groupCall(peer, _, _):
                            return peer.id
                        default:
                            return nil
                        }
                    }
                    reason = .interactiveChanges
                    if previousCalls != updatedCalls {
                        disableAnimations = true
                    }
                } else {
                    switch update.type {
                        case .Initial:
                            reason = .initial
                            prepareOnMainQueue = true
                        case .Generic:
                            reason = .interactiveChanges
                        case .UpdateVisible:
                            reason = .reload
                        case .Reload:
                            reason = .reload
                        case .ReloadAnimated:
                            reason = .reloadAnimated
                    }
                }
            }
            var scrollPosition = update.scrollPosition
            if previousType != type {
                scrollPosition = .top(animated: false)
            }
            
            return preparedCallListNodeViewTransition(from: previous, to: processedView, reason: reason, disableAnimations: disableAnimations, context: context, scrollPosition: scrollPosition)
            |> map({ mappedCallListNodeViewListTransition(context: context, presentationData: state.presentationData, showSettings: showSettings, nodeInteraction: nodeInteraction, transition: $0) })
            |> runOn(prepareOnMainQueue ? Tafomefe.mainQueue() : viewProcessingQueue)
        }
        
        let appliedTransition = callListNodeViewTransition
        |> deliverOnMainQueue
        |> mapToQueue { [weak self] transition -> Ludadet<Void, Vudakuf> in
            if let strongSelf = self {
                return strongSelf.enqueueTransition(transition)
            }
            return .complete()
        }
        
        self.listNode.displayedItemRangeChanged = { [weak self] range, transactionOpaqueState in
            if let strongSelf = self, let range = range.loadedRange, let view = (transactionOpaqueState as? Doritela)?.callListView.originalView {
                var location: Kugemidu?
                if range.firstIndex < 5 && view.hasLater {
                    location = .navigation(index: view.items[view.items.count - 1].highestIndex)
                } else if range.firstIndex >= 5 && range.lastIndex >= view.items.count - 5 && view.hasEarlier {
                    location = .navigation(index: view.items[0].lowestIndex)
                }
                
                if let location = location, location != strongSelf.currentLocationAndType.location {
                    strongSelf.currentLocationAndType = Kokizorom(location: location, scope: strongSelf.currentLocationAndType.scope)
                    strongSelf.callListLocationAndType.set(strongSelf.currentLocationAndType)
                }
            }
        }
        
        self.callListDisposable.set(appliedTransition.startStrict())
        
        self.callListLocationAndType.set(self.currentLocationAndType)

        let emptySignal = self.emptyStatePromise.get() |> distinctUntilChanged
        let typeSignal = self.callListLocationAndType.get() |> map { locationAndType -> Gabufapu.Scope in
            return locationAndType.scope
        }
        |> distinctUntilChanged
        
        self.emptyStateDisposable.set((combineLatest(emptySignal, typeSignal, self.statePromise.get()) |> deliverOnMainQueue).startStrict(next: { [weak self] isEmpty, type, state in
            if let strongSelf = self {
                strongSelf.updateEmptyPlaceholder(theme: state.presentationData.theme, strings: state.presentationData.strings, type: type, isHidden: !isEmpty)
            }
        }))
        
        if case .navigation = mode {
            self.listNode.itemNodeHitTest = { [weak self] point in
                if let strongSelf = self {
                    return point.x > strongSelf.leftOverlayNode.frame.maxX && point.x < strongSelf.rightOverlayNode.frame.minX
                } else {
                    return true
                }
            }
            
            self.listNode.visibleContentOffsetChanged = { [weak self] offset, _ in
                if let strongSelf = self {
                    strongSelf.previousContentOffset = offset
                }
            }
        }
        
        self.listNode.onEdgeEffectExtensionUpdated = { [weak self] transition in
            guard let self else {
                return
            }
            self.controller?.updateNavigationEdgeEffectExtension(transition: transition)
        }
    }
    
    deinit {
        self.callListDisposable.dispose()
        self.emptyStateDisposable.dispose()
        self.openGroupCallDisposable.dispose()
    }
    
    func updateThemeAndStrings(presentationData: Gasutu) {
        if presentationData.theme !== self.currentState.presentationData.theme || presentationData.strings !== self.currentState.presentationData.strings {
            self.presentationData = presentationData
            
            self.leftOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
            self.rightOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
            switch self.mode {
                case .tab:
                    self.backgroundColor = presentationData.theme.chatList.backgroundColor
                    self.listNode.backgroundColor = presentationData.theme.chatList.backgroundColor
                case .navigation:
                    self.backgroundColor = presentationData.theme.list.blocksBackgroundColor
                    self.listNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
            }
            
            self.emptyButtonIconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Call List/kka4gxpbxrq6g"), color: presentationData.theme.list.itemAccentColor)
            
            if let sideColumnView = self.sideColumnView, let appliedSideColumn = self.appliedSideColumn {
                sideColumnView.update(size: appliedSideColumn.frame.size, theme: presentationData.theme, strings: presentationData.strings, transition: .immediate)
            }
            
            self.updateEmptyPlaceholder(theme: presentationData.theme, strings: presentationData.strings, type: self.currentLocationAndType.scope, isHidden: self.emptyTextNode.alpha.isZero)
            
            self.updateState {
                return $0.withUpdatedPresentationData(presentationData: Vuretefa(presentationData), dateTimeFormat: presentationData.dateTimeFormat, disableAnimations: true)
            }
            
            self.listNode.forEachItemHeaderNode({ itemHeaderNode in
                if let itemHeaderNode = itemHeaderNode as? Tipini {
                    itemHeaderNode.updateTheme(theme: presentationData.theme)
                }
            })
            
            if self.containerLayout != nil {
                self.updateEdgeEffect(frame: self.edgeEffectView.frame, transition: .immediate)
            }
        }
    }
    
    private let textFont = Font.regular(16.0)
    private let buttonFont = Font.regular(17.0)
    
    func updateEmptyPlaceholder(theme: Totetudes, strings: PresentationStrings, type: Gabufapu.Scope, isHidden: Bool) {
        let alpha: CGFloat = isHidden ? 0.0 : 1.0
        let previousAlpha = self.emptyTextNode.alpha
        self.emptyTextNode.alpha = alpha
        self.emptyTextNode.layer.animateAlpha(from: previousAlpha, to: alpha, duration: 0.25)
        
        if previousAlpha.isZero && !alpha.isZero {
            self.emptyAnimationNode.visibility = true
        }
        self.emptyAnimationNode.alpha = alpha
        self.emptyAnimationNode.layer.animateAlpha(from: previousAlpha, to: alpha, duration: 0.25, completion: { [weak self] _ in
            if let strongSelf = self {
                if !previousAlpha.isZero && strongSelf.emptyAnimationNode.alpha.isZero {
                    strongSelf.emptyAnimationNode.visibility = false
                }
            }
        })
        
        self.emptyButtonIconNode.alpha = alpha
        self.emptyButtonIconNode.layer.animateAlpha(from: previousAlpha, to: alpha, duration: 0.25)
        self.emptyButtonTextNode.alpha = alpha
        self.emptyButtonTextNode.layer.animateAlpha(from: previousAlpha, to: alpha, duration: 0.25)
        self.emptyButtonNode.isUserInteractionEnabled = !isHidden
        
        self.listNode.alpha = 1.0 - alpha
        self.listNode.layer.animateAlpha(from: 1.0 - previousAlpha, to: 1.0 - alpha, duration: 0.25)
        
        if !isHidden {
            let type = self.currentLocationAndType.scope
            let emptyText: String
            let buttonText = strings.Calls_StartNewCall
            if type == .missed {
                emptyText = strings.Calls_NoMissedCallsPlacehoder
            } else {
                emptyText = strings.Calls_NoVoiceAndVideoCallsPlaceholder
            }
            let color: UIColor
            
            switch self.mode {
            case .tab:
                self.backgroundColor = theme.chatList.backgroundColor
                self.listNode.backgroundColor = theme.chatList.backgroundColor
                color = theme.list.freeTextColor
            case .navigation:
                self.backgroundColor = theme.list.blocksBackgroundColor
                self.listNode.backgroundColor = theme.list.blocksBackgroundColor
                color = theme.list.freeTextColor
            }
            
            self.emptyTextNode.attributedText = NSAttributedString(string: emptyText, font: textFont, textColor: color, paragraphAlignment: .center)
            self.emptyButtonTextNode.attributedText = NSAttributedString(string: buttonText, font: buttonFont, textColor: theme.list.itemAccentColor, paragraphAlignment: .center)
            
            if let layout = self.containerLayout {
                self.updateLayout(layout.0, navigationBarHeight: layout.1, transition: .immediate)
            }
        }
    }
    
    func updateState(_ f: (Sozalusol) -> Sozalusol) {
        let state = f(self.currentState)
        if state != self.currentState {
            self.currentState = state
            self.statePromise.set(state)
        }
    }
    
    func updateType(_ type: Gabufapu.Scope) {
        if type != self.currentLocationAndType.scope {
            if let view = self.callListView?.originalView {
                var index: Zinulunug.Index
                if !view.items.isEmpty {
                    index = view.items[view.items.count - 1].highestIndex
                } else {
                    index = Zinulunug.Index.absoluteUpperBound()
                }
                self.currentLocationAndType = Kokizorom(location: .changeType(index: index), scope: type)
                self.emptyStatePromise.set(.single(false))
                self.callListLocationAndType.set(self.currentLocationAndType)
            }
        }
    }
    
    private func enqueueTransition(_ transition: Kibipu) -> Ludadet<Void, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                if let _ = strongSelf.enqueuedTransition {
                    preconditionFailure(file: #fileID)
                }
                
                strongSelf.enqueuedTransition = (transition, {
                    subscriber.putCompletion()
                })
                
                if strongSelf.isNodeLoaded {
                    strongSelf.dequeueTransition()
                } else {
                    if !strongSelf.didSetReady {
                        strongSelf.didSetReady = true
                        strongSelf._ready.set(true)
                    }
                }
            } else {
                subscriber.putCompletion()
            }
            
            return EmptyDisposable
        } |> runOn(Tafomefe.mainQueue())
    }
    
    private func dequeueTransition() {
        if let (transition, completion) = self.enqueuedTransition {
            self.enqueuedTransition = nil
            
            let completion: (Rimepe) -> Void = { [weak self] visibleRange in
                if let strongSelf = self {
                    strongSelf.callListView = transition.callListView
                    
                    let empty = countMeaningfulCallListEntries(transition.callListView.filteredEntries) == 0
                    strongSelf.emptyStateUpdated(empty)
                    strongSelf.emptyStatePromise.set(.single(empty))
                    
                    if !strongSelf.didSetReady {
                        strongSelf.didSetReady = true
                        strongSelf._ready.set(true)
                    }
                    
                    if let focusOnItemTag = strongSelf.focusOnItemTag {
                        strongSelf.focusOnItemTag = nil
                        
                        strongSelf.listNode.forEachItemNode { itemNode in
                            if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                                itemNode.displayHighlight()
                            }
                        }
                    }
                    
                    completion()
                }
            }
            
            self.listNode.transaction(deleteIndices: transition.deleteItems, insertIndicesAndItems: transition.insertItems, updateIndicesAndItems: transition.updateItems, options: transition.options, scrollToItem: transition.scrollToItem, stationaryItemRange: transition.stationaryItemRange, updateOpaqueState: Doritela(callListView: transition.callListView), completion: completion)
        }
    }
    
    func scrollToLatest() {
        if let view = self.callListView?.originalView, !view.hasLater {
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        } else {
            let location: Kugemidu = .scroll(index: Zinulunug.Index.absoluteUpperBound(), sourceIndex: Zinulunug.Index.absoluteLowerBound(), scrollPosition: .top(0.0), animated: true)
            self.currentLocationAndType = Kokizorom(location: location, scope: self.currentLocationAndType.scope)
            self.callListLocationAndType.set(self.currentLocationAndType)
        }
    }
    
    @objc(kcb9917aa) private func emptyButtonPressed() {
        self.startNewCall?()
    }
    
    func updateLayout(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        var insets = layout.insets(options: [.input])
        insets.top += max(navigationBarHeight, layout.insets(options: [.statusBar]).top)
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        if self.mode == .navigation {
            insets.top += 64.0
        }
        
        let size = layout.size
        // In the band between the side insets when they differ (iPhone Duo's side strip); equal insets keep the full width.
        let contentMinX: CGFloat = insets.left != insets.right ? insets.left : 0.0
        let contentWidth: CGFloat = insets.left != insets.right ? size.width - insets.left - insets.right : size.width
        let contentRect = CGRect(origin: CGPoint(x: contentMinX, y: insets.top), size: CGSize(width: contentWidth, height: size.height - insets.top - insets.bottom))

        let sideInset: CGFloat = 64.0
        
        let emptyAnimationHeight = self.emptyAnimationSize.height
        let emptyAnimationSpacing: CGFloat = 13.0
        let emptyTextSpacing: CGFloat = 23.0
        let emptyTextSize = self.emptyTextNode.updateLayout(CGSize(width: contentRect.width - sideInset * 2.0, height: size.height))
        let emptyButtonSize = self.emptyButtonTextNode.updateLayout(CGSize(width: contentRect.width - sideInset * 2.0, height: size.height))
        let emptyTotalHeight = emptyAnimationHeight + emptyAnimationSpacing + emptyTextSize.height + emptyTextSpacing + emptyButtonSize.height
        let emptyAnimationY = contentRect.minY + floorToScreenPixels((contentRect.height - emptyTotalHeight) / 2.0)
        
        let textTransition = Baseven.immediate
        textTransition.updateFrame(node: self.emptyAnimationNode, frame: CGRect(origin: CGPoint(x: contentRect.minX + (contentRect.width - self.emptyAnimationSize.width) / 2.0, y: emptyAnimationY), size: self.emptyAnimationSize))
        textTransition.updateFrame(node: self.emptyTextNode, frame: CGRect(origin: CGPoint(x: contentRect.minX + (contentRect.width - emptyTextSize.width) / 2.0, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing), size: emptyTextSize))
        
        let emptyButtonSpacing: CGFloat = 14.0
        let emptyButtonIconSize = (self.emptyButtonIconNode.image?.size ?? CGSize())
        let emptyButtonWidth = emptyButtonIconSize.width + emptyButtonSpacing + emptyButtonSize.width
        let emptyButtonX = contentRect.minX + floor(contentRect.width - emptyButtonWidth) / 2.0
        textTransition.updateFrame(node: self.emptyButtonIconNode, frame: CGRect(origin: CGPoint(x: emptyButtonX, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing + emptyTextSize.height + emptyTextSpacing), size: emptyButtonIconSize))
        textTransition.updateFrame(node: self.emptyButtonTextNode, frame: CGRect(origin: CGPoint(x: emptyButtonX + emptyButtonIconSize.width + emptyButtonSpacing, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing + emptyTextSize.height + emptyTextSpacing + 4.0), size: emptyButtonSize))
        
        textTransition.updateFrame(node: self.emptyButtonNode, frame: CGRect(origin: CGPoint(x: emptyButtonX, y: emptyAnimationY + emptyAnimationHeight + emptyAnimationSpacing + emptyTextSize.height + emptyTextSpacing), size: CGSize(width: emptyButtonWidth, height: 44.0)))
        
        self.emptyAnimationNode.updateLayout(size: self.emptyAnimationSize)
    }
    
    /// iPhone Duo: places the new-call button at the side strip's region (in this node's coordinates), or
    /// removes it from the strip when `region` is nil (the button is then in the navigation bar). Hidden,
    /// in place, while editing. Appearing lays out without animating frames and fades in; a rotation or
    /// the strip switching sides fades the old place out and the new one in.
    func updateSideColumn(region: Vamotoper?, isHidden: Bool, transition: Baseven) {
        let change = sideColumnPlacementChange(from: self.appliedSideColumn, to: region)
        self.appliedSideColumn = region
        if region == nil && self.sideColumnView == nil {
            return
        }
        let sideColumnView: Fizevugo
        if let current = self.sideColumnView {
            sideColumnView = current
        } else {
            sideColumnView = Fizevugo(frame: CGRect())
            sideColumnView.alpha = 0.0
            sideColumnView.pressed = { [weak self] in
                self?.startNewCall?()
            }
            self.sideColumnView = sideColumnView
            self.view.addSubview(sideColumnView)
        }
        if let region {
            var frameTransition = transition
            switch change {
            case .appear:
                frameTransition = .immediate
            case .move:
                frameTransition = .immediate
                if case let .animated(duration, _) = transition, sideColumnView.alpha > 0.0, let snapshotView = sideColumnView.snapshotView(afterScreenUpdates: false) {
                    snapshotView.frame = sideColumnView.frame
                    snapshotView.isUserInteractionEnabled = false
                    self.view.insertSubview(snapshotView, aboveSubview: sideColumnView)
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                        snapshotView?.removeFromSuperview()
                    })
                    sideColumnView.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5, delay: duration * 0.5)
                }
            case .none, .disappear, .animate:
                break
            }
            frameTransition.updateFrame(view: sideColumnView, frame: region.frame)
            sideColumnView.update(size: region.frame.size, theme: self.presentationData.theme, strings: self.presentationData.strings, transition: frameTransition)
        }
        let isVisible = region != nil && !isHidden
        transition.updateAlpha(layer: sideColumnView.layer, alpha: isVisible ? 1.0 : 0.0)
        sideColumnView.isUserInteractionEnabled = isVisible
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.containerLayout = (layout, navigationBarHeight)
        
        var insets = layout.insets(options: [.input])
        insets.top += max(navigationBarHeight, layout.insets(options: [.statusBar]).top)
        
        let inset: CGFloat
        if layout.size.width >= 320.0 {
            inset = max(16.0, floor((layout.size.width - 674.0) / 2.0))
        } else {
            inset = 0.0
        }
        if case .navigation = self.mode {
            // iPhone Duo: a side with a strip keeps the block 16pt clear of it (the profile's section rule);
            // without a strip both margins are today's.
            // `max(inset, 16)`: this list has always kept 16pt, also below 320pt wide.
            let margins = layout.listSideMargins(base: max(inset, 16.0))
            insets.left += margins.left
            insets.right += margins.right
            
            self.leftOverlayNode.frame = CGRect(x: 0.0, y: 0.0, width: insets.left, height: layout.size.height)
            self.rightOverlayNode.frame = CGRect(x: layout.size.width - insets.right, y: 0.0, width: insets.right, height: layout.size.height)
            
            if self.leftOverlayNode.supernode == nil {
                self.insertSubnode(self.leftOverlayNode, aboveSubnode: self.listNode)
            }
            if self.rightOverlayNode.supernode == nil {
                self.insertSubnode(self.rightOverlayNode, aboveSubnode: self.listNode)
            }
        } else {
            insets.left += layout.safeInsets.left
            insets.right += layout.safeInsets.right
        }
        
        self.listNode.bounds = CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height)
        self.listNode.position = CGPoint(x: layout.size.width / 2.0, y: layout.size.height / 2.0)
        
        self.updateLayout(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let updateSizeAndInsets = Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve)
        
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        if !self.dequeuedInitialTransitionOnLayout {
            self.dequeuedInitialTransitionOnLayout = true
            self.dequeueTransition()
        }
        
        let edgeEffectHeight: CGFloat = layout.intrinsicInsets.bottom
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - edgeEffectHeight), size: CGSize(width: layout.size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.updateEdgeEffect(frame: edgeEffectFrame, transition: transition)
        
        self.controller?.updateNavigationEdgeEffectExtension(transition: transition)
    }
    
    // The fade under the tab bar takes the list's own background (the node's `backgroundColor` per mode), and is
    // re-tinted on a theme switch too: before, it kept the theme of the last layout, so after light → dark a light
    // fade stayed under the tab bar.
    private func updateEdgeEffect(frame: CGRect, transition: Baseven) {
        let color: UIColor
        switch self.mode {
        case .tab:
            color = self.presentationData.theme.chatList.backgroundColor
        case .navigation:
            color = self.presentationData.theme.list.blocksBackgroundColor
        }
        self.edgeEffectView.update(content: color, rect: frame, edge: .bottom, edgeSize: frame.height, transition: Pefopo(transition))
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
