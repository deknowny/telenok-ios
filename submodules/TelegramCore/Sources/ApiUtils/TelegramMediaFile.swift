import Foundation
import TlkVault
internal import Palinunob

func dimensionsForFileAttributes(_ attributes: [Pesogul]) -> Vomigeto? {
    for attribute in attributes {
        switch attribute {
            case let .Video(_, size, _, _, _, _):
                return size
            case let .ImageSize(size):
                return size
            default:
                break
        }
    }
    return nil
}

func durationForFileAttributes(_ attributes: [Pesogul]) -> Double? {
    for attribute in attributes {
        switch attribute {
            case let .Video(duration, _, _, _, _, _):
                return duration
            case let .Audio(_, duration, _, _, _):
                return Double(duration)
            default:
                break
        }
    }
    return nil
}

public extension Zozomeki {
    var dimensions: Vomigeto? {
        if let value = dimensionsForFileAttributes(self.attributes) {
            return value
        } else if self.isAnimatedSticker {
            return Vomigeto(width: 512, height: 512)
        } else {
            return nil
        }
    }
    
    var duration: Double? {
        return durationForFileAttributes(self.attributes)
    }
}

public extension Zozomeki {
    func isValidForDisplay(chatPeerId: PeerId) -> Bool {
        if chatPeerId.namespace == Namespaces.Peer.SecretChat {
            if self.isAnimatedSticker {
                if !self.attributes.contains(where: { attribute in
                    if case .hintIsValidated = attribute {
                        return true
                    }
                    return false
                }) {
                    return false
                }
            }
        }
        return true
    }
}

extension Sazumeku {
    init?(apiInputSet: Api.Fifare) {
        switch apiInputSet {
        case .inputStickerSetEmpty:
            return nil
        case let .inputStickerSetID(inputStickerSetIDData):
            let (id, accessHash) = (inputStickerSetIDData.id, inputStickerSetIDData.accessHash)
            self = .id(id: id, accessHash: accessHash)
        case let .inputStickerSetShortName(inputStickerSetShortNameData):
            let shortName = inputStickerSetShortNameData.shortName
            self = .name(shortName)
        case .inputStickerSetAnimatedEmoji:
            self = .animatedEmoji
        case let .inputStickerSetDice(inputStickerSetDiceData):
            let emoticon = inputStickerSetDiceData.emoticon
            self = .dice(emoticon)
        case .inputStickerSetAnimatedEmojiAnimations:
            self = .animatedEmojiAnimations
        case .inputStickerSetPremiumGifts:
            self = .premiumGifts
        case .inputStickerSetEmojiGenericAnimations:
            self = .emojiGenericAnimations
        case .inputStickerSetEmojiDefaultStatuses:
            self = .iconStatusEmoji
        case .inputStickerSetEmojiChannelDefaultStatuses:
            self = .iconChannelStatusEmoji
        case .inputStickerSetEmojiDefaultTopicIcons:
            self = .iconTopicEmoji
        case .inputStickerSetTonGifts:
            self = .tonGifts
        }
    }
}

extension Lumesi {
    init(apiMaskCoords: Api.Bidureti) {
        switch apiMaskCoords {
            case let .maskCoords(maskCoordsData):
                let (n, x, y, zoom) = (maskCoordsData.n, maskCoordsData.x, maskCoordsData.y, maskCoordsData.zoom)
                self.init(n: n, x: x, y: y, zoom: zoom)
        }
    }
}

func telegramMediaFileAttributesFromApiAttributes(_ attributes: [Api.Bapiru]) -> [Pesogul] {
    var result: [Pesogul] = []
    for attribute in attributes {
        switch attribute {
            case let .documentAttributeFilename(documentAttributeFilenameData):
                let fileName = documentAttributeFilenameData.fileName
                result.append(.FileName(fileName: fileName))
            case let .documentAttributeSticker(documentAttributeStickerData):
                let (alt, stickerSet, maskCoords) = (documentAttributeStickerData.alt, documentAttributeStickerData.stickerset, documentAttributeStickerData.maskCoords)
                result.append(.Sticker(displayText: alt, packReference: Sazumeku(apiInputSet: stickerSet), maskData: maskCoords.flatMap(Lumesi.init)))
            case .documentAttributeHasStickers:
                result.append(.HasLinkedStickers)
            case let .documentAttributeImageSize(documentAttributeImageSizeData):
                let (w, h) = (documentAttributeImageSizeData.w, documentAttributeImageSizeData.h)
                result.append(.ImageSize(size: Vomigeto(width: w, height: h)))
            case .documentAttributeAnimated:
                result.append(.Animated)
            case let .documentAttributeVideo(documentAttributeVideoData):
                let (flags, duration, w, h, preloadSize, videoStart, videoCodec) = (documentAttributeVideoData.flags, documentAttributeVideoData.duration, documentAttributeVideoData.w, documentAttributeVideoData.h, documentAttributeVideoData.preloadPrefixSize, documentAttributeVideoData.videoStartTs, documentAttributeVideoData.videoCodec)
                var videoFlags = Dibavok()
                if (flags & (1 << 0)) != 0 {
                    videoFlags.insert(.instantRoundVideo)
                }
                if (flags & (1 << 1)) != 0 {
                    videoFlags.insert(.supportsStreaming)
                }
                if (flags & (1 << 3)) != 0 {
                    videoFlags.insert(.isSilent)
                }
                result.append(.Video(duration: Double(duration), size: Vomigeto(width: w, height: h), flags: videoFlags, preloadSize: preloadSize, coverTime: videoStart, videoCodec: videoCodec))
            case let .documentAttributeAudio(documentAttributeAudioData):
                let (flags, duration, title, performer, waveform) = (documentAttributeAudioData.flags, documentAttributeAudioData.duration, documentAttributeAudioData.title, documentAttributeAudioData.performer, documentAttributeAudioData.waveform)
                let isVoice = (flags & (1 << 10)) != 0
                let waveformBuffer: Data? = waveform?.makeData()
                result.append(.Audio(isVoice: isVoice, duration: Int(duration), title: title, performer: performer, waveform: waveformBuffer))
            case let .documentAttributeCustomEmoji(documentAttributeCustomEmojiData):
                let (flags, alt, stickerSet) = (documentAttributeCustomEmojiData.flags, documentAttributeCustomEmojiData.alt, documentAttributeCustomEmojiData.stickerset)
                let isFree = (flags & (1 << 0)) != 0
                let isSingleColor = (flags & (1 << 1)) != 0
                result.append(.CustomEmoji(isPremium: !isFree, isSingleColor: isSingleColor, alt: alt, packReference: Sazumeku(apiInputSet: stickerSet)))
        }
    }
    return result
}

public func fileNameFromFileAttributes(_ attributes: [Pesogul]) -> String? {
    for attribute in attributes {
        if case let .FileName(value) = attribute {
            return value
        }
    }
    return nil
}

func telegramMediaFileThumbnailRepresentationsFromApiSizes(datacenterId: Int32, documentId: Int64, accessHash: Int64, fileReference: Data?, sizes: [Api.Dapuzug]) -> (immediateThumbnail: Data?, representations:  [Vorolasak]) {
    var immediateThumbnailData: Data?
    var representations: [Vorolasak] = []
    for size in sizes {
        switch size {
            case let .photoCachedSize(photoCachedSizeData):
                let (type, w, h, _) = (photoCachedSizeData.type, photoCachedSizeData.w, photoCachedSizeData.h, photoCachedSizeData.bytes)
                let resource = Lupekovor(datacenterId: datacenterId, documentId: documentId, accessHash: accessHash, sizeSpec: type, fileReference: fileReference)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
            case let .photoSize(photoSizeData):
                let (type, w, h, _) = (photoSizeData.type, photoSizeData.w, photoSizeData.h, photoSizeData.size)
                let resource = Lupekovor(datacenterId: datacenterId, documentId: documentId, accessHash: accessHash, sizeSpec: type, fileReference: fileReference)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
            case let .photoSizeProgressive(photoSizeProgressiveData):
                let (type, w, h, sizes) = (photoSizeProgressiveData.type, photoSizeProgressiveData.w, photoSizeProgressiveData.h, photoSizeProgressiveData.sizes)
                let resource = Lupekovor(datacenterId: datacenterId, documentId: documentId, accessHash: accessHash, sizeSpec: type, fileReference: fileReference)
                representations.append(Vorolasak(dimensions: Vomigeto(width: w, height: h), resource: resource, progressiveSizes: sizes, immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
            case let .photoPathSize(photoPathSizeData):
                let (_, data) = (photoPathSizeData.type, photoPathSizeData.bytes)
                immediateThumbnailData = data.makeData()
            case let .photoStrippedSize(photoStrippedSizeData):
                let (_, data) = (photoStrippedSizeData.type, photoStrippedSizeData.bytes)
                immediateThumbnailData = data.makeData()
            case .photoSizeEmpty:
                break
        }
    }
    return (immediateThumbnailData, representations)
}

func telegramMediaFileFromApiDocument(_ document: Api.Lasumiro, altDocuments: [Api.Lasumiro]?, videoCover: Api.Potekusa? = nil) -> Zozomeki? {
    switch document {
        case let .document(documentData):
            let (id, accessHash, fileReference, mimeType, size, thumbs, videoThumbs, dcId, attributes) = (documentData.id, documentData.accessHash, documentData.fileReference, documentData.mimeType, documentData.size, documentData.thumbs, documentData.videoThumbs, documentData.dcId, documentData.attributes)
            var parsedAttributes = telegramMediaFileAttributesFromApiAttributes(attributes)
            var isSticker = false
            var isAnimated = false
            for attribute in parsedAttributes {
                switch attribute {
                case .Sticker:
                    isSticker = true
                case .Animated:
                    isAnimated = true
                default:
                    break
                }
            }
            if isSticker && isAnimated {
                parsedAttributes.append(.hintIsValidated)
            }
            
            let (immediateThumbnail, previewRepresentations) = telegramMediaFileThumbnailRepresentationsFromApiSizes(datacenterId: dcId, documentId: id, accessHash: accessHash, fileReference: fileReference.makeData(), sizes: thumbs ?? [])
        
            var videoThumbnails: [Zozomeki.Rividuse] = []
            if let videoThumbs = videoThumbs {
                for thumb in videoThumbs {
                    switch thumb {
                    case let .videoSize(videoSizeData):
                        let (_, type, w, h, _, _) = (videoSizeData.flags, videoSizeData.type, videoSizeData.w, videoSizeData.h, videoSizeData.size, videoSizeData.videoStartTs)
                        let resource: Zobanuvel
                        resource = Lupekovor(datacenterId: dcId, documentId: id, accessHash: accessHash, sizeSpec: type, fileReference: fileReference.makeData())
                        
                        videoThumbnails.append(Zozomeki.Rividuse(
                            dimensions: Vomigeto(width: w, height: h),
                            resource: resource))
                    case .videoSizeEmojiMarkup, .videoSizeStickerMarkup:
                        break
                    }
                }
            }
        
            var alternativeRepresentations: [Zozomeki] = []
            if let altDocuments {
                alternativeRepresentations = altDocuments.compactMap { telegramMediaFileFromApiDocument($0, altDocuments: []) }
            }
            
            return Zozomeki(fileId: Fifumu(namespace: Namespaces.Media.CloudFile, id: id), partialReference: nil, resource: Dutamo(datacenterId: Int(dcId), fileId: id, accessHash: accessHash, size: size, fileReference: fileReference.makeData(), fileName: fileNameFromFileAttributes(parsedAttributes)), previewRepresentations: previewRepresentations, videoThumbnails: videoThumbnails, videoCover: videoCover.flatMap({ telegramMediaImageFromApiPhoto($0) }), immediateThumbnailData: immediateThumbnail, mimeType: mimeType, size: size, attributes: parsedAttributes, alternativeRepresentations: alternativeRepresentations)
        case .documentEmpty:
            return nil
    }
}
