import XCTest
@testable import TelenokRustCallsCore

/// The group call's levels against tgcalls `group/` @ c1de088 (GroupInstanceCustomImpl.cpp
/// `updateSsrcAudioLevel`, `beginLevelsTimer`, `mappedAudioLevel`; GroupAudioCapturePostProcessor.cpp).
final class TelenokRustGroupLevelsTests: XCTestCase {
    func testConstantsAreTgcalls() {
        XCTAssertEqual(TelenokRustGroupLevels.reportIntervalMs, 100)
        // rnnoise_get_frame_size(); webrtc's S16-scale floats.
        XCTAssertEqual(TelenokRustGroupLevels.captureFrameSamples, 480)
        XCTAssertEqual(TelenokRustGroupLevels.s16Scale, 32768)
        XCTAssertEqual(TelenokRustGroupLevels.reportScale, 2)
    }

    func testRtpLevelBothWays() {
        XCTAssertEqual(TelenokRustGroupLevels.linear(rtpLevel: 0), 1, accuracy: 1e-6)
        XCTAssertEqual(TelenokRustGroupLevels.linear(rtpLevel: 20), 0.1, accuracy: 1e-6)
        XCTAssertEqual(TelenokRustGroupLevels.linear(rtpLevel: 127), powf(10, -6.35), accuracy: 1e-9)
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 0), 127)
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 1), 0)
        // Above full scale clamps to 0; truncation toward zero as static_cast<int>.
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 4), 0)
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 0.1), 20)
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 0.05), 26)
        XCTAssertEqual(TelenokRustGroupLevels.rtpLevel(linear: 1e-9), 127)
    }

    func testTheReportTakesTheLoudestAndAnySpeechThenOurs() {
        var collector = TelenokRustGroupLevels.Collector()
        collector.add(ssrc: 30, rtpLevel: 40, voice: false)
        collector.add(ssrc: 30, rtpLevel: 20, voice: true)
        collector.add(ssrc: 30, rtpLevel: 60, voice: false)
        collector.add(ssrc: 7, rtpLevel: 0, voice: false)
        let report = collector.report(own: .init(level: 0.25, voice: true), isMuted: false)
        XCTAssertEqual(report.map { $0.ssrc }, [7, 30, 0])
        XCTAssertEqual(report[0].level, 2, accuracy: 1e-6)
        XCTAssertFalse(report[0].voice)
        XCTAssertEqual(report[1].level, 0.2, accuracy: 1e-6)
        XCTAssertTrue(report[1].voice)
        XCTAssertEqual(report[2], .init(ssrc: 0, level: 0.5, voice: true))
        // Cleared: only ours next time; muted speech is not speech.
        let next = collector.report(own: .init(level: 0.25, voice: true), isMuted: true)
        XCTAssertEqual(next, [.init(ssrc: 0, level: 0.5, voice: false)])
    }

    func testCaptureFramesGoTo480SampleFramesOnTheS16ScaleAndBack() {
        var frames = TelenokRustGroupLevels.CaptureFrames()
        // A 20 ms packet and a 100-sample tail.
        var samples = [Float](repeating: 0.25, count: 960 + 100)
        var seen: [(count: Int, first: Float)] = []
        samples.withUnsafeMutableBufferPointer { buffer in
            frames.process(buffer.baseAddress!, count: buffer.count) { frame in
                seen.append((frame.count, frame[0]))
                // What RNNoise would write back: halve it.
                for i in 0 ..< frame.count {
                    frame[i] *= 0.5
                }
            }
        }
        XCTAssertEqual(seen.count, 2)
        XCTAssertEqual(seen[0].count, 480)
        XCTAssertEqual(seen[0].first, 8192)
        XCTAssertEqual(samples[0], 0.125)
        XCTAssertEqual(samples[959], 0.125)
        // The tail is not a whole frame: untouched.
        XCTAssertEqual(samples[960], 0.25)
        XCTAssertEqual(samples[1059], 0.25)
    }
}
