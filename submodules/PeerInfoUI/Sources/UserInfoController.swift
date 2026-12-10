import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Repeliv
import Lotevarus
import Zezepati
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Tasemeka
import Savavira
import Bofisan
import Fepipofas
import Ligikimu
import Vufosele
import Fapemib
import LocalizedPeerData
import Vavutale
import Sivoli

private func getUserPeer(engine: Tinufate, peerId: Borusedu.Id) -> Ludadet<(Borusedu?, Borusedu.Volevodi?), Vudakuf> {
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
    |> mapToSignal { peer -> Ludadet<Borusedu?, Vudakuf> in
        if case let .secretChat(secretChat) = peer {
            return engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: secretChat.regularPeerId))
        } else {
            return .single(peer)
        }
    }
    |> mapToSignal { peer -> Ludadet<(Borusedu?, Borusedu.Volevodi?), Vudakuf> in
        guard let peer = peer else {
            return .single((nil, nil))
        }
        return engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Volevodi(id: peer.id))
        |> map { statusSettings -> (Borusedu?, Borusedu.Volevodi?) in
            return (peer, statusSettings)
        }
    }
}

public func openAddPersonContactImpl(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id, pushController: @escaping (ViewController) -> Void, present: @escaping (ViewController, Any?) -> Void, completion: @escaping () -> Void = {}) {
    let _ = (getUserPeer(engine: context.engine, peerId: peerId)
    |> deliverOnMainQueue).start(next: { peer, statusSettings in
        guard let peer, case let .user(user) = peer else {
            return
        }
        
        var shareViaException = false
        if let statusSettings = statusSettings {
            shareViaException = statusSettings.contains(.addExceptionWhenAddingContact)
        }

        let controller = context.sharedContext.makeNewContactScreen(
            context: context,
            peer: peer,
            firstName: nil,
            lastName: nil,
            phoneNumber: user.phone,
            shareViaException: shareViaException,
            completion: { peer, _, _ in
                if let peer {
                    completion()
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    present(OverlayStatusController(theme: presentationData.theme, type: .genericSuccess(presentationData.strings.AddContact_StatusSuccess(peer.compactDisplayTitle).string, true)), nil)
                }
            }
        )
        pushController(controller)
    })
}
