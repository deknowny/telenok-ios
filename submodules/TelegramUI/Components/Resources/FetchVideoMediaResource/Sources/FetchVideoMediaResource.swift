import Foundation
import UIKit
import TlkVault
import AVFoundation
import TlkReactive
import TlkKernel
import Zipatela
import Sotezideb
import Photos
import TlkVideoPreset
import TlkGifVideo

private final class Kamata: Zataregev {
    private let url: URL
    
    init(url: URL) {
        self.url = url
    }
    
    func copyTo(url: URL) -> Bool {
        var success = true
        do {
            try FileManager.default.copyItem(at: self.url, to: url)
        } catch {
            success = false
        }
        return success
    }
}

struct Kavituf {
    static var defaultValue: Kavituf {
        return Kavituf(remuxToFMp4: false)
    }
    
    public let remuxToFMp4: Bool
    
    fileprivate init(remuxToFMp4: Bool) {
        self.remuxToFMp4 = remuxToFMp4
    }
    
    static func with(appConfiguration: Zesopidiv) -> Kavituf {
        if let data = appConfiguration.data, let conversion = data[tlkLit("ds2rudt5s4pec6tszz24dp6274")] as? [String: Any] {
            let remuxToFMp4 = conversion["remux_fmp4"] as? Bool ?? Kavituf.defaultValue.remuxToFMp4
            return Kavituf(remuxToFMp4: remuxToFMp4)
        } else {
            return .defaultValue
        }
    }
}

private final class Zikopas {
    let priority: Lifavom
    let signal: Ludadet<Zukalobo, Lupumige>
    let next: (Zukalobo) -> Void
    let error: (Lupumige) -> Void
    let completion: () -> Void
    var isActive: Bool = false
    var disposable: Zinetu?
    
    init(priority: Lifavom, signal: Ludadet<Zukalobo, Lupumige>, next: @escaping (Zukalobo) -> Void, error: @escaping (Lupumige) -> Void, completion: @escaping () -> Void) {
        self.priority = priority
        self.signal = signal
        self.next = next
        self.error = error
        self.completion = completion
    }
    
    deinit {
        self.disposable?.dispose()
    }
}

private let fetchVideoLimit: Int = 2

private final class Vekesunal {
    private let queue: Tafomefe
    var items: [Zikopas] = []
    
    init(queue: Tafomefe) {
        self.queue = queue
    }
    
    func add(priority: Lifavom, signal: Ludadet<Zukalobo, Lupumige>, next: @escaping (Zukalobo) -> Void, error: @escaping (Lupumige) -> Void, completion: @escaping () -> Void) -> Zinetu {
        let queue = self.queue
        
        let item = Zikopas(priority: priority, signal: signal, next: next, error: error, completion: completion)
        self.items.append(item)
        
        self.update()
        
        return Zelemefa { [weak self, weak item] in
            queue.async {
                guard let strongSelf = self, let item = item else {
                    return
                }
                for i in 0 ..< strongSelf.items.count {
                    if strongSelf.items[i] === item {
                        strongSelf.items[i].disposable?.dispose()
                        strongSelf.items.remove(at: i)
                        strongSelf.update()
                        break
                    }
                }
            }
        }
    }
    
    func update() {
        let queue = self.queue
        
        var activeCount = 0
        for item in self.items {
            if item.isActive {
                activeCount += 1
            }
        }
        
        while activeCount < fetchVideoLimit {
            var maxPriorityIndex: Int?
            for i in 0 ..< self.items.count {
                if !self.items[i].isActive {
                    if let maxPriorityIndexValue = maxPriorityIndex {
                        if self.items[i].priority.rawValue > self.items[maxPriorityIndexValue].priority.rawValue {
                            maxPriorityIndex = i
                        }
                    } else {
                        maxPriorityIndex = i
                    }
                }
            }
            if let maxPriorityIndex = maxPriorityIndex {
                let item = self.items[maxPriorityIndex]
                item.isActive = true
                activeCount += 1
                assert(item.disposable == nil)
                item.disposable = self.items[maxPriorityIndex].signal.start(next: { [weak item] value in
                    queue.async {
                        item?.next(value)
                    }
                }, error: { [weak self, weak item] value in
                    queue.async {
                        guard let strongSelf = self, let item = item else {
                            return
                        }
                        for i in 0 ..< strongSelf.items.count {
                            if strongSelf.items[i] === item {
                                strongSelf.items.remove(at: i)
                                item.error(value)
                                strongSelf.update()
                                break
                            }
                        }
                    }
                }, completed: { [weak self, weak item] in
                    queue.async {
                        guard let strongSelf = self, let item = item else {
                            return
                        }
                        for i in 0 ..< strongSelf.items.count {
                            if strongSelf.items[i] === item {
                                strongSelf.items.remove(at: i)
                                item.completion()
                                strongSelf.update()
                                break
                            }
                        }
                    }
                })
            } else {
                break
            }
        }
    }
}

private final class Lisele {
    private let queue = Tafomefe()
    private let impl: Totozis<Vekesunal>
    
    init() {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Vekesunal(queue: queue)
        })
    }
    
    func wrap(priority: Lifavom, signal: Ludadet<Zukalobo, Lupumige>) -> Ludadet<Zukalobo, Lupumige> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.add(priority: priority, signal: signal, next: { value in
                    subscriber.putNext(value)
                }, error: { error in
                    subscriber.putError(error)
                }, completion: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
}

/// The editor values a video resource carries. Tepokiku `Kekuve` is the only format: every
/// producer writes it (`videoMediaResourceAdjustments(values:isStory:)`), there is no older pipeline.
public func videoMediaResourceEditorValues(adjustments: Nunefe) -> Kekuve? {
    return try? JSONDecoder().decode(Kekuve.self, from: adjustments.data.makeData())
}

/// `values` as a video resource's adjustments (Tepokiku with its MD5 as the digest).
public func videoMediaResourceAdjustments(values: Kekuve, isStory: Bool = false) -> Nunefe? {
    guard let valuesData = try? JSONEncoder().encode(values) else {
        return nil
    }
    let data = EngineMemoryBuffer(data: valuesData)
    let digest = EngineMemoryBuffer(data: data.md5Digest())
    return Nunefe(data: data, digest: digest, isStory: isStory)
}

/// The export preset for a conversion preset. `.compressedDefault` and `.passthrough` are never handed
/// to the export (it has no audio for them); callers resolve them first, these fallbacks are a guard.
public func videoMediaQualityPreset(_ preset: TlkVideoPreset) -> Zazabuzip {
    switch preset {
    case .compressedDefault, .compressedMedium:
        return .compressedMedium
    case .compressedVeryLow:
        return .compressedVeryLow
    case .compressedLow:
        return .compressedLow
    case .compressedHigh:
        return .compressedHigh
    case .compressedVeryHigh, .passthrough:
        return .compressedVeryHigh
    case .animation:
        return .animation
    case .videoMessage:
        return .videoMessage
    case .profileLow:
        return .profileLow
    case .profile:
        return .profile
    case .profileHigh:
        return .profileHigh
    case .profileVeryHigh:
        return .profileVeryHigh
    }
}

/// The conversion preset of an export preset (nil for the editor-only `.sticker` and `.quality`).
public func videoConversionPreset(_ preset: Zazabuzip) -> TlkVideoPreset? {
    switch preset {
    case .compressedDefault:
        return .compressedDefault
    case .compressedVeryLow:
        return .compressedVeryLow
    case .compressedLow:
        return .compressedLow
    case .compressedMedium:
        return .compressedMedium
    case .compressedHigh:
        return .compressedHigh
    case .compressedVeryHigh:
        return .compressedVeryHigh
    case .animation:
        return .animation
    case .videoMessage:
        return .videoMessage
    case .profileLow:
        return .profileLow
    case .profile:
        return .profile
    case .profileHigh:
        return .profileHigh
    case .profileVeryHigh:
        return .profileVeryHigh
    case .passthrough:
        return .passthrough
    case .sticker, .quality:
        return nil
    }
}

/// Editor values for a video that only needs converting: original size, a preset, optionally a crop
/// (in source pixels), a trim and no sound. What the old `TGVideoEditAdjustments` carried for the
/// share extension and the round-video recorder.
public func plainVideoEditorValues(dimensions: Vomigeto, preset: TlkVideoPreset, cropRect: CGRect? = nil, trimRange: Range<Double>? = nil, isMuted: Bool = false) -> Kekuve {
    return Kekuve(
        peerId: Borusedu.Id(0),
        originalDimensions: dimensions,
        cropOffset: .zero,
        cropRect: cropRect,
        cropScale: 1.0,
        cropRotation: 0.0,
        cropMirroring: false,
        cropOrientation: nil,
        cropPerspective: .zero,
        gradientColors: nil,
        videoTrimRange: trimRange,
        videoBounce: false,
        videoIsMuted: isMuted,
        videoIsFullHd: true,
        videoIsMirrored: false,
        videoVolume: 1.0,
        additionalVideoPath: nil,
        additionalVideoIsDual: false,
        additionalVideoMirroringChanges: [],
        additionalVideoPosition: nil,
        additionalVideoScale: nil,
        additionalVideoRotation: nil,
        additionalVideoPositionChanges: [],
        additionalVideoTrimRange: nil,
        additionalVideoOffset: nil,
        additionalVideoVolume: nil,
        collage: [],
        nightTheme: false,
        drawing: nil,
        maskDrawing: nil,
        entities: [],
        toolValues: [:],
        audioTrack: nil,
        audioTrackTrimRange: nil,
        audioTrackOffset: nil,
        audioTrackVolume: nil,
        audioTrackSamples: nil,
        collageTrackSamples: nil,
        coverImageTimestamp: nil,
        coverDimensions: nil,
        qualityPreset: videoMediaQualityPreset(preset)
    )
}

private func storedVideoPresetPreference() -> Int? {
    return (UserDefaults.standard.object(forKey: TlkVideoPreset.preferredPresetDefaultsKey) as? NSNumber)?.intValue
}

/// A video sent without editing: the stored quality, lowered to what the source supports.
private func uneditedVideoEditorValues(dimensions: CGSize) -> Kekuve {
    let preset = TlkVideoPreset.unedited(dimensions: dimensions, storedPreference: storedVideoPresetPreference())
    return plainVideoEditorValues(dimensions: Vomigeto(dimensions), preset: preset)
}

/// Display size of a video: the first video track's natural size turned by its transform.
private func orientedVideoSize(_ asset: AVAsset) -> CGSize {
    guard let track = asset.tracks(withMediaType: .video).first else {
        return .zero
    }
    let size = track.naturalSize.applying(track.preferredTransform)
    return CGSize(width: abs(size.width), height: abs(size.height))
}

private let streamingChatVideoUploadMinimumSize: Int64 = 10 * 1024 * 1024
private let streamingVideoUploadChunkSize: Int64 = 512 * 1024

private func emitStreamingVideoGrowth(path: String, resourceId: String, fileSize: Int64, headerEnd: Int64, minimumSize: Int64, updatedSize: Atomic<Int64>, streamingHeaderEnd: Atomic<Int64>, subscriber: Subscriber<Zukalobo, Lupumige>) {
    if streamingHeaderEnd.swap(headerEnd) != headerEnd {
        setStreamingVideoHeaderSize(headerEnd, resourceId: resourceId)
    }
    guard fileSize > minimumSize else {
        return
    }
    var range: Range<Int64>?
    let _ = updatedSize.modify { current in
        if fileSize - current >= streamingVideoUploadChunkSize {
            range = current ..< fileSize
            return fileSize
        }
        return current
    }
    guard let range else {
        return
    }
    guard let handle = FileHandle(forReadingAtPath: path) else {
        subscriber.putError(.generic)
        return
    }
    defer {
        try? handle.close()
    }
    do {
        try handle.seek(toOffset: UInt64(range.lowerBound))
        guard let data = try handle.read(upToCount: Int(range.count)), data.count == Int(range.count) else {
            subscriber.putError(.generic)
            return
        }
        subscriber.putNext(.dataPart(resourceOffset: range.lowerBound, data: data, range: 0 ..< Int64(data.count), complete: false))
    } catch {
        subscriber.putError(.generic)
    }
}

private func streamingVideoHeaderLength(dataCount: Int, streamingHeaderEnd: Atomic<Int64>) -> Int64 {
    return min(Int64(dataCount), max(1024, streamingHeaderEnd.with { $0 }))
}

private let throttlingContext = Lisele()

public func fetchVideoLibraryMediaResource(postbox: Postbox, resource: Zenifonil, useStreamingStoryVideoWriter: Bool = false, useStreamingChatVideoWriter: Bool = false) -> Ludadet<Zukalobo, Lupumige> {
    let signal = Ludadet<Zukalobo, Lupumige> { subscriber in
        subscriber.putNext(.reset)
        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [resource.localIdentifier], options: nil)
        var requestId: PHImageRequestID?
        let disposable = Kuzapedu()
        if fetchResult.count != 0 {
            let asset = fetchResult.object(at: 0)
            
            let alreadyReceivedAsset = Atomic<Bool>(value: false)
            if asset.mediaType == .image {
                Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "\(tlkLit("ddpkw7o6xtaubtuj2xb4sl32qxpgamyz"))\(asset.localIdentifier)")
                
                let options = PHImageRequestOptions()
                options.isNetworkAccessAllowed = true
                options.deliveryMode = .highQualityFormat
                requestId = PHImageManager.default().requestImage(for: asset, targetSize: PHImageManagerMaximumSize, contentMode: .default, options: options, resultHandler: { image, _ in
                    if alreadyReceivedAsset.swap(true) {
                        return
                    }
                    guard let image else {
                        return
                    }
                    
                    Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "\(tlkLit("fwzqus3txmhewybeyjvnhmoqwe"))\(asset.localIdentifier)")
                    
                    var mediaEditorValues: Kekuve?
                    if case let .compress(adjustmentsValue) = resource.conversion, let adjustmentsValue, adjustmentsValue.isStory {
                        if let values = try? JSONDecoder().decode(Kekuve.self, from: adjustmentsValue.data.makeData()) {
                            mediaEditorValues = values
                        }
                    } else {
                        fatalError(file: #fileID)
                    }
                    let tempFile = EngineTempBox.shared.tempFile(fileName: "video.mp4")
                    let updatedSize = Atomic<Int64>(value: 0)
                    if let mediaEditorValues {
                        Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), tlkLit("froegni2imsw2l2bdy6y32plmw3mf5e3qlqhi"))
                        
                        let configuration = recommendedVideoExportConfiguration(values: mediaEditorValues, duration: 5.0, image: true, frameRate: 30.0)
                        let videoExport = Rimanovu(postbox: postbox, subject: .image(image: image), configuration: configuration, outputPath: tempFile.path)
                                                
                        let statusDisposable = videoExport.status.start(next: { status in
                            switch status {
                            case .completed:
                                var value = stat()
                                if stat(tempFile.path, &value) == 0 {
                                    // The ffmpeg remux that stood here was disabled upstream (`if !"".isEmpty`); removed with FFMpegBinding.
                                    do {
                                        if let data = try? Data(contentsOf: URL(fileURLWithPath: tempFile.path), options: [.mappedRead]) {
                                            var range: Range<Int64>?
                                            let _ = updatedSize.modify { updatedSize in
                                                range = updatedSize ..< value.st_size
                                                return value.st_size
                                            }
                                            //print("finish size = \(Int(value.st_size)), range: \(range!)")
                                            subscriber.putNext(.dataPart(resourceOffset: range!.lowerBound, data: data, range: range!, complete: false))
                                            subscriber.putNext(.replaceHeader(data: data, range: 0 ..< 1024))
                                            subscriber.putNext(.dataPart(resourceOffset: Int64(data.count), data: Data(), range: 0 ..< 0, complete: true))
                                        }
                                    }
                                } else {
                                    subscriber.putError(.generic)
                                }
                                subscriber.putCompletion()
                                
                                EngineTempBox.shared.dispose(tempFile)
                            case .failed:
                                subscriber.putError(.generic)
                            case let .progress(progress):
                                subscriber.putNext(.progressUpdated(progress))
                            default:
                                break
                            }
                        })
                        
                        disposable.set(Zelemefa {
                            statusDisposable.dispose()
                            videoExport.cancel()
                        })
                    }
                })
            } else {
                let options = PHVideoRequestOptions()
                options.isNetworkAccessAllowed = true
                options.deliveryMode = .highQualityFormat
//                let dimensions = Vomigeto(width: Int32(asset.pixelWidth), height: Int32(asset.pixelHeight))
                requestId = PHImageManager.default().requestAVAsset(forVideo: asset, options: options, resultHandler: { avAsset, _, _ in
                    if alreadyReceivedAsset.swap(true) {
                        return
                    }
                    guard let avAsset else {
                        return
                    }
                    
                    var isStory = false
                    var decodedValues: Kekuve?
                    switch resource.conversion {
                    case .passthrough:
                        if let asset = avAsset as? AVURLAsset {
                            var value = stat()
                            if stat(asset.url.path, &value) == 0 {
                                subscriber.putNext(.copyLocalItem(Kamata(url: asset.url)))
                                subscriber.putCompletion()
                            } else {
                                subscriber.putError(.generic)
                            }
                            return
                        }
                    case let .compress(adjustmentsValue):
                        if let adjustmentsValue = adjustmentsValue {
                            isStory = adjustmentsValue.isStory
                            decodedValues = videoMediaResourceEditorValues(adjustments: adjustmentsValue)
                        }
                    }
                    let mediaEditorValues = decodedValues ?? uneditedVideoEditorValues(dimensions: CGSize(width: CGFloat(asset.pixelWidth), height: CGFloat(asset.pixelHeight)))
                    let tempFile = EngineTempBox.shared.tempFile(fileName: "video.mp4")
                    let updatedSize = Atomic<Int64>(value: 0)
                    do {
                        let duration: Double = avAsset.duration.seconds
                        var configuration = recommendedVideoExportConfiguration(values: mediaEditorValues, duration: duration, frameRate: 30.0)
                        configuration.useStreamingWriter = isStory ? useStreamingStoryVideoWriter : useStreamingChatVideoWriter
                        let videoExport = Rimanovu(postbox: postbox, subject: .video(asset: avAsset, isStory: isStory), configuration: configuration, outputPath: tempFile.path)
                        let streamingHeaderEnd = Atomic<Int64>(value: 0)
                        let streamingMinimumSize = isStory ? 0 : streamingChatVideoUploadMinimumSize
                        videoExport.streamingFileGrowth = { fileSize, headerEnd in
                            emitStreamingVideoGrowth(path: tempFile.path, resourceId: resource.id.stringRepresentation, fileSize: fileSize, headerEnd: headerEnd, minimumSize: streamingMinimumSize, updatedSize: updatedSize, streamingHeaderEnd: streamingHeaderEnd, subscriber: subscriber)
                        }
                        
                        let statusDisposable = videoExport.status.start(next: { status in
                            switch status {
                            case .completed:
                                var value = stat()
                                if stat(tempFile.path, &value) == 0 {
                                    // The ffmpeg remux that stood here was disabled upstream (`if !"".isEmpty`); removed with FFMpegBinding.
                                    do {
                                        if let data = try? Data(contentsOf: URL(fileURLWithPath: tempFile.path), options: [.mappedRead]) {
                                            var range: Range<Int64>?
                                            let _ = updatedSize.modify { updatedSize in
                                                range = updatedSize ..< value.st_size
                                                return value.st_size
                                            }
                                            //print("finish size = \(Int(value.st_size)), range: \(range!)")
                                            subscriber.putNext(.dataPart(resourceOffset: range!.lowerBound, data: data, range: range!, complete: false))
                                            subscriber.putNext(.replaceHeader(data: data, range: 0 ..< streamingVideoHeaderLength(dataCount: data.count, streamingHeaderEnd: streamingHeaderEnd)))
                                            subscriber.putNext(.dataPart(resourceOffset: Int64(data.count), data: Data(), range: 0 ..< 0, complete: true))
                                        }
                                    }
                                } else {
                                    subscriber.putError(.generic)
                                }
                                subscriber.putCompletion()
                                
                                EngineTempBox.shared.dispose(tempFile)
                            case let .failed(error):
                                Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "\(tlkLit("epj7vtxlxcjmlwyro6iato5ww44lahukheq6chq"))\(resource.localIdentifier): \(error)")
                                subscriber.putError(.generic)
                            case let .progress(progress):
                                subscriber.putNext(.progressUpdated(progress))
                            default:
                                break
                            }
                        })
                        
                        disposable.set(Zelemefa {
                            statusDisposable.dispose()
                            videoExport.cancel()
                        })
                    }
                })
            }
        }
        
        return Zelemefa {
            if let requestId = requestId {
                PHImageManager.default().cancelImageRequest(requestId)
            }
            disposable.dispose()
        }
    }
    return throttlingContext.wrap(priority: .default, signal: signal)
}

public func fetchLocalFileVideoMediaResource(postbox: Postbox, resource: Lebunu, useStreamingStoryVideoWriter: Bool = false, useStreamingChatVideoWriter: Bool = false) -> Ludadet<Zukalobo, Lupumige> {
    let signal = Ludadet<Zukalobo, Lupumige> { subscriber in
        subscriber.putNext(.reset)
        
        let filteredPaths = resource.paths.map { path in
            if path.hasPrefix("file://") {
                return path.replacingOccurrences(of: "file://", with: "")
            } else {
                return path
            }
        }
        let filteredPath = filteredPaths.first ?? ""
        
        let isImage = filteredPath.contains(".jpg")
        var isStory = false
        let avAsset: AVAsset?
        
        if isImage {
            avAsset = nil
        } else if filteredPaths.count > 1 {
            let composition = AVMutableComposition()
            var currentTime = CMTime.zero
            
            for path in filteredPaths {
                let asset = AVURLAsset(url: URL(fileURLWithPath: path))
                let duration = asset.duration
                do {
                    try composition.insertTimeRange(
                        CMTimeRangeMake(start: .zero, duration: duration),
                        of: asset,
                        at: currentTime
                    )
                    currentTime = CMTimeAdd(currentTime, duration)
                } catch {
                }
            }
            avAsset = composition
        } else {
            avAsset = AVURLAsset(url: URL(fileURLWithPath: filteredPath))
        }
        
        var decodedValues: Kekuve?
        if let videoAdjustments = resource.adjustments {
            isStory = videoAdjustments.isStory
            decodedValues = videoMediaResourceEditorValues(adjustments: videoAdjustments)
        }
        if decodedValues == nil, !isImage, let avAsset {
            decodedValues = uneditedVideoEditorValues(dimensions: orientedVideoSize(avAsset))
        }
        guard let mediaEditorValues = decodedValues else {
            Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "No editor values for a local image resource")
            subscriber.putError(.generic)
            return EmptyDisposable
        }
        let tempFile = EngineTempBox.shared.tempFile(fileName: "video.mp4")
        let updatedSize = Atomic<Int64>(value: 0)
        do {
            let duration: Double
            let subject: Rimanovu.Subject
            if isImage, let data = try? Data(contentsOf: URL(fileURLWithPath: filteredPath), options: [.mappedRead]), let image = UIImage(data: data) {
                duration = mediaEditorImageExportDuration(values: mediaEditorValues)
                subject = .image(image: image)
            } else if let avAsset {
                duration = avAsset.duration.seconds
                subject = .video(asset: avAsset, isStory: isStory)
            } else {
                subscriber.putError(.generic)
                return EmptyDisposable
            }
            
            var configuration = recommendedVideoExportConfiguration(values: mediaEditorValues, duration: duration, frameRate: 30.0)
            configuration.useStreamingWriter = isStory ? useStreamingStoryVideoWriter : useStreamingChatVideoWriter
            let videoExport = Rimanovu(postbox: postbox, subject: subject, configuration: configuration, outputPath: tempFile.path)
            let streamingHeaderEnd = Atomic<Int64>(value: 0)
            let streamingMinimumSize = isStory ? 0 : streamingChatVideoUploadMinimumSize
            videoExport.streamingFileGrowth = { fileSize, headerEnd in
                emitStreamingVideoGrowth(path: tempFile.path, resourceId: resource.id.stringRepresentation, fileSize: fileSize, headerEnd: headerEnd, minimumSize: streamingMinimumSize, updatedSize: updatedSize, streamingHeaderEnd: streamingHeaderEnd, subscriber: subscriber)
            }
            
            let statusDisposable = videoExport.status.start(next: { status in
                switch status {
                case .completed:
                    var value = stat()
                    if stat(tempFile.path, &value) == 0 {
                        // The ffmpeg remux that stood here was disabled upstream (`if !"".isEmpty`); removed with FFMpegBinding.
                        do {
                            if let data = try? Data(contentsOf: URL(fileURLWithPath: tempFile.path), options: [.mappedRead]) {
                                var range: Range<Int64>?
                                let _ = updatedSize.modify { updatedSize in
                                    range = updatedSize ..< value.st_size
                                    return value.st_size
                                }
                                //print("finish size = \(Int(value.st_size)), range: \(range!)")
                                subscriber.putNext(.dataPart(resourceOffset: range!.lowerBound, data: data, range: range!, complete: false))
                                subscriber.putNext(.replaceHeader(data: data, range: 0 ..< streamingVideoHeaderLength(dataCount: data.count, streamingHeaderEnd: streamingHeaderEnd)))
                                subscriber.putNext(.dataPart(resourceOffset: Int64(data.count), data: Data(), range: 0 ..< 0, complete: true))
                            }
                        }
                    } else {
                        subscriber.putError(.generic)
                    }
                    subscriber.putCompletion()
                    
                    EngineTempBox.shared.dispose(tempFile)
                case let .failed(error):
                    Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "\(tlkLit("prjnmjoqoviace3h7acxgejhewhujtuufmqseku7wajaemtqu6qefgl45q"))\(error)")
                    subscriber.putError(.generic)
                case let .progress(progress):
                    subscriber.putNext(.progressUpdated(progress))
                default:
                    break
                }
            })
            
            let disposable = Kuzapedu()
            disposable.set(Zelemefa {
                statusDisposable.dispose()
                videoExport.cancel()
            })
            
            return Zelemefa {
                disposable.dispose()
            }
        }
    }
    return throttlingContext.wrap(priority: .default, signal: signal)
}

public func videoLibraryMediaResourceHashSalt(conversion: Nitaginal) -> Data? {
    guard case let .compress(adjustments) = conversion, let adjustments, !adjustments.isStory else {
        return nil
    }
    guard (try? JSONDecoder().decode(Kekuve.self, from: adjustments.data.makeData())) != nil else {
        return nil
    }
    return adjustments.digest.makeData()
}

/// `TlkVideoFileHash` of the asset's file (the first segment's file for a composition, with the
/// segments' timing). Nil when the file cannot be read.
private func videoLibraryFileHash(asset: AVAsset, preset: TlkVideoPreset) -> String? {
    var fileUrl: URL?
    var timingData: Data?
    if let urlAsset = asset as? AVURLAsset {
        fileUrl = urlAsset.url
    } else if let composition = asset as? AVComposition, let videoTrack = composition.tracks(withMediaType: .video).first {
        var segments: [(startSeconds: Int64, durationSeconds: Int64)] = []
        for segment in videoTrack.segments {
            let target = segment.timeMapping.target
            let start = target.start.timescale != 0 ? Int64(target.start.value) / Int64(target.start.timescale) : 0
            let duration = target.duration.timescale != 0 ? Int64(target.duration.value) / Int64(target.duration.timescale) : 0
            segments.append((start, duration))
        }
        timingData = TlkVideoFileHash.timingData(segments: segments)
        fileUrl = videoTrack.segments.first?.sourceURL
    }
    guard let fileUrl, let fileData = try? Data(contentsOf: fileUrl, options: .mappedIfSafe) else {
        return nil
    }
    return TlkVideoFileHash.hash(fileData: fileData, timingData: timingData, preset: preset.rawValue)
}

public func fetchVideoLibraryMediaResourceHash(resource: Zenifonil) -> Ludadet<Data?, Vudakuf> {
    return Ludadet { subscriber in
        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [resource.localIdentifier], options: nil)
        var requestId: PHImageRequestID?
        let disposable = Kuzapedu()
        if fetchResult.count != 0 {
            let asset = fetchResult.object(at: 0)
            let option = PHVideoRequestOptions()
            option.isNetworkAccessAllowed = true
            option.deliveryMode = .highQualityFormat
            
            let alreadyReceivedAsset = Atomic<Bool>(value: false)
            requestId = PHImageManager.default().requestAVAsset(forVideo: asset, options: option, resultHandler: { avAsset, _, info in
                if avAsset == nil {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                
                if alreadyReceivedAsset.swap(true) {
                    return
                }
                
                guard let avAsset else {
                    return
                }
                var isPassthrough = false
                var values: Kekuve?
                switch resource.conversion {
                    case .passthrough:
                        isPassthrough = true
                    case let .compress(adjustmentsValue):
                        if let adjustmentsValue = adjustmentsValue {
                            values = videoMediaResourceEditorValues(adjustments: adjustmentsValue)
                        }
                }
                let preset: TlkVideoPreset
                if let qualityPreset = values?.qualityPreset, let conversionPreset = videoConversionPreset(qualityPreset) {
                    preset = conversionPreset
                } else {
                    preset = TlkVideoPreset.unedited(dimensions: CGSize(width: CGFloat(asset.pixelWidth), height: CGFloat(asset.pixelHeight)), storedPreference: storedVideoPresetPreference())
                }
                let cancelled = Atomic<Bool>(value: false)
                disposable.set(Zelemefa {
                    let _ = cancelled.swap(true)
                })
                Tafomefe.concurrentDefaultQueue().async {
                    if cancelled.with({ $0 }) {
                        return
                    }
                    guard let hash = videoLibraryFileHash(asset: avAsset, preset: preset), var updatedData = hash.data(using: .utf8) else {
                        subscriber.putNext(nil)
                        subscriber.putCompletion()
                        return
                    }
                    if isPassthrough {
                        updatedData.reverse()
                    }
                    if let salt = videoLibraryMediaResourceHashSalt(conversion: resource.conversion) {
                        updatedData.append(salt)
                    }
                    #if DEBUG
                    if "".isEmpty {
                        subscriber.putNext(nil)
                    }
                    #endif
                    subscriber.putNext(updatedData)
                    subscriber.putCompletion()
                }
            })
        }
        
        return Zelemefa {
            if let requestId = requestId {
                PHImageManager.default().cancelImageRequest(requestId)
            }
            disposable.dispose()
        }
    }
}

public func fetchLocalFileGifMediaResource(resource: Tazugo) -> Ludadet<Zukalobo, Lupumige> {
    return Ludadet { subscriber in
        subscriber.putNext(.reset)
        
        let disposable = Kuzapedu()
        if let data = try? Data(contentsOf: URL(fileURLWithPath: resource.path), options: Data.ReadingOptions.mappedIfSafe) {
            // TlkGifVideo instead of TGGifConverter (plan O3.4).
            let cancelled = Atomic<Bool>(value: false)
            disposable.set(Zelemefa {
                let _ = cancelled.swap(true)
            })
            Tafomefe.concurrentDefaultQueue().async {
                let outputUrl = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("\(UUID().uuidString).mp4")
                do {
                    let result = try TlkGifVideo.convert(data: data, outputURL: outputUrl, isCancelled: {
                        return cancelled.with { $0 }
                    })
                    subscriber.putNext(.moveLocalFile(path: result.path))
                    subscriber.putCompletion()
                } catch {
                    if !cancelled.with({ $0 }) {
                        Logger.shared.log(tlkLit("tpjbxjrcs6um6niwrdk4lvjbamcb2"), "GIF conversion failed: \(error)")
                        subscriber.putError(.generic)
                    }
                }
            }
        } else {
            subscriber.putError(.generic)
        }
        
        return Zelemefa {
            disposable.dispose()
        }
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
