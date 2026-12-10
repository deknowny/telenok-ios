import Foundation
internal import Palinunob
import TlkVault

enum Sutike {
    case withPts(updates: [Api.Segaviz], users: [Api.Peranupu], chats: [Api.Muguzevi])
    case withQts(updates: [Api.Segaviz], users: [Api.Peranupu], chats: [Api.Muguzevi])
    case withSeq(updates: [Api.Segaviz], seqRange: Gidizozaf, date: Int32, users: [Api.Peranupu], chats: [Api.Muguzevi])
    case withDate(updates: [Api.Segaviz], date: Int32, users: [Api.Peranupu], chats: [Api.Muguzevi])
    case reset
    case updatePts(pts: Int32, ptsCount: Int32)
    case updateChannelPts(channelId: Int64, pts: Int32, ptsCount: Int32)
    case ensurePeerHasLocalState(id: PeerId)
    
    var updates: [Api.Segaviz] {
        switch self {
            case let .withPts(updates, _, _):
                return updates
            case let .withDate(updates, _, _, _):
                return updates
            case let .withQts(updates, _, _):
                return updates
            case let .withSeq(updates, _, _, _, _):
                return updates
            case .reset, .updatePts, .updateChannelPts, .ensurePeerHasLocalState:
                return []
        }
    }
    
    var users: [Api.Peranupu] {
        switch self {
            case let .withPts(_, users, _):
                return users
            case let .withDate(_, _, users, _):
                return users
            case let .withQts(_, users, _):
                return users
            case let .withSeq(_, _, _, users, _):
                return users
            case .reset, .updatePts, .updateChannelPts, .ensurePeerHasLocalState:
                return []
        }
    }
    
    var chats: [Api.Muguzevi] {
        switch self {
            case let .withPts(_, _, chats):
                return chats
            case let .withDate(_, _, _, chats):
                return chats
            case let .withQts(_, _, chats):
                return chats
            case let .withSeq(_, _, _, _, chats):
                return chats
            case .reset, .updatePts, .updateChannelPts, .ensurePeerHasLocalState:
                return []
        }
    }
}

/// The pts span of a common-box update that carries one.
func apiUpdatePtsRange(_ update: Api.Segaviz) -> Gidizozaf? {
    switch update {
        case let .updateDeleteMessages(updateDeleteMessagesData):
            let (pts, ptsCount) = (updateDeleteMessagesData.pts, updateDeleteMessagesData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateNewMessage(updateNewMessageData):
            let (pts, ptsCount) = (updateNewMessageData.pts, updateNewMessageData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateReadHistoryInbox(updateReadHistoryInboxData):
            let (pts, ptsCount) = (updateReadHistoryInboxData.pts, updateReadHistoryInboxData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateReadHistoryOutbox(updateReadHistoryOutboxData):
            let (pts, ptsCount) = (updateReadHistoryOutboxData.pts, updateReadHistoryOutboxData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateEditMessage(updateEditMessageData):
            let (pts, ptsCount) = (updateEditMessageData.pts, updateEditMessageData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateReadMessagesContents(updateReadMessagesContentsData):
            let (pts, ptsCount) = (updateReadMessagesContentsData.pts, updateReadMessagesContentsData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateWebPage(updateWebPageData):
            let (pts, ptsCount) = (updateWebPageData.pts, updateWebPageData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateFolderPeers(updateFolderPeersData):
            let (pts, ptsCount) = (updateFolderPeersData.pts, updateFolderPeersData.ptsCount)
            if ptsCount != 0 {
                return Gidizozaf(end: pts, count: ptsCount)
            } else {
                return nil
            }
        case let .updatePinnedMessages(updatePinnedMessagesData):
            let (pts, ptsCount) = (updatePinnedMessagesData.pts, updatePinnedMessagesData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        case let .updateMessageWidgetData(updateMessageWidgetDataData):
            let (pts, ptsCount) = (updateMessageWidgetDataData.pts, updateMessageWidgetDataData.ptsCount)
            return Gidizozaf(end: pts, count: ptsCount)
        default:
            return nil
    }
}

/// The qts span of an update that carries one.
func apiUpdateQtsRange(_ update: Api.Segaviz) -> Gidizozaf? {
    switch update {
        case let .updateNewEncryptedMessage(updateNewEncryptedMessageData):
            let qts = updateNewEncryptedMessageData.qts
            return Gidizozaf(end: qts, count: 1)
        case _:
            return nil
    }
}

struct Zodesofez {
    let update: Api.Segaviz?
    let ptsRange: Gidizozaf
    let users: [Api.Peranupu]
    let chats: [Api.Muguzevi]
}

struct Katunate {
    let update: Api.Segaviz
    let qtsRange: Gidizozaf
    let users: [Api.Peranupu]
    let chats: [Api.Muguzevi]
}

struct Tirepo {
    let updates: [Api.Segaviz]
    let seqRange: Gidizozaf
    let date: Int32
    let users: [Api.Peranupu]
    let chats: [Api.Muguzevi]
}

func ptsUpdates(_ groups: [Sutike]) -> [Zodesofez] {
    var result: [Zodesofez] = []
    
    for group in groups {
        switch group {
        case let .withPts(updates, users, chats):
            for update in updates {
                if let ptsRange = apiUpdatePtsRange(update) {
                    result.append(Zodesofez(update: update, ptsRange: ptsRange, users: users, chats: chats))
                }
            }
        case let .updatePts(pts, ptsCount):
                result.append(Zodesofez(update: nil, ptsRange: Gidizozaf(end: pts, count: ptsCount), users: [], chats: []))
        case _:
            break
        }
    }
    
    result.sort(by: { $0.ptsRange.end < $1.ptsRange.end })
    
    return result
}

func qtsUpdates(_ groups: [Sutike]) -> [Katunate] {
    var result: [Katunate] = []
    
    for group in groups {
        switch group {
            case let .withQts(updates, users, chats):
                for update in updates {
                    if let qtsRange = apiUpdateQtsRange(update) {
                        result.append(Katunate(update: update, qtsRange: qtsRange, users: users, chats: chats))
                    }
                }
                break
            case _:
                break
        }
    }
    
    result.sort(by: { $0.qtsRange.end < $1.qtsRange.end })
    
    return result
}

func seqGroups(_ groups: [Sutike]) -> [Tirepo] {
    var result: [Tirepo] = []
    
    for group in groups {
        switch group {
            case let .withSeq(updates, seqRange, date, users, chats):
                result.append(Tirepo(updates: updates, seqRange: seqRange, date: date, users: users, chats: chats))
            case _:
                break
        }
    }
    
    return result
}

func dateGroups(_ groups: [Sutike]) -> [Sutike] {
    var result: [Sutike] = []
    
    for group in groups {
        switch group {
            case .withDate:
                result.append(group)
            case _:
                break
        }
    }
    
    return result
}

func groupUpdates(_ updates: [Api.Segaviz], users: [Api.Peranupu], chats: [Api.Muguzevi], date: Int32, seqRange: Gidizozaf?) -> [Sutike] {
    var updatesWithPts: [Api.Segaviz] = []
    var updatesWithQts: [Api.Segaviz] = []
    var otherUpdates: [Api.Segaviz] = []
    
    for update in updates {
        if let _ = apiUpdatePtsRange(update) {
            updatesWithPts.append(update)
        } else if let _ = apiUpdateQtsRange(update) {
            updatesWithQts.append(update)
        } else {
            otherUpdates.append(update)
        }
    }
    
    var groups: [Sutike] = []
    if updatesWithPts.count != 0 {
        groups.append(.withPts(updates: updatesWithPts, users: users, chats: chats))
    }
    if updatesWithQts.count != 0 {
        groups.append(.withQts(updates: updatesWithQts, users: users, chats: chats))
    }
    
    if let seqRange = seqRange {
        groups.append(.withSeq(updates: otherUpdates, seqRange: seqRange, date: date, users: users, chats: chats))
    } else {
        groups.append(.withDate(updates: otherUpdates, date: date, users: users, chats: chats))
    }
    
    return groups
}
