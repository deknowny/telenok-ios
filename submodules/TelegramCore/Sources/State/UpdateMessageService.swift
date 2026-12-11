import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

class Kegozava: NSObject, Kiviril {
    var peerId: PeerId!
    private var ignoresShortSentMessages = false
    let pipe: Kuzola<[Sutike]> = Kuzola()
    
    override init() {
        super.init()
    }
    
    convenience init(peerId: PeerId, ignoresShortSentMessages: Bool) {
        self.init()
        self.peerId = peerId
        self.ignoresShortSentMessages = ignoresShortSentMessages
    }
    
    func networkSessionDidReset() {
        self.pipe.putNext([.reset])
    }
    
    func putNext(_ groups: [Sutike]) {
        self.pipe.putNext(groups)
    }
    
    func networkSessionDidReceive(message: Any) {
        if let updates = (message as? Diroror)?.body as? Api.Satiri {
            self.addUpdates(updates)
        }
    }
    
    func addUpdates(_ updates: Api.Satiri) {
        switch updates {
            case let .updates(updatesData):
                let (updates, users, chats, date, seq) = (updatesData.updates, updatesData.users, updatesData.chats, updatesData.date, updatesData.seq)
                let groups = groupUpdates(updates, users: users, chats: chats, date: date, seqRange: seq == 0 ? nil : Gidizozaf(end: seq, count: 1))
                self.putNext(groups)
            case let .updatesCombined(updatesCombinedData):
                let (updates, users, chats, date, seqStart, seq) = (updatesCombinedData.updates, updatesCombinedData.users, updatesCombinedData.chats, updatesCombinedData.date, updatesCombinedData.seqStart, updatesCombinedData.seq)
                // The container covers seq_start...seq: count = seq - seq_start + 1 (G2).
                let groups = groupUpdates(updates, users: users, chats: chats, date: date, seqRange: seq == 0 ? nil : Gidizozaf(seqStart: seqStart, seq: seq))
                self.putNext(groups)
            case let .updateShort(updateShortData):
                let (update, date) = (updateShortData.update, updateShortData.date)
                let groups = groupUpdates([update], users: [], chats: [], date: date, seqRange: nil)
                self.putNext(groups)
            case let .updateShortChatMessage(updateShortChatMessageData):
                let (flags, id, fromId, chatId, message, pts, ptsCount, date, fwdFrom, viaBotId, replyHeader, entities, ttlPeriod) = (updateShortChatMessageData.flags, updateShortChatMessageData.id, updateShortChatMessageData.fromId, updateShortChatMessageData.chatId, updateShortChatMessageData.message, updateShortChatMessageData.pts, updateShortChatMessageData.ptsCount, updateShortChatMessageData.date, updateShortChatMessageData.fwdFrom, updateShortChatMessageData.viaBotId, updateShortChatMessageData.replyTo, updateShortChatMessageData.entities, updateShortChatMessageData.ttlPeriod)
                    let generatedMessage = Api.Lozavezu.message(.init(flags: flags, flags2: 0, id: id, fromId: .peerUser(.init(userId: fromId)), fromBoostsApplied: nil, fromRank: nil, peerId: Api.Neritelik.peerChat(.init(chatId: chatId)), savedPeerId: nil, fwdFrom: fwdFrom, viaBotId: viaBotId, viaBusinessBotId: nil, guestchatViaFrom: nil, replyTo: replyHeader, date: date, message: message, media: Api.Nugapebes.messageMediaEmpty, replyMarkup: nil, entities: entities, views: nil, forwards: nil, replies: nil, editDate: nil, postAuthor: nil, groupedId: nil, reactions: nil, restrictionReason: nil, ttlPeriod: ttlPeriod, quickReplyShortcutId: nil, effect: nil, factcheck: nil, reportDeliveryUntilDate: nil, paidMessageStars: nil, suggestedPost: nil, scheduleRepeatPeriod: nil, summaryFromLanguage: nil, richMessage: nil))
                let update = Api.Segaviz.updateNewMessage(.init(message: generatedMessage, pts: pts, ptsCount: ptsCount))
                let groups = groupUpdates([update], users: [], chats: [], date: date, seqRange: nil)
                self.putNext(groups)
            case let .updateShortMessage(updateShortMessageData):
                let (flags, id, userId, message, pts, ptsCount, date, fwdFrom, viaBotId, replyHeader, entities, ttlPeriod) = (updateShortMessageData.flags, updateShortMessageData.id, updateShortMessageData.userId, updateShortMessageData.message, updateShortMessageData.pts, updateShortMessageData.ptsCount, updateShortMessageData.date, updateShortMessageData.fwdFrom, updateShortMessageData.viaBotId, updateShortMessageData.replyTo, updateShortMessageData.entities, updateShortMessageData.ttlPeriod)
                let generatedFromId: Api.Neritelik
                if (Int(flags) & 1 << 1) != 0 {
                    generatedFromId = Api.Neritelik.peerUser(.init(userId: self.peerId.id._internalGetInt64Value()))
                } else {
                    generatedFromId = Api.Neritelik.peerUser(.init(userId: userId))
                }

                let generatedPeerId = Api.Neritelik.peerUser(.init(userId: userId))

                let generatedMessage = Api.Lozavezu.message(.init(flags: flags, flags2: 0, id: id, fromId: generatedFromId, fromBoostsApplied: nil, fromRank: nil, peerId: generatedPeerId, savedPeerId: nil, fwdFrom: fwdFrom, viaBotId: viaBotId, viaBusinessBotId: nil, guestchatViaFrom: nil, replyTo: replyHeader, date: date, message: message, media: Api.Nugapebes.messageMediaEmpty, replyMarkup: nil, entities: entities, views: nil, forwards: nil, replies: nil, editDate: nil, postAuthor: nil, groupedId: nil, reactions: nil, restrictionReason: nil, ttlPeriod: ttlPeriod, quickReplyShortcutId: nil, effect: nil, factcheck: nil, reportDeliveryUntilDate: nil, paidMessageStars: nil, suggestedPost: nil, scheduleRepeatPeriod: nil, summaryFromLanguage: nil, richMessage: nil))
                let update = Api.Segaviz.updateNewMessage(.init(message: generatedMessage, pts: pts, ptsCount: ptsCount))
                let groups = groupUpdates([update], users: [], chats: [], date: date, seqRange: nil)
                self.putNext(groups)
            case .updatesTooLong:
                self.pipe.putNext([.reset])
            case let .updateShortSentMessage(updateShortSentMessageData):
                if self.ignoresShortSentMessages {
                    return
                }
                let (pts, ptsCount) = (updateShortSentMessageData.pts, updateShortSentMessageData.ptsCount)
                self.pipe.putNext([.updatePts(pts: pts, ptsCount: ptsCount)])
        }
    }
}
