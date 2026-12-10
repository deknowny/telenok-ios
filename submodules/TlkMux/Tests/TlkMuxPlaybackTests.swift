import XCTest
import AVFoundation
import VideoToolbox
import TlkMux

/// Real encoder output (VideoToolbox H.264 with B-frames, AVAudioConverter AAC) muxed by TlkMuxWriter and read back
/// by AVFoundation: every frame decodes, the edit lists hide AAC priming and the reorder delay, durations are right.
final class TlkMuxPlaybackTests: XCTestCase {
    private final class Collected: @unchecked Sendable {
        let lock = NSLock()
        var frames: [(data: Data, pts: CMTime, isKeyframe: Bool, configuration: Data?)] = []
    }

    private static let frameCount = 45
    private static let frameRate: Int32 = 30
    private static let width = 320
    private static let height = 240
    private static let sampleRate = 44100.0

    private func encodeVideo() throws -> [(data: Data, pts: CMTime, isKeyframe: Bool, configuration: Data?)] {
        var session: VTCompressionSession?
        let status = VTCompressionSessionCreate(allocator: nil, width: Int32(TlkMuxPlaybackTests.width), height: Int32(TlkMuxPlaybackTests.height), codecType: kCMVideoCodecType_H264, encoderSpecification: nil, imageBufferAttributes: nil, compressedDataAllocator: nil, outputCallback: nil, refcon: nil, compressionSessionOut: &session)
        let compression = try XCTUnwrap(session)
        XCTAssertEqual(status, noErr)
        VTSessionSetProperty(compression, key: kVTCompressionPropertyKey_AllowFrameReordering, value: kCFBooleanTrue)
        VTSessionSetProperty(compression, key: kVTCompressionPropertyKey_ProfileLevel, value: kVTProfileLevel_H264_High_AutoLevel)
        VTSessionSetProperty(compression, key: kVTCompressionPropertyKey_MaxKeyFrameInterval, value: 30 as CFNumber)
        VTCompressionSessionPrepareToEncodeFrames(compression)

        let collected = Collected()
        for index in 0 ..< TlkMuxPlaybackTests.frameCount {
            var pixelBuffer: CVPixelBuffer?
            CVPixelBufferCreate(nil, TlkMuxPlaybackTests.width, TlkMuxPlaybackTests.height, kCVPixelFormatType_32BGRA, nil, &pixelBuffer)
            let buffer = try XCTUnwrap(pixelBuffer)
            CVPixelBufferLockBaseAddress(buffer, [])
            if let base = CVPixelBufferGetBaseAddress(buffer) {
                memset(base, Int32(index * 5 & 0xff), CVPixelBufferGetDataSize(buffer))
            }
            CVPixelBufferUnlockBaseAddress(buffer, [])
            let pts = CMTime(value: CMTimeValue(index), timescale: TlkMuxPlaybackTests.frameRate)
            VTCompressionSessionEncodeFrame(compression, imageBuffer: buffer, presentationTimeStamp: pts, duration: .invalid, frameProperties: nil, infoFlagsOut: nil) { status, _, sampleBuffer in
                guard status == noErr, let sampleBuffer, let dataBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else {
                    return
                }
                var configuration: Data?
                if let format = CMSampleBufferGetFormatDescription(sampleBuffer), let atoms = CMFormatDescriptionGetExtension(format, extensionKey: kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms) as? [String: Any] {
                    configuration = atoms["avcC"] as? Data
                }
                let length = CMBlockBufferGetDataLength(dataBuffer)
                var data = Data(count: length)
                _ = data.withUnsafeMutableBytes { bytes in
                    CMBlockBufferCopyDataBytes(dataBuffer, atOffset: 0, dataLength: length, destination: bytes.baseAddress!)
                }
                var isKeyframe = true
                if let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[CFString: Any]], let first = attachments.first {
                    isKeyframe = !((first[kCMSampleAttachmentKey_NotSync] as? Bool) ?? false)
                }
                collected.lock.lock()
                collected.frames.append((data, CMSampleBufferGetPresentationTimeStamp(sampleBuffer), isKeyframe, configuration))
                collected.lock.unlock()
            }
        }
        VTCompressionSessionCompleteFrames(compression, untilPresentationTimeStamp: .invalid)
        VTCompressionSessionInvalidate(compression)
        collected.lock.lock()
        defer {
            collected.lock.unlock()
        }
        return collected.frames
    }

    private func encodeAudio(seconds: Double) throws -> (packets: [Data], priming: Int64, configuration: Data) {
        let pcmFormat = try XCTUnwrap(AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: TlkMuxPlaybackTests.sampleRate, channels: 2, interleaved: false))
        let frames = AVAudioFrameCount(seconds * TlkMuxPlaybackTests.sampleRate)
        let input = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: pcmFormat, frameCapacity: frames))
        input.frameLength = frames
        for channel in 0 ..< 2 {
            let samples = input.floatChannelData![channel]
            for index in 0 ..< Int(frames) {
                samples[index] = Float(sin(Double(index) * 2.0 * Double.pi * 440.0 / TlkMuxPlaybackTests.sampleRate) * 0.3)
            }
        }
        var description = AudioStreamBasicDescription(mSampleRate: TlkMuxPlaybackTests.sampleRate, mFormatID: kAudioFormatMPEG4AAC, mFormatFlags: 0, mBytesPerPacket: 0, mFramesPerPacket: 1024, mBytesPerFrame: 0, mChannelsPerFrame: 2, mBitsPerChannel: 0, mReserved: 0)
        let aacFormat = try XCTUnwrap(AVAudioFormat(streamDescription: &description))
        let converter = try XCTUnwrap(AVAudioConverter(from: pcmFormat, to: aacFormat))
        converter.bitRate = 64000
        let leading = Int64(converter.primeInfo.leadingFrames)
        let priming = leading > 0 ? leading : 2112

        var packets: [Data] = []
        var supplied = false
        while true {
            let output = AVAudioCompressedBuffer(format: aacFormat, packetCapacity: 32, maximumPacketSize: max(converter.maximumOutputPacketSize, 2048))
            var error: NSError?
            let result = converter.convert(to: output, error: &error) { _, status in
                if supplied {
                    status.pointee = .endOfStream
                    return nil
                }
                supplied = true
                status.pointee = .haveData
                return input
            }
            if let descriptions = output.packetDescriptions {
                for index in 0 ..< Int(output.packetCount) {
                    let packet = descriptions[index]
                    packets.append(Data(bytes: output.data.advanced(by: Int(packet.mStartOffset)), count: Int(packet.mDataByteSize)))
                }
            }
            if result != .haveData || output.packetCount == 0 {
                break
            }
        }
        // AAC LC, 44100 Hz (index 4), two channels.
        return (packets, priming, Data([0x12, 0x10]))
    }

    func testAVFoundationPlaysTheFile() async throws {
        let frames = try self.encodeVideo()
        XCTAssertEqual(frames.count, TlkMuxPlaybackTests.frameCount)
        let configuration = try XCTUnwrap(frames.first?.configuration)
        let audio = try self.encodeAudio(seconds: 1.5)

        let path = NSTemporaryDirectory() + "tlkmux-play-\(UUID().uuidString).mp4"
        defer {
            try? FileManager.default.removeItem(atPath: path)
        }
        let writer = try XCTUnwrap(TlkMuxWriter(path: path, reservedMoovSize: 32 * 1024))
        let video = writer.addVideoTrack(codec: .h264, width: Int32(TlkMuxPlaybackTests.width), height: Int32(TlkMuxPlaybackTests.height), configuration: configuration, timescale: 90000)
        let sound = writer.addAudioTrack(sampleRate: 44100, channels: 2, bitrate: 64000, priming: Int32(audio.priming), configuration: audio.configuration)
        XCTAssertTrue(writer.writeHeader())

        // DTS as MediaEditorVideoStreamingWriter makes it: the sorted PTS shifted by the reorder depth.
        let frameTicks: Int64 = 3000
        let pts = frames.map { CMTimeConvertScale($0.pts, timescale: 90000, method: .roundHalfAwayFromZero).value }
        let sorted = pts.sorted()
        var depth = 0
        for (index, value) in pts.enumerated() {
            depth = max(depth, index - (sorted.firstIndex(of: value) ?? index))
        }
        var packets: [(track: Int, data: Data, pts: Int64, dts: Int64, duration: Int64, key: Bool, seconds: Double)] = []
        for (index, frame) in frames.enumerated() {
            let dts = index < depth ? sorted[0] - Int64(depth - index) * frameTicks : sorted[index - depth]
            packets.append((video, frame.data, pts[index], min(dts, pts[index]), frameTicks, frame.isKeyframe, Double(dts) / 90000.0))
        }
        let expectedSamples = Int64(1.5 * TlkMuxPlaybackTests.sampleRate)
        for (index, data) in audio.packets.enumerated() {
            let packetPts = Int64(index) * 1024 - audio.priming
            let duration = max(1, min(1024, expectedSamples - packetPts))
            packets.append((sound, data, packetPts, packetPts, duration, true, Double(packetPts) / TlkMuxPlaybackTests.sampleRate))
        }
        packets.sort { $0.seconds < $1.seconds }
        for packet in packets {
            XCTAssertTrue(writer.writePacket(track: packet.track, data: packet.data, pts: packet.pts, dts: packet.dts, duration: packet.duration, isKeyframe: packet.key), writer.lastError ?? "")
        }
        XCTAssertTrue(writer.finish(), writer.lastError ?? "")
        XCTAssertFalse(writer.wroteMoovAtEnd)

        let asset = AVURLAsset(url: URL(fileURLWithPath: path))
        let duration = try await asset.load(.duration)
        XCTAssertEqual(duration.seconds, 1.5, accuracy: 0.01)
        let videoTracks = try await asset.loadTracks(withMediaType: .video)
        let audioTracks = try await asset.loadTracks(withMediaType: .audio)
        XCTAssertEqual(videoTracks.count, 1)
        XCTAssertEqual(audioTracks.count, 1)
        let videoRange = try await videoTracks[0].load(.timeRange)
        XCTAssertEqual(videoRange.start.seconds, 0.0, accuracy: 0.001)
        XCTAssertEqual(videoRange.duration.seconds, 1.5, accuracy: 0.001)
        let audioRange = try await audioTracks[0].load(.timeRange)
        XCTAssertEqual(audioRange.start.seconds, 0.0, accuracy: 0.001)
        XCTAssertEqual(audioRange.duration.seconds, 1.5, accuracy: 0.001)

        let reader = try AVAssetReader(asset: asset)
        let videoOutput = AVAssetReaderTrackOutput(track: videoTracks[0], outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
        let audioOutput = AVAssetReaderTrackOutput(track: audioTracks[0], outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true, AVLinearPCMIsNonInterleaved: false, AVLinearPCMIsBigEndianKey: false])
        reader.add(videoOutput)
        reader.add(audioOutput)
        XCTAssertTrue(reader.startReading())
        var decodedFrames: [Double] = []
        while let sample = videoOutput.copyNextSampleBuffer() {
            if CMSampleBufferGetImageBuffer(sample) != nil {
                decodedFrames.append(CMSampleBufferGetPresentationTimeStamp(sample).seconds)
            }
        }
        var decodedAudio = 0
        var firstAudio: Double?
        var leftChannel: [Float] = []
        while let sample = audioOutput.copyNextSampleBuffer() {
            if firstAudio == nil {
                firstAudio = CMSampleBufferGetPresentationTimeStamp(sample).seconds
            }
            decodedAudio += CMSampleBufferGetNumSamples(sample)
            if leftChannel.count < 4096, let block = CMSampleBufferGetDataBuffer(sample) {
                let length = CMBlockBufferGetDataLength(block)
                var floats = [Float](repeating: 0, count: length / 4)
                _ = floats.withUnsafeMutableBytes { bytes in
                    CMBlockBufferCopyDataBytes(block, atOffset: 0, dataLength: length, destination: bytes.baseAddress!)
                }
                for index in stride(from: 0, to: floats.count, by: 2) {
                    leftChannel.append(floats[index])
                }
            }
        }
        XCTAssertEqual(reader.status, .completed, reader.error.map { "\($0)" } ?? "")
        XCTAssertEqual(decodedFrames.count, TlkMuxPlaybackTests.frameCount)
        XCTAssertEqual(decodedFrames.first ?? -1, 0.0, accuracy: 0.001)
        XCTAssertEqual(decodedFrames, decodedFrames.sorted())
        XCTAssertEqual(firstAudio ?? -1, 0.0, accuracy: 0.001)
        XCTAssertEqual(Double(decodedAudio), 1.5 * TlkMuxPlaybackTests.sampleRate, accuracy: 1.0)
        // The sound starts where the input started: a shift by the priming (2112 samples, a quarter of a 440 Hz
        // period off) would miss the sine by up to 0.13.
        XCTAssertGreaterThan(leftChannel.count, 2048)
        var largestError: Float = 0
        for index in 512 ..< 2048 {
            let expected = Float(sin(Double(index) * 2.0 * Double.pi * 440.0 / TlkMuxPlaybackTests.sampleRate) * 0.3)
            largestError = max(largestError, abs(leftChannel[index] - expected))
        }
        XCTAssertLessThan(largestError, 0.05)
    }
}
