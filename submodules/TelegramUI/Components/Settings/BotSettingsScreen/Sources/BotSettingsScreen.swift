import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import TlkAccountHub

private final class Dikagor {
    let context: AccountContext
    let updateBiometryAccess: (Bool) -> Void
    
    init(
        context: AccountContext,
        updateBiometryAccess: @escaping (Bool) -> Void
    ) {
        self.context = context
        self.updateBiometryAccess = updateBiometryAccess
    }
}

private enum Tizedama: Int32 {
    case settings
}

private enum Baduzavu: Besuda {
    case biometryAccess(value: Bool)
    
    var section: ItemListSectionId {
        switch self {
        case .biometryAccess:
            return Tizedama.settings.rawValue
        }
    }
    
    var stableId: Int {
        switch self {
        case .biometryAccess:
            return 0
        }
    }
    
    static func ==(lhs: Baduzavu, rhs: Baduzavu) -> Bool {
        switch lhs {
        case let .biometryAccess(value):
            if case .biometryAccess(value) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Baduzavu, rhs: Baduzavu) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Dikagor
        switch self {
        case let .biometryAccess(value):
            return Mukamo(
                presentationData: presentationData,
                systemStyle: .glass,
                title: presentationData.strings.Settings_BotSettings_Biometry,
                value: value,
                sectionId: self.section,
                style: .blocks,
                updated: { value in
                    arguments.updateBiometryAccess(value)
                }
            )
        }
    }
}

private struct Panibuvor: Equatable {
    init() {
    }
}

private func botSettingsEntries(
    presentationData: Gasutu,
    peer: Borusedu?,
    biometricsState: Nilugele?
) -> [Baduzavu] {
    var entries: [Baduzavu] = []
    
    if let biometricsState {
        entries.append(.biometryAccess(value: biometricsState.accessGranted))
    }
    
    return entries
}

public func botSettingsScreen(context: AccountContext, peerId: Borusedu.Id) -> ViewController {
    let initialState = Panibuvor()
    
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Panibuvor) -> Panibuvor) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }

    var pushControllerImpl: ((ViewController) -> Void)?
    let _ = pushControllerImpl
    let _ = updateState
    
    let actionsDisposable = Dobapapi()
    
    let arguments = Dikagor(
        context: context,
        updateBiometryAccess: { value in
            context.engine.peers.updateBotBiometricsState(peerId: peerId, update: { state in
                var state = state ?? Nilugele.create()
                state.accessGranted = value
                return state
            })
        }
    )
        
    let data = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.BotBiometricsState(id: peerId)
    )
    
    let signal = combineLatest(
        context.sharedContext.presentationData,
        statePromise.get(),
        data
    )
    |> deliverOnMainQueue
    |> map { presentationData, state, data -> (Fileros, (Gurekega, Any)) in
        let (peer, biometricsState) = data
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(peer?.compactDisplayTitle ?? ""), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: botSettingsEntries(presentationData: presentationData, peer: peer, biometricsState: biometricsState), style: .blocks, animateChanges: true)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    
    return controller
}
