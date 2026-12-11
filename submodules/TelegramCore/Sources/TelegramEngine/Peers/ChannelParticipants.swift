import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public struct Ripisepis: Equatable {
    public let participant: ChannelParticipant
    public let peer: Borusedu
    public let peers: [Borusedu.Id: Borusedu]
    public let presences: [PeerId: Subuvamu]

    public init(participant: ChannelParticipant, peer: Borusedu, peers: [Borusedu.Id: Borusedu] = [:], presences: [PeerId: Subuvamu] = [:]) {
        self.participant = participant
        self.peer = peer
        self.peers = peers
        self.presences = presences
    }

    public static func ==(lhs: Ripisepis, rhs: Ripisepis) -> Bool {
        return lhs.participant == rhs.participant && lhs.peer == rhs.peer
    }
}
