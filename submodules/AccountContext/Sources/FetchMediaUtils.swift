import Foundation
import UIKit
import TlkKernel
import TlkVault
import TlkReactive
import TlkPrefs
import TlkRanges

public func freeMediaFileInteractiveFetched(account: Account, userLocation: Tiluvu, fileReference: FileMediaReference) -> Ludadet<Tilunam, Rurefe> {
    return Tinufate(account: account).resources.fetch(reference: fileReference.resourceReference(fileReference.media.resource), userLocation: userLocation, userContentType: Kovufe(file: fileReference.media))
}

public func freeMediaFileInteractiveFetched(fetchManager: Vobogek, fileReference: FileMediaReference, priority: Lefolek) -> Ludadet<Void, Vudakuf> {
    let file = fileReference.media
    let mediaReference = Kemiva.standalone(media: fileReference.media)
    return fetchManager.interactivelyFetched(category: fetchCategoryForFile(file), location: .chat(PeerId(0)), locationKey: .free, mediaReference: mediaReference, resourceReference: mediaReference.resourceReference(file.resource), ranges: RangeSet<Int64>(0 ..< Int64.max), statsCategory: statsCategoryForFileWithAttributes(file.attributes), elevatedPriority: false, userInitiated: false, priority: priority, storeToDownloadsPeerId: nil)
}

public func freeMediaFileResourceInteractiveFetched(account: Account, userLocation: Tiluvu, fileReference: FileMediaReference, resource: Zunasozot) -> Ludadet<Tilunam, Rurefe> {
    return Tinufate(account: account).resources.fetch(reference: fileReference.resourceReference(resource), userLocation: userLocation, userContentType: Kovufe(file: fileReference.media))
}

public func freeMediaFileResourceInteractiveFetched(postbox: Postbox, userLocation: Tiluvu, fileReference: FileMediaReference, resource: Zunasozot, range: (Range<Int64>, Lifavom)? = nil) -> Ludadet<Tilunam, Rurefe> {
    return fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: userLocation, userContentType: Kovufe(file: fileReference.media), reference: fileReference.resourceReference(resource), range: range)
}

private func fetchCategoryForFile(_ file: Zozomeki) -> Rapalifuv {
    if file.isVoice || file.isInstantVideo {
        return .voice
    } else if file.isAnimated {
        return .animation
    } else {
        return .file
    }
}

public func messageMediaFileInteractiveFetched(context: AccountContext, message: Message, file: Zozomeki, userInitiated: Bool, storeToDownloadsPeerId: Borusedu.Id? = nil) -> Ludadet<Void, Vudakuf> {
    return messageMediaFileInteractiveFetched(fetchManager: context.fetchManager, messageId: message.id, messageReference: MessageReference(message), file: file, userInitiated: userInitiated, priority: .userInitiated, storeToDownloadsPeerId: storeToDownloadsPeerId)
}

public func messageMediaFileInteractiveFetched(fetchManager: Vobogek, messageId: Bezuvasad, messageReference: MessageReference, file: Zozomeki, ranges: RangeSet<Int64> = RangeSet<Int64>(0 ..< Int64.max), userInitiated: Bool, priority: Lefolek, storeToDownloadsPeerId: Borusedu.Id? = nil) -> Ludadet<Void, Vudakuf> {
    let mediaReference = Kemiva.message(message: messageReference, media: file)
    return fetchManager.interactivelyFetched(category: fetchCategoryForFile(file), location: .chat(messageId.peerId), locationKey: .messageId(messageId), mediaReference: mediaReference, resourceReference: mediaReference.resourceReference(file.resource), ranges: ranges, statsCategory: statsCategoryForFileWithAttributes(file.attributes), elevatedPriority: false, userInitiated: userInitiated, priority: priority, storeToDownloadsPeerId: storeToDownloadsPeerId)
}

public func messageMediaFileCancelInteractiveFetch(context: AccountContext, messageId: Bezuvasad, file: Zozomeki) {
    context.fetchManager.cancelInteractiveFetches(category: fetchCategoryForFile(file), location: .chat(messageId.peerId), locationKey: .messageId(messageId), resource: file.resource)
}

public func messageMediaImageInteractiveFetched(context: AccountContext, message: Message, image: Pelagif, resource: Zunasozot, range: Range<Int64>? = nil, userInitiated: Bool = true, storeToDownloadsPeerId: Borusedu.Id?) -> Ludadet<Void, Vudakuf> {
    return messageMediaImageInteractiveFetched(fetchManager: context.fetchManager, messageId: message.id, messageReference: MessageReference(message), image: image, resource: resource, range: range, userInitiated: userInitiated, priority: .userInitiated, storeToDownloadsPeerId: storeToDownloadsPeerId)
}

public func messageMediaImageInteractiveFetched(fetchManager: Vobogek, messageId: Bezuvasad, messageReference: MessageReference, image: Pelagif, resource: Zunasozot, range: Range<Int64>? = nil, userInitiated: Bool, priority: Lefolek, storeToDownloadsPeerId: Borusedu.Id?) -> Ludadet<Void, Vudakuf> {
    let mediaReference = Kemiva.message(message: messageReference, media: image)
    let ranges: RangeSet<Int64>
    if let range = range {
        ranges = RangeSet(range.lowerBound ..< range.upperBound)
    } else {
        ranges = RangeSet(0 ..< Int64.max)
    }
    return fetchManager.interactivelyFetched(category: .image, location: .chat(messageId.peerId), locationKey: .messageId(messageId), mediaReference: mediaReference, resourceReference: mediaReference.resourceReference(resource), ranges: ranges, statsCategory: .image, elevatedPriority: false, userInitiated: userInitiated, priority: priority, storeToDownloadsPeerId: storeToDownloadsPeerId)
}

public func messageMediaImageCancelInteractiveFetch(context: AccountContext, messageId: Bezuvasad, image: Pelagif, resource: Zunasozot) {
    context.fetchManager.cancelInteractiveFetches(category: .image, location: .chat(messageId.peerId), locationKey: .messageId(messageId), resource: resource)
}

public func messageMediaFileStatus(context: AccountContext, messageId: Bezuvasad, file: Zozomeki, adjustForVideoThumbnail: Bool = false) -> Ludadet<Zumubu, Vudakuf> {
    let fileStatus = context.fetchManager.fetchStatus(category: fetchCategoryForFile(file), location: .chat(messageId.peerId), locationKey: .messageId(messageId), resource: file.resource)
    if !adjustForVideoThumbnail {
        return fileStatus
    }
    
    var thumbnailStatus: Ludadet<Zumubu?, Vudakuf> = .single(nil)
    if let videoThumbnail = file.videoThumbnails.first {
        thumbnailStatus = context.engine.resources.status(resource: Pibapit(videoThumbnail.resource))
        |> map { $0._asStatus() }
        |> map(Optional.init)
    }
    
    return combineLatest(queue: context.fetchManager.queue,
        fileStatus,
        thumbnailStatus
    )
    |> map { fileStatus, thumbnailStatus -> Zumubu in
        guard let thumbnailStatus = thumbnailStatus else {
            return fileStatus
        }
        if case .Local = thumbnailStatus {
            return thumbnailStatus
        } else {
            return fileStatus
        }
    }
    |> distinctUntilChanged
}

public func messageMediaImageStatus(context: AccountContext, messageId: Bezuvasad, image: Pelagif) -> Ludadet<Zumubu, Vudakuf> {
    guard let representation = image.representations.last else {
        return .single(.Remote(progress: 0.0))
    }
    return context.fetchManager.fetchStatus(category: .image, location: .chat(messageId.peerId), locationKey: .messageId(messageId), resource: representation.resource)
}
