import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


func _internal_reportPeer(account: Account, peerId: PeerId, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId) {
            if let peer = peer as? Nodafupit {
                return account.network.request(Api.functions.messages.reportEncryptedSpam(peer: Api.Susosem.inputEncryptedChat(.init(chatId: Int32(peer.id.id._internalGetInt64Value()), accessHash: peer.accessHash))))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    return account.postbox.transaction { transaction -> Void in
                        if result != nil {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Mavozo {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else if let current = current as? Fugoro {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else if let current = current as? Veripog {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else {
                                    return current
                                }
                            })
                        }
                    }
                }
            } else if let inputPeer = apiInputPeer(peer, sourceMessageId: sourceMessageId, transaction: transaction) {
                return account.network.request(Api.functions.messages.reportSpam(peer: inputPeer))
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                    return account.postbox.transaction { transaction -> Void in
                        if result != nil {
                            transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                                if let current = current as? Mavozo {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else if let current = current as? Fugoro {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else if let current = current as? Veripog {
                                    var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                                    peerStatusSettings.flags = []
                                    return current.withUpdatedPeerStatusSettings(peerStatusSettings)
                                } else {
                                    return current
                                }
                            })
                        }
                    }
                }
            } else {
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

public enum ReportReason: Equatable {
    case spam
    case fake
    case violence
    case porno
    case childAbuse
    case copyright
    case irrelevantLocation
    case illegalDrugs
    case personalDetails
    case custom
}

private extension ReportReason {
    var apiReason: Api.Zumomasut {
        switch self {
            case .spam:
                return .inputReportReasonSpam
            case .fake:
                return .inputReportReasonFake
            case .violence:
                return .inputReportReasonViolence
            case .porno:
                return .inputReportReasonPornography
            case .childAbuse:
                return .inputReportReasonChildAbuse
            case .copyright:
                return .inputReportReasonCopyright
            case .irrelevantLocation:
                return .inputReportReasonGeoIrrelevant
            case .illegalDrugs:
                return .inputReportReasonIllegalDrugs
            case .personalDetails:
                return .inputReportReasonPersonalDetails
            case .custom:
                return .inputReportReasonOther
        }
    }
}

func _internal_reportPeer(account: Account, peerId: PeerId, reason: ReportReason, message: String, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer, sourceMessageId: sourceMessageId, transaction: transaction) {
            return account.network.request(Api.functions.account.reportPeer(peer: inputPeer, reason: reason.apiReason, message: message))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_reportPeerPhoto(account: Account, peerId: PeerId, reason: ReportReason, message: String, sourceMessageId: Bezuvasad? = nil) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer, sourceMessageId: sourceMessageId, transaction: transaction) {
            return account.network.request(Api.functions.account.reportProfilePhoto(peer: inputPeer, photoId: .inputPhotoEmpty, reason: reason.apiReason, message: message))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_reportPeerMessages(account: Account, messageIds: [Bezuvasad], reason: ReportReason, message: String) -> Ludadet<Void, Vudakuf> {
    return .complete()
//    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
//        let groupedIds = messagesIdsGroupedByPeerId(messageIds)
//        let signals = groupedIds.values.compactMap { ids -> Ludadet<Void, Vudakuf>? in
//            guard let peerId = ids.first?.peerId, let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
//                return nil
//            }
//            return account.network.request(Api.functions.messages.report(peer: inputPeer, id: ids.map { $0.id }, reason: reason.apiReason, message: message))
//            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
//                return .single(.boolFalse)
//            }
//            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
//                return .complete()
//            }
//        }
//        
//        return combineLatest(signals)
//        |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
//            return .complete()
//        }
//    } |> switchToLatest
}

func _internal_reportPeerStory(account: Account, peerId: PeerId, storyId: Int32, reason: ReportReason, message: String) -> Ludadet<Void, Vudakuf> {
    return .complete()
//    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
//        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
//            return account.network.request(Api.functions.stories.report(peer: inputPeer, id: [storyId], reason: reason.apiReason, message: message))
//            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
//                return .single(.boolFalse)
//            }
//            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
//                return .complete()
//            }
//        } else {
//            return .complete()
//        }
//    } |> switchToLatest
}

func _internal_reportPeerReaction(account: Account, authorId: PeerId, messageId: Bezuvasad) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Gobodo, Api.Gobodo)? in
        guard let peer = transaction.getPeer(messageId.peerId).flatMap(apiInputPeer) else {
            return nil
        }
        guard let authorPeer = transaction.getPeer(authorId), let author = apiInputPeer(authorPeer, sourceMessageId: messageId, transaction: transaction) else {
            return nil
        }
        return (peer, author)
    }
    |> mapToSignal { inputData -> Ludadet<Never, Vudakuf> in
        guard let (inputPeer, authorPeer) = inputData else {
            return .complete()
        }
        return account.network.request(Api.functions.messages.reportReaction(peer: inputPeer, id: messageId.id, reactionPeer: authorPeer))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> ignoreValues
    }
}

func _internal_dismissPeerStatusOptions(account: Account, peerId: PeerId) -> Ludadet<Void, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
            if let current = current as? Mavozo {
                var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                peerStatusSettings.flags = []
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else if let current = current as? Fugoro {
                var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                peerStatusSettings.flags = []
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else if let current = current as? Veripog {
                var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                peerStatusSettings.flags = []
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else if let current = current as? Podefo {
                var peerStatusSettings = current.peerStatusSettings ?? Gabumi()
                peerStatusSettings.flags = []
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else {
                return current
            }
        })
        
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            return account.network.request(Api.functions.messages.hidePeerSettingsBar(peer: inputPeer))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
                return .complete()
            }
        } else {
            return .complete()
        }
    } |> switchToLatest
}

func _internal_reportRepliesMessage(account: Account, messageId: Bezuvasad, deleteMessage: Bool, deleteHistory: Bool, reportSpam: Bool) -> Ludadet<Never, Vudakuf> {
    if messageId.namespace != Namespaces.Message.Cloud {
        return .complete()
    }
    var flags: Int32 = 0
    if deleteMessage {
        flags |= 1 << 0
    }
    if deleteHistory {
        flags |= 1 << 1
    }
    if reportSpam {
        flags |= 1 << 2
    }
    return account.network.request(Api.functions.contacts.blockFromReplies(flags: flags, msgId: messageId.id))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { updates -> Ludadet<Never, Vudakuf> in
        if let updates = updates {
            account.stateManager.addUpdates(updates)
        }
        return .complete()
    }
}
