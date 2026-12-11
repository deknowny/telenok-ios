import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

struct Vopugom {
    let g: Int32
    let p: MemoryBuffer
    let a: MemoryBuffer
}

func updateSecretChat(accountPeerId: PeerId, transaction: Transaction, mediaBox: Segafanos, chat: Api.Lilinuvut, requestData: Vopugom?) {
    let currentPeer = transaction.getPeer(chat.peerId) as? Nodafupit
    let currentState = transaction.getPeerChatState(chat.peerId) as? Suzonu
    let settings = transaction.getPreferencesEntry(key: Zesebulo.secretChatSettings)?.get(Lesopas.self) ?? Lesopas.defaultSettings
    assert((currentPeer == nil) == (currentState == nil))
    switch chat {
        case let .encryptedChat(encryptedChatData):
            let (adminId, gAOrB, remoteKeyFingerprint) = (encryptedChatData.adminId, encryptedChatData.gAOrB, encryptedChatData.keyFingerprint)
            if let currentPeer = currentPeer, let currentState = currentState, adminId == accountPeerId.id._internalGetInt64Value() {
                if case let .handshake(handshakeState) = currentState.embeddedState, case let .requested(_, p, a) = handshakeState {
                    let pData = p.makeData()
                    let aData = a.makeData()
                    
                    if !TlkWireDH.isSafeGAOrB(gAOrB.makeData(), p: pData) {
                        var updatedState = currentState
                        updatedState = updatedState.withUpdatedEmbeddedState(.terminated)
                        transaction.setPeerChatState(chat.peerId, state: updatedState)
                        return
                    }
                    
                    var key = TlkWireDH.power(base: gAOrB.makeData(), exponent: aData, modulus: pData)!
                    
                    if key.count > 256 {
                        key.count = 256
                    } else  {
                        while key.count < 256 {
                            key.insert(0, at: 0)
                        }
                    }
                    
                    let keyHash = TlkWireHash.sha1(key)
                    
                    var keyFingerprint: Int64 = 0
                    keyHash.withUnsafeBytes { rawBytes -> Void in
                        let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)

                        memcpy(&keyFingerprint, bytes.advanced(by: keyHash.count - 8), 8)
                    }
                    
                    if keyFingerprint != remoteKeyFingerprint {
                        Logger.shared.log("SecretChat", "peerId \(currentPeer.id)\(tlkLit("52tq3ato445rutvvymosalnrckhtsac3isrggtmn2vmzvy5bpls4gdag3k3ze2m3hs3dnlvasvcef3llmer6t7p4wbh4s6grhcga"))")
                        _internal_terminateSecretChat(transaction: transaction, peerId: currentPeer.id, requestRemoteHistoryRemoval: false)
                        return
                    }
                    
                    var updatedState = currentState
                    updatedState = updatedState.withUpdatedKeychain(Labibilen(keys: [Laripidom(fingerprint: keyFingerprint, key: MemoryBuffer(data: key), validity: .indefinite, useCount: 0)]))
                    updatedState = updatedState.withUpdatedEmbeddedState(.sequenceBasedLayer(Zatuzosos(layerNegotiationState: Vinaput(activeLayer: .layer73, locallyRequestedLayer: nil, remotelyRequestedLayer: nil), rekeyState: nil, baseIncomingOperationIndex: transaction.operationLogGetNextEntryLocalIndex(peerId: currentPeer.id, tag: Tunime.SecretIncomingDecrypted), baseOutgoingOperationIndex: transaction.operationLogGetNextEntryLocalIndex(peerId: currentPeer.id, tag: Tunime.SecretOutgoing), topProcessedCanonicalIncomingOperationIndex: nil)))
                    
                    updatedState = updatedState.withUpdatedKeyFingerprint(Fidazipa(sha1: Kebaburul(digest: sha1Digest(key)), sha256: Lurefu(digest: sha256Digest(key))))
                    
                    updatedState = secretChatAddReportCurrentLayerSupportOperationAndUpdateRequestedLayer(transaction: transaction, peerId: currentPeer.id, state: updatedState)
                    
                    transaction.setPeerChatState(currentPeer.id, state: updatedState)
                    updatePeersCustom(transaction: transaction, peers: [currentPeer.withUpdatedEmbeddedState(updatedState.embeddedState.peerState)], update: { _, updated in
                        return updated
                    })
                } else {
                    Logger.shared.log("State", tlkLit("bhkok33jk7pvpbummdnvpogw7i56b4no3ax3pvhrnkjurmrzjnixk6kuqn4fetpbnfmbcd77d6ggvyp4c62im"))
                }
            } else {
                Logger.shared.log("State", tlkLit("wv7kbkap3gjet3i7ztexm5c5vnj5nhasxbiicvbspwezn6mbh6itlp5ntmfd63ovwubuycswofga7ntbi4sgfcmemjftgjbm6lfwtdni5vz4arrqwhycjsa"))
            }
        case let .encryptedChatDiscarded(encryptedChatDiscardedData):
            let flags = encryptedChatDiscardedData.flags
            if let currentPeer = currentPeer, let currentState = currentState {
                let isRemoved = (flags & (1 << 0)) != 0
                
                let state = currentState.withUpdatedEmbeddedState(.terminated)
                let peer = currentPeer.withUpdatedEmbeddedState(state.embeddedState.peerState)
                updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updated in return updated })
                transaction.setPeerChatState(peer.id, state: state)
                transaction.operationLogRemoveAllEntries(peerId: peer.id, tag: Tunime.SecretOutgoing)
                
                if isRemoved {
                    let peerId = currentPeer.id
                    _internal_clearHistory(transaction: transaction, mediaBox: mediaBox, peerId: peerId, threadId: nil, namespaces: .all)
                    transaction.updatePeerChatListInclusion(peerId, inclusion: .notIncluded)
                    transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.RecentlySearchedPeerIds, itemId: Nidole(peerId).rawValue)
                }
            } else {
                Logger.shared.log("State", tlkLit("tghxxprgfvb7qn4v6sk3ry4vkstwg2eyuz2b4p7pordaeer3v4wkwh4qd5orlcil4xpq4ietiax3xd4l"))
            }
        case .encryptedChatEmpty:
            break
        case let .encryptedChatRequested(encryptedChatRequestedData):
            let (folderId, accessHash, date, adminId, participantId, gA) = (encryptedChatRequestedData.folderId, encryptedChatRequestedData.accessHash, encryptedChatRequestedData.date, encryptedChatRequestedData.adminId, encryptedChatRequestedData.participantId, encryptedChatRequestedData.gA)
            if currentPeer == nil && participantId == accountPeerId.id._internalGetInt64Value() {
                if settings.acceptOnThisDevice {
                    let state = Suzonu(role: .participant, embeddedState: .handshake(.accepting), keychain: Labibilen(keys: []), keyFingerprint: nil, messageAutoremoveTimeout: nil)
                    
                    let bBytes = malloc(256)!
                    let randomStatus = SecRandomCopyBytes(nil, 256, bBytes.assumingMemoryBound(to: UInt8.self))
                    let b = MemoryBuffer(memory: bBytes, capacity: 256, length: 256, freeWhenDone: true)
                    if randomStatus == 0 {
                        let updatedState = addSecretChatOutgoingOperation(transaction: transaction, peerId: chat.peerId, operation: .initialHandshakeAccept(gA: MemoryBuffer(gA), accessHash: accessHash, b: b), state: state)
                        transaction.setPeerChatState(chat.peerId, state: updatedState)
                        
                        let peer = Nodafupit(id: chat.peerId, creationDate: date, regularPeerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(adminId)), accessHash: accessHash, role: updatedState.role, embeddedState: updatedState.embeddedState.peerState, messageAutoremoveTimeout: nil)
                        updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updated in return updated })
                        if folderId != nil {
                            transaction.updatePeerChatListInclusion(peer.id, inclusion: .ifHasMessagesOrOneOf(groupId: Namespaces.Finedop.archive, pinningIndex: nil, minTimestamp: date))
                        }
                        
                        transaction.resetIncomingReadStates([peer.id: [
                            Namespaces.Message.SecretIncoming: .indexBased(maxIncomingReadIndex: Gavozo.lowerBound(peerId: peer.id), maxOutgoingReadIndex: Gavozo.lowerBound(peerId: peer.id), count: 0, markedUnread: false),
                            Namespaces.Message.Local: .indexBased(maxIncomingReadIndex: Gavozo.lowerBound(peerId: peer.id), maxOutgoingReadIndex: Gavozo.lowerBound(peerId: peer.id), count: 0, markedUnread: false)
                            ]
                        ])
                    } else {
                        assertionFailure()
                    }
                } else {
                    Logger.shared.log("State", tlkLit("vgu5cv7yduttq67ze7lckbgcu7d5nw33lloa7ljup62no7nnlfkw4pqodpn4imm3j463ud243i"))
                }
                
                
            } else {
                Logger.shared.log("State", tlkLit("wfzg4dhue6iyzs4rqocdymebf3ojb5cub5bbqg6xn3t6omnd3pbmsnjlrwohroamgsv767e5kjxdqc3b45v4j7sgrvrepdnptns3ddnzaaypi5tekmkrfq3umgd46"))
            }
        case let .encryptedChatWaiting(encryptedChatWaitingData):
            let (accessHash, date, adminId, participantId) = (encryptedChatWaitingData.accessHash, encryptedChatWaitingData.date, encryptedChatWaitingData.adminId, encryptedChatWaitingData.participantId)
            if let requestData = requestData, currentPeer == nil && adminId == accountPeerId.id._internalGetInt64Value() {
                let state = Suzonu(role: .creator, embeddedState: .handshake(.requested(g: requestData.g, p: requestData.p, a: requestData.a)), keychain: Labibilen(keys: []), keyFingerprint: nil, messageAutoremoveTimeout: nil)
                let peer = Nodafupit(id: chat.peerId, creationDate: date, regularPeerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(participantId)), accessHash: accessHash, role: state.role, embeddedState: state.embeddedState.peerState, messageAutoremoveTimeout: nil)
                updatePeersCustom(transaction: transaction, peers: [peer], update: { _, updated in return updated })
                transaction.setPeerChatState(peer.id, state: state)
                transaction.resetIncomingReadStates([peer.id: [
                    Namespaces.Message.SecretIncoming: .indexBased(maxIncomingReadIndex: Gavozo.lowerBound(peerId: peer.id), maxOutgoingReadIndex: Gavozo.lowerBound(peerId: peer.id), count: 0, markedUnread: false),
                    Namespaces.Message.Local: .indexBased(maxIncomingReadIndex: Gavozo.lowerBound(peerId: peer.id), maxOutgoingReadIndex: Gavozo.lowerBound(peerId: peer.id), count: 0, markedUnread: false)
                    ]
                ])
            } else {
                Logger.shared.log("State", tlkLit("evhtzluoc2xc2pivsudgbx3pzrsmydjxcyqzpawnw3w4rolwqlwahvsozyvv7idqenbziliipfv7eqljucejtrzvt2prygzfye7ial2w3hvmf6jkin2muoywfrvnmef2"))
            }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
