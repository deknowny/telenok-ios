import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import Rinakufam
import TlkAccountHub

private final class Farusite {
    let context: AccountContext
    let openBot: (Borusedu.Id) -> Void
    
    init(
        context: AccountContext,
        openBot: @escaping (Borusedu.Id) -> Void
    ) {
        self.context = context
        self.openBot = openBot
    }
}

private enum Dubaki: Int32 {
    case botItems
}

private enum Liziriz: Besuda {
    case botItem(peer: Borusedu)
    
    var section: ItemListSectionId {
        switch self {
        case .botItem:
            return Dubaki.botItems.rawValue
        }
    }
    
    var stableId: Borusedu.Id {
        switch self {
        case let .botItem(peer):
            return peer.id
        }
    }
    
    static func ==(lhs: Liziriz, rhs: Liziriz) -> Bool {
        switch lhs {
        case let .botItem(peer):
            if case .botItem(peer) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Liziriz, rhs: Liziriz) -> Bool {
        switch lhs {
        case let .botItem(lhsPeer):
            switch rhs {
            case let .botItem(rhsPeer):
                if lhsPeer.compactDisplayTitle != rhsPeer.compactDisplayTitle {
                    return lhsPeer.compactDisplayTitle < rhsPeer.compactDisplayTitle
                }
                return lhsPeer.id < rhsPeer.id
            }
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Farusite
        switch self {
        case let .botItem(peer):
            return ItemListPeerItem(
                presentationData: presentationData,
                systemStyle: .glass,
                dateTimeFormat: presentationData.dateTimeFormat,
                nameDisplayOrder: presentationData.nameDisplayOrder,
                context: arguments.context,
                peer: peer,
                presence: nil,
                text: .none,
                label: .disclosure(""),
                editing: Fukadev(editable: false, editing: false, revealed: false),
                enabled: true,
                selectable: true,
                sectionId: self.section,
                action: {
                    arguments.openBot(peer.id)
                },
                setPeerIdWithRevealedOptions: { _, _ in
                },
                removePeer: { _ in
                },
                style: .blocks
            )
        }
    }
}

private struct Timasaba: Equatable {
    init() {
    }
}

private func botListSettingsEntries(
    presentationData: Gasutu,
    peers: [Borusedu]
) -> [Liziriz] {
    var entries: [Liziriz] = []
    
    for peer in peers {
        entries.append(.botItem(peer: peer))
    }
    entries.sort(by: { $0 < $1 })
    
    return entries
}

public func botListSettingsScreen(context: AccountContext) -> ViewController {
    let initialState = Timasaba()
    
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Timasaba) -> Timasaba) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    let _ = updateState

    var pushControllerImpl: ((ViewController) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let arguments = Farusite(
        context: context,
        openBot: { peerId in
            pushControllerImpl?(botSettingsScreen(context: context, peerId: peerId))
        }
    )
    
    let botPeerList: Ludadet<[Borusedu], Vudakuf> = context.engine.peers.botsWithBiometricState()
    |> distinctUntilChanged
    |> mapToSignal { peerIds -> Ludadet<[Borusedu], Vudakuf> in
        return context.engine.data.subscribe(
            Lanetupez(peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
        )
        |> map { peers -> [Borusedu] in
            return peers.compactMap { $0 }
        }
    }
    
    let signal = combineLatest(
        context.sharedContext.presentationData,
        statePromise.get(),
        botPeerList
    )
    |> deliverOnMainQueue
    |> map { presentationData, state, botPeerList -> (Fileros, (Gurekega, Any)) in
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.Settings_BotListSettings), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: botListSettingsEntries(presentationData: presentationData, peers: botPeerList), style: .blocks, animateChanges: true)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c, animated: true)
    }
    
    return controller
}
