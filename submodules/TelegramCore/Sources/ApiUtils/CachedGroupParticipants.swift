import Foundation
import TlkVault
internal import Palinunob


extension Vonarave {
    init(apiParticipant: Api.Fipozoro) {
        switch apiParticipant {
            case let .chatParticipantCreator(chatParticipantCreatorData):
                let (userId, rank) = (chatParticipantCreatorData.userId, chatParticipantCreatorData.rank)
                self = .creator(id: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId)), rank: rank)
            case let .chatParticipantAdmin(chatParticipantAdminData):
                let (userId, inviterId, date, rank) = (chatParticipantAdminData.userId, chatParticipantAdminData.inviterId, chatParticipantAdminData.date, chatParticipantAdminData.rank)
                self = .admin(id: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId)), invitedBy: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(inviterId)), invitedAt: date, rank: rank)
            case let .chatParticipant(chatParticipantData):
                let (userId, inviterId, date, rank) = (chatParticipantData.userId, chatParticipantData.inviterId, chatParticipantData.date, chatParticipantData.rank)
                self = .member(id: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId)), invitedBy: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(inviterId)), invitedAt: date, rank: rank)
        }
    }
}

extension Kavisesi {
    convenience init?(apiParticipants: Api.Zobakori) {
        switch apiParticipants {
            case let .chatParticipants(chatParticipantsData):
                let (participants, version) = (chatParticipantsData.participants, chatParticipantsData.version)
                self.init(participants: participants.map { Vonarave(apiParticipant: $0) }, version: version)
            case .chatParticipantsForbidden:
                return nil
        }
    }
}
