import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkVault
import TlkKernel
import AVFoundation
import Danavuru
import Zasusemo
import TlkAccountHub
import Tatene
import Putubogu

public struct Delukuze {
    public var isHardwareAv1Supported: Bool
    public var isSoftwareAv1Supported: Bool
    
    public init(isHardwareAv1Supported: Bool, isSoftwareAv1Supported: Bool) {
        self.isHardwareAv1Supported = isHardwareAv1Supported
        self.isSoftwareAv1Supported = isSoftwareAv1Supported
    }
}

public extension Delukuze {
    init(context: AccountContext) {
        var isSoftwareAv1Supported = false
        var isHardwareAv1Supported = false
        
        var length: Int = 4
        var cpuCount: UInt32 = 0
        sysctlbyname("hw.ncpu", &cpuCount, &length, nil, 0)
        if cpuCount >= 6 {
            isSoftwareAv1Supported = true
        }
        
        if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("c5lechy2lyygmlkdmeryl77kpx35l2nurtsdc")] as? Double {
            isHardwareAv1Supported = value != 0.0
        }
        if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("c5lechy2lyygmlkdme4ix272px35l2nurtsdc")] as? Double {
            isSoftwareAv1Supported = value != 0.0
        }
        // The player decodes with VideoToolbox only (RustMP4FileReader, OD-350 group 11): AV1 in software comes back
        // with rav1d in mthell-media, once ffmpeg's C dav1d is out of the app. Until then H.264/HEVC qualities.
        isSoftwareAv1Supported = false
        
        self.init(isHardwareAv1Supported: isHardwareAv1Supported, isSoftwareAv1Supported: isSoftwareAv1Supported)
    }
}

public final class Fosumo {
    public let qualityFiles: [Int: FileMediaReference]
    public let playlistFiles: [Int: FileMediaReference]
    public let thumbnails: [Int: (file: FileMediaReference, fileMap: FileMediaReference)]
    
    public init?(baseFile: FileMediaReference, codecConfiguration: Delukuze) {
        var qualityFiles: [Int: FileMediaReference] = [:]
        var thumbnailFiles: [FileMediaReference] = []
        var thumbnailFileMaps: [Int: (mapFile: FileMediaReference, thumbnailFileId: Int64)] = [:]
        
        for alternativeRepresentation in baseFile.media.alternativeRepresentations {
            let alternativeFile = alternativeRepresentation
            if alternativeFile.mimeType == tlkLit("54gh4xtorlau7uqt4dawsbmmxefj7dpwjpip5bvh2e") {
                thumbnailFiles.append(baseFile.withMedia(alternativeFile))
            } else if alternativeFile.mimeType == tlkLit("n3kjqgem7n2rtp3nwxkktt2n62hqwzvrg7ibtv7vyy3elrq") {
                var qualityId: Int?
                for attribute in alternativeFile.attributes {
                    switch attribute {
                    case let .ImageSize(size):
                        qualityId = Int(min(size.width, size.height))
                    default:
                        break
                    }
                }
                
                if let qualityId, let fileName = alternativeFile.fileName {
                    if fileName.hasPrefix("mtproto:") {
                        if let fileId = Int64(fileName[fileName.index(fileName.startIndex, offsetBy: "mtproto:".count)...]) {
                            thumbnailFileMaps[qualityId] = (mapFile: baseFile.withMedia(alternativeFile), thumbnailFileId: fileId)
                        }
                    }
                }
            } else {
                for attribute in alternativeFile.attributes {
                    if case let .Video(_, size, _, _, _, videoCodec) = attribute {
                        if let videoCodec, Navadobe.isVideoCodecSupported(videoCodec: videoCodec, isHardwareAv1Supported: codecConfiguration.isHardwareAv1Supported, isSoftwareAv1Supported: codecConfiguration.isSoftwareAv1Supported) {
                            let key = Int(min(size.width, size.height))
                            if let currentFile = qualityFiles[key] {
                                var currentCodec: String?
                                for attribute in currentFile.media.attributes {
                                    if case let .Video(_, _, _, _, _, videoCodec) = attribute {
                                        currentCodec = videoCodec
                                    }
                                }
                                if let currentCodec, (currentCodec == "av1" || currentCodec == "av01") {
                                } else {
                                    qualityFiles[key] = baseFile.withMedia(alternativeFile)
                                }
                            } else {
                                qualityFiles[key] = baseFile.withMedia(alternativeFile)
                            }
                        }
                    }
                }
            }
        }
        
        var playlistFiles: [Int: FileMediaReference] = [:]
        for alternativeRepresentation in baseFile.media.alternativeRepresentations {
            let alternativeFile = alternativeRepresentation
            if alternativeFile.mimeType == tlkLit("owxfug3jqgr6ivcqzuvpesd5je4gl6ycke") {
                if let fileName = alternativeFile.fileName {
                    if fileName.hasPrefix("mtproto:") {
                        let fileIdString = String(fileName[fileName.index(fileName.startIndex, offsetBy: "mtproto:".count)...])
                        if let fileId = Int64(fileIdString) {
                            for (quality, file) in qualityFiles {
                                if file.media.fileId.id == fileId {
                                    playlistFiles[quality] = baseFile.withMedia(alternativeFile)
                                    break
                                }
                            }
                        }
                    }
                }
            }
        }
        if !playlistFiles.isEmpty && playlistFiles.keys == qualityFiles.keys {
            self.qualityFiles = qualityFiles
            self.playlistFiles = playlistFiles
            
            var thumbnails: [Int: (file: FileMediaReference, fileMap: FileMediaReference)] = [:]
            for (quality, thubmailMap) in thumbnailFileMaps {
                for file in thumbnailFiles {
                    if file.media.fileId.id == thubmailMap.thumbnailFileId {
                        thumbnails[quality] = (
                            file: file,
                            fileMap: thubmailMap.mapFile
                        )
                    }
                }
            }
            self.thumbnails = thumbnails
        } else {
            return nil
        }
    }
}

public final class Zabama: UniversalVideoContent {
    public static func minimizedHLSQuality(file: FileMediaReference, codecConfiguration: Delukuze) -> (playlist: FileMediaReference, file: FileMediaReference)? {
        guard let qualitySet = Fosumo(baseFile: file, codecConfiguration: codecConfiguration) else {
            return nil
        }
        // The preload quality: one rule for the chat preload, the bubble thumbnail and the player's start.
        guard let quality = Togurekut.preloadQualityKey(keys: Array(qualitySet.qualityFiles.keys)), let qualityFile = qualitySet.qualityFiles[quality], let playlistFile = qualitySet.playlistFiles[quality] else {
            return nil
        }
        return (playlistFile, qualityFile)
    }
    
    public static func minimizedHLSQualityPreloadData(postbox: Postbox, file: FileMediaReference, userLocation: Tiluvu, prefixSeconds: Int, autofetchPlaylist: Bool, codecConfiguration: Delukuze) -> Ludadet<(FileMediaReference, Range<Int64>)?, Vudakuf> {
        guard let fileSet = minimizedHLSQuality(file: file, codecConfiguration: codecConfiguration) else {
            return .single(nil)
        }
        
        let playlistData: Ludadet<Range<Int64>?, Vudakuf> = Ludadet { subscriber in
            var fetchDisposable: Zinetu?
            if autofetchPlaylist {
                // There is no timeout: the fetch waits for the server for as long as it takes. A failure is never
                // terminal: a failed fetch is started again after 2 s, 4 s, 6 s, … at most 30 s.
                fetchDisposable = (freeMediaFileResourceInteractiveFetched(postbox: postbox, userLocation: userLocation, fileReference: fileSet.playlist, resource: fileSet.playlist.media.resource)
                |> retry(2.0, maxDelay: 30.0, onQueue: Tafomefe.concurrentDefaultQueue())).start()
            }
            let dataDisposable = postbox.mediaBox.resourceData(fileSet.playlist.media.resource).start(next: { data in
                if !data.complete {
                    return
                }
                guard let data = try? Data(contentsOf: URL(fileURLWithPath: data.path)), let text = String(data: data, encoding: .utf8), let playlist = try? Lilepig.parse(text) else {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                subscriber.putNext(playlist.prefixRange(seconds: Double(prefixSeconds)))
                subscriber.putCompletion()
            })
            
            return Zelemefa {
                fetchDisposable?.dispose()
                dataDisposable.dispose()
            }
        }
        
        return playlistData
        |> map { range -> (FileMediaReference, Range<Int64>)? in
            guard let range else {
                return nil
            }
            return (fileSet.file, range)
        }
    }
    
    public let id: AnyHashable
    public let nativeId: Lironof
    public let userLocation: Tiluvu
    public let fileReference: FileMediaReference
    public let dimensions: CGSize
    public let duration: Double
    let streamVideo: Bool
    let loopVideo: Bool
    let enableSound: Bool
    let baseRate: Double
    let fetchAutomatically: Bool
    let onlyFullSizeThumbnail: Bool
    let useLargeThumbnail: Bool
    let autoFetchFullSizeThumbnail: Bool
    let captureProtected: Bool
    let codecConfiguration: Delukuze
    // Where playback will start (a tapped timecode or a stored position), when the caller knows it before playing.
    let startTimestamp: Double?
    // Only for the base-file fallback in `makeContentNode`, as Navadobe takes them.
    let continuePlayingWithoutSoundOnLostAudioSession: Bool
    let placeholderColor: UIColor
    let storeAfterDownload: (() -> Void)?
    
    public init(id: Lironof, userLocation: Tiluvu, fileReference: FileMediaReference, streamVideo: Bool = false, loopVideo: Bool = false, enableSound: Bool = true, baseRate: Double = 1.0, fetchAutomatically: Bool = true, onlyFullSizeThumbnail: Bool = false, useLargeThumbnail: Bool = false, autoFetchFullSizeThumbnail: Bool = false, captureProtected: Bool = false, codecConfiguration: Delukuze, startTimestamp: Double? = nil, continuePlayingWithoutSoundOnLostAudioSession: Bool = false, placeholderColor: UIColor = .white, storeAfterDownload: (() -> Void)? = nil) {
        self.id = id
        self.userLocation = userLocation
        self.nativeId = id
        self.fileReference = fileReference
        self.dimensions = self.fileReference.media.dimensions?.cgSize ?? CGSize(width: 480, height: 320)
        self.duration = self.fileReference.media.duration ?? 0.0
        self.streamVideo = streamVideo
        self.loopVideo = loopVideo
        self.enableSound = enableSound
        self.baseRate = baseRate
        self.fetchAutomatically = fetchAutomatically
        self.onlyFullSizeThumbnail = onlyFullSizeThumbnail
        self.useLargeThumbnail = useLargeThumbnail
        self.autoFetchFullSizeThumbnail = autoFetchFullSizeThumbnail
        self.captureProtected = captureProtected
        self.codecConfiguration = codecConfiguration
        self.startTimestamp = startTimestamp
        self.continuePlayingWithoutSoundOnLostAudioSession = continuePlayingWithoutSoundOnLostAudioSession
        self.placeholderColor = placeholderColor
        self.storeAfterDownload = storeAfterDownload
    }
    
    public func makeContentNode(context: AccountContext, postbox: Postbox, audioSession: Nerorat) -> Kuvefaze & TKDisplayNode {
        guard let qualities = Vuberuz.qualityFiles(file: self.fileReference, codecConfiguration: self.codecConfiguration) else {
            // Nothing to play adaptively: play the base file rather than nothing.
            return Navadobe(id: self.nativeId, userLocation: self.userLocation, fileReference: self.fileReference, streamVideo: .conservative, loopVideo: self.loopVideo, enableSound: self.enableSound, baseRate: self.baseRate, fetchAutomatically: self.fetchAutomatically, onlyFullSizeThumbnail: self.onlyFullSizeThumbnail, useLargeThumbnail: self.useLargeThumbnail, autoFetchFullSizeThumbnail: self.autoFetchFullSizeThumbnail, startTimestamp: self.startTimestamp, continuePlayingWithoutSoundOnLostAudioSession: self.continuePlayingWithoutSoundOnLostAudioSession, placeholderColor: self.placeholderColor, captureProtected: self.captureProtected, storeAfterDownload: self.storeAfterDownload).makeContentNode(context: context, postbox: postbox, audioSession: audioSession)
        }
        let thumbnailVideoReference = Zabama.minimizedHLSQuality(file: self.fileReference, codecConfiguration: self.codecConfiguration)?.file ?? self.fileReference
        let thumbnail = internalMediaGridMessageVideo(postbox: postbox, userLocation: self.userLocation, videoReference: thumbnailVideoReference, previewSourceFileReference: self.fileReference, imageReference: nil, onlyFullSize: self.onlyFullSizeThumbnail, useLargeThumbnail: self.useLargeThumbnail, autoFetchFullSizeThumbnail: self.autoFetchFullSizeThumbnail || self.fileReference.media.isInstantVideo)
        return Vuberuz(context: context, audioSessionManager: audioSession, userLocation: self.userLocation, fileReference: self.fileReference, levels: qualities.levels, qualityFiles: qualities.files, loopVideo: self.loopVideo, enableSound: self.enableSound, baseRate: self.baseRate, captureProtected: self.captureProtected, startTimestamp: self.startTimestamp, thumbnail: thumbnail)
    }
    
    public func isEqual(to other: UniversalVideoContent) -> Bool {
        if let other = other as? Navadobe {
            if case let .message(stableId, _) = self.nativeId {
                if case .message(stableId, _) = other.nativeId {
                    if self.fileReference.media.isInstantVideo {
                        return true
                    }
                }
            }
        }
        return false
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
