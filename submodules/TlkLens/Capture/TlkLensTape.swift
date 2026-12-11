import Foundation
import UIKit
import AVFoundation
import CoreMedia
import CoreImage
import TlkReactive
import TlkLens

/// One clip being written to an MP4 file. Frames and samples arrive from the capture queues and are written on the
/// tape's own queue; the writer starts with the first frame after `begin()` (once the sound track, when the clip has
/// sound, is there too), and finishes once both tracks have passed the stop time.
final class TlkLensTape {
    enum Outcome {
        /// The first written frame as an upright image, the clip's length, and the camera flips during it
        /// (side, seconds from the clip's start).
        case written(firstFrame: UIImage?, duration: Double, flips: [(TlkLensSide, Double)])
        case failed
    }

    private enum Phase {
        case waiting
        case writing
        case done
    }

    let fileURL: URL
    private let queue = DispatchQueue(label: "me.telenok.lens.tape")
    private let writer: AVAssetWriter
    private let videoSettings: [String: Any]
    private let audioSettings: [String: Any]?
    private let orientation: TlkLensOrientation
    private let renderer: CIContext
    private let onFinish: (Outcome) -> Void

    private var phase: Phase = .waiting
    private var videoTrack: AVAssetWriterInput?
    private var audioTrack: AVAssetWriterInput?
    private var sessionStarted = false
    /// Host seconds: when `begin()` was called, replaced by the first written frame's time.
    private var startTime: CMTime = .invalid
    private var stopTime: CMTime = .invalid
    private var lastVideoTime: CMTime = .invalid
    private var heldAudio: [CMSampleBuffer] = []
    private var videoDone = false
    private var audioDone = false
    private var failed = false
    private var flips: [(TlkLensSide, CMTime)] = []
    private var tookFirstFrame = false

    private let durationValue = Atomic<Double>(value: 0.0)
    private let firstFrameValue = Atomic<UIImage?>(value: nil)

    /// The written length so far, in seconds; from any queue.
    var duration: Double {
        return self.durationValue.with { $0 }
    }

    /// The first written frame, once there is one; from any queue.
    var firstFrame: UIImage? {
        return self.firstFrameValue.with { $0 }
    }

    var expectsAudio: Bool {
        return self.audioSettings != nil
    }

    init?(fileURL: URL, videoSettings: [String: Any], audioSettings: [String: Any]?, orientation: TlkLensOrientation, renderer: CIContext, onFinish: @escaping (Outcome) -> Void) {
        try? FileManager.default.removeItem(at: fileURL)
        guard let writer = try? AVAssetWriter(outputURL: fileURL, fileType: .mp4) else {
            return nil
        }
        writer.shouldOptimizeForNetworkUse = false
        self.writer = writer
        self.fileURL = fileURL
        self.videoSettings = videoSettings
        self.audioSettings = audioSettings
        self.orientation = orientation
        self.renderer = renderer
        self.onFinish = onFinish
    }

    private static func hostNow() -> CMTime {
        return CMTime(seconds: CACurrentMediaTime(), preferredTimescale: CMTimeScale(NSEC_PER_SEC))
    }

    func begin() {
        let now = TlkLensTape.hostNow()
        self.queue.async {
            self.startTime = now
        }
    }

    /// Notes a camera flip, `at` seconds into the clip, or now.
    func noteFlip(to side: TlkLensSide, at offset: CMTime? = nil) {
        let now = TlkLensTape.hostNow()
        self.queue.async {
            if let offset {
                self.flips.append((side, offset))
            } else if self.startTime.isValid {
                self.flips.append((side, now - self.startTime))
            }
        }
    }

    func end() {
        let now = TlkLensTape.hostNow()
        self.queue.async {
            let start: Double? = self.startTime.isValid ? self.startTime.seconds : nil
            let end = TlkLensRules.clipEnd(requested: now.seconds, start: start)
            self.stopTime = CMTime(seconds: end, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
            if self.failed {
                self.finishFailed()
            }
        }
    }

    // MARK: - Monesufov

    func append(_ sampleBuffer: CMSampleBuffer) {
        guard let format = CMSampleBufferGetFormatDescription(sampleBuffer) else {
            return
        }
        let mediaType = CMFormatDescriptionGetMediaType(format)
        self.queue.async {
            guard self.phase != .done, !self.failed else {
                return
            }
            if mediaType == kCMMediaType_Video {
                self.takeVideo(sampleBuffer, format: format)
            } else if mediaType == kCMMediaType_Audio, self.expectsAudio {
                self.takeAudio(sampleBuffer, format: format)
            }
        }
    }

    private func takeVideo(_ sampleBuffer: CMSampleBuffer, format: CMFormatDescription) {
        let time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)

        if self.videoTrack == nil {
            guard self.writer.canApply(outputSettings: self.videoSettings, forMediaType: .video) else {
                self.fail("video settings refused")
                return
            }
            let track = AVAssetWriterInput(mediaType: .video, outputSettings: self.videoSettings, sourceFormatHint: format)
            track.expectsMediaDataInRealTime = true
            track.transform = CGAffineTransform(rotationAngle: CGFloat(TlkLensRules.trackRotation(for: self.orientation)))
            guard self.writer.canAdd(track) else {
                self.fail("video track refused")
                return
            }
            self.writer.add(track)
            self.videoTrack = track
        }

        switch self.phase {
        case .waiting:
            guard self.startTime.isValid, time >= self.startTime else {
                return
            }
            if self.stopTime.isValid && time > self.stopTime {
                // Stopped before the writer ever got its tracks (no sound came): nothing to write.
                self.finishFailed()
                return
            }
            guard TlkLensRules.writerCanStart(hasVideoTrack: self.videoTrack != nil, hasAudioTrack: self.audioTrack != nil, expectsAudio: self.expectsAudio) else {
                return
            }
            guard self.writer.startWriting() else {
                self.fail("writer did not start: \(String(describing: self.writer.error))")
                return
            }
            self.phase = .writing
            // The session starts with the next frame, so the clip's time zero is a whole frame.
            return
        case .writing:
            break
        case .done:
            return
        }

        if !self.sessionStarted {
            self.writer.startSession(atSourceTime: time)
            self.sessionStarted = true
            self.startTime = time
            self.lastVideoTime = time
        }
        guard time >= self.startTime else {
            return
        }
        if self.stopTime.isValid && time > self.stopTime {
            self.videoDone = true
            self.finishIfComplete()
            return
        }
        guard let track = self.videoTrack, self.waitUntilReady(track) else {
            return
        }
        if track.append(sampleBuffer) {
            self.lastVideoTime = time
            let length = (time - self.startTime).seconds
            let _ = self.durationValue.swap(length)
        } else if self.writer.status == .failed {
            self.fail("video append: \(String(describing: self.writer.error))")
            return
        }
        if !self.tookFirstFrame, let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
            self.tookFirstFrame = true
            self.keepFirstFrame(pixelBuffer)
        }
        self.writeHeldAudio()
    }

    private func takeAudio(_ sampleBuffer: CMSampleBuffer, format: CMFormatDescription) {
        if self.audioTrack == nil {
            var settings = self.audioSettings ?? [:]
            if let description = CMAudioFormatDescriptionGetStreamBasicDescription(format) {
                settings[AVSampleRateKey] = description.pointee.mSampleRate
                settings[AVNumberOfChannelsKey] = description.pointee.mChannelsPerFrame
            }
            var layoutSize: Int = 0
            if let layout = CMAudioFormatDescriptionGetChannelLayout(format, sizeOut: &layoutSize), layoutSize > 0 {
                settings[AVChannelLayoutKey] = Data(bytes: layout, count: layoutSize)
            } else {
                settings[AVChannelLayoutKey] = Data()
            }
            guard self.writer.canApply(outputSettings: settings, forMediaType: .audio) else {
                self.fail("audio settings refused")
                return
            }
            let track = AVAssetWriterInput(mediaType: .audio, outputSettings: settings, sourceFormatHint: format)
            track.expectsMediaDataInRealTime = true
            guard self.writer.canAdd(track) else {
                self.fail("audio track refused")
                return
            }
            self.writer.add(track)
            self.audioTrack = track
        }

        guard self.startTime.isValid else {
            return
        }
        let time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        if time < self.startTime {
            return
        }
        if self.stopTime.isValid && time > self.stopTime {
            self.audioDone = true
            self.finishIfComplete()
            return
        }
        self.heldAudio.append(sampleBuffer)
        self.writeHeldAudio()
    }

    /// Writes the held sound that ends before the last written frame.
    private func writeHeldAudio() {
        guard self.sessionStarted, let track = self.audioTrack, !self.heldAudio.isEmpty else {
            return
        }
        let ends = self.heldAudio.map { (CMSampleBufferGetPresentationTimeStamp($0) + CMSampleBufferGetDuration($0)).seconds }
        let split = TlkLensRules.audioReadyToWrite(ends: ends, lastVideoTime: self.lastVideoTime.seconds)
        for index in split.ready {
            let sample = self.heldAudio[index]
            // Sound from before the clip's first frame (the writer started a frame late) is dropped.
            if CMSampleBufferGetPresentationTimeStamp(sample) < self.startTime {
                continue
            }
            guard self.waitUntilReady(track) else {
                break
            }
            if !track.append(sample), self.writer.status == .failed {
                self.fail("audio append: \(String(describing: self.writer.error))")
                return
            }
        }
        self.heldAudio = split.waiting.map { self.heldAudio[$0] }
    }

    /// A real-time track is rarely busy; it gets a short grace before the sample is dropped.
    private func waitUntilReady(_ track: AVAssetWriterInput) -> Bool {
        var attempts = 0
        while !track.isReadyForMoreMediaData {
            attempts += 1
            if attempts > 40 {
                tlkLensLog("track busy, sample dropped")
                return false
            }
            Thread.sleep(forTimeInterval: 0.005)
        }
        return true
    }

    private func keepFirstFrame(_ pixelBuffer: CVPixelBuffer) {
        let renderer = self.renderer
        let orientation: UIImage.Orientation
        switch self.orientation {
        case .portrait:
            orientation = .right
        case .landscapeLeft:
            orientation = .down
        case .landscapeRight:
            orientation = .up
        case .portraitUpsideDown:
            orientation = .left
        }
        let firstFrameValue = self.firstFrameValue
        DispatchQueue.global(qos: .utility).async {
            let picture = CIImage(cvPixelBuffer: pixelBuffer)
            if let image = renderer.createCGImage(picture, from: picture.extent) {
                let _ = firstFrameValue.swap(UIImage(cgImage: image, scale: 1.0, orientation: orientation))
            }
        }
    }

    // MARK: - Ending

    private func fail(_ reason: String) {
        tlkLensLog("tape: \(reason)")
        self.failed = true
        if self.stopTime.isValid {
            self.finishFailed()
        }
    }

    /// Ends a clip that cannot be written: no file, `.failed` reported once (the old recorder waited forever here).
    private func finishFailed() {
        guard self.phase != .done else {
            return
        }
        self.phase = .done
        self.heldAudio.removeAll()
        if self.writer.status == .writing {
            self.writer.cancelWriting()
        }
        try? FileManager.default.removeItem(at: self.fileURL)
        let onFinish = self.onFinish
        DispatchQueue.main.async {
            onFinish(.failed)
        }
    }

    private func finishIfComplete() {
        guard self.phase != .done, TlkLensRules.clipIsComplete(videoDone: self.videoDone, audioDone: self.audioDone, expectsAudio: self.expectsAudio) else {
            return
        }
        self.phase = .done
        self.writeHeldAudio()

        let onFinish = self.onFinish
        let report: (Outcome) -> Void = { outcome in
            DispatchQueue.main.async {
                onFinish(outcome)
            }
        }
        guard !self.failed, self.writer.status == .writing else {
            report(.failed)
            return
        }
        let flips = self.flips.map { ($0.0, $0.1.seconds) }
        self.writer.finishWriting { [weak self] in
            guard let self else {
                report(.failed)
                return
            }
            if self.writer.status == .completed {
                report(.written(firstFrame: self.firstFrame, duration: self.duration, flips: flips))
            } else {
                report(.failed)
            }
        }
    }

    /// Stops without a file.
    func cancel() {
        self.queue.async {
            guard self.phase != .done else {
                return
            }
            self.phase = .done
            self.heldAudio.removeAll()
            if self.writer.status == .writing {
                self.writer.cancelWriting()
            }
            try? FileManager.default.removeItem(at: self.fileURL)
        }
    }

    var isActive: Bool {
        return self.queue.sync { self.phase != .done }
    }
}
