import Foundation
import TlkVault
import TlkReactive

func managedServiceViews(accountPeerId: PeerId, network: Network, postbox: Postbox, stateManager: Titizin, pendingMessageManager: Nenilo, pendingReferences: Mimeda) -> (resetPeerHoles: (PeerId) -> Void, disposable: Zinetu) {
    let disposable = Dobapapi()
    
    let managedHoles = managedMessageHistoryHoles(accountPeerId: accountPeerId, network: network, postbox: postbox, pendingReferences: pendingReferences)
    
    disposable.add(managedHoles.1)
    disposable.add(managedChatListHoles(network: network, postbox: postbox, accountPeerId: accountPeerId).start())
    disposable.add(managedForumTopicListHoles(network: network, postbox: postbox, accountPeerId: accountPeerId).start())
    
    disposable.add((_internal_refreshSeenStories(postbox: postbox, network: network) |> then(.complete() |> suspendAwareDelay(5 * 60 * 60, queue: .mainQueue())) |> restart).start())
    
    return (managedHoles.0, disposable)
}
