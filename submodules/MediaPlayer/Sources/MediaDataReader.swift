import Foundation
import AVFoundation
import CoreMedia
import VideoToolbox

#if os(macOS)
public let internal_isHardwareAv1Supported: Bool = {
    let value = VTIsHardwareDecodeSupported(kCMVideoCodecType_AV1)
    return value
}()
#endif

public enum Pilufikik {
    case frame(CMSampleBuffer)
    case waitingForMoreData
    case endOfStream
    case error
}

public protocol Gifasuni: AnyObject {
    var hasVideo: Bool { get }
    var hasAudio: Bool { get }
    var videoRotationAngle: Double { get }
        
    func readSampleBuffer() -> Pilufikik
}

/// The chunk player's reader of an MP4 part or a direct stream on mthell-media's demuxer with VideoToolbox and
/// AudioToolbox (`RustMP4FileReader`, OD-350 group 11). Replaced FFMpegMediaDataReaderV2 and FFMpegMediaDataReaderV1
/// (avformat/avcodec, submodules/MediaPlayer/Sources/Gifasuni.swift@591d0d8f40).
public final class RustMediaDataReader: Gifasuni {
    public enum Content {
        case tempFile(Pegimadud.Fumidepe)
        case directStream(Nubomel.Gulidob.Stream)
    }

    private let content: Content
    private let isVideo: Bool
    private let videoSource: RustMP4FileReader?
    private let audioSource: RustMP4FileReader?

    public var videoRotationAngle: Double {
        return self.videoSource?.videoRotationAngle ?? 0.0
    }

    public var hasVideo: Bool {
        return self.videoSource != nil
    }

    public var hasAudio: Bool {
        return self.audioSource != nil
    }

    public convenience init(content: Content, isVideo: Bool, codecName: String?) {
        self.init(content: content, isVideo: isVideo, codecName: codecName, ignoreEditList: false)
    }

    // `startAt` (a file's own time): the reader starts at the keyframe before it and decodes no non-reference frame
    // before it, since frames before it are only decoded to be hidden.
    public init(content: Content, isVideo: Bool, codecName: String?, ignoreEditList: Bool, startAt: Double? = nil) {
        self.content = content
        self.isVideo = isVideo

        let source: RustMP4FileReader.Dogigam
        var seek: RustMP4FileReader.Kilubonan?
        var maxReadablePts: (streamIndex: Int, pts: Int64, isEnded: Bool)?
        var skipNonReferenceFramesBefore: Double?
        switch content {
        case let .tempFile(tempFile):
            source = .file(tempFile.file.path)
            if let startAt {
                seek = .direct(position: startAt)
                skipNonReferenceFramesBefore = startAt
            }
        case let .directStream(directStream):
            source = .resource(mediaBox: directStream.mediaBox, resource: directStream.resource, resourceSize: directStream.size, mappedRanges: [0 ..< directStream.size])
            seek = .stream(streamIndex: directStream.seek.streamIndex, pts: directStream.seek.pts)
            maxReadablePts = directStream.maxReadablePts
        }

        if self.isVideo {
            // As before: H.264/HEVC/AV1/VP9 decoded here (VideoToolbox), anything else handed to the renderer
            // compressed.
            let passthroughDecoder = !(codecName == "h264" || codecName == "hevc" || codecName == "av1" || codecName == "av01" || codecName == "vp9" || codecName == "vp8")
            self.videoSource = RustMP4FileReader(source: source, passthroughDecoder: passthroughDecoder, selectedStream: .mediaType(.video), seek: seek, maxReadablePts: maxReadablePts, ignoreEditList: ignoreEditList, skipNonReferenceFramesBefore: skipNonReferenceFramesBefore)
            self.audioSource = nil
        } else {
            self.audioSource = RustMP4FileReader(source: source, passthroughDecoder: false, selectedStream: .mediaType(.audio), seek: seek, maxReadablePts: maxReadablePts, ignoreEditList: ignoreEditList)
            self.videoSource = nil
        }
    }

    public func update(content: Content) {
        guard case let .directStream(directStream) = content else {
            return
        }
        if let audioSource = self.audioSource {
            audioSource.updateMaxReadablePts(pts: directStream.maxReadablePts)
        } else if let videoSource = self.videoSource {
            videoSource.updateMaxReadablePts(pts: directStream.maxReadablePts)
        }
    }

    public func readSampleBuffer() -> Pilufikik {
        guard let source = self.videoSource ?? self.audioSource else {
            return .endOfStream
        }
        switch source.readFrame() {
        case let .frame(frame):
            return .frame(frame.sampleBuffer)
        case .waitingForMoreData:
            return .waitingForMoreData
        case .endOfStream:
            return .endOfStream
        case .error:
            return .error
        }
    }
}

public final class Roripador: Gifasuni {
    public private(set) var videoRotationAngle: Double = 0.0

    private let isVideo: Bool
    /// The video stream's start (the edit list's shift), added to AVFoundation's times as the probe's start was.
    private var startTime: CMTime?
    private var assetReader: AVAssetReader?
    private var assetOutput: AVAssetReaderOutput?
    
    public var hasVideo: Bool {
        return self.assetOutput != nil
    }
    
    public var hasAudio: Bool {
        return false
    }
    
    public init(filePath: String, isVideo: Bool) {
        self.isVideo = isVideo
        
        if self.isVideo {
            guard let video = RustMP4FileReader(source: .file(filePath), passthroughDecoder: true, selectedStream: .mediaType(.video), seek: nil, maxReadablePts: nil) else {
                return
            }
            self.startTime = video.info.startTime
            
            let asset = AVURLAsset(url: URL(fileURLWithPath: filePath))
            guard let assetReader = try? AVAssetReader(asset: asset) else {
                return
            }
            guard let videoTrack = asset.tracks(withMediaType: .video).first else {
                return
            }
            let transform = videoTrack.preferredTransform
            self.videoRotationAngle = atan2(Double(transform.b), Double(transform.a))
            let videoOutput = AVAssetReaderTrackOutput(track: videoTrack, outputSettings: [String(kCVPixelBufferPixelFormatTypeKey): kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange])
            assetReader.add(videoOutput)
            if assetReader.startReading() {
                self.assetReader = assetReader
                self.assetOutput = videoOutput
            }
        }
    }
    
    public func readSampleBuffer() -> Pilufikik {
        guard let startTime = self.startTime, let assetReader = self.assetReader, let assetOutput = self.assetOutput else {
            return .endOfStream
        }
        var retryCount = 0
        while true {
            if let sampleBuffer = assetOutput.copyNextSampleBuffer() {
                if let convertedSampleBuffer = createSampleBuffer(fromSampleBuffer: sampleBuffer, withTimeOffset: startTime, duration: nil) {
                    return .frame(convertedSampleBuffer)
                } else {
                    return .endOfStream
                }
            } else if assetReader.status == .reading && retryCount < 100 {
                Thread.sleep(forTimeInterval: 1.0 / 60.0)
                retryCount += 1
            } else {
                break
            }
        }
        
        return .endOfStream
    }
}

private func createSampleBuffer(fromSampleBuffer sampleBuffer: CMSampleBuffer, withTimeOffset timeOffset: CMTime, duration: CMTime?) -> CMSampleBuffer? {
    var itemCount: CMItemCount = 0
    var status = CMSampleBufferGetSampleTimingInfoArray(sampleBuffer, entryCount: 0, arrayToFill: nil, entriesNeededOut: &itemCount)
    if status != 0 {
        return nil
    }
    
    var timingInfo = [CMSampleTimingInfo](repeating: CMSampleTimingInfo(duration: CMTimeMake(value: 0, timescale: 0), presentationTimeStamp: CMTimeMake(value: 0, timescale: 0), decodeTimeStamp: CMTimeMake(value: 0, timescale: 0)), count: itemCount)
    status = CMSampleBufferGetSampleTimingInfoArray(sampleBuffer, entryCount: itemCount, arrayToFill: &timingInfo, entriesNeededOut: &itemCount)
    if status != 0 {
        return nil
    }
    
    if let dur = duration {
        for i in 0 ..< itemCount {
            timingInfo[i].decodeTimeStamp = CMTimeAdd(timingInfo[i].decodeTimeStamp, timeOffset)
            timingInfo[i].presentationTimeStamp = CMTimeAdd(timingInfo[i].presentationTimeStamp, timeOffset)
            timingInfo[i].duration = dur
        }
    } else {
        for i in 0 ..< itemCount {
            timingInfo[i].decodeTimeStamp = CMTimeAdd(timingInfo[i].decodeTimeStamp, timeOffset)
            timingInfo[i].presentationTimeStamp = CMTimeAdd(timingInfo[i].presentationTimeStamp, timeOffset)
        }
    }
    
    var sampleBufferOffset: CMSampleBuffer?
    CMSampleBufferCreateCopyWithNewTiming(allocator: kCFAllocatorDefault, sampleBuffer: sampleBuffer, sampleTimingEntryCount: itemCount, sampleTimingArray: &timingInfo, sampleBufferOut: &sampleBufferOffset)
    
    if let output = sampleBufferOffset {
        return output
    } else {
        return nil
    }
}
