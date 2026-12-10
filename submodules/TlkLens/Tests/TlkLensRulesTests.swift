import XCTest
import CoreGraphics
import TlkLens

/// The camera's decisions against the old camera's behaviour (submodules/Camera/CameraLegacy at telenok-main
/// 4586e98de3: CameraDevice, CameraUtils, CameraOutput, VideoRecorder, LegacyCamera).
final class TlkLensRulesTests: XCTestCase {
    func testDevicesAloneAtTheBackPreferTheVirtualOnes() {
        XCTAssertEqual(TlkLensRules.devicePreference(side: .back, role: .solo), [.triple, .dual, .dualWide, .wide, .telephoto])
        XCTAssertEqual(TlkLensRules.devicePreference(side: .front, role: .solo), [.wide, .telephoto])
        XCTAssertEqual(TlkLensRules.devicePreference(side: .back, role: .dualMain), [.wide, .telephoto])
        XCTAssertEqual(TlkLensRules.devicePreference(side: .front, role: .dualSecond), [.wide, .telephoto])
    }

    func testFrameLimit() {
        XCTAssertTrue(TlkLensRules.videoFrameLimit(role: .solo, preferWide: false) == (1920, 1080))
        XCTAssertTrue(TlkLensRules.videoFrameLimit(role: .solo, preferWide: true) == (1920, 1440))
        XCTAssertTrue(TlkLensRules.videoFrameLimit(role: .dualSecond, preferWide: false) == (1920, 1440))
        XCTAssertTrue(TlkLensRules.videoFrameLimit(role: .dualMain, preferWide: false) == (1920, 1080))
    }

    func testAchievableFrameRate() {
        let varying = [TlkLensRateRange(lower: 1.0, upper: 60.0)]
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 30.0, ranges: varying), 30.0)
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 120.0, ranges: varying), 60.0)
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 0.5, ranges: varying), 1.0)

        let fixed = [TlkLensRateRange(lower: 24.0, upper: 24.0), TlkLensRateRange(lower: 60.0, upper: 60.0)]
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 30.0, ranges: fixed), 24.0)
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 50.0, ranges: fixed), 60.0)
        // A tie keeps the first fixed rate, as the old camera did.
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 42.0, ranges: fixed), 24.0)

        // The first varying range decides, even after fixed ones.
        let mixed = [TlkLensRateRange(lower: 24.0, upper: 24.0), TlkLensRateRange(lower: 3.0, upper: 30.0)]
        XCTAssertEqual(TlkLensRules.achievableFrameRate(target: 60.0, ranges: mixed), 30.0)

        XCTAssertNil(TlkLensRules.achievableFrameRate(target: 30.0, ranges: []))
    }

    func testZoom() {
        XCTAssertEqual(TlkLensRules.clampZoom(0.5, lowest: 0.5, highest: 10.0), 1.0)
        XCTAssertEqual(TlkLensRules.clampZoom(20.0, lowest: 1.0, highest: 10.0), 10.0)
        XCTAssertEqual(TlkLensRules.clampZoom(3.0, lowest: 1.0, highest: 0.5), 1.0)
        XCTAssertEqual(TlkLensRules.clampZoom(3.0, lowest: 1.0, highest: 10.0), 3.0)

        // A triple camera: ultra wide, wide, telephoto with switch-overs at 2× and 6×: "1×" is factor 2.
        XCTAssertEqual(TlkLensRules.neutralZoom(constituents: [.ultraWide, .wide, .telephoto], switchOverFactors: [2.0, 6.0]), 2.0)
        XCTAssertEqual(TlkLensRules.neutralZoom(constituents: [.wide, .telephoto], switchOverFactors: [2.0]), 1.0)
        XCTAssertEqual(TlkLensRules.neutralZoom(constituents: [], switchOverFactors: []), 1.0)
        XCTAssertEqual(TlkLensRules.neutralZoom(constituents: [.ultraWide, .wide], switchOverFactors: []), 1.0)

        XCTAssertEqual(TlkLensRules.zoomForLevel(1.0, neutral: 2.0), 3.0)
        XCTAssertEqual(TlkLensRules.zoomForScale(1.5, neutral: 2.0), 3.0)
    }

    func testExposureBias() {
        XCTAssertEqual(TlkLensRules.exposureBias(slider: 1.0, lowestBias: -8.0, highestBias: 8.0), 6.8, accuracy: 0.0001)
        XCTAssertEqual(TlkLensRules.exposureBias(slider: -0.5, lowestBias: -8.0, highestBias: 8.0), -3.4, accuracy: 0.0001)
        XCTAssertEqual(TlkLensRules.exposureBias(slider: 0.0, lowestBias: -8.0, highestBias: 8.0), 0.0)
    }

    func testFlashOnlyAtTheBack() {
        XCTAssertTrue(TlkLensRules.usesFlash(side: .back))
        XCTAssertFalse(TlkLensRules.usesFlash(side: .front))
    }

    func testClipEnd() {
        XCTAssertEqual(TlkLensRules.clipEnd(requested: 10.5, start: 10.0), 11.5)
        XCTAssertEqual(TlkLensRules.clipEnd(requested: 15.0, start: 10.0), 15.0)
        XCTAssertEqual(TlkLensRules.clipEnd(requested: 15.0, start: nil), 15.0)
    }

    func testWriterAndCompletion() {
        XCTAssertTrue(TlkLensRules.writerCanStart(hasVideoTrack: true, hasAudioTrack: false, expectsAudio: false))
        XCTAssertFalse(TlkLensRules.writerCanStart(hasVideoTrack: true, hasAudioTrack: false, expectsAudio: true))
        XCTAssertFalse(TlkLensRules.writerCanStart(hasVideoTrack: false, hasAudioTrack: true, expectsAudio: true))
        XCTAssertTrue(TlkLensRules.writerCanStart(hasVideoTrack: true, hasAudioTrack: true, expectsAudio: true))

        XCTAssertTrue(TlkLensRules.clipIsComplete(videoDone: true, audioDone: false, expectsAudio: false))
        XCTAssertFalse(TlkLensRules.clipIsComplete(videoDone: true, audioDone: false, expectsAudio: true))
        XCTAssertFalse(TlkLensRules.clipIsComplete(videoDone: false, audioDone: true, expectsAudio: true))
    }

    func testAudioWaitsForVideo() {
        let split = TlkLensRules.audioReadyToWrite(ends: [1.0, 2.5, 1.5, 3.0], lastVideoTime: 2.0)
        XCTAssertEqual(split.ready, [0, 2])
        XCTAssertEqual(split.waiting, [1, 3])
    }

    func testTrackRotation() {
        XCTAssertEqual(TlkLensRules.trackRotation(for: .portrait), Double.pi / 2.0)
        XCTAssertEqual(TlkLensRules.trackRotation(for: .landscapeLeft), Double.pi)
        XCTAssertEqual(TlkLensRules.trackRotation(for: .landscapeRight), 0.0)
        XCTAssertEqual(TlkLensRules.trackRotation(for: .portraitUpsideDown), -Double.pi / 2.0)
    }

    func testPlaceholders() {
        XCTAssertFalse(TlkLensRules.keepsPlaceholder(now: 12.0, lastKept: 10.0, isRecording: false, keptOnce: false))
        XCTAssertTrue(TlkLensRules.keepsPlaceholder(now: 12.6, lastKept: 10.0, isRecording: false, keptOnce: true))
        XCTAssertTrue(TlkLensRules.keepsPlaceholder(now: 12.6, lastKept: 10.0, isRecording: true, keptOnce: false))
        XCTAssertFalse(TlkLensRules.keepsPlaceholder(now: 12.6, lastKept: 10.0, isRecording: true, keptOnce: true))
        // Stock: LegacyCamera.swift@4586e98de3 — sigma 60 only when a round video could use two cameras.
        XCTAssertEqual(TlkLensRules.placeholderBlur(supportsDual: true, lowPowerMode: false, isIPhoneXR: false), 60.0)
        XCTAssertEqual(TlkLensRules.placeholderBlur(supportsDual: false, lowPowerMode: false, isIPhoneXR: false), 40.0)
        XCTAssertEqual(TlkLensRules.placeholderBlur(supportsDual: true, lowPowerMode: true, isIPhoneXR: false), 40.0)
        XCTAssertEqual(TlkLensRules.placeholderBlur(supportsDual: true, lowPowerMode: false, isIPhoneXR: true), 40.0)
    }

    func testDualCameraSupported() {
        XCTAssertTrue(TlkLensRules.dualCameraSupported(supportsDual: true, forRoundVideo: false, lowPowerMode: true, isIPhoneXR: true))
        XCTAssertFalse(TlkLensRules.dualCameraSupported(supportsDual: true, forRoundVideo: true, lowPowerMode: true, isIPhoneXR: false))
        XCTAssertFalse(TlkLensRules.dualCameraSupported(supportsDual: true, forRoundVideo: true, lowPowerMode: false, isIPhoneXR: true))
        XCTAssertTrue(TlkLensRules.dualCameraSupported(supportsDual: true, forRoundVideo: true, lowPowerMode: false, isIPhoneXR: false))
        XCTAssertFalse(TlkLensRules.dualCameraSupported(supportsDual: false, forRoundVideo: false, lowPowerMode: false, isIPhoneXR: false))
    }

    func testMicMeter() {
        var meter = TlkLensMicMeter()
        XCTAssertEqual(meter.feed(Array(repeating: Int16(100), count: 1199)), [])
        XCTAssertEqual(meter.feed([Int16(-2000)]), [0.5])
        var loud = Array(repeating: Int16(0), count: 2400)
        loud[10] = Int16.min
        loud[1300] = 4000
        let levels = meter.feed(loud)
        XCTAssertEqual(levels.count, 2)
        XCTAssertEqual(levels[0], Float(Int16.max) / 4000.0)
        XCTAssertEqual(levels[1], 1.0)
    }

    func testModeSwitch() {
        XCTAssertTrue(TlkLensModeSwitch.reconfigures(changesMode: true, isRecording: false, isDual: false))
        XCTAssertFalse(TlkLensModeSwitch.reconfigures(changesMode: false, isRecording: false, isDual: false))
        XCTAssertFalse(TlkLensModeSwitch.reconfigures(changesMode: true, isRecording: true, isDual: false))
        XCTAssertFalse(TlkLensModeSwitch.reconfigures(changesMode: true, isRecording: false, isDual: true))
    }

    func testPlaceholderFadeIsTheStocks() {
        // CameraPreviewView.swift:135@42591cffda (CameraLegacy and CameraNeo): UIView.animate(withDuration: 0.3, delay:).
        XCTAssertEqual(TlkLensRules.placeholderFadeDuration, 0.3)
    }
}
