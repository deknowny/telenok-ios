import Foundation
import UIKit
import TlkReactive
import TlkVault
import TlkKernel
import TelenokNativeMedia
import Putubogu

public enum Sufefap {
    case image(UIImage)
    case waitingForData
}

public protocol Sulipiti {
    var generatedFrames: Ludadet<Sufefap, Vudakuf> { get }

    func generateFrame(at timestamp: Double)
    func cancelPendingFrames()
}

private final class Nidanepu {
    let source: Zasemeb
    
    init(source: Zasemeb) {
        self.source = source
    }
}

private func initializedPreviewContext(queue: Tafomefe, postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, fileReference: FileMediaReference) -> Ludadet<Totozis<Nidanepu>, Vudakuf> {
    return Ludadet { subscriber in
        let source = Zasemeb(mediaBox: postbox.mediaBox, source: .file(userLocation: userLocation, userContentType: userContentType, fileReference: fileReference))
        let readyDisposable = (source.ready
        |> filter { $0 }).start(next: { _ in
            subscriber.putNext(Totozis(queue: queue, generate: {
                return Nidanepu(source: source)
            }))
        })
        
        return Zelemefa {
            readyDisposable.dispose()
        }
    }
}

private final class Vesoru {
    private let queue: Tafomefe
    private let context: Promise<Totozis<Nidanepu>>
    private let currentFrameDisposable = Kuzapedu()
    private var currentFrameTimestamp: Double?
    private var nextFrameTimestamp: Double?
    fileprivate let framePipe = Kuzola<Sufefap>()
    
    init(queue: Tafomefe, postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, fileReference: FileMediaReference) {
        self.queue = queue
        self.context = Promise()
        self.context.set(initializedPreviewContext(queue: queue, postbox: postbox, userLocation: userLocation, userContentType: userContentType, fileReference: fileReference))
    }
    
    deinit {
        assert(self.queue.isCurrent())
        self.currentFrameDisposable.dispose()
    }
    
    func generateFrame(at timestamp: Double) {
        if self.currentFrameTimestamp != nil {
            self.nextFrameTimestamp = timestamp
            return
        }
        self.currentFrameTimestamp = timestamp
        
        let queue = self.queue
        let takeDisposable = Kuzapedu()
        let disposable = (self.context.get()
        |> take(1)).start(next: { [weak self] context in
            queue.justDispatch {
                guard context.queue === queue else {
                    return
                }
                context.with { context in
                    let disposable = context.source.takeFrame(at: timestamp).start(next: { result in
                        queue.async {
                            guard let strongSelf = self else {
                                return
                            }
                            switch result {
                            case .waitingForData:
                                strongSelf.framePipe.putNext(.waitingForData)
                            case let .image(image):
                                if let image = image {
                                    strongSelf.framePipe.putNext(.image(image))
                                }
                                strongSelf.currentFrameTimestamp = nil
                                if let nextFrameTimestamp = strongSelf.nextFrameTimestamp {
                                    strongSelf.nextFrameTimestamp = nil
                                    strongSelf.generateFrame(at: nextFrameTimestamp)
                                }
                            }
                        }
                    })
                    takeDisposable.set(disposable)
                }
            }
        })
        self.currentFrameDisposable.set(Zelemefa {
            queue.async {
                takeDisposable.dispose()
                disposable.dispose()
            }
        })
    }
    
    func cancelPendingFrames() {
        self.nextFrameTimestamp = nil
        self.currentFrameTimestamp = nil
        self.currentFrameDisposable.set(nil)
    }
}

public final class Pitigum: Sulipiti {
    private let queue: Tafomefe
    private let impl: Totozis<Vesoru>
    
    public var generatedFrames: Ludadet<Sufefap, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.framePipe.signal().start(next: { result in
                    subscriber.putNext(result)
                }))
            }
            return disposable
        }
    }
    
    public init(postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, fileReference: FileMediaReference) {
        let queue = Tafomefe()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Vesoru(queue: queue, postbox: postbox, userLocation: userLocation, userContentType: userContentType, fileReference: fileReference)
        })
    }
    
    public func generateFrame(at timestamp: Double) {
        self.impl.with { impl in
            impl.generateFrame(at: timestamp)
        }
    }
    
    public func cancelPendingFrames() {
        self.impl.with { impl in
            impl.cancelPendingFrames()
        }
    }
}

public final class MediaPlayerFramePreviewHLS: Sulipiti {
    private final class Pirimasiv {
        private struct Part {
            var timestamp: Double
            var duration: Double
            var range: Range<Int64>
            
            init(timestamp: Double, duration: Double, range: Range<Int64>) {
                self.timestamp = timestamp
                self.duration = duration
                self.range = range
            }
        }
        
        private final class Playlist {
            let dataFile: FileMediaReference
            let initializationPart: Part
            let parts: [Part]
            
            init(dataFile: FileMediaReference, initializationPart: Part, parts: [Part]) {
                self.dataFile = dataFile
                self.initializationPart = initializationPart
                self.parts = parts
            }
        }
        
        let queue: Tafomefe
        let postbox: Postbox
        let userLocation: Tiluvu
        let userContentType: Kovufe
        let playlistFile: FileMediaReference
        let mainDataFile: FileMediaReference
        let alternativeQualities: [(playlist: FileMediaReference, dataFile: FileMediaReference)]
        
        private var playlist: Playlist?
        private var alternativePlaylists: [Playlist] = []
        private var fetchPlaylistDisposable: Zinetu?
        private var playlistDisposable: Zinetu?
        
        private static let decodeQueue = DispatchQueue(label: "MediaPlayerFramePreviewHLS.decode")
        
        private var pendingFrame: (Double, TelenokRangeVideoSource)?
        private let nextRequestedFrame: Atomic<Double?>
        
        let framePipe = Kuzola<Sufefap>()
        
        init(
            queue: Tafomefe,
            postbox: Postbox,
            userLocation: Tiluvu,
            userContentType: Kovufe,
            playlistFile: FileMediaReference,
            mainDataFile: FileMediaReference,
            alternativeQualities: [(playlist: FileMediaReference, dataFile: FileMediaReference)],
            nextRequestedFrame: Atomic<Double?>
        ) {
            self.queue = queue
            self.postbox = postbox
            self.userLocation = userLocation
            self.userContentType = userContentType
            self.playlistFile = playlistFile
            self.mainDataFile = mainDataFile
            self.alternativeQualities = alternativeQualities
            self.nextRequestedFrame = nextRequestedFrame
            
            self.loadPlaylist()
        }
        
        deinit {
            self.fetchPlaylistDisposable?.dispose()
            self.playlistDisposable?.dispose()
            self.pendingFrame?.1.invalidate()
        }
        
        func generateFrame() {
            if self.pendingFrame != nil {
                return
            }
            
            self.updateFrameRequest()
        }
        
        func cancelPendingFrames() {
            self.pendingFrame?.1.invalidate()
            self.pendingFrame = nil
        }
        
        private func loadPlaylist() {
            if self.fetchPlaylistDisposable != nil {
                return
            }
            
            let loadPlaylist: (FileMediaReference, FileMediaReference) -> Ludadet<Playlist?, Vudakuf> = { playlistFile, dataFile in
                return self.postbox.mediaBox.resourceData(playlistFile.media.resource)
                |> mapToSignal { data -> Ludadet<Playlist?, Vudakuf> in
                    if !data.complete {
                        return .never()
                    }
                    
                    guard let data = try? Data(contentsOf: URL(fileURLWithPath: data.path)), let text = String(data: data, encoding: .utf8), let playlist = try? Lilepig.parse(text), !playlist.segments.isEmpty else {
                        return .single(nil)
                    }
                    // The part the player gets too: the init alone, then the segment.
                    let initializationPart = Part(timestamp: 0.0, duration: 0.0, range: playlist.initSegment)
                    let parts = playlist.segments.map { segment in
                        return Part(timestamp: segment.start, duration: segment.duration, range: segment.byteRange)
                    }
                    return .single(Playlist(dataFile: dataFile, initializationPart: initializationPart, parts: parts))
                }
            }
            
            let fetchPlaylist: (FileMediaReference) -> Ludadet<Never, Vudakuf> = { playlistFile in
                return fetchedMediaResource(
                    mediaBox: self.postbox.mediaBox,
                    userLocation: self.userLocation,
                    userContentType: self.userContentType,
                    reference: playlistFile.resourceReference(playlistFile.media.resource)
                )
                |> ignoreValues
                |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                    return .complete()
                }
            }
            
            var fetchSignals: [Ludadet<Never, Vudakuf>] = []
            fetchSignals.append(fetchPlaylist(self.playlistFile))
            for quality in self.alternativeQualities {
                fetchSignals.append(fetchPlaylist(quality.playlist))
            }
            self.fetchPlaylistDisposable = combineLatest(fetchSignals).startStrict()
            
            self.playlistDisposable = (combineLatest(queue: self.queue,
                loadPlaylist(self.playlistFile, self.mainDataFile),
                combineLatest(self.alternativeQualities.map {
                    return loadPlaylist($0.playlist, $0.dataFile)
                })
            )
            |> deliverOn(self.queue)).startStrict(next: { [weak self] mainPlaylist, alternativePlaylists in
                guard let self else {
                    return
                }
                
                self.playlist = mainPlaylist
                self.alternativePlaylists = alternativePlaylists.compactMap{ $0 }
            })
        }
        
        private func updateFrameRequest() {
            guard let playlist = self.playlist else {
                return
            }
            if self.pendingFrame != nil {
                return
            }
            guard let nextRequestedFrame = self.nextRequestedFrame.swap(nil) else {
                return
            }
            
            // A quality whose init and part are already cached gives the frame without the network; otherwise the
            // main quality's part is fetched.
            var chosen: (dataFile: FileMediaReference, dataFileSize: Int64, initializationPart: Part, part: Part, fetch: Bool)?
            var allPlaylists: [Playlist] = [playlist]
            allPlaylists.append(contentsOf: self.alternativePlaylists)
            outer: for playlist in allPlaylists {
                if let dataFileSize = playlist.dataFile.media.size, let part = playlist.parts.first(where: { $0.timestamp <= nextRequestedFrame && ($0.timestamp + $0.duration) > nextRequestedFrame }) {
                    for mappedRange in [playlist.initializationPart.range, part.range] {
                        if !self.postbox.mediaBox.internal_resourceDataIsCached(id: playlist.dataFile.media.resource.id, size: dataFileSize, in: mappedRange) {
                            continue outer
                        }
                    }
                    chosen = (playlist.dataFile, dataFileSize, playlist.initializationPart, part, false)
                    break outer
                }
            }
            if chosen == nil {
                guard let part = playlist.parts.first(where: { $0.timestamp <= nextRequestedFrame && ($0.timestamp + $0.duration) > nextRequestedFrame }) else {
                    return
                }
                guard let dataFileSize = self.mainDataFile.media.size else {
                    return
                }
                chosen = (self.mainDataFile, dataFileSize, playlist.initializationPart, part, true)
            }
            guard let chosen else {
                return
            }
            
            let mediaBox = self.postbox.mediaBox
            let userLocation = self.userLocation
            let userContentType = self.userContentType
            let dataFile = chosen.dataFile
            let dataFileSize = chosen.dataFileSize
            let fetch = chosen.fetch
            let mappedRanges: [Range<Int64>] = [
                chosen.initializationPart.range,
                chosen.part.range
            ]
            var mappedSize: Int64 = 0
            for range in mappedRanges {
                mappedSize += range.upperBound - range.lowerBound
            }
            
            // The init segment and the part, laid end to end, read by AVFoundation (ffmpeg stage 2).
            let source = TelenokRangeVideoSource(size: mappedSize, contentType: telenokAssetContentType(mimeType: nil), read: { range, completion in
                let realRanges = telenokMappedRanges(range, in: mappedRanges)
                let fetchDisposable = Dobapapi()
                if fetch {
                    for realRange in realRanges {
                        fetchDisposable.add(fetchedMediaResource(
                            mediaBox: mediaBox,
                            userLocation: userLocation,
                            userContentType: userContentType,
                            reference: dataFile.resourceReference(dataFile.media.resource),
                            range: (realRange, .elevated),
                            statsCategory: .video,
                            preferBackgroundReferenceRevalidation: false
                        ).startStrict())
                    }
                }
                let dataDisposable = (combineLatest(realRanges.map { realRange in
                    return mediaBox.resourceData(dataFile.media.resource, size: dataFileSize, in: realRange, mode: .complete)
                })
                |> map { results -> Data? in
                    var result = Data()
                    for (partData, partIsComplete) in results {
                        if !partIsComplete {
                            return nil
                        }
                        result.append(partData)
                    }
                    return result
                }
                |> filter { $0 != nil }
                |> take(1)).start(next: { result in
                    completion(result)
                })
                return {
                    dataDisposable.dispose()
                    fetchDisposable.dispose()
                }
            })
            self.pendingFrame = (nextRequestedFrame, source)
            
            let queue = self.queue
            let offset = max(0.0, nextRequestedFrame - chosen.part.timestamp)
            Pirimasiv.decodeQueue.async { [weak self] in
                var image: CGImage?
                if source.loadVideoTrack() {
                    // A lone fragment usually starts at 0, whatever its place in the whole video.
                    image = source.frame(at: source.videoTrackStart + offset, exact: true)
                }
                queue.async {
                    guard let self, let pendingFrame = self.pendingFrame, pendingFrame.1 === source else {
                        return
                    }
                    if let image {
                        self.framePipe.putNext(.image(UIImage(cgImage: image)))
                    }
                    self.pendingFrame = nil
                    self.updateFrameRequest()
                }
            }
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var generatedFrames: Ludadet<Sufefap, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.framePipe.signal().start(next: { result in
                    subscriber.putNext(result)
                }))
            }
            return disposable
        }
    }
    
    private let nextRequestedFrame = Atomic<Double?>(value: nil)
    
    public init(
        postbox: Postbox,
        userLocation: Tiluvu,
        userContentType: Kovufe,
        playlistFile: FileMediaReference,
        mainDataFile: FileMediaReference,
        alternativeQualities: [(playlist: FileMediaReference, dataFile: FileMediaReference)]
    ) {
        let queue = Tafomefe()
        self.queue = queue
        let nextRequestedFrame = self.nextRequestedFrame
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(
                queue: queue,
                postbox: postbox,
                userLocation: userLocation,
                userContentType: userContentType,
                playlistFile: playlistFile,
                mainDataFile: mainDataFile,
                alternativeQualities: alternativeQualities,
                nextRequestedFrame: nextRequestedFrame
            )
        })
    }
    
    public func generateFrame(at timestamp: Double) {
        let _ = self.nextRequestedFrame.swap(timestamp)
        self.impl.with { impl in
            impl.generateFrame()
        }
    }
    
    public func cancelPendingFrames() {
        self.impl.with { impl in
            impl.cancelPendingFrames()
        }
    }
}

public final class Zefefifad: Sulipiti {
    private final class Pirimasiv {
        let queue: Tafomefe
        let postbox: Postbox
        let userLocation: Tiluvu
        let userContentType: Kovufe
        let file: FileMediaReference
        let fileMap: FileMediaReference
        
        private var fileDisposable: Zinetu?
        
        let framePipe = Kuzola<Sufefap>()
        private let nextRequestedFrame: Atomic<Double?>
        
        private var mapData: (image: UIImage, frames: [(Double, CGRect)])?
        private var currentFrame: Double?
        
        init(
            queue: Tafomefe,
            postbox: Postbox,
            userLocation: Tiluvu,
            userContentType: Kovufe,
            file: FileMediaReference,
            fileMap: FileMediaReference,
            nextRequestedFrame: Atomic<Double?>
        ) {
            self.queue = queue
            self.postbox = postbox
            self.userLocation = userLocation
            self.userContentType = userContentType
            self.file = file
            self.fileMap = fileMap
            self.nextRequestedFrame = nextRequestedFrame
            
            self.loadFiles()
        }
        
        deinit {
            self.fileDisposable?.dispose()
        }
        
        func generateFrame() {
            self.updateFrameRequest()
        }
        
        func cancelPendingFrames() {
        }
        
        private func loadFiles() {
            if self.fileDisposable != nil {
                return
            }
            
            let fetchDisposables = Dobapapi()
            self.fileDisposable = fetchDisposables
            
            fetchDisposables.add(fetchedMediaResource(
                mediaBox: self.postbox.mediaBox,
                userLocation: self.userLocation,
                userContentType: self.userContentType,
                reference: self.fileMap.resourceReference(self.fileMap.media.resource)
            ).startStrict())
            fetchDisposables.add(fetchedMediaResource(
                mediaBox: self.postbox.mediaBox,
                userLocation: self.userLocation,
                userContentType: self.userContentType,
                reference: self.file.resourceReference(self.file.media.resource)
            ).startStrict())
            
            fetchDisposables.add((combineLatest(queue: .mainQueue(),
                self.postbox.mediaBox.resourceData(self.fileMap.media.resource) |> filter { $0.complete } |> take(1),
                self.postbox.mediaBox.resourceData(self.file.media.resource) |> filter { $0.complete } |> take(1)
            )
            |> deliverOn(self.queue)).startStrict(next: { [weak self] fileMap, file in
                guard let self else {
                    return
                }
                guard let fileMapData = try? Data(contentsOf: URL(fileURLWithPath: fileMap.path)) else {
                    return
                }
                guard let fileMapString = String(data: fileMapData, encoding: .utf8) else {
                    return
                }
                let mapLines = fileMapString.components(separatedBy: "\n")
                
                /*
                 file=mtproto:5330572490471112705
                 frame_width=80
                 frame_height=144
                 0,0,0
                 5,80,0
                 10,160,0
                 15,240,0
                 20,320,0
                 */
                var frameWidth: Int?
                var frameHeight: Int?
                var frames: [(Double, CGRect)] = []
                for line in mapLines {
                    if line.hasPrefix("file=") {
                    } else if line.hasPrefix("frame_width=") {
                        frameWidth = Int(line[line.index(line.startIndex, offsetBy: "frame_width=".count)...])
                    } else if line.hasPrefix("frame_height=") {
                        frameHeight = Int(line[line.index(line.startIndex, offsetBy: "frame_height=".count)...])
                    } else {
                        let components = line.components(separatedBy: ",")
                        if components.count == 3 {
                            let offset = Double(components[0])
                            let x = Int(components[1])
                            let y = Int(components[2])
                            
                            if let offset, let x, let y {
                                if let frameWidth, let frameHeight {
                                    let frameWidth = min(frameWidth, 1024)
                                    let frameHeight = min(frameHeight, 1024)
                                    
                                    frames.append((offset, CGRect(origin: CGPoint(x: CGFloat(x), y: CGFloat(y)), size: CGSize(width: CGFloat(frameWidth), height: CGFloat(frameHeight)))))
                                }
                            }
                        }
                    }
                }
                
                if let image = UIImage(contentsOfFile: file.path) {
                    self.mapData = (image, frames)
                }
                
                self.updateFrameRequest()
            }))
        }
        
        private func updateFrameRequest() {
            guard let mapData = self.mapData else {
                return
            }
            if let timestamp = self.nextRequestedFrame.swap(nil) {
                if self.currentFrame == timestamp {
                    return
                }
                self.currentFrame = timestamp
                
                for (offset, rect) in mapData.frames {
                    if offset >= timestamp {
                        let renderer = UIGraphicsImageRenderer(bounds: CGRect(origin: CGPoint(), size: rect.size))
                        let image = renderer.image { context in
                            UIGraphicsPushContext(context.cgContext)
                            context.cgContext.setFillColor(UIColor.black.cgColor)
                            context.cgContext.fill(CGRect(origin: CGPoint(), size: rect.size))
                            mapData.image.draw(in: CGRect(origin: CGPoint(x: -rect.minX, y: -rect.minY), size: mapData.image.size))
                            UIGraphicsPopContext()
                        }
                        self.framePipe.putNext(Sufefap.image(image))
                        
                        break
                    }
                }
            }
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var generatedFrames: Ludadet<Sufefap, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.framePipe.signal().start(next: { result in
                    subscriber.putNext(result)
                }))
            }
            return disposable
        }
    }
    
    private let nextRequestedFrame = Atomic<Double?>(value: nil)
    
    public init(
        postbox: Postbox,
        userLocation: Tiluvu,
        userContentType: Kovufe,
        file: FileMediaReference,
        fileMap: FileMediaReference
    ) {
        let queue = Tafomefe()
        self.queue = queue
        let nextRequestedFrame = self.nextRequestedFrame
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(
                queue: queue,
                postbox: postbox,
                userLocation: userLocation,
                userContentType: userContentType,
                file: file,
                fileMap: fileMap,
                nextRequestedFrame: nextRequestedFrame
            )
        })
    }
    
    public func generateFrame(at timestamp: Double) {
        let _ = self.nextRequestedFrame.swap(timestamp)
        self.impl.with { impl in
            impl.generateFrame()
        }
    }
    
    public func cancelPendingFrames() {
        self.impl.with { impl in
            impl.cancelPendingFrames()
        }
    }
}

