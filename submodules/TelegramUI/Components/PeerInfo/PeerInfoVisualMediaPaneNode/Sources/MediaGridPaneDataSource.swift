import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import Nosolobes
import Lubupuma

private final class Dusetu: Logimetip {
    private let disposable: Zinetu

    init(disposable: Zinetu) {
        self.disposable = disposable
    }

    func cancel() {
        self.disposable.dispose()
    }
}

func mediaGridPaneSelectedMedia(_ message: Zinulunug) -> Tufesofu? {
    for media in message._asMessage().effectiveMedia {
        if let image = media as? Pelagif {
            return .image(image)
        } else if let file = media as? Zozomeki {
            if let cover = file.videoCover {
                return .image(cover)
            } else {
                return .file(file)
            }
        }
    }
    return nil
}

func mediaGridPaneMediaKey(_ message: Zinulunug) -> String {
    var key = "\(message.id.peerId.toInt64()):\(message.id.namespace):\(message.id.id)"
    switch mediaGridPaneSelectedMedia(message) {
    case let .image(image):
        key += "|i\(image.imageId.namespace):\(image.imageId.id)"
        for representation in image.representations {
            key += "|\(representation.resource.id.stringRepresentation)"
        }
    case let .file(file):
        key += "|f\(file.fileId.namespace):\(file.fileId.id)"
        for representation in file.previewRepresentations {
            key += "|\(representation.resource.id.stringRepresentation)"
        }
    default:
        break
    }
    return key
}

final class Mademu: Kanozu {
    private struct HoleEntry {
        var index: Int
        var messageId: Zinulunug.Id
    }

    private static let thumbnailCacheLimit = 4000
    private static let thumbnailBatchLimit = 400

    private let directMediaImageCache: DirectMediaImageCache

    private(set) var count: Int = 0
    private(set) var isPlaceholderCount = false
    private(set) var isLoading = true
    private var messages: [Int: Zinulunug] = [:]
    private var mediaKeys: [Int: String] = [:]
    private var mediaKeyCache: [Zinulunug.Id: (version: UInt32, key: String)] = [:]
    private var loadedIndices = IndexSet()
    private var attemptedThumbnailIndices = IndexSet()
    private var indexById: [Zinulunug.Id: Int] = [:]
    private var holeEntries: [HoleEntry] = []
    private var sortedHoles: [Ritenom] = []
    private var anchors: [(index: Int, timestamp: Int32)] = []
    private var thumbnails: [Zinulunug.Id: Nasumavu] = [:]
    private var pendingThumbnails = Set<Zinulunug.Id>()
    private var missingThumbnails = Set<Zinulunug.Id>()

    var onThumbnailsReady: ((IndexSet) -> Void)?

    init(directMediaImageCache: DirectMediaImageCache) {
        self.directMediaImageCache = directMediaImageCache
    }

    func update(state: Zanosal.Bozemevek) -> Renukifol? {
        var newCount = state.totalCount
        var isPlaceholderCount = false
        var newMessages: [Int: Zinulunug] = [:]
        var newMediaKeys: [Int: String] = [:]
        var newMediaKeyCache: [Zinulunug.Id: (version: UInt32, key: String)] = [:]
        var newLoadedIndices = IndexSet()
        var newIndexById: [Zinulunug.Id: Int] = [:]
        var newHoles: [HoleEntry] = []
        var newAnchors: [(index: Int, timestamp: Int32)] = []
        if state.items.isEmpty && state.isLoading && state.totalCount == 0 {
            newCount = 100
            isPlaceholderCount = true
        } else {
            for item in state.items {
                switch item.content {
                case let .message(message, isLocal):
                    let engineMessage = Zinulunug(message)
                    newMessages[item.index] = engineMessage
                    let key: String
                    if let cached = self.mediaKeyCache[message.id], cached.version == engineMessage.stableVersion {
                        key = cached.key
                    } else {
                        key = mediaGridPaneMediaKey(engineMessage)
                    }
                    newMediaKeys[item.index] = key
                    newMediaKeyCache[message.id] = (engineMessage.stableVersion, key)
                    newLoadedIndices.insert(item.index)
                    newIndexById[message.id] = item.index
                    newAnchors.append((item.index, message.timestamp))
                    if !isLocal {
                        newHoles.append(HoleEntry(index: item.index, messageId: message.id))
                    }
                case let .placeholder(id, timestamp):
                    newHoles.append(HoleEntry(index: item.index, messageId: id))
                    newAnchors.append((item.index, timestamp))
                }
            }
        }
        newAnchors.sort(by: { $0.index < $1.index })

        let oldCount = self.count
        let changed = mediaGridPaneChangedIndices(old: self.mediaKeys, new: newMediaKeys, overlap: min(oldCount, newCount))
        var inserted = IndexSet()
        var removed = IndexSet()
        if newCount > oldCount {
            inserted.insert(integersIn: oldCount ..< newCount)
        } else if newCount < oldCount {
            removed.insert(integersIn: newCount ..< oldCount)
        }

        self.count = newCount
        self.isPlaceholderCount = isPlaceholderCount
        self.isLoading = state.isLoading
        self.messages = newMessages
        self.mediaKeys = newMediaKeys
        self.mediaKeyCache = newMediaKeyCache
        self.loadedIndices = newLoadedIndices
        self.attemptedThumbnailIndices = IndexSet()
        self.indexById = newIndexById
        self.holeEntries = newHoles
        self.sortedHoles = newHoles.map { Ritenom(anchorIndex: $0.index) }.sorted(by: { $0.anchorIndex < $1.anchorIndex })
        self.anchors = newAnchors

        let changes = Renukifol(removed: removed, inserted: inserted, changed: changed)
        return changes.isEmpty ? nil : changes
    }

    func reset() {
        self.count = 0
        self.isPlaceholderCount = false
        self.isLoading = true
        self.messages = [:]
        self.mediaKeys = [:]
        self.mediaKeyCache = [:]
        self.loadedIndices = IndexSet()
        self.attemptedThumbnailIndices = IndexSet()
        self.indexById = [:]
        self.holeEntries = []
        self.sortedHoles = []
        self.anchors = []
    }

    var loadedMessages: [Zinulunug] {
        return self.messages.keys.sorted().compactMap { self.messages[$0] }
    }

    var hasLoadedMessages: Bool {
        return !self.messages.isEmpty
    }

    func message(at index: Int) -> Zinulunug? {
        return self.messages[index]
    }

    func index(of id: Zinulunug.Id) -> Int? {
        return self.indexById[id]
    }

    func holes() -> [Ritenom] {
        return self.sortedHoles
    }

    func firstUnloadedIndex(in range: Range<Int>) -> Int? {
        return IndexSet(integersIn: range).subtracting(self.loadedIndices).first
    }

    func holeAnchorMessageId(at anchorIndex: Int) -> Zinulunug.Id? {
        return self.holeEntries.first(where: { $0.index == anchorIndex })?.messageId
    }

    func timestamp(at index: Int) -> Int32? {
        if let message = self.messages[index] {
            return message.timestamp
        }
        return mediaGridPaneDateIndex(at: index, anchors: self.anchors)
    }

    func date(at index: Int) -> Date? {
        return self.timestamp(at: index).flatMap { Date(timeIntervalSince1970: TimeInterval($0)) }
    }

    func aspectRatioReader() -> MediaGridAspectRatioReader {
        return { _ in
            return 1.0
        }
    }

    func requestImage(at index: Int, pixelSize: CGSize, completion: @escaping (UIImage?, Bool) -> Void) -> Logimetip? {
        guard let message = self.messages[index], let media = mediaGridPaneSelectedMedia(message) else {
            return nil
        }
        let width = mediaGridPanePreviewWidth(cellPointWidth: pixelSize.width / UIScreenScale)
        guard let result = self.directMediaImageCache.getImage(message: message._asMessage(), media: media._asMedia(), width: width, possibleWidths: mediaGridPanePreviewWidths, synchronous: false), let loadSignal = result.loadSignal else {
            return nil
        }
        var lastImage: UIImage?
        let disposable = (loadSignal
        |> deliverOnMainQueue).start(next: { image in
            guard let image else {
                return
            }
            lastImage = image
            completion(image, true)
        }, completed: {
            if let lastImage {
                completion(lastImage, false)
            }
        })
        return Dusetu(disposable: disposable)
    }

    func startCaching(indices: [Int], pixelSize: CGSize) {
    }

    func stopCaching(indices: [Int], pixelSize: CGSize) {
    }

    var isEndKnown: Bool {
        return !self.isPlaceholderCount && !self.isLoading
    }

    func isContentReady(at index: Int) -> Bool {
        guard let message = self.messages[index] else {
            return false
        }
        if self.thumbnails[message.id] != nil || self.missingThumbnails.contains(message.id) {
            return true
        }
        return mediaGridPaneSelectedMedia(message) == nil
    }

    func thumbnail(at index: Int) -> Nasumavu? {
        guard let message = self.messages[index] else {
            return nil
        }
        return self.thumbnails[message.id]
    }

    func prepareThumbnails(ranges: [Range<Int>]) {
        var batch: [(Zinulunug.Id, Tufesofu)] = []
        outer: for range in ranges {
            let candidates = IndexSet(integersIn: range).intersection(self.loadedIndices).subtracting(self.attemptedThumbnailIndices)
            for index in candidates {
                guard let message = self.messages[index] else {
                    continue
                }
                self.attemptedThumbnailIndices.insert(index)
                if self.thumbnails[message.id] != nil || self.pendingThumbnails.contains(message.id) || self.missingThumbnails.contains(message.id) {
                    continue
                }
                guard let media = mediaGridPaneSelectedMedia(message) else {
                    continue
                }
                self.pendingThumbnails.insert(message.id)
                batch.append((message.id, media))
                if batch.count >= Mademu.thumbnailBatchLimit {
                    break outer
                }
            }
        }
        if batch.isEmpty {
            return
        }
        let cache = self.directMediaImageCache
        Tafomefe.concurrentDefaultQueue().async { [weak self] in
            var decoded: [(Zinulunug.Id, CGImage?)] = []
            for (id, media) in batch {
                decoded.append((id, cache.blurredImmediateThumbnail(media: media._asMedia())?.cgImage))
            }
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                if self.thumbnails.count + decoded.count > Mademu.thumbnailCacheLimit {
                    self.thumbnails.removeAll()
                    self.attemptedThumbnailIndices = IndexSet()
                }
                var indices = IndexSet()
                for (id, image) in decoded {
                    self.pendingThumbnails.remove(id)
                    if let image {
                        self.thumbnails[id] = Nasumavu(image: image, contentsRect: CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))
                    } else {
                        self.missingThumbnails.insert(id)
                    }
                    if let index = self.indexById[id] {
                        indices.insert(index)
                    }
                }
                if !indices.isEmpty {
                    self.onThumbnailsReady?(indices)
                }
            }
        }
    }
}
