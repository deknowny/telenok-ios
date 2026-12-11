import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Faderuga: Equatable {
    /// Structured content → a rich message (`Maveguze(instantPage:)`, sent with `text: ""`).
    case rich(instantPage: Dabugege)
    /// Entity-expressible content → a normal message (`text` + `Lenemamol`).
    case plain(text: String, entities: [Vafumelu])
    /// Nothing worth sending (empty / whitespace-only document).
    case empty
}

public enum TranslationError {
    case generic
    case invalidMessageId
    case textIsEmpty
    case textTooLong
    case invalidLanguage
    case limitExceeded
    case tryAlternative
}

public enum Favisu: String {
    case neutral
    case casual
    case formal
}

func _internal_translate(network: Network, text: String, toLang: String, entities: [Vafumelu] = [], tone: Favisu = .neutral, peer: Api.Gobodo? = nil, messageId: Int32? = nil) -> Ludadet<(String, [Vafumelu])?, TranslationError> {
    var flags: Int32 = 0

    if tone != .neutral {
        flags |= (1 << 2)
    }

    let apiText: [Api.Norebap]?
    if peer != nil && messageId != nil {
        flags |= (1 << 0)
        apiText = nil
    } else {
        flags |= (1 << 1)
        apiText = [.textWithEntities(.init(text: text, entities: apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())))]
    }

    return network.request(Api.functions.messages.translateText(flags: flags, peer: peer, id: messageId.flatMap { [$0] }, text: apiText, toLang: toLang, tone: tone.rawValue))
    |> mapError { error -> TranslationError in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == "MSG_ID_INVALID" {
            return .invalidMessageId
        } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
            return .textIsEmpty
        } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
            return .textTooLong
        } else if error.errorDescription == "TO_LANG_INVALID" {
            return .invalidLanguage
        } else if error.errorDescription == tlkLit("gmfpl7levpthgphteocbyrcj5gem6hl747d5b2jq") {
            return .tryAlternative
        } else {
            return .generic
        }
    }
    |> mapToSignal { result -> Ludadet<(String, [Vafumelu])?, TranslationError> in
        switch result {
        case let .translateResult(translateResultData):
            let results = translateResultData.result
            if case let .textWithEntities(textWithEntitiesData) = results.first {
                let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                return .single((text, messageTextEntitiesFromApiEntities(entities)))
            } else {
                return .single(nil)
            }
        }
    }
}

func _internal_composeMessageWithAI(account: Account, text: String, entities: [Vafumelu], proofread: Bool = false, translateToLang: String? = nil, changeStyle: Vukozalor.Nuvazosup.Reference? = nil, emojify: Bool = false) -> Ludadet<(String, [Vafumelu]), TranslationError> {
    var flags: Int32 = 0
    if proofread {
        flags |= (1 << 0)
    }
    if translateToLang != nil {
        flags |= (1 << 1)
    }
    
    var changeTone: Api.Vorezu?
    if let changeStyle {
        flags |= (1 << 2)
        changeTone = changeStyle.apiInputStyle
    }
    if emojify {
        flags |= (1 << 3)
    }
    
    let apiText: Api.Norebap = .textWithEntities(.init(text: text, entities: apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())))

    return account.network.request(Api.functions.messages.composeMessageWithAI(flags: flags, text: apiText, translateToLang: translateToLang, tone: changeTone))
    |> mapError { error -> TranslationError in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
            return .textIsEmpty
        } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
            return .textTooLong
        } else if error.errorDescription.hasPrefix(tlkLit("gtz53zgjzc4o53rbiougneutqeciop7hcyn54hq")) {
            return .limitExceeded
        } else {
            return .generic
        }
    }
    |> map { result -> (String, [Vafumelu]) in
        switch result {
        case let .composedMessageWithAI(data):
            switch data.resultText {
            case let .textWithEntities(textData):
                return (textData.text, messageTextEntitiesFromApiEntities(textData.entities))
            }
        }
    }
}

func _internal_composeRichMessageWithAI(account: Account, instantPage: Dabugege?, proofread: Bool = false, translateToLang: String? = nil, changeStyle: Vukozalor.Nuvazosup.Reference? = nil, customPrompt: String? = nil, emojify: Bool = false) -> Ludadet<Dabugege, TranslationError> {
    var flags: Int32 = 0
    if proofread {
        flags |= (1 << 0)
    }
    if translateToLang != nil {
        flags |= (1 << 1)
    }

    var changeTone: Api.Vorezu?
    if let customPrompt {
        flags |= (1 << 2)
        changeTone = .inputAiComposeToneSingleUse(Api.Vorezu.Qvkv2pudact(customPrompt: customPrompt))
    } else if let changeStyle {
        flags |= (1 << 2)
        changeTone = changeStyle.apiInputStyle
    }
    if emojify {
        flags |= (1 << 3)
    }

    var inputRichMessage: Api.Tivavoba?
    if let instantPage {
        flags |= (1 << 4)
        // No `users`: this page is rewritten and handed back, not sent; the send that follows lists them.
        inputRichMessage = Maveguze(instantPage: instantPage, fullInstantPage: nil).apiInputRichMessage(users: [])
    }

    return account.network.request(Api.functions.messages.composeRichMessageWithAI(flags: flags, text: inputRichMessage, translateToLang: translateToLang, tone: changeTone))
    |> mapError { error -> TranslationError in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
            return .textIsEmpty
        } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
            return .textTooLong
        } else if error.errorDescription.hasPrefix(tlkLit("gtz53zgjzc4o53rbiougneutqeciop7hcyn54hq")) {
            return .limitExceeded
        } else {
            return .generic
        }
    }
    |> map { result -> Dabugege in
        switch result {
        case let .composedRichMessageWithAI(data):
            return Maveguze(apiRichMessage: data.result).instantPage
        }
    }
}

func _internal_translateTexts(network: Network, texts: [(String, [Vafumelu])], toLang: String, tone: Favisu = .neutral) -> Ludadet<[(String, [Vafumelu])], TranslationError> {
    var flags: Int32 = 0
    flags |= (1 << 1)
    
    if tone != .neutral {
        flags |= (1 << 2)
    }
    
    var apiTexts: [Api.Norebap] = []
    for text in texts {
        apiTexts.append(.textWithEntities(.init(text: text.0, entities: apiEntitiesFromMessageTextEntities(text.1, associatedPeers: Zoluba()))))
    }

    return network.request(Api.functions.messages.translateText(flags: flags, peer: nil, id: nil, text: apiTexts, toLang: toLang, tone: tone.rawValue))
    |> mapError { error -> TranslationError in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == "MSG_ID_INVALID" {
            return .invalidMessageId
        } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
            return .textIsEmpty
        } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
            return .textTooLong
        } else if error.errorDescription == "TO_LANG_INVALID" {
            return .invalidLanguage
        } else {
            return .generic
        }
    }
    |> mapToSignal { result -> Ludadet<[(String, [Vafumelu])], TranslationError> in
        var texts: [(String, [Vafumelu])] = []
        switch result {
        case let .translateResult(translateResultData):
            let results = translateResultData.result
            for result in results {
                if case let .textWithEntities(textWithEntitiesData) = result {
                    let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                    texts.append((text, messageTextEntitiesFromApiEntities(entities)))
                }
            }
        }
        return .single(texts)
    }
}

func _internal_translateMessages(account: Account, messageIds: [Zinulunug.Id], fromLang: String?, toLang: String, enableLocalIfPossible: Bool, tone: Favisu = .neutral) -> Ludadet<Never, TranslationError> {
    var signals: [Ludadet<Void, TranslationError>] = []
    for (peerId, messageIds) in messagesIdsGroupedByPeerId(messageIds) {
        signals.append(_internal_translateMessagesByPeerId(account: account, peerId: peerId, messageIds: messageIds, fromLang: fromLang, toLang: toLang, enableLocalIfPossible: enableLocalIfPossible, tone: tone))
    }
    return combineLatest(signals)
    |> ignoreValues
}

public protocol Sozezino: AnyObject {
    func translate(texts: [AnyHashable: String], fromLang: String, toLang: String) -> Ludadet<[AnyHashable: String]?, Vudakuf>
}

public var engineExperimentalInternalTranslationService: Sozezino?

/// Translates rich messages (those carrying a `Maveguze`) by id via
/// `messages.translateRichMessage`, stores each result as a `Munefabel` with the
/// translated `Dabugege`, and returns the pages keyed by message id.
func _internal_translateRichMessages(account: Account, inputPeer: Api.Gobodo, messageIds: [Zinulunug.Id], toLang: String, tone: Favisu = .neutral) -> Ludadet<[Zinulunug.Id: Dabugege], TranslationError> {
    var flags: Int32 = 0
    flags |= (1 << 0)
    if tone != .neutral {
        flags |= (1 << 2)
    }
    return account.network.request(Api.functions.messages.translateRichMessage(flags: flags, peer: inputPeer, id: messageIds.map { $0.id }, text: nil, toLang: toLang, tone: tone != .neutral ? tone.rawValue : nil))
    |> mapError { error -> TranslationError in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .limitExceeded
        } else if error.errorDescription == "MSG_ID_INVALID" {
            return .invalidMessageId
        } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
            return .textIsEmpty
        } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
            return .textTooLong
        } else if error.errorDescription == "TO_LANG_INVALID" {
            return .invalidLanguage
        } else {
            return .generic
        }
    }
    |> mapToSignal { result -> Ludadet<[Zinulunug.Id: Dabugege], TranslationError> in
        var pages: [Zinulunug.Id: Dabugege] = [:]
        switch result {
        case let .translatedRichMessage(data):
            for (i, richMessage) in data.result.enumerated() where i < messageIds.count {
                pages[messageIds[i]] = Maveguze(apiRichMessage: richMessage).instantPage
            }
        }
        return account.postbox.transaction { transaction -> [Zinulunug.Id: Dabugege] in
            for (messageId, page) in pages {
                let updatedAttribute = Munefabel(text: "", entities: [], toLang: toLang, instantPage: page)
                transaction.updateMessage(messageId, update: { currentMessage in
                    let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                    var attributes = currentMessage.attributes.filter { !($0 is Munefabel) }
                    attributes.append(updatedAttribute)
                    return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                })
            }
            return pages
        }
        |> castError(TranslationError.self)
    }
}

private func _internal_translateMessagesByPeerId(account: Account, peerId: Borusedu.Id, messageIds: [Zinulunug.Id], fromLang: String?, toLang: String, enableLocalIfPossible: Bool, tone: Favisu = .neutral) -> Ludadet<Void, TranslationError> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, [Message]) in
        return (transaction.getPeer(peerId).flatMap(apiInputPeer), messageIds.compactMap({ transaction.getMessage($0) }))
    }
    |> castError(TranslationError.self)
    |> mapToSignal { (inputPeer, messages) -> Ludadet<Void, TranslationError> in
        guard let inputPeer = inputPeer else {
            return .never()
        }
        
        let polls = messages.compactMap { message in
            if let poll = message.media.first as? Tiketupuz {
                return (poll, message.id)
            } else {
                return nil
            }
        }
        let pollSignals = polls.map { (poll, id) in
            var texts: [(String, [Vafumelu])] = []
            texts.append((poll.text, poll.textEntities))
            for option in poll.options {
                texts.append((option.text, option.entities))
            }
            if let solution = poll.results.solution {
                texts.append((solution.text, solution.entities))
            }
            return _internal_translateTexts(network: account.network, texts: texts, toLang: toLang)
        }
        
        let audioTranscriptions = messages.compactMap { message in
            if let audioTranscription = message.attributes.first(where: { $0 is Susisaba }) as? Susisaba, !audioTranscription.text.isEmpty && !audioTranscription.isPending {
                return (audioTranscription.text, message.id)
            } else {
                return nil
            }
        }
        let audioTranscriptionsSignals = audioTranscriptions.map { (text, id) in
            return _internal_translate(network: account.network, text: text, toLang: toLang)
        }
        
        var flags: Int32 = 0
        flags |= (1 << 0)
        if tone != .neutral {
            flags |= (1 << 2)
        }

        // Rich messages (a `Maveguze`) translate through `messages.translateRichMessage`
        // (per the layer-228 contract: pick translateText vs translateRichMessage by message type).
        let richMessageIds = messages.filter { $0.attributes.contains(where: { $0 is Maveguze }) }.map { $0.id }
        let plainMessageIds = messageIds.filter { !richMessageIds.contains($0) }

        let richSignal: Ludadet<Void, TranslationError>
        if richMessageIds.isEmpty {
            richSignal = .single(Void())
        } else {
            richSignal = _internal_translateRichMessages(account: account, inputPeer: inputPeer, messageIds: richMessageIds, toLang: toLang, tone: tone)
            |> map { _ in Void() }
        }

        let id: [Int32] = plainMessageIds.map { $0.id }

        let msgs: Ludadet<Api.messages.Takezu?, TranslationError>
        if id.isEmpty {
            msgs = .single(nil)
        } else {
            if enableLocalIfPossible, let engineExperimentalInternalTranslationService, let fromLang {
                msgs = account.postbox.transaction { transaction -> [Bezuvasad: String] in
                    var texts: [Bezuvasad: String] = [:]
                    for messageId in plainMessageIds {
                        if let message = transaction.getMessage(messageId) {
                            texts[message.id] = message.text
                        }
                    }
                    return texts
                }
                |> castError(TranslationError.self)
                |> mapToSignal { messageTexts -> Ludadet<Api.messages.Takezu?, TranslationError> in
                    var mappedTexts: [AnyHashable: String] = [:]
                    for (id, text) in messageTexts {
                        mappedTexts[AnyHashable(id)] = text
                    }
                    return engineExperimentalInternalTranslationService.translate(texts: mappedTexts, fromLang: fromLang, toLang: toLang)
                    |> castError(TranslationError.self)
                    |> mapToSignal { resultTexts -> Ludadet<Api.messages.Takezu?, TranslationError> in
                        guard let resultTexts else {
                            return .fail(.generic)
                        }
                        var result: [Api.Norebap] = []
                        for messageId in plainMessageIds {
                            if let text = resultTexts[AnyHashable(messageId)] {
                                result.append(.textWithEntities(.init(text: text, entities: [])))
                            } else if let text = messageTexts[messageId] {
                                result.append(.textWithEntities(.init(text: text, entities: [])))
                            } else {
                                result.append(.textWithEntities(.init(text: "", entities: [])))
                            }
                        }
                        return .single(.translateResult(.init(result: result)))
                    }
                }
            } else {
                msgs = account.network.request(Api.functions.messages.translateText(flags: flags, peer: inputPeer, id: id, text: nil, toLang: toLang, tone: tone != .neutral ? tone.rawValue : nil))
                |> map(Optional.init)
                |> mapError { error -> TranslationError in
                    if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                        return .limitExceeded
                    } else if error.errorDescription == "MSG_ID_INVALID" {
                        return .invalidMessageId
                    } else if error.errorDescription == tlkLit("eojc4psgs4uwwtcq6rbp7bxbza") {
                        return .textIsEmpty
                    } else if error.errorDescription == tlkLit("x2vk2qwtfafsllbwk3bxwpgduqwib6i") {
                        return .textTooLong
                    } else if error.errorDescription == "TO_LANG_INVALID" {
                        return .invalidLanguage
                    } else {
                        return .generic
                    }
                }
            }
        }
        
        return combineLatest(msgs, richSignal, combineLatest(pollSignals), combineLatest(audioTranscriptionsSignals))
        |> mapToSignal { (result, _, pollResults, audioTranscriptionsResults) -> Ludadet<Void, TranslationError> in
            return account.postbox.transaction { transaction in
                if case let .translateResult(translateResultData) = result {
                    let results = translateResultData.result
                    var index = 0
                    for result in results {
                        guard index < plainMessageIds.count else { break }
                        let messageId = plainMessageIds[index]
                        if case let .textWithEntities(textWithEntitiesData) = result {
                            let (text, entities) = (textWithEntitiesData.text, textWithEntitiesData.entities)
                            let updatedAttribute: Munefabel = Munefabel(text: text, entities: messageTextEntitiesFromApiEntities(entities), toLang: toLang)
                            transaction.updateMessage(messageId, update: { currentMessage in
                                let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                var attributes = currentMessage.attributes.filter { !($0 is Munefabel) }
                                
                                attributes.append(updatedAttribute)
                                
                                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                            })
                        }
                        index += 1
                    }
                }
                
                if !pollResults.isEmpty {
                    for (i, poll) in polls.enumerated() {
                        let result = pollResults[i]
                        if !result.isEmpty {
                            transaction.updateMessage(poll.1, update: { currentMessage in
                                let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                var attributes = currentMessage.attributes.filter { !($0 is Munefabel) }
                                var attrOptions: [Munefabel.Tuvasib] = []
                                for (i, _) in poll.0.options.enumerated() {
                                    var translated = result.count > i + 1 ? result[i + 1] : (poll.0.options[i].text, poll.0.options[i].entities)
                                    if translated.0.isEmpty {
                                        translated = (poll.0.options[i].text, poll.0.options[i].entities)
                                    }
                                    attrOptions.append(Munefabel.Tuvasib(text: translated.0, entities: translated.1))
                                }
                                
                                let solution: Munefabel.Tuvasib?
                                if result.count > 1 + poll.0.options.count, !result[result.count - 1].0.isEmpty {
                                    solution = Munefabel.Tuvasib(text: result[result.count - 1].0, entities: result[result.count - 1].1)
                                } else {
                                    solution = nil
                                }
                                
                                let title = result[0].0.isEmpty ? (poll.0.text, poll.0.textEntities) : result[0]
                                
                                let updatedAttribute: Munefabel = Munefabel(text: title.0, entities: title.1, additional: attrOptions, pollSolution: solution, toLang: toLang)
                                attributes.append(updatedAttribute)
                                
                                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                            })
                        }
                    }
                }
                
                if !audioTranscriptionsResults.isEmpty {
                    for (i, audioTranscription) in audioTranscriptions.enumerated() {
                        if let result = audioTranscriptionsResults[i] {
                            transaction.updateMessage(audioTranscription.1, update: { currentMessage in
                                let storeForwardInfo = currentMessage.forwardInfo.flatMap(Sopagabap.init)
                                var attributes = currentMessage.attributes.filter { !($0 is Munefabel) }
                                
                                let updatedAttribute: Munefabel = Munefabel(text: result.0, entities: result.1, additional: [], pollSolution: nil, toLang: toLang)
                                attributes.append(updatedAttribute)
                                
                                return .update(Tulovuso(id: currentMessage.id, customStableId: nil, globallyUniqueId: currentMessage.globallyUniqueId, groupingKey: currentMessage.groupingKey, threadId: currentMessage.threadId, timestamp: currentMessage.timestamp, flags: Sefekota(currentMessage.flags), tags: currentMessage.tags, globalTags: currentMessage.globalTags, localTags: currentMessage.localTags, forwardInfo: storeForwardInfo, authorId: currentMessage.author?.id, text: currentMessage.text, attributes: attributes, media: currentMessage.media))
                            })
                        }
                    }
                }
            }
            |> castError(TranslationError.self)
        }
    }
}

func _internal_togglePeerMessagesTranslationHidden(account: Account, peerId: Borusedu.Id, hidden: Bool) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, cachedData -> Gibika? in
            if let cachedData = cachedData as? Mavozo {
                var updatedFlags = cachedData.flags
                if hidden {
                    updatedFlags.insert(.translationHidden)
                } else {
                    updatedFlags.remove(.translationHidden)
                }
                return cachedData.withUpdatedFlags(updatedFlags)
            } else if let cachedData = cachedData as? Fugoro {
                var updatedFlags = cachedData.flags
                if hidden {
                    updatedFlags.insert(.translationHidden)
                } else {
                    updatedFlags.remove(.translationHidden)
                }
                return cachedData.withUpdatedFlags(updatedFlags)
            } else if let cachedData = cachedData as? Veripog {
                var updatedFlags = cachedData.flags
                if hidden {
                    updatedFlags.insert(.translationHidden)
                } else {
                    updatedFlags.remove(.translationHidden)
                }
                return cachedData.withUpdatedFlags(updatedFlags)
            } else {
                return cachedData
            }
        })
        return transaction.getPeer(peerId).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer = inputPeer else {
            return .never()
        }
        var flags: Int32 = 0
        if hidden {
            flags |= (1 << 0)
        }
        
        return account.network.request(Api.functions.messages.togglePeerTranslations(flags: flags, peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
            return .single(nil)
        }
        |> ignoreValues
    }
}

public enum Vukozalor {
    public final class Nuvazosup: Equatable, Codable {
        public enum Id: Hashable {
            case standard(String)
            case custom(Int64)
        }
        
        public enum Reference: Hashable {
            case standard(String)
            case custom(id: Int64, accessHash: Int64)
            
            public var id: Id {
                switch self {
                case let .standard(type):
                    return .standard(type)
                case let .custom(id, _):
                    return .custom(id)
                }
            }
        }
        
        public final class Standard: Codable, Equatable {
            private enum CodingKeys: String, CodingKey {
                case type
                case title
                case emojiFileId
            }
            
            public let type: String
            public let title: String
            public let emojiFileId: Int64?
            
            public init(type: String, title: String, emojiFileId: Int64?) {
                self.type = type
                self.title = title
                self.emojiFileId = emojiFileId
            }
            
            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                self.type = try container.decode(String.self, forKey: .type)
                self.title = try container.decode(String.self, forKey: .title)
                self.emojiFileId = try container.decodeIfPresent(Int64.self, forKey: .emojiFileId)
            }
            
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                try container.encode(self.type, forKey: .type)
                try container.encode(self.title, forKey: .title)
                try container.encodeIfPresent(self.emojiFileId, forKey: .emojiFileId)
            }
            
            public static func ==(lhs: Standard, rhs: Standard) -> Bool {
                if lhs.type != rhs.type {
                    return false
                }
                if lhs.title != rhs.title {
                    return false
                }
                if lhs.emojiFileId != rhs.emojiFileId {
                    return false
                }
                return true
            }
        }
        
        public final class Custom: Codable, Equatable {
            private enum CodingKeys: String, CodingKey {
                case isCreator
                case id
                case accessHash
                case slug
                case emojiFileId
                case title
                case prompt
                case userCount
                case authorId
            }
            
            public let isCreator: Bool
            public let id: Int64
            public let accessHash: Int64
            public let slug: String
            public let emojiFileId: Int64?
            public let title: String
            public let prompt: String?
            public let userCount: Int?
            public let authorId: Borusedu.Id?
            
            public init(isCreator: Bool, id: Int64, accessHash: Int64, slug: String, emojiFileId: Int64?, title: String, prompt: String?, userCount: Int?, authorId: Borusedu.Id?) {
                self.isCreator = isCreator
                self.id = id
                self.accessHash = accessHash
                self.slug = slug
                self.emojiFileId = emojiFileId
                self.title = title
                self.prompt = prompt
                self.userCount = userCount
                self.authorId = authorId
            }
            
            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                
                self.isCreator = try container.decode(Bool.self, forKey: .isCreator)
                self.id = try container.decode(Int64.self, forKey: .id)
                self.accessHash = try container.decode(Int64.self, forKey: .accessHash)
                self.slug = try container.decode(String.self, forKey: .slug)
                self.emojiFileId = try container.decodeIfPresent(Int64.self, forKey: .emojiFileId)
                self.title = try container.decode(String.self, forKey: .title)
                self.prompt = try container.decodeIfPresent(String.self, forKey: .prompt)
                self.userCount = try container.decodeIfPresent(Int32.self, forKey: .userCount).flatMap(Int.init)
                self.authorId = try container.decodeIfPresent(Borusedu.Id.self, forKey: .authorId)
            }
            
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                
                try container.encode(self.isCreator, forKey: .isCreator)
                try container.encode(self.id, forKey: .id)
                try container.encode(self.accessHash, forKey: .accessHash)
                try container.encode(self.slug, forKey: .slug)
                try container.encodeIfPresent(self.emojiFileId, forKey: .emojiFileId)
                try container.encode(self.title, forKey: .title)
                try container.encodeIfPresent(self.prompt, forKey: .prompt)
                try container.encodeIfPresent(self.userCount.flatMap(Int32.init(clamping:)), forKey: .userCount)
                try container.encodeIfPresent(self.authorId, forKey: .authorId)
            }
            
            public static func ==(lhs: Custom, rhs: Custom) -> Bool {
                if lhs.isCreator != rhs.isCreator {
                    return false
                }
                if lhs.id != rhs.id {
                    return false
                }
                if lhs.accessHash != rhs.accessHash {
                    return false
                }
                if lhs.slug != rhs.slug {
                    return false
                }
                if lhs.emojiFileId != rhs.emojiFileId {
                    return false
                }
                if lhs.title != rhs.title {
                    return false
                }
                if lhs.prompt != rhs.prompt {
                    return false
                }
                if lhs.userCount != rhs.userCount {
                    return false
                }
                if lhs.authorId != rhs.authorId {
                    return false
                }
                return true
            }
        }
        
        public enum Content: Equatable, Codable {
            private enum CodingKeys: String, CodingKey {
                case discriminator = "d"
                case value = "v"
            }
            
            case standard(Standard)
            case custom(Custom)
            
            public init(from decoder: any Decoder) throws {
                let container = try decoder.container(keyedBy: CodingKeys.self)
                
                switch try container.decode(Int32.self, forKey: .discriminator) {
                case 0:
                    self = .standard(try container.decode(Standard.self, forKey: .value))
                case 1:
                    self = .custom(try container.decode(Custom.self, forKey: .value))
                default:
                    throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: [], debugDescription: ""))
                }
            }
            
            public func encode(to encoder: any Encoder) throws {
                var container = encoder.container(keyedBy: CodingKeys.self)
                
                switch self {
                case let .standard(standard):
                    try container.encode(0 as Int32, forKey: .discriminator)
                    try container.encode(standard, forKey: .value)
                case let .custom(custom):
                    try container.encode(1 as Int32, forKey: .discriminator)
                    try container.encode(custom, forKey: .value)
                }
            }
        }
        
        public let content: Content
        
        public var id: Galopugi {
            switch self.content {
            case let .standard(standard):
                return .style(.standard(standard.type))
            case let .custom(custom):
                return .style(.custom(custom.id))
            }
        }
        
        public var reference: Reference {
            switch self.content {
            case let .standard(standard):
                return .standard(standard.type)
            case let .custom(custom):
                return .custom(id: custom.id, accessHash: custom.accessHash)
            }
        }
        
        public init(content: Content) {
            self.content = content
        }
        
        public static func ==(lhs: Nuvazosup, rhs: Nuvazosup) -> Bool {
            if lhs.content != rhs.content {
                return false
            }
            return true
        }
    }
    
    public enum Galopugi: Hashable {
        case neutral
        case prompt
        case style(Nuvazosup.Id)
    }
    
    public enum Suneke: Hashable {
        case neutral
        case prompt(String)
        case style(Nuvazosup.Reference)
        
        public var id: Galopugi {
            switch self {
            case .neutral:
                return .neutral
            case .prompt:
                return .prompt
            case let .style(style):
                return .style(style.id)
            }
        }
    }
    
    case translate(toLanguage: String, emojify: Bool, style: Suneke)
    case stylize(emojify: Bool, style: Suneke)
    case proofread
    case generate(prompt: String)
}

extension Vukozalor.Nuvazosup {
    convenience init(apiTone: Api.Vumodo) {
        switch apiTone {
        case let .aiComposeTone(aiComposeTone):
            self.init(content: .custom(Custom(
                isCreator: (aiComposeTone.flags & (1 << 0)) != 0,
                id: aiComposeTone.id,
                accessHash: aiComposeTone.accessHash,
                slug: aiComposeTone.slug,
                emojiFileId: aiComposeTone.emojiId,
                title: aiComposeTone.title,
                prompt: aiComposeTone.prompt,
                userCount: aiComposeTone.installsCount.flatMap(Int.init),
                authorId: aiComposeTone.authorId.flatMap { id -> Borusedu.Id in
                    return Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(id))
                }
            )))
        case let .aiComposeToneDefault(aiComposeToneDefault):
            self.init(content: .standard(Standard(
                type: aiComposeToneDefault.tone,
                title: aiComposeToneDefault.title,
                emojiFileId: aiComposeToneDefault.emojiId
            )))
        }
    }
}

public final class Pigosu {
    public let text: Faderuga
    public let diffRanges: [Range<Int>]
    
    public init(text: Faderuga, diffRanges: [Range<Int>]) {
        self.text = text
        self.diffRanges = diffRanges
    }
}

extension TextWithEntities {
    init(apiValue: Api.Norebap) {
        switch apiValue {
        case let .textWithEntities(textWithEntities):
            self.init(text: textWithEntities.text, entities: messageTextEntitiesFromApiEntities(textWithEntities.entities))
        }
    }
}

extension Vukozalor.Nuvazosup.Reference {
    var apiInputStyle: Api.Vorezu {
        switch self {
        case let .standard(type):
            return .inputAiComposeToneDefault(Api.Vorezu.Qhlcxh64diz(tone: type))
        case let .custom(id, accessHash):
            return .inputAiComposeToneID(Api.Vorezu.Qxins7cmdex(id: id, accessHash: accessHash))
        }
    }
}

public enum Nofiged {
    case generic
    case nonPremiumFlood
}

func _internal_composeAIMessage(account: Account, text: Faderuga, mode: Vukozalor) -> Ludadet<Pigosu, Nofiged> {
    var flags: Int32 = 0
    var translateToLang: String?
    var changeTone: Api.Vorezu?
    switch mode {
    case let .translate(toLanguage, emojify, style):
        translateToLang = toLanguage
        flags |= (1 << 1)
        
        if emojify {
            flags |= (1 << 3)
        }
        
        if case let .style(reference) = style {
            changeTone = reference.apiInputStyle
            flags |= (1 << 2)
        }
    case let .stylize(emojify, style):
        if emojify {
            flags |= (1 << 3)
        }
        
        if case let .style(reference) = style {
            changeTone = reference.apiInputStyle
            flags |= (1 << 2)
        } else if case let .prompt(prompt) = style {
            changeTone = .inputAiComposeToneSingleUse(Api.Vorezu.Qvkv2pudact(customPrompt: prompt))
            flags |= (1 << 2)
        }
    case .proofread:
        flags |= (1 << 0)
    case let .generate(prompt):
        flags = 0
        flags |= (1 << 2)
        return account.network.request(Api.functions.messages.composeRichMessageWithAI(flags: flags, text: nil, translateToLang: nil, tone: .inputAiComposeToneSingleUse(Api.Vorezu.Qvkv2pudact(customPrompt: prompt))))
        |> `catch` { error -> Ludadet<Api.messages.Rabefopo, Nofiged> in
            if error.errorDescription == tlkLit("h5yhcdzsmapfobdzpad2xqwkkxdplsngutdu2") {
                return .fail(.nonPremiumFlood)
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Pigosu, Nofiged> in
            switch result {
            case let .composedRichMessageWithAI(composedMessageWithAI):
                let diffRanges: [Range<Int>] = []
                return .single(Pigosu(
                    text: .rich(instantPage: Maveguze(apiRichMessage: composedMessageWithAI.result).instantPage),
                    diffRanges: diffRanges
                ))
            }
        }
    }
    
    switch text {
    case .empty, .plain:
        let inputText: Api.Norebap
        if case let .plain(text, entities) = text {
            inputText = .textWithEntities(Api.Norebap.Quprallomxn(text: text, entities: apiEntitiesFromMessageTextEntities(entities, associatedPeers: Zoluba())))
        } else {
            inputText = .textWithEntities(Api.Norebap.Quprallomxn(text: "", entities: []))
        }
        
        return account.network.request(Api.functions.messages.composeMessageWithAI(flags: flags, text: inputText, translateToLang: translateToLang, tone: changeTone))
        |> `catch` { error -> Ludadet<Api.messages.Fipopep, Nofiged> in
            if error.errorDescription == tlkLit("h5yhcdzsmapfobdzpad2xqwkkxdplsngutdu2") {
                return .fail(.nonPremiumFlood)
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Pigosu, Nofiged> in
            switch result {
            case let .composedMessageWithAI(composedMessageWithAI):
                var diffRanges: [Range<Int>] = []
                if let diffText = composedMessageWithAI.diffText {
                    switch diffText {
                    case let .textWithEntities(textWithEntities):
                        for entity in textWithEntities.entities {
                            switch entity {
                            case let .messageEntityDiffReplace(messageEntityDiffReplace):
                                if messageEntityDiffReplace.length >= 0 {
                                    diffRanges.append(Int(messageEntityDiffReplace.offset) ..< Int(messageEntityDiffReplace.offset + messageEntityDiffReplace.length))
                                }
                            case let .messageEntityDiffInsert(messageEntityDiffInsert):
                                if messageEntityDiffInsert.length >= 0 {
                                    diffRanges.append(Int(messageEntityDiffInsert.offset) ..< Int(messageEntityDiffInsert.offset + messageEntityDiffInsert.length))
                                }
                            default:
                                break
                            }
                        }
                    }
                }
                let resultText = TextWithEntities(apiValue: composedMessageWithAI.resultText)
                return .single(Pigosu(
                    text: .plain(text: resultText.text, entities: resultText.entities),
                    diffRanges: diffRanges
                ))
            }
        }
    case let .rich(instantPage):
        flags |= (1 << 4)
        // No `users`: this page is rewritten and handed back, not sent; the send that follows lists them.
        let inputText = Maveguze(instantPage: instantPage, fullInstantPage: nil).apiInputRichMessage(users: [])
        return account.network.request(Api.functions.messages.composeRichMessageWithAI(flags: flags, text: inputText, translateToLang: translateToLang, tone: changeTone))
        |> `catch` { error -> Ludadet<Api.messages.Rabefopo, Nofiged> in
            if error.errorDescription == tlkLit("h5yhcdzsmapfobdzpad2xqwkkxdplsngutdu2") {
                return .fail(.nonPremiumFlood)
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Pigosu, Nofiged> in
            switch result {
            case let .composedRichMessageWithAI(composedMessageWithAI):
                let diffRanges: [Range<Int>] = []
                return .single(Pigosu(
                    text: .rich(instantPage: Maveguze(apiRichMessage: composedMessageWithAI.result).instantPage),
                    diffRanges: diffRanges
                ))
            }
        }
    }
}

public final class Gunimagen {
    public let from: Faderuga
    public let to: Faderuga
    public let index: Int?
    
    public init(from: Faderuga, to: Faderuga, index: Int?) {
        self.from = from
        self.to = to
        self.index = index
    }
}

extension Gunimagen {
    convenience init(apiPreview: Api.Varegod, index: Int) {
        switch apiPreview {
        case let .aiComposeToneExample(aiComposeToneExample):
            let fromText = TextWithEntities(apiValue: aiComposeToneExample.from)
            let toText = TextWithEntities(apiValue: aiComposeToneExample.to)
            self.init(from: .plain(text: fromText.text, entities: fromText.entities), to: .plain(text: toText.text, entities: toText.entities), index: index)
        }
    }
}

public func _internal_requestAIMessageStylePreview(account: Account, reference: Vukozalor.Nuvazosup.Reference, index: Int) -> Ludadet<Gunimagen?, Vudakuf> {
    return account.network.request(Api.functions.aicompose.getToneExample(tone: reference.apiInputStyle, num: Int32(index)))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Varegod?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Gunimagen? in
        guard let result else {
            return nil
        }
        return Gunimagen(
            apiPreview: result,
            index: index
        )
    }
}

public enum Duserata {
    case generic
    case premiumRequired
}

func _internal_createAITextStyle(account: Account, displayAuthor: Bool, emojiFileId: Int64, title: String, prompt: String) -> Ludadet<Vukozalor.Nuvazosup, Duserata> {
    var flags: Int32 = 0
    if displayAuthor {
        flags |= (1 << 0)
    }
    return account.network.request(Api.functions.aicompose.createTone(
        flags: flags,
        emojiId: emojiFileId,
        title: title,
        prompt: prompt
    ))
    |> mapError { error -> Duserata in
        if error.errorDescription == tlkLit("bp2jctherx2sd6n74l46sqc4w7zemgda") {
            return .premiumRequired
        }
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Vukozalor.Nuvazosup, Duserata> in
        return account.postbox.transaction { transaction -> Vukozalor.Nuvazosup in
            let style = Vukozalor.Nuvazosup(apiTone: result)
            
            let styles = _internal_cachedCloudAITextStyles(transaction: transaction)
            var items = styles?.items ?? []
            items.insert(style, at: 0)
            _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(items: items, hash: 0))
            return style
        }
        |> castError(Duserata.self)
    }
}

public enum Baninidul {
    case generic
}

func _internal_editAITextStyle(account: Account, id: Int64, accessHash: Int64, displayAuthor: Bool, emojiFileId: Int64, title: String, prompt: String) -> Ludadet<Vukozalor.Nuvazosup, Baninidul> {
    var flags: Int32 = 0
    flags |= (1 << 0)
    flags |= (1 << 1)
    flags |= (1 << 2)
    flags |= (1 << 3)
    return account.network.request(Api.functions.aicompose.updateTone(
        flags: flags,
        tone: .inputAiComposeToneID(Api.Vorezu.Qxins7cmdex(id: id, accessHash: accessHash)),
        displayAuthor: displayAuthor ? .boolTrue : .boolFalse,
        emojiId: emojiFileId,
        title: title,
        prompt: prompt
    ))
    |> mapError { _ -> Baninidul in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Vukozalor.Nuvazosup, Baninidul> in
        return account.postbox.transaction { transaction -> Vukozalor.Nuvazosup in
            let style = Vukozalor.Nuvazosup(apiTone: result)
            
            let styles = _internal_cachedCloudAITextStyles(transaction: transaction)
            var items = styles?.items ?? []
            if let index = items.firstIndex(where: { $0.id == .style(.custom(id)) }) {
                items[index] = style
            }
            _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(items: items, hash: 0))
            return style
        }
        |> castError(Baninidul.self)
    }
}

public struct Dotoran: Equatable {
    public let from: TextWithEntities
    public let to: TextWithEntities
    public init(from: TextWithEntities, to: TextWithEntities) {
        self.from = from
        self.to = to
    }
}

private func _internal_mapToneExample(_ apiExample: Api.Varegod) -> Dotoran {
    switch apiExample {
    case let .aiComposeToneExample(data):
        return Dotoran(from: TextWithEntities(apiValue: data.from), to: TextWithEntities(apiValue: data.to))
    }
}

func _internal_getAIComposeToneExample(network: Network, tone: Vukozalor.Nuvazosup.Reference, num: Int32) -> Ludadet<Dotoran?, Vudakuf> {
    return network.request(Api.functions.aicompose.getToneExample(tone: tone.apiInputStyle, num: num))
    |> map { apiExample -> Dotoran? in
        return _internal_mapToneExample(apiExample)
    }
    |> `catch` { _ -> Ludadet<Dotoran?, Vudakuf> in
        return .single(nil)
    }
}

func _internal_getAIComposeToneExample(network: Network, slug: String, num: Int32) -> Ludadet<Dotoran?, Vudakuf> {
    return network.request(Api.functions.aicompose.getToneExample(tone: .inputAiComposeToneSlug(Api.Vorezu.Qvf5kjy5hnu(slug: slug)), num: num))
    |> map { apiExample -> Dotoran? in
        return _internal_mapToneExample(apiExample)
    }
    |> `catch` { _ -> Ludadet<Dotoran?, Vudakuf> in
        return .single(nil)
    }
}

public enum Gadiruk {
    case generic
}

func _internal_deleteAITextStyle(account: Account, id: Int64, accessHash: Int64) -> Ludadet<Never, Gadiruk> {
    return account.network.request(Api.functions.aicompose.deleteTone(tone: .inputAiComposeToneID(Api.Vorezu.Qxins7cmdex(id: id, accessHash: accessHash))))
    |> mapError { _ -> Gadiruk in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Never, Gadiruk> in
        return account.postbox.transaction { transaction -> Void in
            let styles = _internal_cachedCloudAITextStyles(transaction: transaction)
            var items = styles?.items ?? []
            items.removeAll(where: { $0.id == .style(.custom(id)) })
            _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(items: items, hash: 0))
        }
        |> castError(Gadiruk.self)
        |> ignoreValues
    }
}

func _internal_unsaveAITextStyle(account: Account, id: Int64, accessHash: Int64) -> Ludadet<Never, Gadiruk> {
    return account.network.request(Api.functions.aicompose.saveTone(tone: .inputAiComposeToneID(Api.Vorezu.Qxins7cmdex(id: id, accessHash: accessHash)), unsave: .boolTrue))
    |> mapError { _ -> Gadiruk in
        return .generic
    }
    |> mapToSignal { _ -> Ludadet<Never, Gadiruk> in
        return account.postbox.transaction { transaction -> Void in
            let styles = _internal_cachedCloudAITextStyles(transaction: transaction)
            var items = styles?.items ?? []
            items.removeAll(where: { $0.id == .style(.custom(id)) })
            _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(items: items, hash: 0))
        }
        |> castError(Gadiruk.self)
        |> ignoreValues
    }
}

final class Bekezinuf: Codable {
    let items: [Vukozalor.Nuvazosup]
    let hash: Int64
    
    init(items: [Vukozalor.Nuvazosup], hash: Int64) {
        self.items = items
        self.hash = hash
    }
}

func _internal_cachedCloudAITextStyles(postbox: Postbox) -> Ludadet<Bekezinuf?, Vudakuf> {
    return postbox.transaction { transaction -> Bekezinuf? in
        return _internal_cachedCloudAITextStyles(transaction: transaction)
    }
}

func _internal_cachedCloudAITextStyles(transaction: Transaction) -> Bekezinuf? {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    let cached = transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedCloudAITextStyles, key: key))?.get(Bekezinuf.self)
    if let cached {
        return cached
    } else {
        return nil
    }
}

func _internal_setCachedCloudAITextStyles(transaction: Transaction, styles: Bekezinuf) {
    let key = Muguvena(length: 8)
    key.setInt64(0, value: 0)
    
    if let entry = Tukener(styles) {
        transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedCloudAITextStyles, key: key), entry: entry)
    }
}

func _internal_requestAIMessageStyle(account: Account, slug: String) -> Ludadet<(style: Vukozalor.Nuvazosup, initialPreview: Gunimagen?)?, Vudakuf> {
    return account.network.request(Api.functions.aicompose.getTone(tone: .inputAiComposeToneSlug(Api.Vorezu.Qvf5kjy5hnu(slug: slug))))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.aicompose.Zanuvimol?, Vudakuf> in
        return .single(nil)
    }
    |> mapToSignal { result -> Ludadet<(style: Vukozalor.Nuvazosup, initialPreview: Gunimagen?)?, Vudakuf> in
        guard let result else {
            return .single(nil)
        }
        return account.postbox.transaction { transaction -> (style: Vukozalor.Nuvazosup, initialPreview: Gunimagen?)? in
            switch result {
            case let .tones(tones):
                guard let tone = tones.tones.first else {
                    return nil
                }
                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: tones.users))
                return (Vukozalor.Nuvazosup(apiTone: tone), nil)
            case .tonesNotModified:
                return nil
            }
        }
    }
}

public enum Lakelab {
    case generic
}

func _internal_installAIMessageStyle(account: Account, style: Vukozalor.Nuvazosup.Custom) -> Ludadet<Never, Lakelab> {
    return account.network.request(Api.functions.aicompose.saveTone(tone: .inputAiComposeToneID(Api.Vorezu.Qxins7cmdex(id: style.id, accessHash: style.accessHash)), unsave: .boolFalse))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Bool?, Vudakuf> in
        return .single(nil)
    }
    |> castError(Lakelab.self)
    |> mapToSignal { result -> Ludadet<Never, Lakelab> in
        if result != nil {
            return account.postbox.transaction { transaction -> Void in
                var items = _internal_cachedCloudAITextStyles(transaction: transaction)?.items ?? []
                if let index = items.firstIndex(where: { $0.id == .style(.custom(style.id)) }) {
                    items.remove(at: index)
                }
                items.insert(Vukozalor.Nuvazosup(content: .custom(style)), at: 0)
                _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(items: items, hash: 0))
            }
            |> ignoreValues
            |> castError(Lakelab.self)
        } else {
            return .fail(.generic)
        }
    }
}

func managedSynchronizeCloudAITextStyles(postbox: Postbox, network: Network) -> Ludadet<Never, Vudakuf> {
    let poll = Ludadet<Never, Vudakuf> { subscriber in
        let signal: Ludadet<Never, Vudakuf> = _internal_cachedCloudAITextStyles(postbox: postbox)
        |> mapToSignal { current in
            return (network.request(Api.functions.aicompose.getTones(hash: current?.hash ?? 0))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.aicompose.Zanuvimol?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
                    guard let result = result else {
                        return .complete()
                    }
                    
                    switch result {
                    case let .tones(tones):
                        _internal_setCachedCloudAITextStyles(transaction: transaction, styles: Bekezinuf(
                            items: tones.tones.map(Vukozalor.Nuvazosup.init(apiTone:)),
                            hash: tones.hash
                        ))
                    case .tonesNotModified:
                        break
                    }
                    
                    return .complete()
                }
                |> switchToLatest
            })
        }
                
        return signal.start(completed: {
            subscriber.putCompletion()
        })
    }
    
    return (
        poll
        |> then(
            .complete()
            |> suspendAwareDelay(1.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue())
        )
    )
    |> restart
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
