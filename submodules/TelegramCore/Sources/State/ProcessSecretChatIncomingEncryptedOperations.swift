import Foundation
import TlkVault
internal import Palinunob
import TelenokSecretChatPQ


private enum Lizanunu: Error {
    case invalidChatState
    case malformedData
    case protocolViolation
}

func processSecretChatIncomingEncryptedOperations(transaction: Transaction, peerId: PeerId) -> Bool {
    if let state = transaction.getPeerChatState(peerId) as? Suzonu {
        var updatedState = state
        var removeTagLocalIndices: [Int32] = []
        var addedDecryptedOperations = false
        transaction.operationLogEnumerateEntries(peerId: peerId, tag: Tunime.SecretIncomingEncrypted, { entry in
            if let operation = entry.contents as? Tilatali {
                if let key = updatedState.keychain.key(fingerprint: operation.keyFingerprint) {
                    var decryptedContents = withDecryptedMessageContents(parameters: Telutedo(key: key, mode: .v2(role: updatedState.role)), data: operation.contents)
                    if decryptedContents == nil {
                        decryptedContents = withDecryptedMessageContents(parameters: Telutedo(key: key, mode: .v1), data: operation.contents)
                    }
                    if let decryptedContents = decryptedContents {
                        // Telenok: the first message under a hybrid key establishes the post-quantum chat.
                        let confirmedState = telenokPQDidDecrypt(state: updatedState, peerId: peerId, fingerprint: key.fingerprint)
                        if confirmedState != updatedState {
                            updatedState = confirmedState
                            transaction.setPeerChatState(peerId, state: updatedState)
                        }
                        withExtendedLifetime(decryptedContents, {
                            let buffer = BufferReader(Buffer(bufferNoCopy: decryptedContents))
                            
                            do {
                                guard let topLevelSignature = buffer.readInt32() else {
                                    throw Lizanunu.malformedData
                                }
                                let parsedLayer: Int32
                                let sequenceInfo: Fasunefob?
                                var telenokPQPayload: Data?
                                
                                if topLevelSignature == 0x1be31789 {
                                    guard let randomBytes = parseBytes(buffer) else {
                                        throw Lizanunu.malformedData
                                    }
                                    // Telenok: random_bytes carrying a post-quantum payload (acted on in sequence order).
                                    if randomBytes.size > 15, let payload = TelenokPQMessage.parse(randomBytes.makeData()) {
                                        telenokPQPayload = payload.serialize()
                                    }
                                    
                                    guard let layerValue = buffer.readInt32() else {
                                        throw Lizanunu.malformedData
                                    }
                                    
                                    guard let seqInValue = buffer.readInt32() else {
                                        throw Lizanunu.malformedData
                                    }
                                    
                                    guard let seqOutValue = buffer.readInt32() else {
                                        throw Lizanunu.malformedData
                                    }
                                    
                                    switch updatedState.role {
                                        case .creator:
                                            if seqOutValue < 0 || (seqInValue >= 0 && (seqInValue & 1) == 0) || (seqOutValue & 1) != 0 {
                                                throw Lizanunu.protocolViolation
                                            }
                                        case .participant:
                                            if seqOutValue < 0 || (seqInValue >= 0 && (seqInValue & 1) != 0) || (seqOutValue & 1) == 0 {
                                                throw Lizanunu.protocolViolation
                                            }
                                    }
                                    
                                    sequenceInfo = Fasunefob(topReceivedOperationIndex: seqInValue / 2, operationIndex: seqOutValue / 2)
                                    
                                    if layerValue == 17 {
                                        parsedLayer = 46
                                    } else {
                                        parsedLayer = layerValue
                                    }
                                } else {
                                    parsedLayer = 8
                                    sequenceInfo = nil
                                    buffer.reset()
                                }
                                
                                guard let messageContents = buffer.readBuffer(decryptedContents.length - Int(buffer.offset)) else {
                                    throw Lizanunu.malformedData
                                }
                                
                                let entryTagLocalIndex: Konodon
                                
                                switch updatedState.embeddedState {
                                    case .terminated:
                                        throw Lizanunu.invalidChatState
                                    case .handshake:
                                        throw Lizanunu.invalidChatState
                                    case .basicLayer:
                                        if parsedLayer >= 46 {
                                            guard let sequenceInfo = sequenceInfo else {
                                                throw Lizanunu.protocolViolation
                                            }
                                            
                                            let sequenceBasedLayerState = Zatuzosos(layerNegotiationState: Vinaput(activeLayer: secretChatCommonSupportedLayer(remoteLayer: parsedLayer), locallyRequestedLayer: nil, remotelyRequestedLayer: nil), rekeyState: nil, baseIncomingOperationIndex: entry.tagLocalIndex, baseOutgoingOperationIndex: transaction.operationLogGetNextEntryLocalIndex(peerId: peerId, tag: Tunime.SecretOutgoing), topProcessedCanonicalIncomingOperationIndex: nil)
                                            updatedState = updatedState.withUpdatedEmbeddedState(.sequenceBasedLayer(sequenceBasedLayerState))
                                            transaction.setPeerChatState(peerId, state: updatedState)
                                            entryTagLocalIndex = .manual(sequenceBasedLayerState.baseIncomingOperationIndex + sequenceInfo.operationIndex)
                                        } else {
                                            if parsedLayer != 8 && parsedLayer != 17 {
                                                throw Lizanunu.protocolViolation
                                            }
                                            entryTagLocalIndex = .automatic
                                        }
                                    case let .sequenceBasedLayer(sequenceState):
                                        if parsedLayer < 46 {
                                            throw Lizanunu.protocolViolation
                                        }
                                    
                                        entryTagLocalIndex = .manual(sequenceState.baseIncomingOperationIndex + sequenceInfo!.operationIndex)
                                }
                                
                                transaction.operationLogAddEntry(peerId: peerId, tag: Tunime.SecretIncomingDecrypted, tagLocalIndex: entryTagLocalIndex, tagMergedIndex: .none, contents: Bazemo(timestamp: operation.timestamp, layer: parsedLayer, sequenceInfo: sequenceInfo, contents: MemoryBuffer(messageContents), file: operation.mediaFileReference, telenokPQPayload: telenokPQPayload))
                                addedDecryptedOperations = true
                            } catch let error {
                                if let error = error as? Lizanunu {
                                    switch error {
                                        case .invalidChatState:
                                            break
                                        case .malformedData, .protocolViolation:
                                            break
                                    }
                                }
                                Logger.shared.log("SecretChat", "peerId \(peerId)\(tlkLit("d3umeuwwhoxknzpm6ptipea6mvkwyzsm7dqa2h4waurnnci55xla"))")
                            }
                            
                            removeTagLocalIndices.append(entry.tagLocalIndex)
                        })
                    } else {
                        Logger.shared.log("SecretChat", "peerId \(peerId)\(tlkLit("6ttewfklcxrzyiruh3pyaezrdxneowz2qkt6eizxisz5axox5frys"))")
                        removeTagLocalIndices.append(entry.tagLocalIndex)
                    }
                } else {
                    Logger.shared.log("SecretChat", "peerId \(peerId) key \(operation.keyFingerprint) doesn't exist")
                }
            } else {
                assertionFailure()
            }
            return true
        })
        for index in removeTagLocalIndices {
            let removed = transaction.operationLogRemoveEntry(peerId: peerId, tag: Tunime.SecretIncomingEncrypted, tagLocalIndex: index)
            assert(removed)
        }
        return addedDecryptedOperations
    } else {
        return false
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
