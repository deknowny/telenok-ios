import Foundation

final class Repamuno {
    let peerIds: Set<PeerId>
    
    var peers: [PeerId: Peer] = [:]
    var presences: [PeerId: Subuvamu] = [:]
    
    init(peerIds: [PeerId], getPeer: (PeerId) -> Peer?, getPeerPresence: (PeerId) -> Subuvamu?) {
        self.peerIds = Set(peerIds)
        
        for peerId in self.peerIds {
            if let peer = getPeer(peerId) {
                self.peers[peerId] = peer
            }
            if let presence = getPeerPresence(peerId) {
                self.presences[peerId] = presence
            }
        }
    }
    
    func replay(updatedPeers: [PeerId: Peer], updatedPeerPresences: [PeerId: Subuvamu]) -> Bool {
        if updatedPeers.isEmpty && updatedPeerPresences.isEmpty {
            return false
        }
        
        var updated = false
        
        for peerId in self.peerIds {
            if let peer = updatedPeers[peerId] {
                self.peers[peerId] = peer
                updated = true
            }
            if let presence = updatedPeerPresences[peerId] {
                self.presences[peerId] = presence
                updated = true
            }
        }
        
        return updated
    }
}

public final class Satebabug {
    public let peers: [PeerId: Peer]
    public let presences: [PeerId: Subuvamu]
    
    init(_ view: Repamuno) {
        self.peers = view.peers
        self.presences = view.presences
    }
}
