import XCTest
import CoreMedia
@testable import Danavuru

// The audio track of a video message / round video reaches the player as decoded PCM (OD-350 group 11). A round video
// plays through Gapilu's direct-fetch source, whose audio side is a RustMP4FileReader opened on the audio
// stream (Gifasuni.RustMediaDataReader, isVideo: false, passthroughDecoder: false): it demuxes the AAC/Opus
// track with mthell-media's demuxer and decodes it to PCM sample buffers for AVSampleBufferAudioRenderer — the same
// reader and decode the stock player ran through FFMpegFileReader (passthroughDecoder: false, 48 kHz,
// playbackChannelCount). This guards the "a round video plays its picture but is silent" symptom at the decode level.
// AudioToolbox decodes offline (no AURemoteIO), so it runs on a simulator that has no working audio device.
//
// Fixtures/fragment.mp4 and fragment720.mp4 each carry a 440 Hz AAC tone (RustMP4FileReaderStartTests documents how
// fragment.mp4 was made).
final class RustMP4AudioDecodeTests: XCTestCase {
    private struct Decoded {
        var frames: Int
        var peak: Int16
    }

    private func decodeAudio(_ name: String) throws -> Decoded {
        let path = try XCTUnwrap(Bundle(for: RustMP4AudioDecodeTests.self).path(forResource: name, ofType: "mp4"))
        let reader = try XCTUnwrap(RustMP4FileReader(
            source: .file(path),
            passthroughDecoder: false,
            selectedStream: .mediaType(.audio),
            seek: nil,
            maxReadablePts: nil,
            ignoreEditList: false
        ), "\(name): no audio reader — the track's codec was not recognised, so the round video would be silent")

        var result = Decoded(frames: 0, peak: 0)
        loop: while true {
            switch reader.readFrame() {
            case let .frame(frame):
                result.frames += self.appendPeak(frame.sampleBuffer, into: &result.peak)
            case .waitingForMoreData:
                XCTFail("\(name): a whole file never waits for more data")
                break loop
            case .endOfStream:
                break loop
            case .error:
                XCTFail("\(name): the audio reader errored")
                break loop
            }
        }
        return result
    }

    /// The frames in one PCM sample buffer and the loudest 16-bit sample it holds.
    private func appendPeak(_ sampleBuffer: CMSampleBuffer, into peak: inout Int16) -> Int {
        guard let format = CMSampleBufferGetFormatDescription(sampleBuffer),
              let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(format)?.pointee,
              asbd.mBytesPerFrame > 0 else {
            return 0
        }
        guard let blockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer) else {
            return 0
        }
        var length = 0
        var pointer: UnsafeMutablePointer<CChar>?
        guard CMBlockBufferGetDataPointer(blockBuffer, atOffset: 0, lengthAtOffsetOut: nil, totalLengthOut: &length, dataPointerOut: &pointer) == noErr,
              let base = pointer, length >= 2 else {
            return 0
        }
        base.withMemoryRebound(to: Int16.self, capacity: length / 2) { samples in
            for i in 0 ..< (length / 2) {
                let magnitude = samples[i] == Int16.min ? Int16.max : abs(samples[i])
                if magnitude > peak {
                    peak = magnitude
                }
            }
        }
        return length / Int(asbd.mBytesPerFrame)
    }

    func testTheRoundVideoAudioReaderDecodesAudiblePCM() throws {
        for name in ["fragment", "fragment720"] {
            let decoded = try self.decodeAudio(name)
            // A silent track (the trim dropping every frame, or the decoder giving nothing) is the "no sound" bug.
            XCTAssertGreaterThan(decoded.frames, 0, "\(name): the audio reader decoded no PCM frames")
            XCTAssertGreaterThan(Int(decoded.peak), 1000, "\(name): the decoded PCM is silent (peak \(decoded.peak))")
        }
    }
}
