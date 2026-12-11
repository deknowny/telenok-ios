import Foundation
import TlkVault

import TelenokSecretChatPQ
import TlkWireCrypto

private let keyUseCountThreshold: Int32 = 100

func secretChatInitiateRekeySessionIfNeeded(transaction: Transaction, peerId: PeerId, state: Suzonu) -> Suzonu {
    switch state.embeddedState {
        case let .sequenceBasedLayer(sequenceState):
            if let _ = sequenceState.rekeyState {
                return state
            }
            let tagLocalIndex = transaction.operationLogGetNextEntryLocalIndex(peerId: peerId, tag: Tunime.SecretOutgoing)
            let canonicalIndex = sequenceState.canonicalOutgoingOperationIndex(tagLocalIndex)
            let pqContext = telenokPQContext(transaction: transaction, peerId: peerId, state: state)
            // Telenok: besides the use threshold, the creator rekeys at once to make the first post-quantum offer.
            let wantsPQProbe = TelenokPQMachine.wantsProbe(state.telenokPQState, context: pqContext)
            if let key = state.keychain.latestKey(validForSequenceBasedCanonicalIndex: canonicalIndex), key.useCount >= keyUseCountThreshold || wantsPQProbe {
                let sessionId = Int64.random(in: Int64.min ... Int64.max)
                // The offer goes right before the requestKey of the same exchange, so the peer has it when it accepts.
                let (pqState, offerPayload) = TelenokPQMachine.startExchange(state.telenokPQState, exchangeId: sessionId, context: pqContext)
                if let offerPayload {
                    Logger.shared.log("SecretChat", "peerId \(peerId) rekey session \(sessionId) with a post-quantum offer")
                    transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .telenokPQ(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), payload: MemoryBuffer(data: offerPayload)), mutable: true, delivered: false))
                }
                let stateWithOffer = state.withTelenokPQState(pqState)
                let aBytes = malloc(256)!
                let _ = SecRandomCopyBytes(nil, 256, aBytes.assumingMemoryBound(to: UInt8.self))
                let a = MemoryBuffer(memory: aBytes, capacity: 256, length: 256, freeWhenDone: true)
                
                transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsRequestKey(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: sessionId, a: a), mutable: true, delivered: false))
                return stateWithOffer.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(Filizume(id: sessionId, data: .requesting))))
            }
        default:
            break
    }
    return state
}

func secretChatAdvanceRekeySessionIfNeeded(transaction: Transaction, peerId: PeerId, state: Suzonu, action: Diramebud) -> Suzonu {
    switch state.embeddedState {
    case let .sequenceBasedLayer(sequenceState):
        switch action {
        case let .pfsAbortSession(rekeySessionId):
            if let rekeySession = sequenceState.rekeyState, rekeySession.id == rekeySessionId {
                let abortedState = state.withTelenokPQState(TelenokPQMachine.abortExchange(state.telenokPQState, exchangeId: rekeySessionId))
                return abortedState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(nil)))
            }
        case let .pfsAcceptKey(rekeySessionId, gB, remoteKeyFingerprint):
            if let rekeySession = sequenceState.rekeyState, rekeySession.id == rekeySessionId {
                switch rekeySession.data {
                    case let .requested(a, config):
                        //var gValue: Int32 = config.g.byteSwapped
                        let p = config.p.makeData()
                        
                        let aData = a.makeData()
                        if !TlkWireDH.isSafeGAOrB(gB.makeData(), p: p) {
                            return state.withUpdatedEmbeddedState(.terminated)
                        }
                        
                        var dhKey = TlkWireDH.power(base: gB.makeData(), exponent: aData, modulus: p)!
                        
                        if dhKey.count > 256 {
                            dhKey.count = 256
                        } else  {
                            while dhKey.count < 256 {
                                dhKey.insert(0, at: 0)
                            }
                        }
                        
                        // Telenok: the hybrid key if the peer accepted our post-quantum offer (its fingerprint is then the
                        // hybrid's), the DH key if it answered classically; anything else aborts, as a mismatch always did.
                        let (pqState, resolution) = TelenokPQMachine.resolveAccept(state.telenokPQState, exchangeId: rekeySessionId, dhKey: dhKey, remoteFingerprint: remoteKeyFingerprint, context: telenokPQContext(transaction: transaction, peerId: peerId, state: state))
                        let resolvedState = state.withTelenokPQState(pqState)
                        let key: Data
                        let keyFingerprint: Int64
                        let isHybrid: Bool
                        switch resolution {
                        case let .hybrid(hybridKey, fingerprint):
                            key = hybridKey
                            keyFingerprint = fingerprint
                            isHybrid = true
                            Logger.shared.log("SecretChat", "peerId \(peerId) rekey session \(rekeySession.id) post-quantum hybrid key \(fingerprint)")
                        case let .classical(classicalKey, fingerprint):
                            key = classicalKey
                            keyFingerprint = fingerprint
                            isHybrid = false
                        case .reject:
                            Logger.shared.log("SecretChat", "peerId \(peerId) rekey session \(rekeySession.id)\(tlkLit("32vzn5civmb7gpb44r5mlcwmtyld5jxwe7fjy22ntd5gstextmxret4dciexeitfqd2k6"))")
                            transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsAbortSession(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: rekeySession.id), mutable: true, delivered: false))
                            return resolvedState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(nil)))
                        }
                        
                        transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsCommitKey(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: rekeySession.id, keyFingerprint: keyFingerprint), mutable: true, delivered: false))
                        
                        let keyValidityOperationIndex = transaction.operationLogGetNextEntryLocalIndex(peerId: peerId, tag: Tunime.SecretOutgoing)
                        let keyValidityOperationCanonicalIndex = sequenceState.canonicalOutgoingOperationIndex(keyValidityOperationIndex)
                        
                        if isHybrid {
                            // The first message under the new key: the peer's decrypting it confirms the hybrid there
                            // (the peer's own noop after the commit confirms it here).
                            transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .noop(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max)), mutable: true, delivered: false))
                        }
                        
                        return resolvedState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(nil))).withUpdatedKeychain(resolvedState.keychain.withUpdatedKey(fingerprint: keyFingerprint, { _ in
                            return Laripidom(fingerprint: keyFingerprint, key: MemoryBuffer(data: key), validity: .sequenceBasedIndexRange(fromCanonicalIndex: keyValidityOperationCanonicalIndex), useCount: 0)
                        }))
                    default:
                        assertionFailure()
                        break
                }
            }
        case let .pfsCommitKey(rekeySessionId, keyFingerprint):
            if let rekeySession = sequenceState.rekeyState, rekeySession.id == rekeySessionId {
                if case let .accepted(key, localKeyFingerprint) = rekeySession.data, keyFingerprint == localKeyFingerprint {
                    let keyValidityOperationIndex = transaction.operationLogGetNextEntryLocalIndex(peerId: peerId, tag: Tunime.SecretOutgoing)
                    let keyValidityOperationCanonicalIndex = sequenceState.canonicalOutgoingOperationIndex(keyValidityOperationIndex)
                    
                    var updatedState = state.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(nil))).withUpdatedKeychain(state.keychain.withUpdatedKey(fingerprint: keyFingerprint, { _ in
                        return Laripidom(fingerprint: keyFingerprint, key: key, validity: .sequenceBasedIndexRange(fromCanonicalIndex: keyValidityOperationCanonicalIndex), useCount: 0)
                    }))
                    updatedState = updatedState.withTelenokPQState(TelenokPQMachine.responderCommitted(updatedState.telenokPQState, exchangeId: rekeySessionId, fingerprint: keyFingerprint))
                    
                    transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .noop(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max)), mutable: true, delivered: false))
                    
                    return updatedState
                } else {
                    assertionFailure()
                }
            } else {
                assertionFailure()
            }
        case let .pfsRequestKey(rekeySessionId, gA):
            var acceptSession = true
            var abortedOwnSession = false
            var responderState = state
            if let rekeySession = sequenceState.rekeyState {
                switch rekeySession.data {
                    case .requesting, .requested:
                        if rekeySessionId < rekeySession.id {
                            transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsAbortSession(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: rekeySession.id), mutable: true, delivered: false))
                            responderState = responderState.withTelenokPQState(TelenokPQMachine.abortExchange(responderState.telenokPQState, exchangeId: rekeySession.id))
                            abortedOwnSession = true
                        } else {
                            acceptSession = false
                        }
                    case .accepting, .accepted:
                        break
                }
            }
            
            if acceptSession {
                // Telenok: answer the peer's post-quantum offer for this exchange (right before the acceptKey); a hybrid
                // chat refuses an exchange that comes without one.
                let (pqState, pqResponse) = TelenokPQMachine.respond(responderState.telenokPQState, exchangeId: rekeySessionId, context: telenokPQContext(transaction: transaction, peerId: peerId, state: responderState))
                responderState = responderState.withTelenokPQState(pqState)
                switch pqResponse {
                case .classical:
                    break
                case let .hybrid(acceptPayload):
                    Logger.shared.log("SecretChat", "peerId \(peerId) rekey session \(rekeySessionId) accepting a post-quantum offer")
                    transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .telenokPQ(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), payload: MemoryBuffer(data: acceptPayload)), mutable: true, delivered: false))
                case .abort:
                    Logger.shared.log("SecretChat", "peerId \(peerId) rekey session \(rekeySessionId) without a post-quantum offer in a hybrid chat, aborting")
                    transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsAbortSession(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: rekeySessionId), mutable: true, delivered: false))
                    if abortedOwnSession {
                        return responderState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(nil)))
                    }
                    return responderState
                }
                let bBytes = malloc(256)!
                let _ = SecRandomCopyBytes(nil, 256, bBytes.assumingMemoryBound(to: UInt8.self))
                let b = MemoryBuffer(memory: bBytes, capacity: 256, length: 256, freeWhenDone: true)
                
                let rekeySession = Filizume(id: rekeySessionId, data: .accepting)
                
                transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretOutgoing, tagLocalIndex: .automatic, tagMergedIndex: .automatic, contents: Bobanida(contents: .pfsAcceptKey(layer: sequenceState.layerNegotiationState.activeLayer, actionGloballyUniqueId: Int64.random(in: Int64.min ... Int64.max), rekeySessionId: rekeySession.id, gA: gA, b: b), mutable: true, delivered: false))
                return responderState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceState.withUpdatedRekeyState(rekeySession)))
            }
        }
    default:
        break
    }
    return state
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
