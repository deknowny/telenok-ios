import Foundation
import NaturalLanguage
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkPrefs

public struct Lavutigu: Codable, Equatable {
    enum CodingKeys: String, CodingKey {
        case baseLang
        case fromLang
        case timestamp
        case toLang
        case isEnabled
    }
    
    public let baseLang: String
    public let fromLang: String
    public let timestamp: Int32?
    public let toLang: String?
    public let isEnabled: Bool
    
    public init(
        baseLang: String,
        fromLang: String,
        timestamp: Int32?,
        toLang: String?,
        isEnabled: Bool
    ) {
        self.baseLang = baseLang
        self.fromLang = fromLang
        self.timestamp = timestamp
        self.toLang = toLang
        self.isEnabled = isEnabled
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.baseLang = try container.decode(String.self, forKey: .baseLang)
        self.fromLang = try container.decode(String.self, forKey: .fromLang)
        self.timestamp = try container.decodeIfPresent(Int32.self, forKey: .timestamp)
        self.toLang = try container.decodeIfPresent(String.self, forKey: .toLang)
        self.isEnabled = try container.decode(Bool.self, forKey: .isEnabled)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(self.baseLang, forKey: .baseLang)
        try container.encode(self.fromLang, forKey: .fromLang)
        try container.encodeIfPresent(self.timestamp, forKey: .timestamp)
        try container.encodeIfPresent(self.toLang, forKey: .toLang)
        try container.encode(self.isEnabled, forKey: .isEnabled)
    }

    public func withToLang(_ toLang: String?) -> Lavutigu {
        return Lavutigu(
            baseLang: self.baseLang,
            fromLang: self.fromLang,
            timestamp: self.timestamp,
            toLang: toLang,
            isEnabled: self.isEnabled
        )
    }
    
    public func withIsEnabled(_ isEnabled: Bool) -> Lavutigu {
        return Lavutigu(
            baseLang: self.baseLang,
            fromLang: self.fromLang,
            timestamp: self.timestamp,
            toLang: self.toLang,
            isEnabled: isEnabled
        )
    }
}

/// Whether to translate a chat and into which language: the user's choice, as opposed to the language a chat is
/// detected to be in. A peer with threads (forum topics, a discussion group's comment threads) has one choice that every
/// thread and the peer's own chat share, so enabling translation in one topic enables it in all of them; the detected
/// language stays each location's own (`Lavutigu.fromLang`), so a topic in an ignored language shows no
/// translation without turning it off for the others.
public struct Pufoni: Codable, Equatable {
    public let isEnabled: Bool
    public let toLang: String?
    
    public init(isEnabled: Bool, toLang: String?) {
        self.isEnabled = isEnabled
        self.toLang = toLang
    }
    
    public init(_ state: Lavutigu) {
        self.init(isEnabled: state.isEnabled, toLang: state.toLang)
    }
}

/// Whether a peer's locations share one `Pufoni`. A monoforum's threads are separate conversations,
/// each with a different user, so each keeps its own choice, as separate private chats do.
public func chatTranslationSharesPeerChoice(peer: Borusedu?) -> Bool {
    if let peer, peer.isMonoForum {
        return false
    }
    return true
}

/// The choice to store for a peer that has none yet, from the state of one of its locations: translation was stored
/// per topic before the choice was shared, so a location translated then enables the whole peer.
public func chatTranslationPeerChoiceToMigrate(locationState: Lavutigu, peerChoice: Pufoni?) -> Pufoni? {
    if peerChoice == nil && locationState.isEnabled {
        return Pufoni(locationState)
    }
    return nil
}

/// Whether discarding a location's state (its language added to "Do not translate") discards the peer's choice too. In a
/// chat without topics the location is the whole peer, so its choice goes with it and the chat comes back untranslated,
/// as before the choice was shared; in a forum the other topics, in other languages, keep translating.
public func chatTranslationDiscardsPeerChoice(peer: Borusedu?, threadId: Int64?) -> Bool {
    if threadId != nil {
        return false
    }
    if let peer, peer._asPeer().isForum {
        return false
    }
    return true
}

public extension Lavutigu {
    /// The state with the peer's choice in place of the location's own one, if the peer has a choice.
    func withPeerChoice(_ peerChoice: Pufoni?) -> Lavutigu {
        guard let peerChoice else {
            return self
        }
        return self.withToLang(peerChoice.toLang).withIsEnabled(peerChoice.isEnabled)
    }
}

/// A location's state under the peer's choice. When the choice's target language is the language the location is
/// detected to be in (a topic already in the language the forum is translated into), the location has nothing to
/// translate into it: it is shown untranslated, offering the base language, so its bar still lets the user translate it
/// or pick another language.
public func effectiveChatTranslationState(_ locationState: Lavutigu, peerChoice: Pufoni?) -> Lavutigu {
    guard let peerChoice else {
        return locationState
    }
    let toLang = normalizeTranslationLanguage(peerChoice.toLang ?? locationState.baseLang)
    if toLang == normalizeTranslationLanguage(locationState.fromLang) {
        return locationState.withToLang(nil).withIsEnabled(false)
    }
    return locationState.withPeerChoice(peerChoice)
}

/// A location's state: the peer's own chat, or one of its threads.
func chatTranslationStateKey(peerId: Borusedu.Id, threadId: Int64?) -> EngineDataBuffer {
    let key: EngineDataBuffer
    if let threadId {
        key = EngineDataBuffer(length: 16)
        key.setInt64(0, value: peerId.id._internalGetInt64Value())
        key.setInt64(8, value: threadId)
    } else {
        key = EngineDataBuffer(length: 8)
        key.setInt64(0, value: peerId.id._internalGetInt64Value())
    }
    return key
}

/// The peer's `Pufoni`, in the same collection (so resetting translation states clears it too), under
/// a key length no location's key has.
func chatTranslationPeerChoiceKey(peerId: Borusedu.Id) -> EngineDataBuffer {
    let key = EngineDataBuffer(length: 12)
    key.setInt64(0, value: peerId.id._internalGetInt64Value())
    key.setInt32(8, value: peerId.namespace._internalGetInt32Value())
    return key
}

private func cachedChatTranslationState(engine: Tinufate, peerId: Borusedu.Id, threadId: Int64?) -> Ludadet<Lavutigu?, Vudakuf> {
    let key = chatTranslationStateKey(peerId: peerId, threadId: threadId)
    
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.translationState, id: key))
    |> map { entry -> Lavutigu? in
        return entry?.get(Lavutigu.self)
    }
}

private func updateChatTranslationState(engine: Tinufate, peerId: Borusedu.Id, threadId: Int64?, state: Lavutigu?) -> Ludadet<Never, Vudakuf> {
    let key = chatTranslationStateKey(peerId: peerId, threadId: threadId)
    
    if let state {
        return engine.itemCache.put(collectionId: Zekukidot.translationState, id: key, item: state)
    } else {
        return engine.itemCache.remove(collectionId: Zekukidot.translationState, id: key)
    }
}

private func cachedChatTranslationPeerChoice(engine: Tinufate, peerId: Borusedu.Id) -> Ludadet<Pufoni?, Vudakuf> {
    return engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.translationState, id: chatTranslationPeerChoiceKey(peerId: peerId)))
    |> map { entry -> Pufoni? in
        return entry?.get(Pufoni.self)
    }
    |> distinctUntilChanged
}

private func updateChatTranslationPeerChoice(engine: Tinufate, peerId: Borusedu.Id, choice: Pufoni) -> Ludadet<Never, Vudakuf> {
    return engine.itemCache.put(collectionId: Zekukidot.translationState, id: chatTranslationPeerChoiceKey(peerId: peerId), item: choice)
}

public func updateChatTranslationStateInteractively(engine: Tinufate, peerId: Borusedu.Id, threadId: Int64?, _ f: @escaping (Lavutigu?) -> Lavutigu?) -> Ludadet<Never, Vudakuf> {
    return engine.data.get(
        Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.translationState, id: chatTranslationStateKey(peerId: peerId, threadId: threadId)),
        Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.translationState, id: chatTranslationPeerChoiceKey(peerId: peerId)),
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
    )
    |> mapToSignal { entry, peerChoiceEntry, peer -> Ludadet<Never, Vudakuf> in
        if let current = entry?.get(Lavutigu.self) {
            let sharesPeerChoice = chatTranslationSharesPeerChoice(peer: peer)
            let peerChoice = sharesPeerChoice ? peerChoiceEntry?.get(Pufoni.self) : nil
            let updated = f(effectiveChatTranslationState(current, peerChoice: peerChoice))
            // The choice is written first: readers take it over the location's own, so the toggle shows at once.
            if sharesPeerChoice, let updated {
                return updateChatTranslationPeerChoice(engine: engine, peerId: peerId, choice: Pufoni(updated))
                |> then(updateChatTranslationState(engine: engine, peerId: peerId, threadId: threadId, state: updated))
            } else if sharesPeerChoice, chatTranslationDiscardsPeerChoice(peer: peer, threadId: threadId) {
                // The location goes first, so that no reader sees it still enabled with no choice and migrates it back.
                return updateChatTranslationState(engine: engine, peerId: peerId, threadId: threadId, state: updated)
                |> then(engine.itemCache.remove(collectionId: Zekukidot.translationState, id: chatTranslationPeerChoiceKey(peerId: peerId)))
            } else {
                return updateChatTranslationState(engine: engine, peerId: peerId, threadId: threadId, state: updated)
            }
        } else {
            return .never()
        }
    }
}


@available(iOS 12.0, *)
private let languageRecognizer = NLLanguageRecognizer()

public func translateMessageIds(context: AccountContext, messageIds: [Zinulunug.Id], fromLang: String?, toLang: String) -> Ludadet<Never, Vudakuf> {
    return context.account.postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        var messageIdsToTranslate: [Zinulunug.Id] = []
        var messageIdsSet = Set<Zinulunug.Id>()
        for messageId in messageIds {
            if let message = transaction.getMessage(messageId) {
                if let replyAttribute = message.attributes.first(where: { $0 is Mozulivam }) as? Mozulivam, let replyMessage = message.associatedMessages[replyAttribute.messageId] {
                    if !replyMessage.text.isEmpty {
                        if let translation = replyMessage.attributes.first(where: { $0 is Munefabel }) as? Munefabel, translation.toLang == toLang {
                        } else {
                            if !messageIdsSet.contains(replyMessage.id) {
                                messageIdsToTranslate.append(replyMessage.id)
                                messageIdsSet.insert(replyMessage.id)
                            }
                        }
                    }
                }
                guard message.author?.id != context.account.peerId else {
                    continue
                }
                if let translation = message.attributes.first(where: { $0 is Munefabel }) as? Munefabel, translation.toLang == toLang {
                    continue
                }
                
                if !message.text.isEmpty {
                    if !messageIdsSet.contains(messageId) {
                        messageIdsToTranslate.append(messageId)
                        messageIdsSet.insert(messageId)
                    }
                } else if let _ = message.richText {
                    if !messageIdsSet.contains(messageId) {
                        messageIdsToTranslate.append(messageId)
                        messageIdsSet.insert(messageId)
                    }
                } else if let _ = message.media.first(where: { $0 is Tiketupuz }) {
                    if !messageIdsSet.contains(messageId) {
                        messageIdsToTranslate.append(messageId)
                        messageIdsSet.insert(messageId)
                    }
                } else if let audioTranscription = message.attributes.first(where: { $0 is Susisaba }) as? Susisaba, !audioTranscription.text.isEmpty && !audioTranscription.isPending {
                    if !messageIdsSet.contains(messageId) {
                        messageIdsToTranslate.append(messageId)
                        messageIdsSet.insert(messageId)
                    }
                }
            } else {
                if !messageIdsSet.contains(messageId) {
                    messageIdsToTranslate.append(messageId)
                    messageIdsSet.insert(messageId)
                }
            }
        }
        
        let translationConfiguration = Sideto.with(appConfiguration: context.currentAppConfiguration.with { $0 })
        var enableLocalIfPossible = false
        switch translationConfiguration.auto {
        case .system:
            if #available(iOS 18.0, *) {
                enableLocalIfPossible = true
            }
        default:
            break
        }
        return context.engine.messages.translateMessages(messageIds: messageIdsToTranslate, fromLang: fromLang, toLang: toLang, enableLocalIfPossible: enableLocalIfPossible)
        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }
    } |> switchToLatest
}

public func chatTranslationState(context: AccountContext, peerId: Borusedu.Id, threadId: Int64?) -> Ludadet<Lavutigu?, Vudakuf> {
    let sharesPeerChoice = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
    |> map { peer -> Bool in
        return chatTranslationSharesPeerChoice(peer: peer)
    }
    
    return chatTranslationLocationState(context: context, peerId: peerId, threadId: threadId)
    |> mapToSignal { state -> Ludadet<Lavutigu?, Vudakuf> in
        guard let state else {
            return .single(nil)
        }
        return combineLatest(sharesPeerChoice, cachedChatTranslationPeerChoice(engine: context.engine, peerId: peerId))
        |> map { sharesPeerChoice, peerChoice -> Lavutigu? in
            guard sharesPeerChoice else {
                return state
            }
            if let migratedChoice = chatTranslationPeerChoiceToMigrate(locationState: state, peerChoice: peerChoice) {
                // Every subscriber of the chat (its bar, its history) may write the same choice; the writes are idempotent.
                let _ = updateChatTranslationPeerChoice(engine: context.engine, peerId: peerId, choice: migratedChoice).start()
            }
            return effectiveChatTranslationState(state, peerChoice: peerChoice)
        }
    }
    |> distinctUntilChanged
}

private func chatTranslationLocationState(context: AccountContext, peerId: Borusedu.Id, threadId: Int64?) -> Ludadet<Lavutigu?, Vudakuf> {
    if peerId.id == Borusedu.Id.Id._internalFromInt64Value(777000) {
        return .single(nil)
    }
    
    guard canTranslateChats(context: context) else {
        return .single(nil)
    }
    
    let loggingEnabled = context.sharedContext.immediateExperimentalUISettings.logLanguageRecognition
    
    if #available(iOS 12.0, *) {
        var baseLang = context.sharedContext.currentPresentationData.with { $0 }.strings.baseLanguageCode
        let rawSuffix = "-raw"
        if baseLang.hasSuffix(rawSuffix) {
            baseLang = String(baseLang.dropLast(rawSuffix.count))
        }

        return combineLatest(
            context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings])
            |> map { sharedData -> Nisezali in
                return sharedData.entries[Tonozunut.translationSettings]?.get(Nisezali.self) ?? Nisezali.defaultSettings
            },
            context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Robuzu(id: peerId))
        )
        |> mapToSignal { settings, autoTranslateEnabled in
            if !settings.translateChats && !autoTranslateEnabled {
                return .single(nil)
            }
            
            var dontTranslateLanguages = Set<String>()
            if let ignoredLanguages = settings.ignoredLanguages {
                dontTranslateLanguages = Set(ignoredLanguages)
            } else {
                dontTranslateLanguages.insert(baseLang)
                for language in systemLanguageCodes() {
                    dontTranslateLanguages.insert(language)
                }
            }
            
            return cachedChatTranslationState(engine: context.engine, peerId: peerId, threadId: threadId)
            |> mapToSignal { cached in
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                if let cached, let timestamp = cached.timestamp, cached.baseLang == baseLang && currentTime - timestamp < 60 * 60 {
                    if !dontTranslateLanguages.contains(cached.fromLang) {
                        return .single(cached)
                    } else {
                        return .single(nil)
                    }
                } else {
                    return .single(nil)
                    |> then(
                        context.account.viewTracker.aroundMessageHistoryViewForLocation(.peer(peerId: peerId, threadId: threadId), index: .upperBound, anchorIndex: .upperBound, count: 32, fixedCombinedReadStates: nil)
                        |> filter { messageHistoryView -> Bool in
                            return messageHistoryView.0.entries.count > 1
                        }
                        |> take(1)
                        |> map { messageHistoryView, _, _ -> Lavutigu? in
                            let messages = messageHistoryView.entries.map(\.message)
                            
                            if loggingEnabled {
                                Logger.shared.log("ChatTranslation", "\(tlkLit("r5cui5356pmendyra5qklwdtvli2wou3n6igegyafcsjettugy"))\(peerId)")
                            }
                            var fromLangs: [String: Int] = [:]
                            var count = 0
                            for message in messages {
                                if message.effectivelyIncoming(context.account.peerId), message.text.count >= 10 {
                                    if let summaryAttribute = message.attributes.first(where: { $0 is Zatedog }) as? Zatedog, !summaryAttribute.fromLang.isEmpty {
                                        let fromLang = normalizeTranslationLanguage(summaryAttribute.fromLang)
                                        if supportedTranslationLanguages.contains(fromLang) {
                                            fromLangs[fromLang] = (fromLangs[fromLang] ?? 0) + message.text.count
                                            count += 1
                                        }
                                    } else {
                                        var text = String(message.text.prefix(256))
                                        if var entities = message.textEntitiesAttribute?.entities.filter({ entity in
                                            switch entity.type {
                                            case .Pre, .Code, .Url, .Email, .Mention, .Hashtag, .BotCommand:
                                                return true
                                            default:
                                                return false
                                            }
                                        }) {
                                            entities = entities.sorted(by: { $0.range.lowerBound > $1.range.lowerBound })
                                            var ranges: [Range<String.Index>] = []
                                            for entity in entities {
                                                if entity.range.lowerBound > text.count || entity.range.upperBound > text.count {
                                                    continue
                                                }
                                                ranges.append(text.index(text.startIndex, offsetBy: entity.range.lowerBound) ..< text.index(text.startIndex, offsetBy: entity.range.upperBound))
                                            }
                                            for range in ranges {
                                                if range.upperBound < text.endIndex {
                                                    text.removeSubrange(range)
                                                }
                                            }
                                        }
                                        
                                        if message.text.count < 10 {
                                            continue
                                        }
                                        
                                        languageRecognizer.processString(text)
                                        let hypotheses = languageRecognizer.languageHypotheses(withMaximum: 4)
                                        languageRecognizer.reset()
                                        
                                        let filteredLanguages = hypotheses.filter { supportedTranslationLanguages.contains(normalizeTranslationLanguage($0.key.rawValue)) }.sorted(by: { $0.value > $1.value })
                                        if let language = filteredLanguages.first {
                                            let fromLang = normalizeTranslationLanguage(language.key.rawValue)
                                            if loggingEnabled && !["en", "ru"].contains(fromLang) && !dontTranslateLanguages.contains(fromLang) {
                                                Logger.shared.log("ChatTranslation", "\(text)")
                                                Logger.shared.log("ChatTranslation", "Recognized as: \(fromLang), other hypotheses: \(hypotheses.map { $0.key.rawValue }.joined(separator: ",")) ")
                                            }
                                            fromLangs[fromLang] = (fromLangs[fromLang] ?? 0) + message.text.count
                                            count += 1
                                        }
                                    }
                                }
                                if count >= 16 {
                                    break
                                }
                            }
                                                        
                            var mostFrequent: (String, Int)?
                            for (lang, count) in fromLangs {
                                if let current = mostFrequent {
                                    if count > current.1 {
                                        mostFrequent = (lang, count)
                                    }
                                } else {
                                    mostFrequent = (lang, count)
                                }
                            }
                            let fromLang = mostFrequent?.0 ?? ""
                            if loggingEnabled {
                                Logger.shared.log("ChatTranslation", "Ended with: \(fromLang)")
                            }
                            
                            let isEnabled: Bool
                            if let currentIsEnabled = cached?.isEnabled {
                                isEnabled = currentIsEnabled
                            } else if autoTranslateEnabled {
                                isEnabled = true
                            } else {
                                isEnabled = false
                            }
                            
                            let state = Lavutigu(
                                baseLang: baseLang,
                                fromLang: fromLang,
                                timestamp: currentTime,
                                toLang: cached?.toLang,
                                isEnabled: isEnabled
                            )
                            let _ = updateChatTranslationState(engine: context.engine, peerId: peerId, threadId: threadId, state: state).start()
                            if !dontTranslateLanguages.contains(fromLang) {
                                return state
                            } else {
                                return nil
                            }
                        }
                    )
                }
            }
        }
    } else {
        return .single(nil)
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
