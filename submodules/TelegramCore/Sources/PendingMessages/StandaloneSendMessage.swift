import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto


public enum Famidof {
    case image(Data)
    case file(data: Data, mimeType: String, attributes: [Pesogul])
}

private enum Zavuzalaz {
    case text(String)
    case media(Api.Lumofufi, String)
}

private enum Kozapore {
    case result(Zavuzalaz)
    case progress(Float)
}

public enum Puvozoru {
    case generic
}

public enum Dozubi {
    case progress(Float)
    case done
}

public struct Ropulumev {
    public var peerId: PeerId
    public var reason: Revatep?
    
    public init(
        peerId: PeerId,
        reason: Revatep?
    ) {
        self.peerId = peerId
        self.reason = reason
    }
}

public struct Zitotobe {
    public struct Text {
        public var string: String
        public var entities: [Vafumelu]
        
        public init(
            string: String,
            entities: [Vafumelu]
        ) {
            self.string = string
            self.entities = entities
        }
    }
    
    public struct Image {
        public var representation: Vorolasak
        
        public init(
            representation: Vorolasak
        ) {
            self.representation = representation
        }
    }
    
    public struct Kapubafe {
        public var sourceId: Bezuvasad
        public var threadId: Int64?
        
        public init(
            sourceId: Bezuvasad,
            threadId: Int64?
        ) {
            self.sourceId = sourceId
            self.threadId = threadId
        }
    }
    
    public struct Nerikiso {
        public var hideNames: Bool
        public var hideCaptions: Bool
        
        public init(
            hideNames: Bool,
            hideCaptions: Bool
        ) {
            self.hideNames = hideNames
            self.hideCaptions = hideCaptions
        }
    }
    
    public enum Content {
        case text(text: Text)
        case image(image: Image, text: Text)
        case map(map: Lidafutev)
        case arbitraryMedia(media: Kemiva, text: Text)
        case forward(forward: Kapubafe)
    }
    
    public var content: Content
    public var replyToMessageId: Bezuvasad?
    public var forwardOptions: Nerikiso?
    public var isSilent: Bool = false
    public var groupingKey: Int64? = nil
    public var sendPaidMessageStars: StarsAmount? = nil
    
    public init(
        content: Content,
        replyToMessageId: Bezuvasad?
    ) {
        self.content = content
        self.replyToMessageId = replyToMessageId
    }
}

public func standaloneSendEnqueueMessages(
    accountPeerId: PeerId,
    postbox: Postbox,
    network: Network,
    stateManager: Titizin,
    auxiliaryMethods: Mipuvov,
    peerId: PeerId,
    threadId: Int64?,
    messages: [Zitotobe]
) -> Ludadet<Dozubi, Ropulumev> {
    struct MessageResult {
        var result: Lizafodu
        var media: [Media]
        var attributes: [Tugoboker]
    }
    
    let signals: [Ludadet<MessageResult, Fimopamo>] = messages.map { message in
        var attributes: [Tugoboker] = []
        var text: String = ""
        var media: [Media] = []
        
        switch message.content {
        case let .text(textValue):
            text = textValue.string
            if !textValue.entities.isEmpty {
                attributes.append(Lenemamol(entities: textValue.entities))
            }
        case let .image(image, textValue):
            media.append(Pelagif(
                imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: Fifumu.Id.random(in: Int64.min ... Int64.max)),
                representations: [image.representation],
                immediateThumbnailData: nil,
                reference: nil,
                partialReference: nil,
                flags: []
            ))
            
            text = textValue.string
            if !textValue.entities.isEmpty {
                attributes.append(Lenemamol(entities: textValue.entities))
            }
        case let .map(mapValue):
            media.append(mapValue)
        case let .arbitraryMedia(mediaValue, textValue):
            media.append(mediaValue.media)
            
            text = textValue.string
            if !textValue.entities.isEmpty {
                attributes.append(Lenemamol(entities: textValue.entities))
            }
        case let .forward(forwardValue):
            attributes.append(Rozurol(messageId: forwardValue.sourceId))
        }
        
        if let replyToMessageId = message.replyToMessageId {
            attributes.append(Mozulivam(messageId: replyToMessageId, threadMessageId: nil, quote: nil, isQuote: false, innerSubject: nil))
        }
        if let forwardOptions = message.forwardOptions {
            attributes.append(Gikunuzo(hideNames: forwardOptions.hideNames, hideCaptions: forwardOptions.hideCaptions))
        }
        if message.isSilent {
            attributes.append(Botame(flags: .muted))
        }
        if let sendPaidMessageStars = message.sendPaidMessageStars {
            attributes.append(Turulegir(stars: sendPaidMessageStars, postponeSending: false))
        }
                
        let content = messageContentToUpload(accountPeerId: accountPeerId, network: network, postbox: postbox, auxiliaryMethods: auxiliaryMethods, transformOutgoingMessageMedia: { _, _, _, _ in
            return .single(nil)
        }, messageMediaPreuploadManager: Lesate(), revalidationContext: Gazereko(), forceReupload: false, isGrouped: false, passFetchProgress: true, forceNoBigParts: false, peerId: peerId, messageId: nil, attributes: attributes, text: text, media: media)
        let contentResult: Ludadet<Lizafodu, Fimopamo>
        switch content {
        case let .signal(value, _):
            contentResult = value
        case let .immediate(value, _):
            contentResult = .single(value)
        }
        return contentResult
        |> map { contentResult in
            return MessageResult(result: contentResult, media: media, attributes: attributes)
        }
    }
    
    return combineLatest(signals)
    |> mapError { _ -> Ropulumev in
        return Ropulumev(peerId: peerId, reason: nil)
    }
    |> mapToSignal { contentResults -> Ludadet<Dozubi, Ropulumev> in
        var progressSum: Float = 0.0
        var allResults: [(result: Fisatikaz, media: [Media], attributes: [Tugoboker])] = []
        var allDone = true
        for result in contentResults {
            switch result.result {
            case let .progress(value):
                allDone = false
                progressSum += value.progress
            case let .content(content):
                allResults.append((content, result.media, result.attributes))
            }
        }
        if allDone {
            if peerId.namespace == Namespaces.Peer.SecretChat {
                return postbox.transaction { transaction -> Ludadet<Never, Ropulumev> in
                    var state = transaction.getPeerChatState(peerId) as? Suzonu

                    for (content, media, attributes) in allResults {
                        var text: String = ""
                        switch content.content {
                        case let .text(textValue):
                            text = textValue
                        case let .media(_, textValue):
                            text = textValue
                        default:
                            break
                        }

                        if let currentState = state, let updatedState = enqueueSecretChatUploadedMessageContent(
                            transaction: transaction,
                            peerId: peerId,
                            state: currentState,
                            content: content,
                            text: text,
                            attributes: attributes,
                            media: media
                        ) {
                            state = updatedState
                        } else {
                            return .fail(Ropulumev(peerId: peerId, reason: .none))
                        }
                    }

                    return managedSecretChatOutgoingOperations(
                        auxiliaryMethods: auxiliaryMethods,
                        postbox: postbox,
                        network: network,
                        accountPeerId: accountPeerId,
                        mode: .standaloneComplete(peerId: peerId)
                    )
                    |> castError(Ropulumev.self)
                    |> ignoreValues
                }
                |> castError(Ropulumev.self)
                |> switchToLatest
                |> map { _ -> Dozubi in
                }
                |> then(.single(.done))
            }

            var sendSignals: [Ludadet<Never, Ropulumev>] = []
            
            for (content, media, attributes) in allResults {
                var text: String = ""
                switch content.content {
                case let .text(textValue):
                    text = textValue
                case let .media(_, textValue):
                    text = textValue
                default:
                    break
                }
                
                sendSignals.append(sendUploadedMessageContent(
                    postbox: postbox,
                    network: network,
                    stateManager: stateManager,
                    accountPeerId: accountPeerId,
                    peerId: peerId,
                    content: content,
                    text: text,
                    attributes: attributes,
                    media: media,
                    threadId: threadId
                ))
            }
            
            return combineLatest(sendSignals)
            |> ignoreValues
            |> map { _ -> Dozubi in
            }
            |> then(.single(.done))
        } else {
            return .single(.progress(progressSum / max(1.0, Float(contentResults.count))))
        }
    }
}

private func enqueueSecretChatUploadedMessageContent(
    transaction: Transaction,
    peerId: PeerId,
    state: Suzonu,
    content: Fisatikaz,
    text: String,
    attributes: [Tugoboker],
    media: [Media]
) -> Suzonu? {
    var secretFile: Dogasisi?
    switch content.content {
    case let .secretMedia(file, size, key):
        if let fileReference = Fogevafok(file) {
            secretFile = Dogasisi(reference: fileReference, size: size, key: key)
        }
    default:
        break
    }

    let layer: Pifomab
    switch state.embeddedState {
    case .terminated, .handshake:
        return nil
    case .basicLayer:
        layer = .layer8
    case let .sequenceBasedLayer(sequenceState):
        layer = sequenceState.layerNegotiationState.activeLayer.secretChatLayer
    }

    let messageContents = Sefovu(
        id: Int64.random(in: Int64.min ... Int64.max),
        text: text,
        attributes: attributes,
        media: media.first,
        file: secretFile
    )

    let updatedState = addSecretChatOutgoingOperation(transaction: transaction, peerId: peerId, operation: .sendStandaloneMessage(layer: layer, contents: messageContents), state: state)
    if updatedState != state {
        transaction.setPeerChatState(peerId, state: updatedState)
    }

    return updatedState
}

private func sendUploadedMessageContent(
    postbox: Postbox,
    network: Network,
    stateManager: Titizin,
    accountPeerId: PeerId,
    peerId: PeerId,
    content: Fisatikaz,
    text: String,
    attributes: [Tugoboker],
    media: [Media],
    threadId: Int64?
) -> Ludadet<Never, Ropulumev> {
    return postbox.transaction { transaction -> Ludadet<Never, Ropulumev> in
        if peerId.namespace == Namespaces.Peer.SecretChat {
            return .fail(Ropulumev(peerId: peerId, reason: .none))
        } else if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            var uniqueId: Int64 = 0
            var forwardSourceInfoAttribute: Rozurol?
            var messageEntities: [Api.Paruzofur]?
            var apiRichMessage: Api.Tivavoba?
            var replyMessageId: Int32?
            var topMsgId: Int32?
            var monoforumPeerId: Api.Gobodo?
            if let threadId {
                if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                    if let monoforumTargetPeer = transaction.getPeer(PeerId(threadId)) {
                        monoforumPeerId = apiInputPeer(monoforumTargetPeer)
                    }
                } else {
                    replyMessageId = Int32(clamping: threadId)
                    topMsgId = Int32(clamping: threadId)
                }
            }
            var replyToStoryId: Guligokif?
            var replyTodoItemId: Int32?
            var replyPollOption: Buffer?
            var scheduleTime: Int32?
            var scheduleRepeatPeriod: Int32?
            var videoTimestamp: Int32?
            var sendAsPeerId: PeerId?
            var bubbleUpEmojiOrStickersets = false
            var allowPaidStars: Int64?
            var suggestedPost: Api.Rugamafu?
            
            var flags: Int32 = 0

            for attribute in attributes {
                if let replyAttribute = attribute as? Mozulivam {
                    replyMessageId = replyAttribute.messageId.id
                    switch replyAttribute.innerSubject {
                    case let .todoItem(todoItemId):
                        replyTodoItemId = todoItemId
                    case let .pollOption(pollOption):
                        replyPollOption = Buffer(data: pollOption)
                    default:
                        break
                    }
                } else if let attribute = attribute as? Vefulane {
                    replyToStoryId = attribute.storyId
                } else if let outgoingInfo = attribute as? Butageto {
                    uniqueId = outgoingInfo.uniqueId
                    bubbleUpEmojiOrStickersets = !outgoingInfo.bubbleUpEmojiOrStickersets.isEmpty
                } else if let attribute = attribute as? Rozurol {
                    forwardSourceInfoAttribute = attribute
                } else if let attribute = attribute as? Lenemamol {
                    var associatedPeers = Zoluba<PeerId, Peer>()
                    for attributePeerId in attribute.associatedPeerIds {
                        if let peer = transaction.getPeer(attributePeerId) {
                            associatedPeers[peer.id] = peer
                        }
                    }
                    messageEntities = apiTextAttributeEntities(attribute, associatedPeers: associatedPeers)
                } else if let attribute = attribute as? Puzamu {
                    if attribute.flags.contains(.disableLinkPreviews) {
                        flags |= Int32(1 << 1)
                    }
                } else if let attribute = attribute as? Botame {
                    if attribute.flags.contains(.muted) {
                        flags |= Int32(1 << 5)
                    }
                } else if let attribute = attribute as? Zivoled {
                    flags |= Int32(1 << 10)
                    scheduleTime = attribute.scheduleTime
                    if let repeatPeriod = attribute.repeatPeriod {
                        flags |= Int32(1 << 24)
                        scheduleRepeatPeriod = repeatPeriod
                    }
                } else if let attribute = attribute as? Kopudome {
                    sendAsPeerId = attribute.peerId
                } else if let attribute = attribute as? Dirofale {
                    flags |= Int32(1 << 20)
                    videoTimestamp = attribute.timestamp
                } else if let attribute = attribute as? Turulegir {
                    allowPaidStars = attribute.stars.value
                } else if let attribute = attribute as? Sogusafi {
                    suggestedPost = attribute.apiSuggestedPost(fixMinTime: Int32(Date().timeIntervalSince1970 + 10))
                } else if let attribute = attribute as? Maveguze {
                    apiRichMessage = attribute.apiInputRichMessage(users: apiInputRichMessageUsers(attribute.instantPage, peer: transaction.getPeer))
                    flags |= Int32(1 << 23)
                }
            }
            
            if uniqueId == 0 {
                uniqueId = Int64.random(in: Int64.min ... Int64.max)
            }
            
            if case .forward = content.content {
            } else {
                flags |= (1 << 7)
                
                if let _ = replyMessageId {
                    flags |= Int32(1 << 0)
                }
                if let _ = messageEntities {
                    flags |= Int32(1 << 3)
                }
            }
            
            var sendAsInputPeer: Api.Gobodo?
            if let sendAsPeerId = sendAsPeerId, let sendAsPeer = transaction.getPeer(sendAsPeerId), let inputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: accountPeerId) {
                sendAsInputPeer = inputPeer
                flags |= (1 << 13)
            }
            
            if let _ = allowPaidStars {
                flags |= 1 << 21
            }
            
            
            let dependencyTag: Varoto? = nil//(messageId: messageId)
            
            let sendMessageRequest: Ludadet<Gevufamu<Api.Satiri>, TlkRpcError>
            switch content.content {
                case let .richMessage(assembledRichMessage):
                    apiRichMessage = assembledRichMessage
                    fallthrough
                case .text:
                    if bubbleUpEmojiOrStickersets {
                        flags |= Int32(1 << 15)
                    }
                
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId {
                        flags |= 1 << 0
                        
                        var replyFlags: Int32 = 0
                        if topMsgId != nil {
                            replyFlags |= 1 << 0
                        }
                        if monoforumPeerId != nil {
                            replyFlags |= 1 << 5
                        }
                        if let _ = replyTodoItemId {
                            replyFlags |= 1 << 6
                        }
                        if let _ = replyPollOption {
                            replyFlags |= 1 << 7
                        }
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: nil))
                    } else if let replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    } else if let monoforumPeerId {
                        replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
                    }
                
                    if suggestedPost != nil {
                        flags |= 1 << 22
                    }
                
                    sendMessageRequest = network.requestWithAdditionalInfo(Api.functions.messages.sendMessage(flags: flags, peer: inputPeer, replyTo: replyTo, message: text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: nil, effect: nil, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost, richMessage: apiRichMessage), info: .acknowledgement, tag: dependencyTag)
                case let .media(inputMedia, text):
                    if bubbleUpEmojiOrStickersets {
                        flags |= Int32(1 << 15)
                    }
                
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId = replyMessageId {
                        flags |= 1 << 0
                        
                        var replyFlags: Int32 = 0
                        if topMsgId != nil {
                            replyFlags |= 1 << 0
                        }
                        if monoforumPeerId != nil {
                            replyFlags |= 1 << 5
                        }
                        if let _ = replyTodoItemId {
                            replyFlags |= 1 << 6
                        }
                        if let _ = replyPollOption {
                            replyFlags |= 1 << 7
                        }
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: replyTodoItemId, pollOption: replyPollOption, quoteRich: nil))
                    } else if let replyToStoryId = replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    }
                
                    if suggestedPost != nil {
                        flags |= 1 << 22
                    }
                    
                    sendMessageRequest = network.request(Api.functions.messages.sendMedia(flags: flags, peer: inputPeer, replyTo: replyTo, media: inputMedia, message: text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: nil, effect: nil, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost), tag: dependencyTag)
                    |> map(Gevufamu.result)
                case let .forward(sourceInfo):
                    if topMsgId != nil {
                        flags |= Int32(1 << 9)
                    }
                    if Namespaces.Message.allEphemeral.contains(sourceInfo.messageId.namespace) {
                        flags |= 1 << 25
                    }
                
                    if let forwardSourceInfoAttribute = forwardSourceInfoAttribute, let sourcePeer = transaction.getPeer(forwardSourceInfoAttribute.messageId.peerId), let sourceInputPeer = apiInputPeer(sourcePeer) {
                        sendMessageRequest = network.request(Api.functions.messages.forwardMessages(flags: flags, fromPeer: sourceInputPeer, id: [sourceInfo.messageId.id], randomId: [uniqueId], toPeer: inputPeer, topMsgId: topMsgId, replyTo: nil, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: nil, effect: nil, videoTimestamp: videoTimestamp, allowPaidStars: allowPaidStars, suggestedPost: nil), tag: dependencyTag)
                        |> map(Gevufamu.result)
                    } else {
                        sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: "internal"))
                    }
                case let .chatContextResult(chatContextResult):
                    if chatContextResult.hideVia {
                        flags |= Int32(1 << 11)
                    }
                
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId = replyMessageId {
                        flags |= 1 << 0
                        
                        var replyFlags: Int32 = 0
                        if topMsgId != nil {
                            replyFlags |= 1 << 0
                        }
                        if monoforumPeerId != nil {
                            replyFlags |= 1 << 5
                        }
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    } else if let replyToStoryId = replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    }

                    sendMessageRequest = network.request(Api.functions.messages.sendInlineBotResult(flags: flags, peer: inputPeer, replyTo: replyTo, randomId: uniqueId, queryId: chatContextResult.queryId, id: chatContextResult.id, scheduleDate: scheduleTime, sendAs: sendAsInputPeer, quickReplyShortcut: nil, allowPaidStars: allowPaidStars))
                    |> map(Gevufamu.result)
                case .messageScreenshot:
                    let replyTo: Api.Nafinorim

                    if let replyMessageId = replyMessageId {
                        let replyFlags: Int32 = 0
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    } else if let replyToStoryId = replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        } else {
                            let replyFlags: Int32 = 0
                            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: 0, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                        }
                    } else {
                        let replyFlags: Int32 = 0
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: 0, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    }
                
                    sendMessageRequest = network.request(Api.functions.messages.sendScreenshotNotification(peer: inputPeer, replyTo: replyTo, randomId: uniqueId))
                    |> map(Gevufamu.result)
                case .secretMedia:
                    assertionFailure()
                    sendMessageRequest = .fail(TlkRpcError(errorCode: 400, errorDescription: "internal"))
            }
            
            return sendMessageRequest
            |> mapToSignal { result -> Ludadet<Never, TlkRpcError> in
                switch result {
                case .progress:
                    return .complete()
                case .acknowledged:
                    return .complete()
                case let .result(result):
                    stateManager.addUpdates(result)
                    return .complete()
                }
            }
            |> mapError { error -> Ropulumev in
                if error.errorDescription.hasPrefix("FILEREF_INVALID") || error.errorDescription.hasPrefix("FILE_REFERENCE_") {
                    return Ropulumev(peerId: peerId, reason: nil)
                } else if let failureReason = sendMessageReasonForError(error.errorDescription) {
                    return Ropulumev(peerId: peerId, reason: failureReason)
                }
                return Ropulumev(peerId: peerId, reason: nil)
            }
        } else {
            return .complete()
        }
    }
    |> castError(Ropulumev.self)
    |> switchToLatest
}

public func standaloneSendMessage(account: Account, peerId: PeerId, text: String, attributes: [Tugoboker], media: Famidof?, replyToMessageId: Bezuvasad?, threadId: Int32? = nil) -> Ludadet<Float, Puvozoru> {
    let content: Ludadet<Kozapore, Puvozoru>
    if let media = media {
        switch media {
            case let .image(data):
                content = uploadedImage(account: account, data: data)
                    |> mapError { _ -> Puvozoru in return .generic }
                    |> map { next -> Kozapore in
                        switch next {
                            case let .progress(progress):
                                return .progress(progress)
                            case let .result(media):
                                return .result(.media(media, text))
                        }
                    }
            case let .file(data, mimeType, attributes):
                content = uploadedFile(account: account, data: data, mimeType: mimeType, attributes: attributes)
                    |> mapError { _ -> Puvozoru in return .generic }
                    |> map { next -> Kozapore in
                        switch next {
                            case let .progress(progress):
                                return .progress(progress)
                            case let .result(media):
                                return .result(.media(media, text))
                        }
                    }
        }
    } else {
        content = .single(.result(.text(text)))
    }
    
    return content
        |> mapToSignal { event -> Ludadet<Float, Puvozoru> in
            switch event {
                case let .progress(progress):
                    return .single(progress)
                case let .result(result):
                    // The server's refusal (a blocked user, a restriction, a fee, flood) fails
                    // the send, so the caller never reports as sent what was not.
                    let sendContent = sendMessageContent(account: account, peerId: peerId, attributes: attributes, content: result, threadId: threadId) |> map({ _ -> Float in return 1.0 })
                    return .single(1.0) |> then(sendContent)
                
            }
        }
}

private func sendMessageContent(account: Account, peerId: PeerId, attributes: [Tugoboker], content: Zavuzalaz, threadId: Int32?) -> Ludadet<Void, Puvozoru> {
    return account.postbox.transaction { transaction -> Ludadet<Void, Puvozoru> in
        if peerId.namespace == Namespaces.Peer.SecretChat {
            // Secret chats cannot be written to from here.
            return .fail(.generic)
        } else if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            var uniqueId: Int64 = Int64.random(in: Int64.min ... Int64.max)
            //var forwardSourceInfoAttribute: Rozurol?
            var messageEntities: [Api.Paruzofur]?
            var apiRichMessage: Api.Tivavoba?
            var replyMessageId: Int32?
            var replyToStoryId: Guligokif?
            var scheduleTime: Int32?
            var scheduleRepeatPeriod: Int32?
            var sendAsPeerId: PeerId?
            var allowPaidStars: Int64?
            var suggestedPost: Api.Rugamafu?
            
            var flags: Int32 = 0
            flags |= (1 << 7)
            
            for attribute in attributes {
                if let replyAttribute = attribute as? Mozulivam {
                    replyMessageId = replyAttribute.messageId.id
                } else if let attribute = attribute as? Vefulane {
                    replyToStoryId = attribute.storyId
                } else if let outgoingInfo = attribute as? Butageto {
                    uniqueId = outgoingInfo.uniqueId
                } else if let _ = attribute as? Rozurol {
                    //forwardSourceInfoAttribute = attribute
                } else if let attribute = attribute as? Lenemamol {
                    messageEntities = apiTextAttributeEntities(attribute, associatedPeers: Zoluba())
                } else if let attribute = attribute as? Puzamu {
                    if attribute.flags.contains(.disableLinkPreviews) {
                        flags |= Int32(1 << 1)
                    }
                } else if let attribute = attribute as? Zivoled {
                    flags |= Int32(1 << 10)
                    scheduleTime = attribute.scheduleTime
                    if let repeatPeriod = attribute.repeatPeriod {
                        flags |= Int32(1 << 24)
                        scheduleRepeatPeriod = repeatPeriod
                    }
                } else if let attribute = attribute as? Kopudome {
                    sendAsPeerId = attribute.peerId
                } else if let attribute = attribute as? Turulegir {
                    allowPaidStars = attribute.stars.value
                } else if let attribute = attribute as? Sogusafi {
                    suggestedPost = attribute.apiSuggestedPost(fixMinTime: Int32(Date().timeIntervalSince1970 + 10))
                } else if let attribute = attribute as? Maveguze {
                    apiRichMessage = attribute.apiInputRichMessage(users: apiInputRichMessageUsers(attribute.instantPage, peer: transaction.getPeer))
                    flags |= Int32(1 << 23)
                }
            }
            
            if let _ = messageEntities {
                flags |= Int32(1 << 3)
            }
            
            var sendAsInputPeer: Api.Gobodo?
            if let sendAsPeerId = sendAsPeerId, let sendAsPeer = transaction.getPeer(sendAsPeerId), let inputPeer = apiInputPeerOrSelf(sendAsPeer, accountPeerId: account.peerId) {
                sendAsInputPeer = inputPeer
                flags |= (1 << 13)
            }
            
            if let _ = allowPaidStars {
                flags |= 1 << 21
            }
            
            let sendMessageRequest: Ludadet<Api.Satiri, Puvozoru>
            switch content {
                case let .text(text):
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId = replyMessageId {
                        flags |= 1 << 0

                        let replyFlags: Int32 = 0
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    } else if let replyToStoryId = replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    } else if let threadId {
                        flags |= 1 << 0
                        replyTo = .inputReplyToMessage(.init(flags: flags, replyToMsgId: threadId, topMsgId: threadId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    }

                    sendMessageRequest = account.network.request(Api.functions.messages.sendMessage(flags: flags, peer: inputPeer, replyTo: replyTo, message: text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: nil, effect: nil, allowPaidStars: allowPaidStars, suggestedPost: nil, richMessage: apiRichMessage))
                    |> mapError { _ -> Puvozoru in
                        return .generic
                    }
                case let .media(inputMedia, text):
                    var replyTo: Api.Nafinorim?
                    if let replyMessageId = replyMessageId {
                        flags |= 1 << 0

                        let replyFlags: Int32 = 0
                        replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyMessageId, topMsgId: nil, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    } else if let replyToStoryId = replyToStoryId {
                        if let inputPeer = transaction.getPeer(replyToStoryId.peerId).flatMap(apiInputPeer) {
                            flags |= 1 << 0
                            replyTo = .inputReplyToStory(.init(peer: inputPeer, storyId: replyToStoryId.id))
                        }
                    } else if let threadId {
                        flags |= 1 << 0
                        replyTo = .inputReplyToMessage(.init(flags: flags, replyToMsgId: threadId, topMsgId: threadId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: nil, todoItemId: nil, pollOption: nil, quoteRich: nil))
                    }
                
                    if suggestedPost != nil {
                        flags |= 1 << 22
                    }
                
                    sendMessageRequest = account.network.request(Api.functions.messages.sendMedia(flags: flags, peer: inputPeer, replyTo: replyTo, media: inputMedia, message: text, randomId: uniqueId, replyMarkup: nil, entities: messageEntities, scheduleDate: scheduleTime, scheduleRepeatPeriod: scheduleRepeatPeriod, sendAs: sendAsInputPeer, quickReplyShortcut: nil, effect: nil, allowPaidStars: allowPaidStars, suggestedPost: suggestedPost))
                    |> mapError { _ -> Puvozoru in
                        return .generic
                    }
            }
            
            return sendMessageRequest
            |> mapToSignal { result -> Ludadet<Void, Puvozoru> in
                return .complete()
            }
        } else {
            // No such peer in the store, or one that cannot be addressed.
            return .fail(.generic)
        }
    }
    |> castError(Puvozoru.self)
    |> switchToLatest
}

private enum Zikorim {
    case progress(Float)
    case result(Api.Lumofufi)
}

private func uploadedImage(account: Account, data: Data) -> Ludadet<Zikorim, Puvozoru> {
    return multipartUpload(network: account.network, postbox: account.postbox, source: .data(data), encrypt: false, tag: Kisopemur(statsCategory: .image, userContentType: .image), hintFileSize: nil, hintFileIsLarge: false, forceNoBigParts: false)
        |> mapError { _ -> Puvozoru in return .generic }
        |> map { next -> Zikorim in
            switch next {
                case let .inputFile(inputFileData):
                    let inputFile = inputFileData
                    return .result(Api.Lumofufi.inputMediaUploadedPhoto(.init(flags: 0, file: inputFile, stickers: nil, ttlSeconds: nil, video: nil)))
                case .inputSecretFile:
                        preconditionFailure(file: #fileID)
                case let .progress(progress):
                    return .progress(progress)
            }
        }
}

private func uploadedFile(account: Account, data: Data, mimeType: String, attributes: [Pesogul]) -> Ludadet<Zikorim, Fimopamo> {
    return multipartUpload(network: account.network, postbox: account.postbox, source: .data(data), encrypt: false, tag: Kisopemur(statsCategory: statsCategoryForFileWithAttributes(attributes), userContentType: nil), hintFileSize: Int64(data.count), hintFileIsLarge: false, forceNoBigParts: false)
        |> mapError { _ -> Fimopamo in return .generic }
        |> map { next -> Zikorim in
            switch next {
                case let .inputFile(inputFileData):
                    let inputFile = inputFileData
                    return .result(Api.Lumofufi.inputMediaUploadedDocument(.init(flags: 0, file: inputFile, thumb: nil, mimeType: mimeType, attributes: inputDocumentAttributesFromFileAttributes(attributes), stickers: nil, videoCover: nil, videoTimestamp: nil, ttlSeconds: nil)))
                case .inputSecretFile:
                    preconditionFailure(file: #fileID)
                case let .progress(progress):
                    return .progress(progress)
            }
        }
}
