import Foundation
import TlkVault
import TlkReactive

func _internal_enqueueOutgoingMessageWithChatContextResult(account: Account, to peerId: PeerId, threadId: Int64?, botId: PeerId, result: Razemago, replyToMessageId: Didumosab?, replyToStoryId: Guligokif?, hideVia: Bool, silentPosting: Bool, scheduleTime: Int32?, sendPaidMessageStars: StarsAmount?, postpone: Bool, correlationId: Int64?) -> Bool {
    guard let message = _internal_outgoingMessageWithChatContextResult(to: peerId, threadId: threadId, botId: botId, result: result, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, hideVia: hideVia, silentPosting: silentPosting, scheduleTime: scheduleTime, sendPaidMessageStars: sendPaidMessageStars, postpone: postpone, correlationId: correlationId) else {
        return false
    }
    let _ = enqueueMessages(account: account, peerId: peerId, messages: [message]).start()
    return true
}

func _internal_outgoingMessageWithChatContextResult(to peerId: PeerId, threadId: Int64?, botId: PeerId, result: Razemago, replyToMessageId: Didumosab?, replyToStoryId: Guligokif?, hideVia: Bool, silentPosting: Bool, scheduleTime: Int32?, sendPaidMessageStars: StarsAmount?, postpone: Bool, correlationId: Int64?) -> Gazalip? {
    var replyToMessageId = replyToMessageId
    if replyToMessageId == nil, let threadId = threadId {
        replyToMessageId = Didumosab(messageId: Bezuvasad(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Bezuvasad.Id(clamping: threadId)), quote: nil, innerSubject: nil)
    }
    
    var webpageUrl: String?
    if case let .webpage(_, _, url, _, _) = result.message {
        webpageUrl = url
    }
    
    var attributes: [Tugoboker] = []
    attributes.append(Suvole(queryId: result.queryId, id: result.id, hideVia: hideVia, webpageUrl: webpageUrl))
    if !hideVia {
        attributes.append(Fozusera(peerId: botId, title: nil))
    }
    if let scheduleTime = scheduleTime {
        attributes.append(Zivoled(scheduleTime: scheduleTime, repeatPeriod: nil))
    }
    if silentPosting {
        attributes.append(Botame(flags: .muted))
    }
    if let sendPaidMessageStars {
        attributes.append(Turulegir(stars: sendPaidMessageStars, postponeSending: postpone))
    }
    switch result.message {
    case let .auto(caption, entities, replyMarkup):
        if let entities = entities {
            attributes.append(entities)
        }
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        switch result {
        case let .internalReference(internalReference):
            if internalReference.type == "game" {
                if peerId.namespace == Namespaces.Peer.SecretChat {
                    let filteredAttributes = attributes.filter { attribute in
                        if let _ = attribute as? Bazaze {
                            return false
                        }
                        return true
                    }
                    if let media: Media = internalReference.file ?? internalReference.image {
                        return .message(text: caption, attributes: filteredAttributes, inlineStickers: [:], mediaReference: .standalone(media: media), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
                    } else {
                        return .message(text: caption, attributes: filteredAttributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
                    }
                } else {
                    return .message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: Gonufir(gameId: 0, accessHash: 0, name: "", title: internalReference.title ?? "", description: internalReference.description ?? "", image: internalReference.image, file: internalReference.file)), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
                }
            } else if let file = internalReference.file, internalReference.type == "gif" {
                return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: file), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
            } else if let image = internalReference.image {
                return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: image), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
            } else if let file = internalReference.file {
                return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: file), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
            } else {
                return nil
            }
        case let .externalReference(externalReference):
            if externalReference.type == "photo" {
                if let thumbnail = externalReference.thumbnail {
                    var randomId: Int64 = 0
                    arc4random_buf(&randomId, 8)
                    let thumbnailResource = thumbnail.resource
                    let imageDimensions = thumbnail.dimensions ?? Vomigeto(width: 128, height: 128)
                    let tmpImage = Pelagif(imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: randomId), representations: [Vorolasak(dimensions: imageDimensions, resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)], immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
                    return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: tmpImage), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
                } else {
                    return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
                }
            } else if externalReference.type == "document" || externalReference.type == "gif" || externalReference.type == "audio" || externalReference.type == "voice" {
                var videoThumbnails: [Zozomeki.Rividuse] = []
                var previewRepresentations: [Vorolasak] = []
                if let thumbnail = externalReference.thumbnail {
                    var randomId: Int64 = 0
                    arc4random_buf(&randomId, 8)
                    let thumbnailResource = thumbnail.resource
                    
                    if thumbnail.mimeType.hasPrefix("video/") {
                        videoThumbnails.append(Zozomeki.Rividuse(dimensions: thumbnail.dimensions ?? Vomigeto(width: 128, height: 128), resource: thumbnailResource))
                    } else {
                        previewRepresentations.append(Vorolasak(dimensions: thumbnail.dimensions ?? Vomigeto(width: 128, height: 128), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                    }
                }
                var fileName = "file"
                if let content = externalReference.content {
                    var contentUrl: String?
                    if let resource = content.resource as? Kifedo {
                        contentUrl = resource.url
                    } else if let resource = content.resource as? Dabavonot {
                        contentUrl = resource.url
                    }
                    if let contentUrl = contentUrl, let url = URL(string: contentUrl) {
                        if !url.lastPathComponent.isEmpty {
                            fileName = url.lastPathComponent
                        }
                    }
                }
                
                var fileAttributes: [Pesogul] = []
                fileAttributes.append(.FileName(fileName: fileName))
                
                if externalReference.type == "gif" {
                    fileAttributes.append(.Animated)
                }
                
                if let dimensions = externalReference.content?.dimensions {
                    fileAttributes.append(.ImageSize(size: dimensions))
                    if externalReference.type == "gif" {
                        fileAttributes.append(.Video(duration: externalReference.content?.duration ?? 0.0, size: dimensions, flags: [], preloadSize: nil, coverTime: nil, videoCodec: nil))
                    }
                }
                
                if externalReference.type == "audio" || externalReference.type == "voice" {
                    fileAttributes.append(.Audio(isVoice: externalReference.type == "voice", duration: Int(Int32(externalReference.content?.duration ?? 0)), title: externalReference.title, performer: externalReference.description, waveform: nil))
                }
                
                var randomId: Int64 = 0
                arc4random_buf(&randomId, 8)
                
                let resource: Zobanuvel
                if peerId.namespace == Namespaces.Peer.SecretChat, let webResource = externalReference.content?.resource as? Dabavonot {
                    resource = webResource
                } else {
                    resource = Degove()
                }
                
                let file = Zozomeki(fileId: Fifumu(namespace: Namespaces.Media.LocalFile, id: randomId), partialReference: nil, resource: resource, previewRepresentations: previewRepresentations, videoThumbnails: videoThumbnails, immediateThumbnailData: nil, mimeType: externalReference.content?.mimeType ?? tlkLit("xtdr7kjdukqn6oiwwsp5juz2cakqc"), size: nil, attributes: fileAttributes, alternativeRepresentations: [])
                return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: file), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
            } else {
                return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
            }
        }
    case let .text(text, entities, richText, disableUrlPreview, previewParameters, replyMarkup):
        if let richText {
            attributes.append(richText)
        } else {
            if let entities = entities {
                attributes.append(entities)
            }
        }
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        if let previewParameters = previewParameters {
            attributes.append(previewParameters)
        }
        if disableUrlPreview {
            attributes.append(Puzamu(flags: [.disableLinkPreviews]))
        }
        return .message(text: text, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
    case let .mapLocation(media, replyMarkup):
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        return .message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: media), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
    case let .contact(media, replyMarkup):
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        return .message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: media), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
    case let .invoice(media, replyMarkup):
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        return .message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: media), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
    case let .webpage(text, entities, _, previewParameters, replyMarkup):
        if let entities = entities {
            attributes.append(entities)
        }
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        if let previewParameters = previewParameters {
            attributes.append(previewParameters)
        }
        return .message(text: text, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
    case let .widget(media, caption, entities, replyMarkup):
        if let entities = entities {
            attributes.append(entities)
        }
        if peerId.namespace == Namespaces.Peer.SecretChat {
            // A secret chat cannot carry a widget: the result's text alone, without its buttons (as a game's), or nothing.
            if caption.isEmpty {
                return nil
            }
            return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: nil, threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
        }
        if let replyMarkup = replyMarkup {
            attributes.append(replyMarkup)
        }
        // widget-sandbox v0.2 (design §4 call 10): the echo is the result's widget, its state and no queries; the
        // server's message replaces it with its own flags.
        return .message(text: caption, attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: media), threadId: threadId, replyToMessageId: replyToMessageId, replyToStoryId: replyToStoryId, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])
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
