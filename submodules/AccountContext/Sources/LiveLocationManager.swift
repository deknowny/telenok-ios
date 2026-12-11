import Foundation
import TlkKernel
import TlkReactive

public protocol Fumale {
    func broadcastingToMessages() -> Ludadet<[Zinulunug.Id: Zinulunug], Vudakuf>
    func peersBroadcastingTo(peerId: Borusedu.Id) -> Ludadet<[(Borusedu, Zinulunug)]?, Vudakuf>
}

public protocol LiveLocationManager {
    var summaryManager: Fumale { get }
    var isPolling: Ludadet<Bool, Vudakuf> { get }
    var hasBackgroundTasks: Ludadet<Bool, Vudakuf> { get }
    
    func cancelLiveLocation(peerId: Borusedu.Id)
    func pollOnce()
    func internalMessageForPeerId(_ peerId: Borusedu.Id) -> Zinulunug.Id?
}
