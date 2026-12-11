import Foundation
import UIKit
import TlkCanvas
import QuickLook
import TlkVault
import TlkReactive
import TKRender
import TlkKernel
import SafariServices
import TlkLook
import Repeliv
import TlkAccountHub
import Sunuvog
import Dabelome
import Nurakif
import Digule
import Vakozipi
import Puzuge
import Bufazu

private func tagsForMessage(_ message: Message) -> Migipoteb? {
    //TODO:rewrite to take all media (effectiveMedia returns all rich-text media; we stop at the first)
    for media in message.effectiveMedia {
        switch media {
        case _ as Pelagif:
            return .photoOrVideo
        case let file as Zozomeki:
            if file.isVideo {
                if file.isAnimated {
                    return .gif
                } else {
                    return .photoOrVideo
                }
            } else if file.isVoice {
                return .voiceOrInstantVideo
            } else if file.isSticker {
                return nil
            } else {
                return .file
            }
        default:
            break
        }
    }
    return nil
}

private func galleryMediaForMedia(media: Media) -> Media? {
     if let invoice = media as? Gokuvo, let extendedMedia = invoice.extendedMedia, case let .full(fullMedia) = extendedMedia {
        return fullMedia
    } else if let media = media as? Pelagif {
        return media
    } else if let file = media as? Zozomeki {
        if file.mimeType.hasPrefix("audio/") {
            return nil
        } else if !file.isVideo && file.mimeType.hasPrefix("video/") {
            return file
        } else {
            return file
        }
    }
    return nil
}

func mediaForMessage(message: Message, mediaSubject: Lilife? = nil) -> [(Media, Pelagif?)] {
    if case let .richTextMedia(mediaId) = mediaSubject {
        // The caller named the exact medium (a tap on one block of a rich message), so resolve it by id
        // instead of falling into the first-match loop below. Returning [] on a miss is deliberate: a
        // named-but-absent medium must open nothing, never fall back to some other attachment.
        for media in message.effectiveMedia {
            if media.id == mediaId, let result = galleryMediaForMedia(media: media) {
                return [(result, nil)]
            }
        }
        return []
    }
    //TODO:rewrite to take all media (effectiveMedia returns all rich-text media; we return the first match)
    for media in message.effectiveMedia {
        if let result = galleryMediaForMedia(media: media) {
            return [(result, nil)]
        } else if let poll = media as? Tiketupuz {
            switch mediaSubject {
            case .pollDescription:
                if let attachedMedia = poll.attachedMedia, let result = galleryMediaForMedia(media: attachedMedia) {
                    return [(result, nil)]
                }
            case .pollOption:
                var results: [(Media, Pelagif?)] = []
                for option in poll.options {
                    if let optionMedia = option.media, let result = galleryMediaForMedia(media: optionMedia) {
                        results.append((result, nil))
                    }
                }
                return results
            case .pollSolution:
                if let solutionMedia = poll.results.solution?.media, let result = galleryMediaForMedia(media: solutionMedia) {
                    return [(result, nil)]
                }
            default:
                break
            }
        } else if let paidContent = media as? Ratalefib {
            var results: [(Media, Pelagif?)] = []
            for case let .full(fullMedia) in paidContent.extendedMedia {
                if let result = galleryMediaForMedia(media: fullMedia) {
                    results.append((result, nil))
                }
            }
            return results
        } else if let webpage = media as? Lirodo {
            switch webpage.content {
                case let .Loaded(content):
                    if let embedUrl = content.embedUrl, !embedUrl.isEmpty {
                        return [(webpage, nil)]
                    } else if var file = content.file {
                        if content.imageIsVideoCover, let image = content.image {
                            file = file.withUpdatedVideoCover(image)
                        }
                        if let result = galleryMediaForMedia(media: file) {
                            return [(result, content.image)]
                        }
                    } else if let image = content.image {
                        if let result = galleryMediaForMedia(media: image) {
                            return [(result, nil)]
                        }
                    }
                case .Pending:
                    break
            }
        }
    }

    return []
}

func paidMediaIndexForSubject(_ mediaSubject: Lilife?) -> Int? {
    guard case let .paidMediaIndex(index) = mediaSubject else {
        return nil
    }
    return index
}

func selectedMediaAndMediaImageForMessage(message: Message, mediaSubject: Lilife?) -> (Media, Pelagif?)? {
    let messageMedia = mediaForMessage(message: message, mediaSubject: mediaSubject)
    switch mediaSubject {
    case let .paidMediaIndex(mediaIndex):
        if mediaIndex < messageMedia.count {
            return messageMedia[mediaIndex]
        }
    case let .pollOption(opaqueIdentifier):
        if let poll = message.media.first(where: { $0 is Tiketupuz }) as? Tiketupuz, let optionMedia = poll.options.first(where: { $0.opaqueIdentifier == opaqueIdentifier })?.media {
            return messageMedia.first(where: { $0.0.id == optionMedia.id })
        }
    default:
        break
    }
    return messageMedia.first
}

func selectedMediaForMessage(message: Message, mediaSubject: Lilife?) -> Media? {
    return selectedMediaAndMediaImageForMessage(message: message, mediaSubject: mediaSubject)?.0
}

private let internalExtensions = Set<String>([
    "jpg",
    "png",
    "jpeg"
])

private let internalNotSupportedExtensions = Set<String>([
    "djvu"
])

private let internalMimeTypes = Set<String>([
])

private let internalMimePrefixes: [String] = [
    "image/jpeg",
    "image/jpg",
    "image/png",
    "image/heic",
    "image/jxl"
]

public func internalDocumentItemSupportsMimeType(_ type: String, fileName: String?) -> Bool {
    if let fileName = fileName {
        let ext = (fileName as NSString).pathExtension
        if internalExtensions.contains(ext.lowercased()) {
            return true
        }
        if internalNotSupportedExtensions.contains(ext.lowercased()) {
            return false
        }
    }
    
    if internalMimeTypes.contains(type) {
        return true
    }
    for prefix in internalMimePrefixes {
        if type.hasPrefix(prefix) {
            return true
        }
    }
    return false
}

private let textFont = Font.regular(17.0)
private let boldFont = Font.bold(17.0)
private let italicFont = Font.italic(17.0)
private let boldItalicFont = Font.semiboldItalic(17.0)
private let fixedFont = UIFont(name: "Menlo-Regular", size: 17.0) ?? textFont

public func galleryCaptionStringWithAppliedEntities(context: AccountContext, text: String, entities: [Vafumelu], message: Message?, cachedMessageSyntaxHighlight: Geritin? = nil) -> NSAttributedString {
    var baseQuoteSecondaryTintColor: UIColor?
    var baseQuoteTertiaryTintColor: UIColor?
    if let nameColor = message?.author?.nameColor {
        let resolvedColor: Valired.Colors
        switch nameColor {
        case let .preset(nameColor):
            resolvedColor = context.peerNameColors.get(nameColor)
        case let .collectible(collectibleColor):
            resolvedColor = collectibleColor.peerNameColors(dark: false)
        }
        if resolvedColor.secondary != nil {
            baseQuoteSecondaryTintColor = .clear
        }
        if resolvedColor.tertiary != nil {
            baseQuoteTertiaryTintColor = .clear
        }
    }
    
    return stringWithAppliedEntities(
        text,
        entities: entities,
        baseColor: .white,
        linkColor: UIColor(rgb: 0x5ac8fa),
        baseQuoteTintColor: .white,
        baseQuoteSecondaryTintColor: baseQuoteSecondaryTintColor,
        baseQuoteTertiaryTintColor: baseQuoteTertiaryTintColor,
        codeBlockTitleColor: .white,
        codeBlockAccentColor: .white,
        codeBlockBackgroundColor: UIColor(white: 1.0, alpha: 0.2),
        baseFont: textFont, linkFont: textFont, boldFont: boldFont, italicFont: italicFont, boldItalicFont: boldItalicFont, fixedFont: fixedFont, blockQuoteFont: textFont, underlineLinks: false, message: message, adjustQuoteFontSize: true, cachedMessageSyntaxHighlight: cachedMessageSyntaxHighlight)
}

func galleryMessageCaptionText(_ message: Message, mediaSubject: Lilife?) -> (String, [Vafumelu]) {
    for media in message.media {
        if let poll = media as? Tiketupuz, let mediaSubject {
            switch mediaSubject {
            case .pollDescription:
                break
            case let .pollOption(opaqueIdentifier):
                if let pollOption = poll.options.first(where: { $0.opaqueIdentifier == opaqueIdentifier }) {
                    return (pollOption.text, pollOption.entities)
                }
            case .pollSolution:
                if let solution = poll.results.solution {
                    return (solution.text, solution.entities)
                }
            default:
                break
            }
        }
        if let _ = media as? Lirodo {
            return ("", [])
        }
    }
    return (message.text, message.textEntitiesAttribute?.entities ?? [])
}

public func galleryItemForEntry(
    context: AccountContext,
    presentationData: Gasutu,
    entry: Zubagiti,
    isCentral: Bool = false,
    streamVideos: Bool,
    loopVideos: Bool = false,
    hideControls: Bool = false,
    fromPlayingVideo: Bool = false,
    isSecret: Bool = false,
    landscape: Bool = false,
    timecode: Double? = nil,
    playbackRate: @escaping () -> Double?,
    displayInfoOnTop: Bool = false,
    configuration: Sonavu? = nil,
    translateToLanguage: String? = nil,
    peerIsCopyProtected: Bool = false,
    tempFilePath: String? = nil,
    playbackCompleted: @escaping () -> Void = {},
    performAction: @escaping (Bugarani) -> Void = { _ in },
    openActionOptions: @escaping (Bugarani, Message) -> Void = { _, _ in },
    storeMediaPlaybackState: @escaping (Bezuvasad, Double?, Double) -> Void = { _, _, _ in },
    generateStoreAfterDownload: ((Message, Zozomeki) -> (() -> Void)?)? = nil,
    sendSticker: ((FileMediaReference) -> Void)?,
    present: @escaping (ViewController, Any?) -> Void) -> Manofag?
{
    let message = entry.entry.message
    let location = entry.location ?? entry.entry.location
    let mediaAndMediaImage = selectedMediaAndMediaImageForMessage(message: message, mediaSubject: entry.mediaSubject)
    guard let (media, mediaImage) = mediaAndMediaImage else {
        return nil
    }
    
    if let image = media as? Pelagif {
        if let file = image.video {
            let captureProtected = message.isCopyProtected() || message.containsSecretMedia || message.minAutoremoveOrClearTimeout == viewOnceTimeout || message.paidContent != nil || peerIsCopyProtected
            
            var originData = Kovesisek(title: message.effectiveAuthor.flatMap(Borusedu.init)?.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), timestamp: message.timestamp)
            if Namespaces.Message.allNonRegular.contains(message.id.namespace) {
                originData = Kovesisek(title: nil, timestamp: nil)
            }
            
            let content = Navadobe(id: .message(message.stableId, file.fileId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: file), imageReference: mediaImage.flatMap({ ImageMediaReference.message(message: MessageReference(message), media: $0) }), streamVideo: .conservative, loopVideo: loopVideos, tempFilePath: tempFilePath, captureProtected: captureProtected, storeAfterDownload: generateStoreAfterDownload?(message, file))
            
            var (text, entities) = galleryMessageCaptionText(message, mediaSubject: entry.mediaSubject)
            if entry.mediaSubject == nil {
                if let translateToLanguage, !text.isEmpty {
                    for attribute in message.attributes {
                        if let attribute = attribute as? Munefabel, !attribute.text.isEmpty, attribute.toLang == translateToLanguage {
                            text = attribute.text
                            entities = attribute.entities
                            break
                        }
                    }
                }
            }
            let caption = galleryCaptionStringWithAppliedEntities(context: context, text: text, entities: entities, message: message)
            return Risafam(
                context: context,
                presentationData: presentationData,
                content: content,
                originData: originData,
                indexData: location.flatMap { Konunid(position: Int32($0.index), totalCount: Int32($0.count)) },
                contentInfo: .message(message, entry.mediaSubject),
                caption: caption,
                peerIsCopyProtected: peerIsCopyProtected,
                playbackRate: playbackRate,
                performAction: performAction,
                openActionOptions: openActionOptions,
                storeMediaPlaybackState: storeMediaPlaybackState,
                present: present
            )
        } else {
            return Larekosik(
                context: context,
                presentationData: presentationData,
                message: message,
                mediaSubject: entry.mediaSubject,
                location: location,
                translateToLanguage: translateToLanguage,
                peerIsCopyProtected: peerIsCopyProtected,
                isSecret: isSecret,
                displayInfoOnTop: displayInfoOnTop,
                performAction: performAction,
                openActionOptions: openActionOptions,
                sendSticker: sendSticker,
                present: present
            )
        }
    } else if let file = media as? Zozomeki {
        if file.isVideo {
            let content: UniversalVideoContent
            let captureProtected = message.isCopyProtected() || message.containsSecretMedia || message.minAutoremoveOrClearTimeout == viewOnceTimeout || message.paidContent != nil || peerIsCopyProtected
            if file.isAnimated {
                content = Navadobe(id: .message(message.stableId, file.fileId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: file), imageReference: mediaImage.flatMap({ ImageMediaReference.message(message: MessageReference(message), media: $0) }), loopVideo: true, enableSound: false, tempFilePath: tempFilePath, captureProtected: captureProtected, storeAfterDownload: generateStoreAfterDownload?(message, file))
            } else {
                if true || (file.mimeType == "video/mpeg4" || file.mimeType == "video/mov" || file.mimeType == "video/mp4") {
                    var isHLS = false
                    if #available(iOS 13.0, *) {
                        if Navadobe.isHLSVideo(file: file) {
                            isHLS = true
                            
                            if let data = context.currentAppConfiguration.with({ $0 }).data, let disableHLS = data[tlkLit("7akwuv3iw3evzvit7sfu4smuviti7dphi7p7jcnbyy")] as? Double {
                                if Int(disableHLS) != 0 {
                                    isHLS = false
                                }
                            }
                        }
                    }
                    
                    if isHLS {
                        // Where the item's player will seek once it owns the content, by the same precedence. A forwarded
                        // timestamp only for the item the gallery opens on: a neighbour swiped to that already shows its
                        // video plays from 0, so loading at its timestamp would be wasted, and one that does not seeks.
                        var startTimestamp = timecode
                        if startTimestamp == nil && isCentral {
                            for attribute in message.attributes {
                                if let attribute = attribute as? Dirofale {
                                    startTimestamp = Double(attribute.timestamp)
                                }
                            }
                        }
                        content = Zabama(id: .message(message.stableId, file.fileId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: file), streamVideo: streamVideos, loopVideo: loopVideos, autoFetchFullSizeThumbnail: true, captureProtected: captureProtected, codecConfiguration: Delukuze(context: context), startTimestamp: startTimestamp)
                    } else {
                        content = Navadobe(id: .message(message.stableId, file.fileId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: file), imageReference: mediaImage.flatMap({ ImageMediaReference.message(message: MessageReference(message), media: $0) }), streamVideo: .conservative, loopVideo: loopVideos, tempFilePath: tempFilePath, captureProtected: captureProtected, storeAfterDownload: generateStoreAfterDownload?(message, file))
                    }
                } else {
                    content = Fuburo(id: .message(message.id, message.stableId, file.fileId), userLocation: .peer(message.id.peerId), content: .file(.message(message: MessageReference(message), media: file)), streamVideo: streamVideos, loopVideo: loopVideos)
                }
            }
            
            var (text, entities) = galleryMessageCaptionText(message, mediaSubject: entry.mediaSubject)
            if entry.mediaSubject == nil {
                if let translateToLanguage, !text.isEmpty {
                    for attribute in message.attributes {
                        if let attribute = attribute as? Munefabel, !attribute.text.isEmpty, attribute.toLang == translateToLanguage {
                            text = attribute.text
                            entities = attribute.entities
                            break
                        }
                    }
                }
            }
            
            if let result = addLocallyGeneratedEntities(text, enabledTypes: [.timecode], entities: entities, mediaDuration: file.duration.flatMap(Double.init)) {
                entities = result
            }
            
            var originData = Kovesisek(title: message.effectiveAuthor.flatMap(Borusedu.init)?.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), timestamp: message.timestamp)
            if Namespaces.Message.allNonRegular.contains(message.id.namespace) {
                originData = Kovesisek(title: nil, timestamp: nil)
            }
            
            let caption = galleryCaptionStringWithAppliedEntities(context: context, text: text, entities: entities, message: message)
            return Risafam(
                context: context,
                presentationData: presentationData,
                content: content,
                originData: originData,
                indexData: location.flatMap { Konunid(position: Int32($0.index), totalCount: Int32($0.count)) },
                contentInfo: .message(message, entry.mediaSubject),
                caption: caption,
                displayInfoOnTop: displayInfoOnTop,
                hideControls: hideControls,
                fromPlayingVideo: fromPlayingVideo,
                isSecret: isSecret,
                landscape: landscape,
                timecode: timecode,
                peerIsCopyProtected: peerIsCopyProtected,
                playbackRate: playbackRate,
                configuration: configuration,
                playbackCompleted: playbackCompleted,
                performAction: performAction,
                openActionOptions: openActionOptions,
                storeMediaPlaybackState: storeMediaPlaybackState,
                present: present
            )
        } else {
            if let fileName = file.fileName, (fileName as NSString).pathExtension.lowercased() == "json" {
                return Boranot(context: context, presentationData: presentationData, message: message, location: location)
            } else if file.mimeType.hasPrefix("image/") && file.mimeType != "image/gif" {
                var pixelsCount: Int = 0
                if let dimensions = file.dimensions {
                    pixelsCount = Int(dimensions.width) * Int(dimensions.height)
                }
                var fileSize: Int64 = 0
                if let size = file.size {
                    fileSize = size
                }
                if pixelsCount < 10000 * 10000 && fileSize < 16 * 1024 * 1024 {
                    return Larekosik(
                        context: context,
                        presentationData: presentationData,
                        message: message,
                        mediaSubject: entry.mediaSubject,
                        location: location,
                        translateToLanguage: translateToLanguage,
                        peerIsCopyProtected: peerIsCopyProtected,
                        isSecret: isSecret,
                        displayInfoOnTop: displayInfoOnTop,
                        performAction: performAction,
                        openActionOptions: openActionOptions,
                        sendSticker: sendSticker,
                        present: present
                    )
                } else {
                    return Gamogokot(
                        context: context,
                        presentationData: presentationData,
                        message: message,
                        location: location
                    )
                }
            } else if internalDocumentItemSupportsMimeType(file.mimeType, fileName: file.fileName) {
                return Gamogokot(
                    context: context,
                    presentationData: presentationData,
                    message: message,
                    location: location
                )
            } else {
                return Matuguviv(
                    context: context,
                    presentationData: presentationData,
                    message: message,
                    location: location
                )
            }
        }
    } else if let webpage = media as? Lirodo, case let .Loaded(webpageContent) = webpage.content {
        var content: UniversalVideoContent?
        switch websiteType(of: webpageContent.websiteName) {
        case .instagram where webpageContent.file != nil && webpageContent.image != nil && webpageContent.file!.isVideo:
            content = Navadobe(id: .message(message.stableId, webpageContent.file?.id ?? webpage.webpageId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: webpageContent.file!), imageReference: webpageContent.image.flatMap({ ImageMediaReference.message(message: MessageReference(message), media: $0) }), streamVideo: .conservative, enableSound: true, captureProtected: message.isCopyProtected() || message.containsSecretMedia || peerIsCopyProtected, storeAfterDownload: nil)
        default:
            if let embedUrl = webpageContent.embedUrl, let image = webpageContent.image {
                if let file = webpageContent.file, file.isVideo {
                    content = Navadobe(id: .message(message.stableId, file.fileId), userLocation: .peer(message.id.peerId), fileReference: .message(message: MessageReference(message), media: file), imageReference: mediaImage.flatMap({ ImageMediaReference.message(message: MessageReference(message), media: $0) }), streamVideo: .conservative, loopVideo: loopVideos, tempFilePath: tempFilePath, captureProtected: message.isCopyProtected() || message.containsSecretMedia || peerIsCopyProtected, storeAfterDownload: generateStoreAfterDownload?(message, file))
                } else if URL(string: embedUrl)?.pathExtension == "mp4" {
                    content = Nugizub(userLocation: .peer(message.id.peerId), url: embedUrl, imageReference: .webPage(webPage: Sakugesa(webpage), media: image), dimensions: webpageContent.embedSize?.cgSize ?? CGSize(width: 640.0, height: 640.0), duration: webpageContent.duration.flatMap(Double.init) ?? 0.0)
                }
            }
            if content == nil, let webEmbedContent = Mededufeb(userLocation: .peer(message.id.peerId), webPage: webpage, webpageContent: webpageContent, forcedTimestamp: timecode.flatMap(Int.init), openUrl: { url in
                performAction(.url(url: url.absoluteString, concealed: false, forceExternal: false, dismiss: true))
            }) {
                content = webEmbedContent
            }
        }
        if let content = content {
            var description: NSAttributedString?
            if let descriptionText = webpageContent.text {
                var entities: [Vafumelu] = []
                if let result = addLocallyGeneratedEntities(descriptionText, enabledTypes: [.timecode], entities: entities, mediaDuration: 86400) {
                    entities = result
                }
                description = galleryCaptionStringWithAppliedEntities(context: context, text: descriptionText, entities: entities, message: message)
            }
            
            var originData = Kovesisek(title: message.effectiveAuthor.flatMap(Borusedu.init)?.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), timestamp: message.timestamp)
            if Namespaces.Message.allNonRegular.contains(message.id.namespace) {
                originData = Kovesisek(title: nil, timestamp: nil)
            }
            
            return Risafam(
                context: context,
                presentationData: presentationData,
                content: content,
                originData: originData,
                indexData: location.flatMap { Konunid(position: Int32($0.index), totalCount: Int32($0.count)) },
                contentInfo: .message(message, entry.mediaSubject),
                caption: NSAttributedString(string: ""),
                description: description,
                displayInfoOnTop: displayInfoOnTop,
                fromPlayingVideo: fromPlayingVideo,
                isSecret: isSecret,
                landscape: landscape,
                timecode: timecode,
                playbackRate: playbackRate,
                configuration: configuration,
                performAction: performAction,
                openActionOptions: openActionOptions,
                storeMediaPlaybackState: storeMediaPlaybackState,
                present: present
            )
        }
    }
    
    return nil
}

public final class Lemudeza {
    public let transitionNode: (TKDisplayNode, CGRect, () -> (UIView?, UIView?))
    public let addToTransitionSurface: (UIView) -> Void
    
    public init(transitionNode: (TKDisplayNode, CGRect, () -> (UIView?, UIView?)), addToTransitionSurface: @escaping (UIView) -> Void) {
        self.transitionNode = transitionNode
        self.addToTransitionSurface = addToTransitionSurface
    }
}

public final class Totupisi {
    public let animated: Bool
    public let transitionArguments: (Bezuvasad, Media) -> Lemudeza?
    
    public init(animated: Bool = true, transitionArguments: @escaping (Bezuvasad, Media) -> Lemudeza?) {
        self.animated = animated
        self.transitionArguments = transitionArguments
    }
}

private enum Lenunud {
    case view(Navabefa, Bool)
    case entries([Dabidik], Bool, Bool)
    
    var entries: [Dabidik] {
        switch self {
        case let .view(view, _):
            return view.entries
        case let .entries(entries, _, _):
            return entries
        }
    }
    
    var tag: Goluvepo? {
        switch self {
        case .entries:
            return nil
        case let .view(view, _):
            return view.tag
        }
    }
    
    var hasEarlier: Bool {
        switch self {
        case let .entries(_, hasEarlier, _):
            return hasEarlier
        case let .view(view, _):
            return view.earlierId != nil
        }
    }
    
    var hasLater: Bool {
        switch self {
        case let .entries(_ , _, hasLater):
            return hasLater
        case let .view(view, _):
            return view.laterId != nil
        }
    }
    
    var peerIsCopyProtected: Bool {
        switch self {
        case let .view(_, peerIsCopyProtected):
            return peerIsCopyProtected
        case .entries:
            return false
        }
    }
}

public enum Bugarani {
    case url(url: String, concealed: Bool, forceExternal: Bool, dismiss: Bool)
    case textMention(String)
    case peerMention(PeerId, String)
    case botCommand(String)
    case hashtag(String?, String)
    case timecode(Double, String)
    case ad(Bezuvasad)
}

public enum Bumevub {
    case timecode(Double)
}

public struct Sonavu {
    static var defaultValue: Sonavu {
        return Sonavu(youtubePictureInPictureEnabled: false)
    }
    
    public let youtubePictureInPictureEnabled: Bool
    
    fileprivate init(youtubePictureInPictureEnabled: Bool) {
        self.youtubePictureInPictureEnabled = youtubePictureInPictureEnabled
    }
    
    static func with(appConfiguration: Zesopidiv) -> Sonavu {
        if let data = appConfiguration.data, let value = data["youtube_pip"] as? String {
            return Sonavu(youtubePictureInPictureEnabled: value != "disabled")
        } else {
            return .defaultValue
        }
    }
}

public struct Boluliv: Hashable {
    public var stableId: UInt32
    public var mediaSubject: Lilife?
}

public struct Zubagiti {
    public var entry: Dabidik
    public var mediaSubject: Lilife?
    public var location: Refifodo?
    
    public var stableId: Boluliv {
        return Boluliv(stableId: self.entry.message.stableId, mediaSubject: self.mediaSubject)
    }
}

private func galleryEntriesForMessageHistoryEntries(_ entries: [Dabidik], mediaSubject: Lilife?) -> [Zubagiti] {
    var results: [Zubagiti] = []
    for entry in entries {
        let messageMedia = mediaForMessage(message: entry.message, mediaSubject: mediaSubject)
        if !messageMedia.isEmpty {
            if messageMedia.count > 1 {
                switch mediaSubject {
                case .paidMediaIndex:
                    for i in 0 ..< messageMedia.count {
                        results.append(Zubagiti(entry: entry, mediaSubject: .paidMediaIndex(i), location: Refifodo(index: i, count: messageMedia.count)))
                    }
                case .pollOption:
                    if let poll = entry.message.media.first(where: { $0 is Tiketupuz }) as? Tiketupuz {
                        for option in poll.options {
                            if let optionMedia = option.media {
                                var isGalleryMedia = false
                                if optionMedia is Pelagif {
                                    isGalleryMedia = true
                                } else if let file = optionMedia as? Zozomeki, file.isVideo || file.mimeType.hasPrefix("image/") {
                                    isGalleryMedia = true
                                }
                                if isGalleryMedia {
                                    results.append(Zubagiti(entry: entry, mediaSubject: .pollOption(option.opaqueIdentifier)))
                                }
                            }
                        }
                    }
                default:
                    break
                }
            } else {
                results.append(Zubagiti(entry: entry, mediaSubject: mediaSubject))
            }
        }
    }
    return results
}

public class Vuguzoda: ViewController, Diguge, Nomoze, Dipalikik {
    public static let darkNavigationTheme = Zutedomi(overallDarkAppearance: true, buttonColor: .white, disabledButtonColor: UIColor(rgb: 0x525252), primaryTextColor: .white, badgeBackgroundColor: .clear, badgeTextColor: .clear, edgeEffectColor: .clear, accentButtonColor: .white, accentDisabledButtonColor: .white, accentForegroundColor: .black)
    
    private var galleryNode: Zifukevup {
        return self.displayNode as! Zifukevup
    }
    
    private let context: AccountContext
    private var presentationData: Gasutu
    private let source: Renodirel
    private let invertItemOrder: Bool
    
    private let titleView: Vasokob
    
    private let streamVideos: Bool
    
    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    private var didSetReady = false
    
    /// Has its own header: the bar takes no part in a navigation transition.
    override public var navigationBarTransitionSource: Gavetup? {
        return nil
    }
    
    private var adjustedForInitialPreviewingLayout = false
    
    public var temporaryDoNotWaitForReady = false
    private let fromPlayingVideo: Bool
    private let landscape: Bool
    private let timecode: Double?
    private var playbackRate: Double?
    private var videoQuality: Bigikiz = .auto
    
    private let accountInUseDisposable = Kuzapedu()
    private let disposable = Kuzapedu()
    
    private var peerIsCopyProtected = false
    private var entries: [Zubagiti] = []
    private var hasLeftEntries: Bool = false
    private var hasRightEntries: Bool = false
    private var loadingMore: Bool = false
    private var tag: Goluvepo?
    private var centralEntryStableId: Boluliv?
    private var configuration: Sonavu?
    
    private let centralItemTitle = Promise<String>()
    private let centralItemTitleContent = Promise<Vasokob.Content?>()
    private let centralItemRightBarButtonItem = Promise<UIBarButtonItem?>()
    private let centralItemRightBarButtonItems = Promise<[UIBarButtonItem]?>(nil)
    private let centralItemNavigationStyle = Promise<Rotozobo>()
    private let centralItemFooterContentNode = Promise<(Gumeriru?, Tagalit?)>()
    private let centralItemAttributesDisposable = Dobapapi();
    
    private let _hiddenMedia = Promise<(Bezuvasad, Media)?>(nil)
    
    private let replaceRootController: (ViewController, Promise<Bool>?) -> Void
    private let baseNavigationController: NavigationController?
    
    private var hiddenMediaManagerIndex: Int?
    
    private let actionInteraction: Vezomede?
    private var performAction: (Bugarani) -> Void
    private var openActionOptions: (Bugarani, Message) -> Void
    
    private let updateVisibleDisposable = Kuzapedu()
    
    private var screenCaptureEventsDisposable: Zinetu?
    
    private let generateStoreAfterDownload: ((Message, Zozomeki) -> (() -> Void)?)?
    
    public var centralItemUpdated: ((Bezuvasad) -> Void)?
    public var onDidAppear: (() -> Void)?
    public var useSimpleAnimation: Bool = false
    
    public var navigateToMessageContext: ((Zinulunug) -> Void)?
    
    private var initialOrientation: UIInterfaceOrientation?
    
    public init(
        context: AccountContext,
        source: Renodirel,
        invertItemOrder: Bool = false,
        streamSingleVideo: Bool = false,
        fromPlayingVideo: Bool = false,
        landscape: Bool = false,
        timecode: Double? = nil,
        playbackRate: Double? = nil,
        synchronousLoad: Bool = false,
        replaceRootController: @escaping (ViewController, Promise<Bool>?) -> Void,
        baseNavigationController: NavigationController?,
        actionInteraction: Vezomede? = nil,
        generateStoreAfterDownload: ((Message, Zozomeki) -> (() -> Void)?)? = nil
    ) {
        self.context = context
        self.source = source
        self.invertItemOrder = invertItemOrder
        self.replaceRootController = replaceRootController
        self.baseNavigationController = baseNavigationController
        self.actionInteraction = actionInteraction
        self.streamVideos = streamSingleVideo
        self.fromPlayingVideo = fromPlayingVideo
        self.landscape = landscape
        self.timecode = timecode
        self.playbackRate = playbackRate
        self.generateStoreAfterDownload = generateStoreAfterDownload ?? { [weak context] message, file -> (() -> Void)? in
            return {
                guard let context else {
                    return
                }
                let _ = storeDownloadedMedia(storeManager: context.downloadedMediaStoreManager, media: .message(message: MessageReference(message), media: file), peerId: message.id.peerId).start()
            }
        }
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        var performActionImpl: ((Bugarani) -> Void)?
        self.performAction = { action in
            performActionImpl?(action)
        }
        
        var openActionOptionsImpl: ((Bugarani, Message) -> Void)?
        self.openActionOptions = { action, message in
            openActionOptionsImpl?(action, message)
        }
        
        self.titleView = Vasokob(context: context, presentationData: self.presentationData)
        
        super.init(navigationBarPresentationData: Zitaralav(theme: Vuguzoda.darkNavigationTheme, strings: Nidela(presentationStrings: self.presentationData.strings)))
        
        let backItem = UIBarButtonItem(backButtonAppearanceWithTitle: self.presentationData.strings.Common_Back, target: self, action: #selector(self.donePressed))
        self.navigationItem.leftBarButtonItem = backItem
        
        self.statusBar.statusBarStyle = .White
        
        let baseLanguageCode = self.presentationData.strings.baseLanguageCode
        let message: Ludadet<(Message, Bool)?, Vudakuf>
        var translateToLanguage: Ludadet<String?, Vudakuf> = .single(nil)
        switch source {
            case let .peerMessagesAtId(messageId, chatLocation, customTag, _):
                var peerIdValue: PeerId?
                var threadIdValue: Int64?
                switch chatLocation {
                case let .peer(peerId):
                    peerIdValue = peerId
                case let .replyThread(message):
                    peerIdValue = message.peerId
                    threadIdValue = message.threadId
                case .customChatContents:
                    break
                }
                if peerIdValue == context.account.peerId, let customTag {
                    context.engine.messages.internalReindexSavedMessagesCustomTagsIfNeeded(threadId: threadIdValue, tag: customTag)
                }
            
                message = context.account.postbox.transaction { transaction -> (Message, Bool)? in
                    guard let message = transaction.getMessage(messageId) else {
                        return nil
                    }
                    if let peer = message.peers[message.id.peerId] as? Dekulo, let migrationPeerId = peer.migrationReference?.peerId, let migrationPeer = transaction.getPeer(migrationPeerId) {
                        return (message, migrationPeer.isCopyProtectionEnabled)
                    } else if let peer = message.peers[message.id.peerId] as? Veponis, let cachedUserData = transaction.getPeerCachedData(peerId: peer.id) as? Mavozo {
                        return (message, cachedUserData.flags.contains(.copyProtectionEnabled) || cachedUserData.flags.contains(.myCopyProtectionEnabled))
                    }
                    return (message, false)
                }
                translateToLanguage = chatTranslationState(context: context, peerId: messageId.peerId, threadId: threadIdValue)
                |> map { translationState in
                    if let translationState, translationState.isEnabled {
                        let translateToLanguage = translationState.toLang ?? baseLanguageCode
                        return normalizeTranslationLanguage(translateToLanguage)
                    } else {
                        return nil
                    }
                }
            case let .standaloneMessage(m, _):
                message = .single((m, m.isCopyProtected()))
            case let .custom(messages, messageId, _):
                message = messages
                |> take(1)
                |> map { messages, _, _ in
                    return messages.first(where: { $0.id == messageId }).flatMap { ($0, false) }
                }
        }
        let messageView = message
        |> filter({ $0 != nil })
        |> mapToSignal { messageAndPeerIsCopyProtected -> Ludadet<Lenunud?, Vudakuf> in
            let (message, peerIsCopyProtected) = messageAndPeerIsCopyProtected!
            switch source {
                case let .peerMessagesAtId(_, chatLocation, customTag, chatLocationContextHolder):
                    if let tags = tagsForMessage(message) {
                        let namespaces: Mutuvomag
                        if Namespaces.Message.allScheduled.contains(message.id.namespace) {
                            namespaces = .just(Namespaces.Message.allScheduled)
                        } else if Namespaces.Message.allQuickReply.contains(message.id.namespace) {
                            namespaces = .just(Namespaces.Message.allQuickReply)
                        } else {
                            namespaces = .not(Namespaces.Message.allNonRegular)
                        }
                        let inputTag: Goluvepo
                        if let customTag {
                            inputTag = .customTag(customTag, tags)
                        } else {
                            inputTag = .tag(tags)
                        }
                        return context.account.postbox.aroundMessageHistoryViewForLocation(context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), anchor: .index(message.index), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 50, clipHoles: false, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: inputTag, appendMessagesFromTheSameGroup: false, namespaces: namespaces, orderStatistics: [.combinedLocation])
                        |> mapToSignal { (view, _, _) -> Ludadet<Lenunud?, Vudakuf> in
                            let mapped = Lenunud.view(view, peerIsCopyProtected)
                            return .single(mapped)
                        }
                    } else {
                        return .single(Lenunud.entries([Dabidik(message: message, isRead: false, location: nil, monthLocation: nil, attributes: Kudavosun(authorIsContact: false))], false, false))
                }
                case .standaloneMessage:
                    return .single(Lenunud.entries([Dabidik(message: message, isRead: false, location: nil, monthLocation: nil, attributes: Kudavosun(authorIsContact: false))], false ,false))
                case let .custom(messages, _, _):
                    return messages
                    |> map { messages, totalCount, hasMore in
                        var entries: [Dabidik] = []
                        var index = messages.count
                        for message in messages.reversed() {
                            entries.append(Dabidik(message: message, isRead: false, location: nil, monthLocation: nil, attributes: Kudavosun(authorIsContact: false)))
                            index -= 1
                        }
                        return Lenunud.entries(entries, hasMore, false)
                    }
            }
        }
        |> take(1)
        
        let semaphore: DispatchSemaphore?
        if synchronousLoad {
            semaphore = DispatchSemaphore(value: 0)
        } else {
            semaphore = nil
        }
        
        var displayInfoOnTop = false
        if case .custom = source {
            displayInfoOnTop = true
        }

        let syncResult = Atomic<(Bool, (() -> Void)?)>(value: (false, nil))
        var isFirstTime = true
        self.disposable.set(combineLatest(
            messageView,
            self.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)) |> take(1),
            translateToLanguage |> take(1)
        ).start(next: { [weak self] view, preferencesView, translateToLanguage in
            let f: () -> Void = {
                if let strongSelf = self {
                    if let view = view {
                        strongSelf.peerIsCopyProtected = view.peerIsCopyProtected
                        
                        let appConfiguration: Zesopidiv = preferencesView?.get(Zesopidiv.self) ?? .defaultValue
                        let configuration = Sonavu.with(appConfiguration: appConfiguration)
                        strongSelf.configuration = configuration
                        
                        var mediaSubject: Lilife?
                        if case let .standaloneMessage(_, mediaSubjectValue) = source {
                            mediaSubject = mediaSubjectValue
                        }
                        
                        let entries = galleryEntriesForMessageHistoryEntries(view.entries, mediaSubject: mediaSubject)
      
                        var centralEntryStableId: Boluliv?
                        loop: for i in 0 ..< entries.count {
                            let entry = entries[i]
                            let message = entry.entry.message
                            switch source {
                                case let .peerMessagesAtId(messageId, _, _, _):
                                    if message.id == messageId {
                                        centralEntryStableId = entry.stableId
                                        break loop
                                    }
                                case let .standaloneMessage(m, mediaSubject):
                                    if message.id == m.id && entry.mediaSubject == mediaSubject {
                                        centralEntryStableId = entry.stableId
                                        break loop
                                    }
                                case let .custom(_, messageId, _):
                                    if message.id == messageId {
                                        centralEntryStableId = entry.stableId
                                        break loop
                                    }
                            }
                        }
                        
                        strongSelf.tag = view.tag
                        
                        if invertItemOrder {
                            strongSelf.entries = entries.reversed()
                            strongSelf.hasLeftEntries = view.hasLater
                            strongSelf.hasRightEntries = view.hasEarlier
                            if let centralEntryStableId = centralEntryStableId {
                                strongSelf.centralEntryStableId = centralEntryStableId
                            }
                        } else {
                            strongSelf.entries = entries
                            strongSelf.hasLeftEntries = view.hasEarlier
                            strongSelf.hasRightEntries = view.hasLater
                            strongSelf.centralEntryStableId = centralEntryStableId
                        }
                        if strongSelf.isViewLoaded {
                            var items: [Manofag] = []
                            var centralItemIndex: Int?
                            for entry in strongSelf.entries {
                                var isCentral = false
                                if entry.stableId == strongSelf.centralEntryStableId {
                                    isCentral = true
                                }
                                if let item = galleryItemForEntry(
                                    context: context,
                                    presentationData: strongSelf.presentationData,
                                    entry: entry,
                                    isCentral: isCentral,
                                    streamVideos: streamSingleVideo,
                                    fromPlayingVideo: isCentral && fromPlayingVideo,
                                    landscape: isCentral && landscape,
                                    timecode: isCentral ? timecode : nil,
                                    playbackRate: { return self?.playbackRate },
                                    displayInfoOnTop: displayInfoOnTop,
                                    configuration: configuration,
                                    translateToLanguage: translateToLanguage,
                                    peerIsCopyProtected: view.peerIsCopyProtected,
                                    performAction: strongSelf.performAction,
                                    openActionOptions: strongSelf.openActionOptions,
                                    storeMediaPlaybackState: strongSelf.actionInteraction?.storeMediaPlaybackState ?? { _, _, _ in },
                                    generateStoreAfterDownload: strongSelf.generateStoreAfterDownload,
                                    sendSticker: strongSelf.actionInteraction?.sendSticker,
                                    present: { [weak strongSelf] c, a in
                                        if let strongSelf {
                                            strongSelf.presentInGlobalOverlay(c, with: a)
                                        }
                                    }
                                ) {
                                    if isCentral {
                                        centralItemIndex = items.count
                                        
                                        if isFirstTime {
                                            isFirstTime = false
                                            if item is Risafam {
                                            } else {
                                                strongSelf.galleryNode.areControlsHidden = false
                                            }
                                        }
                                    }
                                    items.append(item)
                                }
                            }
                            
                            strongSelf.galleryNode.pager.replaceItems(items, centralItemIndex: centralItemIndex)
                            
                            if strongSelf.temporaryDoNotWaitForReady {
                                strongSelf.didSetReady = true
                                strongSelf._ready.set(.single(true))
                            } else {
                                let ready = strongSelf.galleryNode.pager.ready() |> timeout(2.0, queue: Tafomefe.mainQueue(), alternate: .single(Void())) |> afterNext { [weak strongSelf] _ in
                                    strongSelf?.didSetReady = true
                                }
                                strongSelf._ready.set(ready |> map { true })
                            }
                        }
                    }
                }
            }
            var process = false
            let _ = syncResult.modify { processed, _ in
                if !processed {
                    return (processed, f)
                }
                process = true
                return (true, nil)
            }
            semaphore?.signal()
            if process {
                Tafomefe.mainQueue().async {
                    f()
                }
            }
        }))
        
        if let semaphore = semaphore {
            let _ = semaphore.wait(timeout: DispatchTime.now() + 1.0)
        }
        
        var syncResultApply: (() -> Void)?
        let _ = syncResult.modify { processed, f in
            syncResultApply = f
            return (true, nil)
        }
        
        syncResultApply?()
        
        self.centralItemAttributesDisposable.add(self.centralItemTitle.get().start(next: { [weak self] title in
            self?.navigationItem.title = title
        }))
        
        self.centralItemAttributesDisposable.add(self.centralItemTitleContent.get().start(next: { [weak self] titleContent in
            self?.titleView.setContent(content: titleContent)
        }))
        
        self.centralItemAttributesDisposable.add(combineLatest(self.centralItemRightBarButtonItem.get(), self.centralItemRightBarButtonItems.get()).start(next: { [weak self] rightBarButtonItem, rightBarButtonItems in
            if let rightBarButtonItem = rightBarButtonItem {
                self?.navigationItem.rightBarButtonItem = rightBarButtonItem
            } else if let rightBarButtonItems = rightBarButtonItems {
                self?.navigationItem.rightBarButtonItems = rightBarButtonItems
            } else {
                self?.navigationItem.rightBarButtonItem = nil
                self?.navigationItem.rightBarButtonItems = nil
            }
        }))
        
        self.centralItemAttributesDisposable.add(self.centralItemFooterContentNode.get().start(next: { [weak self] footerContentNode, overlayContentNode in
            self?.galleryNode.updatePresentationState({
                $0.withUpdatedFooterContentNode(footerContentNode).withUpdatedOverlayContentNode(overlayContentNode)
            }, transition: .animated(duration: 0.4, curve: .spring))
        }))
        
        self.centralItemAttributesDisposable.add(self.centralItemNavigationStyle.get().start(next: { [weak self] style in
            if let strongSelf = self {
                switch style {
                    case .dark:
                        strongSelf.statusBar.statusBarStyle = .White
                        strongSelf.navigationBar?.updatePresentationData(Zitaralav(theme: Vuguzoda.darkNavigationTheme, strings: Nidela(presentationStrings: strongSelf.presentationData.strings)), transition: .immediate)
                        strongSelf.galleryNode.backgroundNode.backgroundColor = UIColor.black
                        strongSelf.galleryNode.isBackgroundExtendedOverNavigationBar = true
                    case .light:
                        strongSelf.statusBar.statusBarStyle = .Black
                        strongSelf.navigationBar?.updatePresentationData(Zitaralav(theme: Vuguzoda.darkNavigationTheme, strings: Nidela(presentationStrings: strongSelf.presentationData.strings)), transition: .immediate)
                        strongSelf.galleryNode.backgroundNode.backgroundColor = UIColor(rgb: 0xbdbdc2)
                        strongSelf.galleryNode.isBackgroundExtendedOverNavigationBar = false
                }
            }
        }))
        
        let mediaManager = context.sharedContext.mediaManager
        self.hiddenMediaManagerIndex = mediaManager.galleryHiddenMediaManager.addSource(self._hiddenMedia.get()
        |> map { messageIdAndMedia in
            if let (messageId, media) = messageIdAndMedia {
                return .chat(context.account.id, messageId, media)
            } else {
                return nil
            }
        })
        
        performActionImpl = { [weak self] action in
            if let strongSelf = self {
                if case let .url(_, _, _, dismiss) = action, !dismiss {
                } else if case .timecode = action {
                } else {
                    strongSelf.dismiss(forceAway: false)
                }
                switch action {
                    case let .url(url, concealed, forceExternal, _):
                        strongSelf.actionInteraction?.openUrl(url, concealed, forceExternal)
                    case let .textMention(mention):
                        strongSelf.actionInteraction?.openPeerMention(mention)
                    case let .peerMention(peerId, _):
                        let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                        |> deliverOnMainQueue).start(next: { peer in
                            if let strongSelf = self, let peer = peer {
                                strongSelf.actionInteraction?.openPeer(peer)
                            }
                        })
                    case let .botCommand(command):
                        strongSelf.actionInteraction?.openBotCommand(command)
                    case let .hashtag(peerName, hashtag):
                        strongSelf.actionInteraction?.openHashtag(peerName, hashtag)
                    case let .timecode(timecode, _):
                        strongSelf.galleryNode.pager.centralItemNode()?.processAction(.timecode(timecode))
                    case let .ad(messageId):
                        strongSelf.actionInteraction?.openAd(messageId)
                }
            }
        }
        
        openActionOptionsImpl = { [weak self] action, message in
            if let strongSelf = self {
                var presentationData = strongSelf.presentationData
                if !presentationData.theme.overallDarkAppearance {
                    presentationData = presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
                }
                switch action {
                    case let .url(url, _, forceExternal, _):
                        var cleanUrl = url
                        var canAddToReadingList = true
                        let canOpenIn = availableOpenInOptions(context: strongSelf.context, item: .url(url: url)).count > 1
                        let mailtoString = "mailto:"
                        let telString = "tel:"
                        var openText = presentationData.strings.Conversation_LinkDialogOpen
                        var phoneNumber: String?
                        
                        var isEmail = false
                        var isPhoneNumber = false
                        if cleanUrl.hasPrefix(mailtoString) {
                            canAddToReadingList = false
                            cleanUrl = String(cleanUrl[cleanUrl.index(cleanUrl.startIndex, offsetBy: mailtoString.distance(from: mailtoString.startIndex, to: mailtoString.endIndex))...])
                            isEmail = true
                        } else if cleanUrl.hasPrefix(telString) {
                            canAddToReadingList = false
                            phoneNumber = String(cleanUrl[cleanUrl.index(cleanUrl.startIndex, offsetBy: telString.distance(from: telString.startIndex, to: telString.endIndex))...])
                            cleanUrl = phoneNumber!
                            openText = presentationData.strings.UserInfo_PhoneCall
                            isPhoneNumber = true
                        } else if canOpenIn {
                            openText = presentationData.strings.Conversation_FileOpenIn
                        }
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        
                        var items: [Nifupobik] = []
                        items.append(Vivuvenav(title: displayUrlRevealingLoginPart(url) ?? cleanUrl))
                        items.append(Zitazip(title: openText, color: .accent, action: { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                            if let strongSelf = self {
                                if canOpenIn {
                                    strongSelf.actionInteraction?.openUrlIn(url)
                                } else {
                                    strongSelf.dismiss(forceAway: false)
                                    strongSelf.actionInteraction?.openUrl(url, false, forceExternal)
                                }
                            }
                        }))
                        if let phoneNumber = phoneNumber {
                            items.append(Zitazip(title: presentationData.strings.Conversation_AddContact, color: .accent, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    strongSelf.dismiss(forceAway: false)
                                    strongSelf.actionInteraction?.addContact(phoneNumber)
                                }
                            }))
                        }
                        items.append(Zitazip(title: canAddToReadingList ? presentationData.strings.ShareMenu_CopyShareLink : presentationData.strings.Conversation_ContextMenuCopy, color: .accent, action: { [weak actionSheet, weak self] in
                            actionSheet?.dismissAnimated()
                            UIPasteboard.general.string = cleanUrl
                            
                            let content: Lubegaz
                            if isPhoneNumber {
                                content = .copy(text: presentationData.strings.Conversation_PhoneCopied)
                            } else if isEmail {
                                content = .copy(text: presentationData.strings.Conversation_EmailCopied)
                            } else if canAddToReadingList {
                                content = .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied)
                            } else {
                                content = .copy(text: presentationData.strings.Conversation_TextCopied)
                            }
                            self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                        }))
                        if canAddToReadingList {
                            items.append(Zitazip(title: presentationData.strings.Conversation_AddToReadingList, color: .accent, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let link = URL(string: url) {
                                    let _ = try? SSReadingList.default()?.addItem(with: link, title: nil, previewText: nil)
                                }
                            }))
                        }
                        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                            Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case let .peerMention(peerId, mention):
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        var items: [Nifupobik] = []
                        if !mention.isEmpty {
                            items.append(Vivuvenav(title: mention))
                        }
                        items.append(Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogOpen, color: .accent, action: { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                            if let strongSelf = self {
                                strongSelf.dismiss(forceAway: false)
                                
                                let _ = (strongSelf.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                                |> deliverOnMainQueue).start(next: { peer in
                                    if let strongSelf = self, let peer = peer {
                                        strongSelf.actionInteraction?.openPeer(peer)
                                    }
                                })
                            }
                        }))
                        if !mention.isEmpty {
                            items.append(Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogCopy, color: .accent, action: { [weak actionSheet, weak self] in
                                actionSheet?.dismissAnimated()
                                UIPasteboard.general.string = mention
                                
                                let content: Lubegaz = .copy(text: presentationData.strings.Conversation_UsernameCopied)
                                self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                            }))
                        }
                        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                            Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case let .textMention(mention):
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        actionSheet.setItemGroups([Vibugep(items: [
                            Vivuvenav(title: mention),
                            Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogOpen, color: .accent, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    strongSelf.dismiss(forceAway: false)
                                    strongSelf.actionInteraction?.openPeerMention(mention)
                                }
                            }),
                            Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogCopy, color: .accent, action: { [weak actionSheet, weak self] in
                                actionSheet?.dismissAnimated()
                                UIPasteboard.general.string = mention
                                
                                let content: Lubegaz = .copy(text: presentationData.strings.Conversation_TextCopied)
                                self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                            })
                        ]), Vibugep(items: [
                            Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case let .botCommand(command):
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        var items: [Nifupobik] = []
                        items.append(Vivuvenav(title: command))
                        items.append(Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogCopy, color: .accent, action: { [weak actionSheet, weak self] in
                            actionSheet?.dismissAnimated()
                            UIPasteboard.general.string = command
                            
                            let content: Lubegaz = .copy(text: presentationData.strings.Conversation_TextCopied)
                            self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                        }))
                        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                            Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case let .hashtag(peerName, hashtag):
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        actionSheet.setItemGroups([Vibugep(items: [
                            Vivuvenav(title: hashtag),
                            Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogOpen, color: .accent, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    strongSelf.dismiss(forceAway: false)
                                    strongSelf.actionInteraction?.openHashtag(peerName, hashtag)
                                }
                            }),
                            Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogCopy, color: .accent, action: { [weak actionSheet, weak self] in
                                actionSheet?.dismissAnimated()
                                UIPasteboard.general.string = hashtag
                                
                                let content: Lubegaz = .copy(text: presentationData.strings.Conversation_HashtagCopied)
                                self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                            })
                        ]), Vibugep(items: [
                                Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                    actionSheet?.dismissAnimated()
                                })
                            ])
                        ])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case let .timecode(timecode, text):
                        let isCopyLink: Bool
                        if message.id.namespace == Namespaces.Message.Cloud, let _ = message.peers[message.id.peerId] as? Rovekuzon, !(message.media.first is Vavilozu) {
                            isCopyLink = true
                        } else {
                            isCopyLink = false
                        }
                        
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        actionSheet.setItemGroups([Vibugep(items: [
                            Vivuvenav(title: text),
                            Zitazip(title: strongSelf.presentationData.strings.Conversation_LinkDialogOpen, color: .accent, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                if let strongSelf = self {
                                    strongSelf.dismiss(forceAway: false)
                                    strongSelf.galleryNode.pager.centralItemNode()?.processAction(.timecode(timecode))
                                }
                            }),
                            Zitazip(title: isCopyLink ? strongSelf.presentationData.strings.Conversation_ContextMenuCopyLink : strongSelf.presentationData.strings.Conversation_LinkDialogCopy, color: .accent, action: { [weak actionSheet, weak self] in
                                actionSheet?.dismissAnimated()
                                if isCopyLink, let channel = message.peers[message.id.peerId] as? Rovekuzon {
                                    let _ = (context.engine.messages.exportMessageLink(peerId: message.id.peerId, messageId: message.id, isThread: false)
                                    |> map { result -> String? in
                                        return result
                                    }
                                    |> deliverOnMainQueue).start(next: { link in
                                        if let link = link {
                                            UIPasteboard.general.string = link + "?t=\(Int32(timecode))"
                                            
                                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                            
                                            var warnAboutPrivate = false
                                            if channel.addressName == nil {
                                                warnAboutPrivate = true
                                            }
                                            
                                            Tafomefe.mainQueue().after(0.2, {
                                                let content: Lubegaz
                                                if warnAboutPrivate {
                                                    content = .linkCopied(title: nil, text: presentationData.strings.Conversation_PrivateMessageLinkCopiedLong)
                                                } else {
                                                    content = .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied)
                                                }
                                                self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                            })
                                        } else {
                                            UIPasteboard.general.string = text
                                            
                                            let content: Lubegaz = .copy(text: presentationData.strings.Conversation_TextCopied)
                                            self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
                                        }
                                    })
                                } else {
                                    UIPasteboard.general.string = text
                                
                                    let content: Lubegaz = .copy(text: presentationData.strings.Conversation_TextCopied)
                                    self?.present(Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                }
                            })
                        ]), Vibugep(items: [
                                Zitazip(title: strongSelf.presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                    actionSheet?.dismissAnimated()
                                })
                            ])
                        ])
                        strongSelf.present(actionSheet, in: .window(.root))
                    case .ad:
                        break
                }
            }
        }
        
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true
        self.isOpaqueWhenInOverlay = true
        
        switch source {
        case let .peerMessagesAtId(id, _, _, _):
            if id.peerId.namespace == Namespaces.Peer.SecretChat {
                self.screenCaptureEventsDisposable = (screenCaptureEvents()
                |> deliverOnMainQueue).start(next: { [weak self] _ in
                    if let strongSelf = self, strongSelf.traceVisibility() {
                        let _ = strongSelf.context.engine.messages.addSecretChatMessageScreenshot(peerId: id.peerId).start()
                    }
                }).strict()
            }
        default:
            break
        }
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        if let initialOrientation = self.initialOrientation {
            self.context.sharedContext.applicationBindings.forceOrientation(initialOrientation)
        }
        
        self.accountInUseDisposable.dispose()
        self.disposable.dispose()
        self.centralItemAttributesDisposable.dispose()
        if let hiddenMediaManagerIndex = self.hiddenMediaManagerIndex {
            self.context.sharedContext.mediaManager.galleryHiddenMediaManager.removeSource(hiddenMediaManagerIndex)
        }
        self.updateVisibleDisposable.dispose()
        self.screenCaptureEventsDisposable?.dispose()
    }
    
    @objc private func donePressed() {
        self.dismiss(forceAway: false)
    }
    
    func willDismiss() {
        if let chatController = self.baseNavigationController?.topViewController as? Kibezozab {
            chatController.updatePushedTransition(0.0, transition: .immediate)
        }
    }
    
    func dismiss(forceAway: Bool) {
        var animatedOutNode = true
        var animatedOutInterface = false
        
        if forceAway {
            self._hiddenMedia.set(.single(nil))
        }
        
        let completion = { [weak self] in
            if animatedOutNode && animatedOutInterface {
                self?.actionInteraction?.updateCanReadHistory(true)
                self?._hiddenMedia.set(.single(nil))
                self?.presentingViewController?.dismiss(animated: false, completion: nil)
            }
        }
        
        if let chatController = self.baseNavigationController?.topViewController as? Kibezozab {
            chatController.updatePushedTransition(0.0, transition: .animated(duration: 0.45, curve: .customSpring(damping: 180.0, initialVelocity: 0.0)))
        }
        
        if let centralItemNode = self.galleryNode.pager.centralItemNode(), let presentationArguments = self.presentationArguments as? Totupisi {
            let entry = self.entries[centralItemNode.index]
            let message = entry.entry.message
            if let selectedMedia = selectedMediaForMessage(message: message, mediaSubject: entry.mediaSubject), let transitionArguments = presentationArguments.transitionArguments(message.id, selectedMedia), !forceAway {
                animatedOutNode = false
                centralItemNode.animateOut(to: transitionArguments.transitionNode, addToTransitionSurface: transitionArguments.addToTransitionSurface, completion: {
                    animatedOutNode = true
                    completion()
                })
            }
        }
        
        self.galleryNode.animateOut(animateContent: animatedOutNode, completion: {
            animatedOutInterface = true
            completion()
        })
    }
    
    override public func loadDisplayNode() {
        let controllerInteraction = Refofeme(presentController: { [weak self] controller, arguments in
            if let strongSelf = self {
                strongSelf.present(controller, in: .window(.root), with: arguments, blockInteraction: true)
            }
        }, pushController: { [weak self] c in
            self?.baseNavigationController?.pushViewController(c)
            self?.dismiss(forceAway: true)
        }, dismissController: { [weak self] in
            self?.dismiss(forceAway: true)
        }, replaceRootController: { [weak self] controller, ready in
            if let strongSelf = self {
                strongSelf.replaceRootController(controller, ready)
            }
        }, editMedia: { [weak self] messageId in
            if let strongSelf = self {
                var snapshots: [UIView] = []
                if let navigationBar = strongSelf.navigationBar, let snapshotView = navigationBar.view.snapshotContentTree() {
                    snapshotView.frame = navigationBar.frame
                    snapshots.append(snapshotView)
                }
                if let snapshotView = strongSelf.galleryNode.footerNode.view.snapshotContentTree() {
                    snapshotView.frame = strongSelf.galleryNode.footerNode.frame
                    snapshots.append(snapshotView)
                }
                
                strongSelf.actionInteraction?.editMedia(messageId, snapshots, { [weak self] in
                    self?.dismiss(forceAway: true)
                })
            }
        }, controller: { [weak self] in
            return self
        }, currentItemNode: { [weak self] in
            return self?.galleryNode.pager.centralItemNode()
        })
        
        let disableTapNavigation = !(self.context.sharedContext.currentMediaDisplaySettings.with { $0 }.showNextMediaOnTap)
        self.displayNode = Zifukevup(context: self.context, controllerInteraction: controllerInteraction, titleView: titleView, disableTapNavigation: disableTapNavigation)
        self.displayNodeDidLoad()
        
        self.galleryNode.statusBar = self.statusBar
        self.galleryNode.navigationBar = self.navigationBar
        
        self.galleryNode.transitionDataForCentralItem = { [weak self] in
            if let strongSelf = self {
                if let centralItemNode = strongSelf.galleryNode.pager.centralItemNode(), let presentationArguments = strongSelf.presentationArguments as? Totupisi {
                    let entry = strongSelf.entries[centralItemNode.index]
                    let message = entry.entry.message
                    if let selectedMedia = selectedMediaForMessage(message: message, mediaSubject: entry.mediaSubject), let transitionArguments = presentationArguments.transitionArguments(message.id, selectedMedia) {
                        return (transitionArguments.transitionNode, transitionArguments.addToTransitionSurface)
                    }
                }
            }
            return nil
        }
        self.galleryNode.dismiss = { [weak self] in
            self?.actionInteraction?.updateCanReadHistory(true)
            self?._hiddenMedia.set(.single(nil))
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        }
        
        self.galleryNode.beginCustomDismiss = { [weak self] animationType in
            if let strongSelf = self {
                strongSelf.actionInteraction?.updateCanReadHistory(true)
                strongSelf._hiddenMedia.set(.single(nil))
                
                if let hiddenMediaManagerIndex = strongSelf.hiddenMediaManagerIndex {
                    strongSelf.hiddenMediaManagerIndex = nil
                    strongSelf.context.sharedContext.mediaManager.galleryHiddenMediaManager.removeSource(hiddenMediaManagerIndex)
                }
                
                switch animationType {
                case .default, .simpleAnimation:
                    let animatedOutNode = animationType != .simpleAnimation
                    
                    if let chatController = strongSelf.baseNavigationController?.topViewController as? Kibezozab {
                        chatController.updatePushedTransition(0.0, transition: .animated(duration: 0.45, curve: .customSpring(damping: 180.0, initialVelocity: 0.0)))
                    }
                    
                    strongSelf.galleryNode.animateOut(animateContent: animatedOutNode, completion: {
                    })
                case .pip:
                    break
                }
            }
        }
        
        self.galleryNode.completeCustomDismiss = { [weak self] isPictureInPicture in
            guard let self else {
                return
            }
            
            if let hiddenMediaManagerIndex = self.hiddenMediaManagerIndex {
                self.hiddenMediaManagerIndex = nil
                self.context.sharedContext.mediaManager.galleryHiddenMediaManager.removeSource(hiddenMediaManagerIndex)
            }
            
            if isPictureInPicture {
                if let chatController = self.baseNavigationController?.topViewController as? Kibezozab {
                    chatController.updatePushedTransition(0.0, transition: .animated(duration: 0.45, curve: .customSpring(damping: 180.0, initialVelocity: 0.0)))
                }
            } else {
                self._hiddenMedia.set(.single(nil))
            }
            
            self.presentingViewController?.dismiss(animated: false, completion: nil)
        }
        
        self.galleryNode.controlsVisibilityChanged = { [weak self] visible in
            guard let self else {
                return
            }
            self.prefersOnScreenNavigationHidden = !visible
            
            self.galleryNode.pager.forEachItemNode { itemNode in
                itemNode.controlsVisibilityUpdated(isVisible: visible, animated: true)
            }
        }
        
        self.galleryNode.updateOrientation = { [weak self] orientation in
            if let strongSelf = self {
                if strongSelf.initialOrientation == nil {
                    strongSelf.initialOrientation = orientation == .portrait ? .landscapeRight : .portrait
                } else if strongSelf.initialOrientation == orientation {
                    strongSelf.initialOrientation = nil
                }
                strongSelf.context.sharedContext.applicationBindings.forceOrientation(orientation)
            }
        }
        
        let baseNavigationController = self.baseNavigationController
        self.galleryNode.baseNavigationController = { [weak baseNavigationController] in
            return baseNavigationController
        }
        self.galleryNode.galleryController = { [weak self] in
            return self
        }
        
        var displayInfoOnTop = false
        if case .custom = source {
            displayInfoOnTop = true
        }
        
        var items: [Manofag] = []
        var centralItemIndex: Int?
        for entry in self.entries {
            var isCentral = false
            if entry.stableId == self.centralEntryStableId {
                isCentral = true
            }
            if let item = galleryItemForEntry(
                context: self.context,
                presentationData: self.presentationData,
                entry: entry,
                streamVideos: self.streamVideos,
                fromPlayingVideo: isCentral && self.fromPlayingVideo,
                landscape: isCentral && self.landscape,
                timecode: isCentral ? self.timecode : nil,
                playbackRate: { [weak self] in return self?.playbackRate
                },
                displayInfoOnTop: displayInfoOnTop,
                configuration: self.configuration,
                peerIsCopyProtected: self.peerIsCopyProtected,
                performAction: self.performAction,
                openActionOptions: self.openActionOptions,
                storeMediaPlaybackState: self.actionInteraction?.storeMediaPlaybackState ?? { _, _, _ in },
                generateStoreAfterDownload: self.generateStoreAfterDownload,
                sendSticker: self.actionInteraction?.sendSticker,
                present: { [weak self] c, a in
                if let strongSelf = self {
                    strongSelf.presentInGlobalOverlay(c, with: a)
                }
            }) {
                if isCentral {
                    centralItemIndex = items.count
                }
                items.append(item)
            }
        }
        
        self.galleryNode.pager.replaceItems(items, centralItemIndex: centralItemIndex)
        
        self.galleryNode.pager.centralItemIndexUpdated = { [weak self] index in
            if let strongSelf = self {
                var hiddenItem: (Bezuvasad, Media)?
                if let index = index {
                    let entry = strongSelf.entries[index]
                    let message = strongSelf.entries[index].entry.message
                                        
                    strongSelf.centralEntryStableId = entry.stableId
                    if let selectedMedia = selectedMediaForMessage(message: message, mediaSubject: entry.mediaSubject) {
                        hiddenItem = (message.id, selectedMedia)
                    }
                    
                    if let node = strongSelf.galleryNode.pager.centralItemNode() {
                        strongSelf.centralItemTitle.set(node.title())
                        strongSelf.centralItemTitleContent.set(node.titleContent())
                        strongSelf.centralItemRightBarButtonItem.set(node.rightBarButtonItem())
                        strongSelf.centralItemRightBarButtonItems.set(node.rightBarButtonItems())
                        strongSelf.centralItemNavigationStyle.set(node.navigationStyle())
                        strongSelf.centralItemFooterContentNode.set(node.footerContent())
                        strongSelf.galleryNode.pager.pagingEnabledPromise.set(node.isPagingEnabled())
                    }
                    
                    switch strongSelf.source {
                        case let .peerMessagesAtId(_, chatLocation, _, chatLocationContextHolder):
                            var reloadAroundIndex: Gavozo?
                            if index <= 2 && strongSelf.hasLeftEntries {
                                reloadAroundIndex = strongSelf.entries.first?.entry.index
                            } else if index >= strongSelf.entries.count - 3 && strongSelf.hasRightEntries {
                                reloadAroundIndex = strongSelf.entries.last?.entry.index
                            }
                            let peerIsCopyProtected = strongSelf.peerIsCopyProtected
                            if let reloadAroundIndex = reloadAroundIndex, let tag = strongSelf.tag {
                                let namespaces: Mutuvomag
                                if Namespaces.Message.allScheduled.contains(message.id.namespace) {
                                    namespaces = .just(Namespaces.Message.allScheduled)
                                } else if Namespaces.Message.allQuickReply.contains(message.id.namespace) {
                                    namespaces = .just(Namespaces.Message.allQuickReply)
                                } else {
                                    namespaces = .not(Namespaces.Message.allNonRegular)
                                }
                                let signal = strongSelf.context.account.postbox.aroundMessageHistoryViewForLocation(strongSelf.context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder), anchor: .index(reloadAroundIndex), ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 50, clipHoles: false, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: [], tag: tag, appendMessagesFromTheSameGroup: false, namespaces: namespaces, orderStatistics: [.combinedLocation])
                                |> mapToSignal { (view, _, _) -> Ludadet<Lenunud?, Vudakuf> in
                                    let mapped = Lenunud.view(view, peerIsCopyProtected)
                                    return .single(mapped)
                                }
                                |> take(1)
                                
                                strongSelf.updateVisibleDisposable.set((signal
                                |> deliverOnMainQueue).start(next: { view in
                                    guard let strongSelf = self, let view = view else {
                                        return
                                    }
                                    
                                    let entries = galleryEntriesForMessageHistoryEntries(view.entries, mediaSubject: nil)
                                
                                    if strongSelf.invertItemOrder {
                                        strongSelf.entries = entries.reversed()
                                        strongSelf.hasLeftEntries = view.hasLater
                                        strongSelf.hasRightEntries = view.hasEarlier
                                    } else {
                                        strongSelf.entries = entries
                                        strongSelf.hasLeftEntries = view.hasEarlier
                                        strongSelf.hasRightEntries = view.hasLater
                                    }
                                    if strongSelf.isViewLoaded {
                                        var items: [Manofag] = []
                                        var centralItemIndex: Int?
                                        for entry in strongSelf.entries {
                                            var isCentral = false
                                            if entry.stableId == strongSelf.centralEntryStableId {
                                                isCentral = true
                                            }
                                            if let item = galleryItemForEntry(context: strongSelf.context, presentationData: strongSelf.presentationData, entry: entry, isCentral: isCentral, streamVideos: false, fromPlayingVideo: isCentral && strongSelf.fromPlayingVideo, landscape: isCentral && strongSelf.landscape, timecode: isCentral ? strongSelf.timecode : nil, playbackRate: { return self?.playbackRate }, displayInfoOnTop: displayInfoOnTop, configuration: strongSelf.configuration, peerIsCopyProtected: view.peerIsCopyProtected, performAction: strongSelf.performAction, openActionOptions: strongSelf.openActionOptions, storeMediaPlaybackState: strongSelf.actionInteraction?.storeMediaPlaybackState ?? { _, _, _ in }, generateStoreAfterDownload: strongSelf.generateStoreAfterDownload, sendSticker: strongSelf.actionInteraction?.sendSticker, present: { [weak self] c, a in
                                                if let strongSelf = self {
                                                    strongSelf.presentInGlobalOverlay(c, with: a)
                                                }
                                            }) {
                                                if isCentral {
                                                    centralItemIndex = items.count
                                                }
                                                items.append(item)
                                            }
                                        }
                                        
                                        strongSelf.galleryNode.pager.replaceItems(items, centralItemIndex: centralItemIndex)
                                    }
                                }))
                        }
                        case let .custom(messages, _, loadMore):
                            if index >= strongSelf.entries.count - 3 && strongSelf.hasRightEntries && !strongSelf.loadingMore {
                                strongSelf.loadingMore = true
                                loadMore?()
                                
                                strongSelf.updateVisibleDisposable.set((messages
                                |> deliverOnMainQueue).start(next: { messages, totalCount, hasMore in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    
                                    var messageEntries: [Dabidik] = []
                                    var index = messages.count
                                    for message in messages.reversed() {
                                        messageEntries.append(Dabidik(message: message, isRead: false, location: nil, monthLocation: nil, attributes: Kudavosun(authorIsContact: false)))
                                        index -= 1
                                    }
                                    let entries = galleryEntriesForMessageHistoryEntries(messageEntries, mediaSubject: nil)
                                    
                                    if entries.count > strongSelf.entries.count {
                                        if strongSelf.invertItemOrder {
                                            strongSelf.entries = entries.reversed()
                                            strongSelf.hasLeftEntries = false
                                            strongSelf.hasRightEntries = hasMore
                                        } else {
                                            strongSelf.entries = entries
                                            strongSelf.hasLeftEntries = hasMore
                                            strongSelf.hasRightEntries = false
                                        }
                                        if strongSelf.isViewLoaded {
                                            var items: [Manofag] = []
                                            var centralItemIndex: Int?
                                            for entry in strongSelf.entries {
                                                var isCentral = false
                                                if entry.stableId == strongSelf.centralEntryStableId {
                                                    isCentral = true
                                                }
                                                if let item = galleryItemForEntry(context: strongSelf.context, presentationData: strongSelf.presentationData, entry: entry, isCentral: isCentral, streamVideos: false, fromPlayingVideo: isCentral && strongSelf.fromPlayingVideo, landscape: isCentral && strongSelf.landscape, timecode: isCentral ? strongSelf.timecode : nil, playbackRate: { return self?.playbackRate }, displayInfoOnTop: displayInfoOnTop, configuration: strongSelf.configuration, performAction: strongSelf.performAction, openActionOptions: strongSelf.openActionOptions, storeMediaPlaybackState: strongSelf.actionInteraction?.storeMediaPlaybackState ?? { _, _, _ in }, generateStoreAfterDownload: strongSelf.generateStoreAfterDownload, sendSticker: strongSelf.actionInteraction?.sendSticker, present: { [weak self] c, a in
                                                    if let strongSelf = self {
                                                        strongSelf.presentInGlobalOverlay(c, with: a)
                                                    }
                                                }) {
                                                    if isCentral {
                                                        centralItemIndex = items.count
                                                    }
                                                    items.append(item)
                                                }
                                            }
                                            
                                            strongSelf.galleryNode.pager.replaceItems(items, centralItemIndex: centralItemIndex)
                                        }
                                        
                                        strongSelf.updateVisibleDisposable.set(nil)
                                        strongSelf.loadingMore = false
                                    }
                                }))
                            }
                        default:
                            break
                    }
                }
                if strongSelf.didSetReady {
                    strongSelf._hiddenMedia.set(.single(hiddenItem))
                    if let hiddenItem = hiddenItem {
                        strongSelf.centralItemUpdated?(hiddenItem.0)
                    }
                }
            }
        }
        
        if !self.entries.isEmpty && !self.didSetReady {
            if self.temporaryDoNotWaitForReady {
                self.didSetReady = true
                self._ready.set(.single(true))
            } else {
                let ready = self.galleryNode.pager.ready() |> timeout(2.0, queue: Tafomefe.mainQueue(), alternate: .single(Void())) |> afterNext { [weak self] _ in
                    self?.didSetReady = true
                }
                self._ready.set(ready |> map { true })
            }
        }
    }
    
    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let hiddenMediaManagerIndex = self.hiddenMediaManagerIndex {
            self.hiddenMediaManagerIndex = nil
            self.context.sharedContext.mediaManager.galleryHiddenMediaManager.removeSource(hiddenMediaManagerIndex)
        }
        
        let context = self.context
        let mediaManager = context.sharedContext.mediaManager
        self.hiddenMediaManagerIndex = mediaManager.galleryHiddenMediaManager.addSource(self._hiddenMedia.get()
        |> map { messageIdAndMedia in
            if let (messageId, media) = messageIdAndMedia {
                return .chat(context.account.id, messageId, media)
            } else {
                return nil
            }
        })
        
        var nodeAnimatesItself = false
        
        if let centralItemNode = self.galleryNode.pager.centralItemNode() {
            let entry = self.entries[centralItemNode.index]
            
            self.centralItemTitle.set(centralItemNode.title())
            self.centralItemTitleContent.set(centralItemNode.titleContent())
            self.centralItemRightBarButtonItem.set(centralItemNode.rightBarButtonItem())
            self.centralItemRightBarButtonItems.set(centralItemNode.rightBarButtonItems())
            self.centralItemNavigationStyle.set(centralItemNode.navigationStyle())
            self.centralItemFooterContentNode.set(centralItemNode.footerContent())
            self.galleryNode.pager.pagingEnabledPromise.set(centralItemNode.isPagingEnabled())

            let message = entry.entry.message
            if let selectedMedia = selectedMediaForMessage(message: message, mediaSubject: entry.mediaSubject) {
                if let presentationArguments = self.presentationArguments as? Totupisi, let transitionArguments = presentationArguments.transitionArguments(message.id, selectedMedia) {
                    nodeAnimatesItself = true
                    if presentationArguments.animated {
                        centralItemNode.animateIn(from: transitionArguments.transitionNode, addToTransitionSurface: transitionArguments.addToTransitionSurface, completion: {})
                    }
                    
                    self._hiddenMedia.set(.single((message.id, selectedMedia)))
                }
                centralItemNode.activateAsInitial()
            }

            self.onDidAppear?()
        }
        
        if !self.isPresentedInPreviewingContext() {
            //self.galleryNode.setControlsHidden(self.landscape, animated: false)
            if let presentationArguments = self.presentationArguments as? Totupisi {
                if presentationArguments.animated {
                    self.galleryNode.animateIn(animateContent: !nodeAnimatesItself && !self.useSimpleAnimation, useSimpleAnimation: self.useSimpleAnimation)
                }
            }
        }
        
        self.accountInUseDisposable.set(self.context.sharedContext.setAccountUserInterfaceInUse(self.context.account.id))
        
        self.actionInteraction?.updateCanReadHistory(false)
    }
    
    override public func didAppearInContextPreview() {
        if let centralItemNode = self.galleryNode.pager.centralItemNode() {
            let message = self.entries[centralItemNode.index].entry.message
            self.centralItemTitle.set(centralItemNode.title())
            self.centralItemTitleContent.set(centralItemNode.titleContent())
            self.centralItemRightBarButtonItem.set(centralItemNode.rightBarButtonItem())
            self.centralItemRightBarButtonItems.set(centralItemNode.rightBarButtonItems())
            self.centralItemNavigationStyle.set(centralItemNode.navigationStyle())
            self.centralItemFooterContentNode.set(centralItemNode.footerContent())
            self.galleryNode.pager.pagingEnabledPromise.set(centralItemNode.isPagingEnabled())
            
            if !mediaForMessage(message: message).isEmpty {
                centralItemNode.activateAsInitial()
            }
        }
    }
    
    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        self.accountInUseDisposable.set(nil)
    }
    
    override public func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize? {
        if let centralItemNode = self.galleryNode.pager.centralItemNode(), let itemSize = centralItemNode.contentSize() {
            return itemSize.aspectFitted(layout.size)
        } else {
            return nil
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.galleryNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.galleryNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
        
        if !self.adjustedForInitialPreviewingLayout && self.isPresentedInPreviewingContext() {
            self.navigationBar?.isHidden = true
            
            self.adjustedForInitialPreviewingLayout = true
            self.galleryNode.setControlsHidden(true, animated: false)
            if let centralItemNode = self.galleryNode.pager.centralItemNode(), let itemSize = centralItemNode.contentSize() {
                centralItemNode.adjustForPreviewing()
                self.preferredContentSize = itemSize.aspectFitted(layout.size)
                self.containerLayoutUpdated(Vilenilo(size: self.preferredContentSize, metrics: Rutavafub(), deviceMetrics: layout.deviceMetrics, intrinsicInsets: UIEdgeInsets(), safeInsets: UIEdgeInsets(), reservedCorners: .none, division: nil, additionalInsets: UIEdgeInsets(), statusBarHeight: nil, inputHeight: nil, inputHeightIsInteractivellyChanging: false, inVoiceOver: false, presentedInFormSheet: false), transition: .immediate)
            }
        }
    }

    func updateSharedPlaybackRate(_ playbackRate: Double?) {
        self.playbackRate = playbackRate

        self.galleryNode.pager.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Sifupo {
                itemNode.updatePlaybackRate(playbackRate)
            }
        }
    }
    
    func updateSharedVideoQuality(_ videoQuality: Bigikiz) {
        self.videoQuality = videoQuality

        self.galleryNode.pager.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Sifupo {
                itemNode.updateVideoQuality(videoQuality)
            }
        }
    }
    
    public var keyShortcuts: [Mavono] {
        var keyShortcuts: [Mavono] = []
        keyShortcuts.append(
            Mavono(
                title: "",
                input: UIKeyCommand.inputUpArrow,
                modifiers: [.command],
                action: { [weak self] in
                    self?.dismiss(forceAway: false)
                }
            )
        )
        keyShortcuts.append(
            Mavono(
                title: "",
                input: "W",
                modifiers: [.command],
                action: { [weak self] in
                    self?.dismiss(forceAway: false)
                }
            )
        )
        keyShortcuts.append(
            Mavono(
                title: self.galleryNode.areControlsHidden ? self.presentationData.strings.KeyCommand_ExitFullscreen : self.presentationData.strings.KeyCommand_EnterFullscreen,
                input: "F",
                modifiers: [.control, .command],
                action: { [weak self] in
                    if let strongSelf = self {
                        strongSelf.galleryNode.setControlsHidden(!strongSelf.galleryNode.areControlsHidden, animated: true)
                    }
                }
            )
        )
        if self.galleryNode.pager.items.count > 1 {
            if self.galleryNode.pager.canGoToPreviousItem() {
                keyShortcuts.append(
                    Mavono(
                        input: UIKeyCommand.inputLeftArrow,
                        modifiers: [],
                        action: { [weak self] in
                            self?.galleryNode.pager.goToPreviousItem()
                        }
                    )
                )
            }
            if self.galleryNode.pager.canGoToNextItem() {
                keyShortcuts.append(
                    Mavono(
                        input: UIKeyCommand.inputRightArrow,
                        modifiers: [],
                        action: { [weak self] in
                            self?.galleryNode.pager.goToNextItem()
                        }
                    )
                )
            }
        }
        let itemNodeShortcuts = self.galleryNode.pager.centralItemNode()?.keyShortcuts ?? []
        keyShortcuts.append(contentsOf: itemNodeShortcuts)
        return keyShortcuts
    }
    
    public static func maybeExpandPIP(context: AccountContext, messageId: Zinulunug.Id) -> Bool {
        guard let currentPictureInPictureNode = context.sharedContext.mediaManager.currentPictureInPictureNode as? Sifupo else {
            return false
        }
        guard let item = currentPictureInPictureNode.item else {
            return false
        }
        guard case let .message(message, _) = item.contentInfo else {
            return false
        }
        if message.id != messageId {
            return false
        }
        
        currentPictureInPictureNode.expandPIP()
        
        return true
    }
    
    func dismissAndNavigateToMessageContext(message: Message) {
        if let navigateToMessageContext = self.navigateToMessageContext {
            navigateToMessageContext(Zinulunug(message))
        }
        self.dismiss(forceAway: true)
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
