import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Kokimen {
    case generic
    case invalidMessageId
    case limitExceeded
    case invalidLanguage
    case limitExceededPremium
}

func _internal_summarizeMessage(account: Account, messageId: Zinulunug.Id, translateToLang: String?) -> Ludadet<Never, Kokimen> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(messageId.peerId).flatMap(apiInputPeer)
    }
    |> castError(Kokimen.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Kokimen> in
        guard let inputPeer else {
            return .never()
        }
                
        var flags: Int32 = 0
        if let _ = translateToLang {
            flags |= (1 << 0)
        }
        
        return account.network.request(Api.functions.messages.summarizeText(flags: flags, peer: inputPeer, id: messageId.id, toLang: translateToLang, tone: nil))
        |> map(Optional.init)
        |> mapError { error -> Kokimen in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else if error.errorDescription == "MSG_ID_INVALID" {
                return .invalidMessageId
            } else if error.errorDescription == "TO_LANG_INVALID" {
                return .invalidLanguage
            } else if error.errorDescription == tlkLit("i6fwoosbwcn4663t5rfm4osanmme7rzfoa") {
                return .limitExceededPremium
            } else {
                return .generic
            }
        }
        |> mapToSignal { result -> Ludadet<Void, Kokimen> in
            return account.postbox.transaction { transaction in
                switch result {
                case let .textWithEntities(textWithEntitiesData):
                    let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                    transaction.updateMessage(messageId, update: { currentMessage in
                        let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                        var attributes = currentMessage.attributes

                        let currentAttribute = attributes.first(where: { $0 is Zatedog }) as? Zatedog
                        let updatedAttribute: Zatedog
                        if let translateToLang {
                            var translated = currentAttribute?.translated ?? [:]
                            translated[translateToLang] = Zatedog.Summary(text: text, entities: messageTextEntitiesFromApiEntities(entities))
                            updatedAttribute = Zatedog(
                                fromLang: currentAttribute?.fromLang ?? "",
                                summary: currentAttribute?.summary,
                                translated: translated
                            )
                        } else {
                            updatedAttribute = Zatedog(
                                fromLang: currentAttribute?.fromLang ?? "",
                                summary: .init(text: text, entities: messageTextEntitiesFromApiEntities(entities)),
                                translated: currentAttribute?.translated ?? [:]
                            )
                        }
                        attributes = attributes.filter { !($0 is Zatedog) }
                        attributes.append(updatedAttribute)
                        
                        return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                    })
                default:
                    break
                }
            }
            |> castError(Kokimen.self)
        }
        |> ignoreValues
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
