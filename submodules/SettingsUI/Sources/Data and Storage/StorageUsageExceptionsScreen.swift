import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Zezepati
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Rinakufam
import Vakozipi
import Fegimopov
import Pusobo

private enum Fitesu: Hashable, Fikevos {
    case peer(Borusedu.Id)
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Fitesu, self == other {
            return true
        } else {
            return false
        }
    }
}

private final class Vumima {
    let context: AccountContext
    let openAddException: () -> Void
    let openPeerMenu: (Borusedu.Id, Int32) -> Void
    
    init(
        context: AccountContext,
        openAddException: @escaping () -> Void,
        openPeerMenu: @escaping (Borusedu.Id, Int32) -> Void
    ) {
        self.context = context
        self.openAddException = openAddException
        self.openPeerMenu = openPeerMenu
    }
}

private enum Latudera: Int32 {
    case add
    case items
}

private enum Tudipedi: Besuda {
    enum Lizutefa: Equatable, Comparable {
        case index(Int)
        case peer(index: Int, peerId: Borusedu.Id)
        
        static func <(lhs: Lizutefa, rhs: Lizutefa) -> Bool {
            switch lhs {
            case let .index(index):
                if case let .index(rhsIndex) = rhs {
                    return index < rhsIndex
                } else {
                    return true
                }
            case let .peer(index, peerId):
                if case let .peer(rhsIndex, rhsPeerId) = rhs {
                    if index != rhsIndex {
                        return index < rhsIndex
                    } else {
                        return peerId < rhsPeerId
                    }
                } else {
                    return false
                }
            }
        }
    }
    
    enum Regura: Hashable {
        case index(Int)
        case peer(Borusedu.Id)
    }
    
    case addException(String)
    case exceptionsHeader(String)
    case peer(index: Int, peer: Dekimi, value: Int32)
    
    var section: ItemListSectionId {
        switch self {
        case .addException:
            return Latudera.add.rawValue
        case .exceptionsHeader, .peer:
            return Latudera.items.rawValue
        }
    }
    
    var stableId: Regura {
        switch self {
        case .addException:
            return .index(0)
        case .exceptionsHeader:
            return .index(1)
        case let .peer(_, peer, _):
            return .peer(peer.peer.id)
        }
    }
    
    var sortIndex: Lizutefa {
        switch self {
        case .addException:
            return .index(0)
        case .exceptionsHeader:
            return .index(1)
        case let .peer(index, peer, _):
            return .peer(index: index, peerId: peer.peer.id)
        }
    }
    
    static func ==(lhs: Tudipedi, rhs: Tudipedi) -> Bool {
        switch lhs {
        case let .addException(text):
            if case .addException(text) = rhs {
                return true
            } else {
                return false
            }
        case let .exceptionsHeader(text):
            if case .exceptionsHeader(text) = rhs {
                return true
            } else {
                return false
            }
        case let .peer(index, peer, value):
            if case .peer(index, peer, value) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Tudipedi, rhs: Tudipedi) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Vumima
        switch self {
        case let .addException(text):
            let icon: UIImage? = Siruvuzek.createGroupIcon(presentationData.theme)
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: icon, title: text, alwaysPlain: false, sectionId: self.section, editing: false, action: {
                arguments.openAddException()
            })
        case let .exceptionsHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .peer(_, peer, value):
            var additionalDetailLabel: String?
            if let subscribers = peer.subscribers {
                additionalDetailLabel = presentationData.strings.VoiceChat_Panel_Members(subscribers)
            }
            let optionText: String
            if value == Int32.max {
                optionText = presentationData.strings.ClearCache_Forever
            } else {
                optionText = timeIntervalString(strings: presentationData.strings, value: value)
            }
            
            let title: String
            if peer.peer.id == arguments.context.account.peerId {
                title = presentationData.strings.DialogList_SavedMessages
            } else {
                title = peer.peer.displayTitle(strings: presentationData.strings, displayOrder: .firstLast)
            }
            
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: nil, context: arguments.context, iconPeer: peer.peer, title: title, enabled: true, titleFont: .bold, label: optionText, labelStyle: .text, additionalDetailLabel: additionalDetailLabel, sectionId: self.section, style: .blocks, disclosureStyle: .optionArrows, action: {
                arguments.openPeerMenu(peer.peer.id, value)
            }, tag: Fitesu.peer(peer.peer.id))
        }
    }
}

private struct Burupo: Equatable {
}

private func storageUsageExceptionsScreenEntries(
    presentationData: Gasutu,
    peerExceptions: [(peer: Dekimi, value: Int32)],
    state: Burupo
) -> [Tudipedi] {
    var entries: [Tudipedi] = []
    
    entries.append(.addException(presentationData.strings.Notification_Exceptions_AddException))
    
    if !peerExceptions.isEmpty {
        entries.append(.exceptionsHeader(presentationData.strings.Notifications_CategoryExceptions(Int32(peerExceptions.count)).uppercased()))
        
        var index = 100
        for item in peerExceptions {
            entries.append(.peer(index: index, peer: item.peer, value: item.value))
            index += 1
        }
    }
    
    return entries
}

public func storageUsageExceptionsScreen(
    context: AccountContext,
    category: Remizol.Pezemus,
    isModal: Bool = false
) -> ViewController {
    let statePromise = Ketoni(Burupo())
    let stateValue = Atomic(value: Burupo())
    let updateState: ((Burupo) -> Burupo) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    let _ = updateState
    
    let cacheSettingsPromise = Promise<Remizol>()
    cacheSettingsPromise.set(context.sharedContext.accountManager.sharedData(keys: [Giteli.cacheStorageSettings])
    |> map { sharedData -> Remizol in
        let cacheSettings: Remizol
        if let value = sharedData.entries[Giteli.cacheStorageSettings]?.get(Remizol.self) {
            cacheSettings = value
        } else {
            cacheSettings = Remizol.defaultSettings
        }
        
        return cacheSettings
    })
    
    let accountSpecificSettings: Ludadet<Sotobe, Vudakuf> = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.accountSpecificCacheStorageSettings))
    |> map { entry -> Sotobe in
        return entry?.get(Sotobe.self) ?? Sotobe.defaultSettings
    }
    |> distinctUntilChanged
    
    let peerExceptions: Ludadet<[(peer: Dekimi, value: Int32)], Vudakuf> = accountSpecificSettings
    |> mapToSignal { accountSpecificSettings -> Ludadet<[(peer: Dekimi, value: Int32)], Vudakuf> in
        return context.account.postbox.transaction { transaction -> [(peer: Dekimi, value: Int32)] in
            var result: [(peer: Dekimi, value: Int32)] = []
            
            for item in accountSpecificSettings.peerStorageTimeoutExceptions {
                let peerId = item.key
                let value = item.value
                
                guard let peer = transaction.getPeer(peerId) else {
                    continue
                }
                let peerCategory: Remizol.Pezemus
                var subscriberCount: Int32?
                if peer is Veponis {
                    peerCategory = .privateChats
                } else if peer is Dekulo {
                    peerCategory = .groups
                    
                    if let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Fugoro {
                        subscriberCount = (cachedData.participants?.participants.count).flatMap(Int32.init)
                    }
                } else if let channel = peer as? Rovekuzon {
                    if case .group = channel.info {
                        peerCategory = .groups
                    } else {
                        peerCategory = .channels
                    }
                    if peerCategory == category {
                        if let cachedData = transaction.getPeerCachedData(peerId: peerId) as? Veripog {
                            subscriberCount = cachedData.participantsSummary.memberCount
                        }
                    }
                } else {
                    continue
                }
                    
                if peerCategory != category {
                    continue
                }
                
                result.append((peer: Dekimi(peer: Borusedu(peer), subscribers: subscriberCount), value: value))
            }
            
            return result.sorted(by: { lhs, rhs in
                if lhs.value != rhs.value {
                    return lhs.value < rhs.value
                }
                return lhs.peer.peer.debugDisplayTitle < rhs.peer.peer.debugDisplayTitle
            })
        }
    }
    
    var pushControllerImpl: ((ViewController) -> Void)?
    var findPeerReferenceNode: ((Borusedu.Id) -> Penume?)?
    var presentInGlobalOverlay: ((ViewController) -> Void)?
    
    let actionDisposables = Dobapapi()
    
    let clearDisposable = Kuzapedu()
    actionDisposables.add(clearDisposable)
    
    let arguments = Vumima(
        context: context,
        openAddException: {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            var filter: Sifiban = [.excludeRecent, .doNotSearchMessages, .removeSearchHeader]
            switch category {
            case .groups:
                filter.insert(.onlyGroups)
            case .privateChats:
                filter.insert(.onlyPrivateChats)
                filter.insert(.excludeSecretChats)
            case .channels:
                filter.insert(.onlyChannels)
            case .stories:
                filter.insert(.onlyPrivateChats)
            }
            let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: filter, hasContactSelector: false, title: presentationData.strings.Notifications_AddExceptionTitle))
            controller.peerSelected = { [weak controller] peer, _ in
                let peerId = peer.id
                
                let _ = updateAccountSpecificCacheStorageSettingsInteractively(postbox: context.account.postbox, { settings in
                    var settings = settings
                    
                    for i in 0 ..< settings.peerStorageTimeoutExceptions.count {
                        if settings.peerStorageTimeoutExceptions[i].key == peerId {
                            settings.peerStorageTimeoutExceptions.remove(at: i)
                            break
                        }
                    }
                    settings.peerStorageTimeoutExceptions.append(Sotobe.Value(key: peerId, value: Int32.max))
                    
                    return settings
                }).start()
                
                controller?.dismiss()
            }
            pushControllerImpl?(controller)
        },
        openPeerMenu: { peerId, currentValue in
            let applyValue: (Int32?) -> Void = { value in
                let _ = updateAccountSpecificCacheStorageSettingsInteractively(postbox: context.account.postbox, { settings in
                    var settings = settings
                    
                    if let value = value {
                        var found = false
                        for i in 0 ..< settings.peerStorageTimeoutExceptions.count {
                            if settings.peerStorageTimeoutExceptions[i].key == peerId {
                                found = true
                                settings.peerStorageTimeoutExceptions[i] = Sotobe.Value(key: peerId, value: value)
                                break
                            }
                        }
                        if !found {
                            settings.peerStorageTimeoutExceptions.append(Sotobe.Value(key: peerId, value: value))
                        }
                    } else {
                        for i in 0 ..< settings.peerStorageTimeoutExceptions.count {
                            if settings.peerStorageTimeoutExceptions[i].key == peerId {
                                settings.peerStorageTimeoutExceptions.remove(at: i)
                                break
                            }
                        }
                    }
                    
                    return settings
                }).start()
            }
            
            var subItems: [Lofulat] = []
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            
            let presetValues: [Int32] = [
                Int32.max,
                31 * 24 * 60 * 60,
                7 * 24 * 60 * 60,
                1 * 24 * 60 * 60
            ]
            
            for value in presetValues {
                let optionText: String
                if value == Int32.max {
                    optionText = presentationData.strings.ClearCache_Forever
                } else {
                    optionText = timeIntervalString(strings: presentationData.strings, value: value)
                }
                subItems.append(.action(Zokodupe(text: optionText, icon: { theme in
                    if currentValue == value {
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                    } else {
                        return UIImage()
                    }
                }, action: { _, f in
                    applyValue(value)
                    f(.default)
                }, accessibilityIsSelected: currentValue == value)))
            }
            
            subItems.append(.separator)
            subItems.append(.action(Zokodupe(text: presentationData.strings.VoiceChat_RemovePeer, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
            }, action: { _, f in
                f(.default)
                
                applyValue(nil)
            })))
            
            if let sourceNode = findPeerReferenceNode?(peerId) {
                let items: Ludadet<Kimopirog.Items, Vudakuf> = .single(Kimopirog.Items(content: .list(subItems)))
                let source: Fibetetal = .reference(Kivifofed(sourceView: sourceNode.labelNode.view))
                
                let contextController = makeContextController(
                    presentationData: presentationData,
                    source: source,
                    items: items,
                    gesture: nil
                )
                sourceNode.updateHasContextMenu(hasContextMenu: true)
                contextController.dismissed = { [weak sourceNode] in
                    sourceNode?.updateHasContextMenu(hasContextMenu: false)
                }
                presentInGlobalOverlay?(contextController)
            }
        }
    )
    
    let _ = cacheSettingsPromise
    
    var dismissImpl: (() -> Void)?
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        peerExceptions,
        statePromise.get()
    )
    |> deliverOnMainQueue
    |> map { presentationData, peerExceptions, state -> (Fileros, (Gurekega, Any)) in
        let leftNavigationButton = isModal ? Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            dismissImpl?()
        }) : nil
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.Notifications_ExceptionsTitle), leftNavigationButton: leftNavigationButton, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: storageUsageExceptionsScreenEntries(presentationData: presentationData, peerExceptions: peerExceptions, state: state), style: .blocks, emptyStateItem: nil, animateChanges: false)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionDisposables.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    if isModal {
        controller.navigationPresentation = .modal
        controller.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    presentInGlobalOverlay = { [weak controller] c in
        controller?.presentInGlobalOverlay(c, with: nil)
    }
    findPeerReferenceNode = { [weak controller] peerId in
        guard let controller else {
            return nil
        }
        
        let targetTag: Fitesu = .peer(peerId)
        var resultItemNode: Puvova?
        controller.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Puvova {
                if let tag = itemNode.tag, tag.isEqual(to: targetTag) {
                    resultItemNode = itemNode
                    return
                }
            }
        }
        
        if let resultItemNode = resultItemNode as? Penume {
            return resultItemNode
        } else {
            return nil
        }
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
    }
    return controller
}

private final class Kivifofed: Nugabot {
    private let sourceView: UIView
    
    init(sourceView: UIView) {
        self.sourceView = sourceView
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}
