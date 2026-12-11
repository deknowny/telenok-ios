import Foundation
import CoreMedia

// [SELFTEST] Debug/dev-only audio DECODE self-test for the "everything silent" investigation.
//
// It feeds a bundled compressed-audio fixture through the EXACT decode path the player uses — `RustMP4FileReader`
// (`RustMP4Movie` demux) + `RustMP4AudioDecoder` (our AudioToolbox `AudioConverter` wrapper) — and logs how many
// compressed packets went in versus how many PCM frames came out. The [AUDIO-DECODE] lines from makeConverter/drain
// fire alongside, naming the input/output ASBD, the magic cookie, and the `AudioConverterNew`/`FillComplexBuffer`
// OSStatus. `pcm_frames_out == 0` (often with a noErr status) is the broken-decoder signature.
//
// Never runs in release: the only caller (AppDelegate) is behind `#if DEBUG` and the `TELENOK_AUDIO_SELFTEST` env
// flag; there is no UI, account, or network here. All output is stderr, so `devicectl device console` shows it.
public func telenokRunAudioDecodeSelfTest(aacFixturePath: String?) {
    func log(_ message: String) {
        if let data = ("[SELFTEST/AAC] " + message + "\n").data(using: .utf8) {
            data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
        }
    }

    let path = aacFixturePath
        ?? Bundle.main.path(forResource: "9859-1-video_note", ofType: "mp4")
    guard let path, FileManager.default.fileExists(atPath: path) else {
        log("fixture not found — bundle 9859-1-video_note.mp4 in the test build or pass TELENOK_AUDIO_SELFTEST_AAC=<abs path>")
        return
    }

    // The same reader the round-video / video-message player opens for the audio track.
    guard let reader = RustMP4FileReader(
        source: .file(path),
        passthroughDecoder: false,
        selectedStream: .mediaType(.audio),
        seek: nil,
        maxReadablePts: nil,
        ignoreEditList: false
    ) else {
        log("no audio reader for \(path) — RustMP4Movie found no decodable audio track (0 sample entries or unknown codec)")
        return
    }

    var packetsIn = 0
    var pcmFramesOut = 0
    var result = "endOfStream"
    loop: for _ in 0 ..< 500 {
        switch reader.readFrame() {
        case let .frame(frame):
            packetsIn += 1
            pcmFramesOut += CMSampleBufferGetNumSamples(frame.sampleBuffer)
            if packetsIn >= 50 {
                result = "stopped-at-50"
                break loop
            }
        case .waitingForMoreData:
            result = tlkLit("vllanmjdv6to2pyls7p4jxyqcajrs")
            break loop
        case .endOfStream:
            result = "endOfStream"
            break loop
        case .error:
            result = "error"
            break loop
        }
    }

    log("packets_in=\(packetsIn) pcm_frames_out=\(pcmFramesOut) result=\(result) path=\(path)")
    log("done")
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
