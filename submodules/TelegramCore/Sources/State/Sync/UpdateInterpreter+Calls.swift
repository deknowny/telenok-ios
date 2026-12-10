import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Calls and group calls.
extension Guzila {
    mutating func applyPhoneCall(_ updatePhoneCallData: Api.Segaviz.Qdzma4juyws) {
        updatedState.addUpdateCall(updatePhoneCallData.phoneCall)
    }
    
    mutating func applyPhoneCallSignalingData(_ updatePhoneCallSignalingData: Api.Segaviz.Qvtpuvb3xi5) {
        updatedState.addCallSignalingData(callId: updatePhoneCallSignalingData.phoneCallId, data: updatePhoneCallSignalingData.data.makeData())
    }
    
    mutating func applyGroupCallParticipants(_ updateGroupCallParticipantsData: Api.Segaviz.Q2ul3rhs2ku) {
        let (call, participants, version) = (updateGroupCallParticipantsData.call, updateGroupCallParticipantsData.participants, updateGroupCallParticipantsData.version)
        switch call {
        case let .inputGroupCall(inputGroupCallData):
            let (id, accessHash) = (inputGroupCallData.id, inputGroupCallData.accessHash)
            updatedState.updateGroupCallParticipants(id: id, accessHash: accessHash, participants: participants, version: version)
        case .inputGroupCallSlug, .inputGroupCallInviteMessage:
            break
        }
    }
    
    mutating func applyGroupCall(_ updateGroupCallData: Api.Segaviz.Qqc26esjmdb) {
        updatedState.updateGroupCall(peerId: updateGroupCallData.peer?.peerId, call: updateGroupCallData.call)
    }
    
    mutating func applyGroupCallChainBlocks(_ updateGroupCallChainBlocksData: Api.Segaviz.Qhmyycv7wzb) {
        let (call, subChainId, blocks, nextOffset) = (updateGroupCallChainBlocksData.call, updateGroupCallChainBlocksData.subChainId, updateGroupCallChainBlocksData.blocks, updateGroupCallChainBlocksData.nextOffset)
        if case let .inputGroupCall(inputGroupCallData) = call {
            let (id, accessHash) = (inputGroupCallData.id, inputGroupCallData.accessHash)
            updatedState.updateGroupCallChainBlocks(id: id, accessHash: accessHash, subChainId: subChainId, blocks: blocks.map { $0.makeData() }, nextOffset: nextOffset)
        }
    }
    
    mutating func applyGroupCallMessage(_ updateGroupCallMessageData: Api.Segaviz.Qh7bl2hg33n) {
        let (call, message) = (updateGroupCallMessageData.call, updateGroupCallMessageData.message)
        if case let .inputGroupCall(inputGroupCallData) = call {
            let id = inputGroupCallData.id
            switch message {
            case let .groupCallMessage(groupCallMessageData):
                let (flags, messageId, fromId, date, message, paidMessageStars) = (groupCallMessageData.flags, groupCallMessageData.id, groupCallMessageData.fromId, groupCallMessageData.date, groupCallMessageData.message, groupCallMessageData.paidMessageStars)
                updatedState.updateGroupCallMessage(id: id, authorId: fromId.peerId, isFromAdmin: (flags & (1 << 1)) != 0, messageId: messageId, text: message, date: date, paidMessageStars: paidMessageStars)
            }
        }
    }
    
    mutating func applyGroupCallEncryptedMessage(_ updateGroupCallEncryptedMessageData: Api.Segaviz.Qxfqm4xcssw) {
        let (call, fromId, encryptedMessage) = (updateGroupCallEncryptedMessageData.call, updateGroupCallEncryptedMessageData.fromId, updateGroupCallEncryptedMessageData.encryptedMessage)
        if case let .inputGroupCall(inputGroupCallData) = call {
            let id = inputGroupCallData.id
            updatedState.updateGroupCallOpaqueMessage(id: id, authorId: fromId.peerId, data: encryptedMessage.makeData())
        }
    }
}
