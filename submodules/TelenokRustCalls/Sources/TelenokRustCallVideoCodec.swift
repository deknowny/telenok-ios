import Foundation
import CoreMedia
import CoreVideo
import VideoToolbox
import TelenokRustCallsCore

/// The call's outgoing video on Apple's frameworks only (OD-350; docs/calls-rust.md, step 3):
/// VTCompressionSession, H.264 constrained baseline (what the engine negotiates: profile-level-id
/// 42e01f, packetization mode 1), realtime, no frame reordering. Access units go out in Annex B with
/// SPS/PPS in front of every keyframe, as str0m packetizes them.
///
/// Everything on `queue` (the engine's); `encode` takes frames from anywhere through the engine.
final class TelenokRustCallVideoEncoder {
    /// An access unit (Annex B), its RTP time (90 kHz) and rotation, on `queue`.
    var onAccessUnit: ((Data, UInt64, UInt16) -> Void)?

    private let queue: DispatchQueue
    private let profile: TelenokRustCallVideoProfile
    private var session: VTCompressionSession?
    private var sessionSize: (width: Int, height: Int) = (0, 0)
    private var clock = TelenokRustCallVideoClock()
    private var keyframeRequested = true
    private var isStopped = false

    init(queue: DispatchQueue, profile: TelenokRustCallVideoProfile = .standard) {
        self.queue = queue
        self.profile = profile
    }

    deinit {
        if let session = self.session {
            VTCompressionSessionInvalidate(session)
        }
    }

    /// The peer asked for one (PLI), or video just started: the next frame is an IDR.
    func requestKeyframe() {
        self.keyframeRequested = true
    }

    /// One captured frame, `rotation` degrees clockwise, captured at `seconds` (host clock).
    func encode(_ pixelBuffer: CVPixelBuffer, rotation: UInt16, seconds: Double) {
        if self.isStopped {
            return
        }
        let size = self.profile.encodedSize(width: CVPixelBufferGetWidth(pixelBuffer), height: CVPixelBufferGetHeight(pixelBuffer))
        guard size.width > 0, size.height > 0 else {
            return
        }
        if self.session == nil || self.sessionSize != size {
            self.makeSession(size)
        }
        guard let session = self.session else {
            return
        }
        let rtpTime = self.clock.rtpTime(seconds: seconds)
        var properties: CFDictionary?
        if self.keyframeRequested {
            self.keyframeRequested = false
            properties = [kVTEncodeFrameOptionKey_ForceKeyFrame as String: true] as CFDictionary
        }
        let presentation = CMTime(value: CMTimeValue(rtpTime), timescale: CMTimeScale(TelenokRustCallVideoClock.rate))
        let queue = self.queue
        let status = VTCompressionSessionEncodeFrame(
            session,
            imageBuffer: pixelBuffer,
            presentationTimeStamp: presentation,
            duration: .invalid,
            frameProperties: properties,
            infoFlagsOut: nil,
            outputHandler: { [weak self] status, _, sampleBuffer in
                guard status == noErr, let sampleBuffer, let unit = TelenokRustCallVideoEncoder.annexB(sampleBuffer) else {
                    return
                }
                queue.async {
                    self?.onAccessUnit?(unit, rtpTime, rotation)
                }
            }
        )
        if status != noErr {
            // A broken session (e.g. after the app was in the background): a new one next frame.
            self.dropSession()
        }
    }

    func stop() {
        self.isStopped = true
        self.dropSession()
    }

    private func makeSession(_ size: (width: Int, height: Int)) {
        self.dropSession()
        var created: VTCompressionSession?
        let status = VTCompressionSessionCreate(
            allocator: kCFAllocatorDefault,
            width: Int32(size.width),
            height: Int32(size.height),
            codecType: kCMVideoCodecType_H264,
            encoderSpecification: nil,
            imageBufferAttributes: nil,
            compressedDataAllocator: nil,
            outputCallback: nil,
            refcon: nil,
            compressionSessionOut: &created
        )
        guard status == noErr, let session = created else {
            return
        }
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_RealTime, value: kCFBooleanTrue)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_ProfileLevel, value: kVTProfileLevel_H264_ConstrainedBaseline_AutoLevel)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_AllowFrameReordering, value: kCFBooleanFalse)
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_AverageBitRate, value: NSNumber(value: self.profile.bitrate))
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_ExpectedFrameRate, value: NSNumber(value: self.profile.framesPerSecond))
        VTSessionSetProperty(session, key: kVTCompressionPropertyKey_MaxKeyFrameIntervalDuration, value: NSNumber(value: self.profile.keyframeIntervalSeconds))
        VTCompressionSessionPrepareToEncodeFrames(session)
        self.session = session
        self.sessionSize = size
        // A new size means new SPS/PPS: the peer's decoder needs a keyframe.
        self.keyframeRequested = true
    }

    private func dropSession() {
        if let session = self.session {
            VTCompressionSessionCompleteFrames(session, untilPresentationTimeStamp: .invalid)
            VTCompressionSessionInvalidate(session)
        }
        self.session = nil
        self.sessionSize = (0, 0)
    }

    /// An encoded sample (AVCC) → Annex B, SPS and PPS in front of keyframes.
    private static func annexB(_ sampleBuffer: CMSampleBuffer) -> Data? {
        guard let block = CMSampleBufferGetDataBuffer(sampleBuffer) else {
            return nil
        }
        var length = 0
        var pointer: UnsafeMutablePointer<CChar>?
        guard CMBlockBufferGetDataPointer(block, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &pointer) == kCMBlockBufferNoErr, let pointer else {
            return nil
        }
        let avcc = Data(bytes: pointer, count: length)
        var unit = Data()
        if TelenokRustCallVideoEncoder.isKeyframe(sampleBuffer), let format = CMSampleBufferGetFormatDescription(sampleBuffer) {
            for index in 0 ..< 2 {
                var setPointer: UnsafePointer<UInt8>?
                var setSize = 0
                if CMVideoFormatDescriptionGetH264ParameterSetAtIndex(format, parameterSetIndex: index, parameterSetPointerOut: &setPointer, parameterSetSizeOut: &setSize, parameterSetCountOut: nil, nalUnitHeaderLengthOut: nil) == noErr, let setPointer {
                    unit.append(contentsOf: TelenokRustCallAnnexB.startCode)
                    unit.append(setPointer, count: setSize)
                }
            }
        }
        guard let frame = TelenokRustCallAnnexB.annexB(fromAVCC: avcc) else {
            return nil
        }
        unit.append(frame)
        return unit
    }

    private static func isKeyframe(_ sampleBuffer: CMSampleBuffer) -> Bool {
        guard let attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, createIfNecessary: false) as? [[CFString: Any]], let first = attachments.first else {
            return true
        }
        return (first[kCMSampleAttachmentKey_NotSync] as? Bool) != true
    }
}

/// The call's incoming video: Annex B access units from the engine → VTDecompressionSession →
/// NV12 pixel buffers (full range, Metal-compatible, as tgcalls' decoder gives the call screen).
/// TelenokRustCallDecodeGate decides when to (re)configure and when to ask for a keyframe.
///
/// Everything on `queue` (the engine's).
final class TelenokRustCallVideoDecoder {
    /// A decoded frame and its rotation (degrees clockwise), on `queue`.
    var onFrame: ((CVPixelBuffer, UInt16) -> Void)?
    /// The decoder has no usable reference: ask the peer for a keyframe, on `queue`.
    var onNeedKeyframe: (() -> Void)?

    private let queue: DispatchQueue
    private var gate = TelenokRustCallDecodeGate()
    private var format: CMVideoFormatDescription?
    private var session: VTDecompressionSession?

    init(queue: DispatchQueue) {
        self.queue = queue
    }

    deinit {
        if let session = self.session {
            VTDecompressionSessionInvalidate(session)
        }
    }

    func decode(_ accessUnit: Data, rotation: UInt16) {
        switch self.gate.accept(accessUnit) {
        case .dropAndRequestKeyframe:
            self.onNeedKeyframe?()
            return
        case let .configureAndDecode(sps, pps):
            if !self.configure(sps: sps, pps: pps) {
                self.failed()
                return
            }
        case .decode:
            break
        }
        guard let session = self.session, let format = self.format else {
            self.failed()
            return
        }
        guard let sample = TelenokRustCallVideoDecoder.sample(TelenokRustCallAnnexB.avcc(fromAnnexB: accessUnit), format: format) else {
            return
        }
        let queue = self.queue
        let status = VTDecompressionSessionDecodeFrame(session, sampleBuffer: sample, flags: [], infoFlagsOut: nil, outputHandler: { [weak self] status, _, imageBuffer, _, _ in
            queue.async {
                guard let self else {
                    return
                }
                if status == noErr, let imageBuffer {
                    self.onFrame?(imageBuffer, rotation)
                } else {
                    self.failed()
                }
            }
        })
        if status != noErr {
            self.failed()
        }
    }

    func stop() {
        if let session = self.session {
            VTDecompressionSessionInvalidate(session)
        }
        self.session = nil
        self.format = nil
    }

    private func failed() {
        self.gate.decodeFailed()
        self.onNeedKeyframe?()
    }

    private func configure(sps: Data, pps: Data) -> Bool {
        self.stop()
        var created: CMVideoFormatDescription?
        let status: OSStatus = sps.withUnsafeBytes { spsRaw in
            pps.withUnsafeBytes { ppsRaw in
                guard let spsBase = spsRaw.bindMemory(to: UInt8.self).baseAddress, let ppsBase = ppsRaw.bindMemory(to: UInt8.self).baseAddress else {
                    return -1
                }
                let pointers: [UnsafePointer<UInt8>] = [spsBase, ppsBase]
                let sizes: [Int] = [sps.count, pps.count]
                return CMVideoFormatDescriptionCreateFromH264ParameterSets(allocator: kCFAllocatorDefault, parameterSetCount: 2, parameterSetPointers: pointers, parameterSetSizes: sizes, nalUnitHeaderLength: 4, formatDescriptionOut: &created)
            }
        }
        guard status == noErr, let format = created else {
            return false
        }
        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any](),
            kCVPixelBufferMetalCompatibilityKey as String: true,
        ]
        var session: VTDecompressionSession?
        let sessionStatus = VTDecompressionSessionCreate(allocator: kCFAllocatorDefault, formatDescription: format, decoderSpecification: nil, imageBufferAttributes: attributes as CFDictionary, outputCallback: nil, decompressionSessionOut: &session)
        guard sessionStatus == noErr, let session else {
            return false
        }
        VTSessionSetProperty(session, key: kVTDecompressionPropertyKey_RealTime, value: kCFBooleanTrue)
        self.format = format
        self.session = session
        return true
    }

    /// AVCC bytes → a ready sample buffer of `format`.
    private static func sample(_ avcc: Data, format: CMVideoFormatDescription) -> CMSampleBuffer? {
        guard !avcc.isEmpty else {
            return nil
        }
        var block: CMBlockBuffer?
        guard CMBlockBufferCreateWithMemoryBlock(allocator: kCFAllocatorDefault, memoryBlock: nil, blockLength: avcc.count, blockAllocator: kCFAllocatorDefault, customBlockSource: nil, offsetToData: 0, dataLength: avcc.count, flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block) == kCMBlockBufferNoErr, let block else {
            return nil
        }
        let copied = avcc.withUnsafeBytes { raw -> OSStatus in
            guard let base = raw.baseAddress else {
                return -1
            }
            return CMBlockBufferReplaceDataBytes(with: base, blockBuffer: block, offsetIntoDestination: 0, dataLength: avcc.count)
        }
        guard copied == kCMBlockBufferNoErr else {
            return nil
        }
        var sample: CMSampleBuffer?
        var size = avcc.count
        guard CMSampleBufferCreateReady(allocator: kCFAllocatorDefault, dataBuffer: block, formatDescription: format, sampleCount: 1, sampleTimingEntryCount: 0, sampleTimingArray: nil, sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sample) == noErr else {
            return nil
        }
        return sample
    }
}
