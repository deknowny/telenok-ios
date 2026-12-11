import XCTest
import AudioToolbox
import TelenokRustMediaCore

/// TelenokProgressiveAudioFile: the container from the first bytes, the seek's frame arithmetic, and AudioToolbox
/// reading WAV/FLAC through the read callbacks in the player's format without needing the whole file up front.
final class TelenokProgressiveAudioFileTests: XCTestCase {
    private func wav(sampleRate: Int, channels: Int, frames: Int) -> Data {
        var data = Data()
        func u32(_ value: Int) {
            var v = UInt32(value).littleEndian
            data.append(Data(bytes: &v, count: 4))
        }
        func u16(_ value: Int) {
            var v = UInt16(value).littleEndian
            data.append(Data(bytes: &v, count: 2))
        }
        let byteCount = frames * channels * 2
        data.append("RIFF".data(using: .ascii)!)
        u32(36 + byteCount)
        data.append("WAVEfmt ".data(using: .ascii)!)
        u32(16)
        u16(1)
        u16(channels)
        u32(sampleRate)
        u32(sampleRate * channels * 2)
        u16(channels * 2)
        u16(16)
        data.append("data".data(using: .ascii)!)
        u32(byteCount)
        for frame in 0 ..< frames {
            for channel in 0 ..< channels {
                var sample = Int16(truncatingIfNeeded: (frame * 37 + channel * 1000) % 20000 - 10000).littleEndian
                data.append(Data(bytes: &sample, count: 2))
            }
        }
        return data
    }

    private func samples(_ pcm: Data) -> [Int16] {
        return pcm.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
    }

    func testHints() {
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("ID3\u{4}\0\0".utf8)), kAudioFileMP3Type)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data([0xFF, 0xFB, 0x90, 0x64])), kAudioFileMP3Type)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data([0xFF, 0xF1, 0x50, 0x80])), kAudioFileAAC_ADTSType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data([0xFF, 0xF9, 0x50, 0x80])), kAudioFileAAC_ADTSType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("fLaC\0\0\0\"".utf8)), kAudioFileFLACType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("RIFF\0\0\0\0WAVE".utf8)), kAudioFileWAVEType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("FORM\0\0\0\0AIFF".utf8)), kAudioFileAIFFType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("FORM\0\0\0\0AIFC".utf8)), kAudioFileAIFCType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("caff\0\u{1}\0\0".utf8)), kAudioFileCAFType)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: Data("#!AMR\n".utf8)), kAudioFileAMRType)
        // Ogg is mthell-media's, an MP4 the demuxer's; a reserved MPEG layer and a RIFF that is not WAVE are not audio here.
        XCTAssertNil(TelenokProgressiveAudioFile.fileTypeHint(head: Data("OggS\0\u{2}".utf8)))
        XCTAssertNil(TelenokProgressiveAudioFile.fileTypeHint(head: Data([0, 0, 0, 0x20, 0x66, 0x74, 0x79, 0x70])))
        XCTAssertNil(TelenokProgressiveAudioFile.fileTypeHint(head: Data([0xFF, 0xE0, 0, 0])))
        XCTAssertNil(TelenokProgressiveAudioFile.fileTypeHint(head: Data("RIFF\0\0\0\0AVI ".utf8)))
        XCTAssertNil(TelenokProgressiveAudioFile.fileTypeHint(head: Data()))
    }

    func testSeekFrames() {
        XCTAssertEqual(TelenokProgressiveAudioFile.seekFrames(seconds: 0.0, fileSampleRate: 48000).fileFrame, 0)
        XCTAssertEqual(TelenokProgressiveAudioFile.seekFrames(seconds: -1.0, fileSampleRate: 48000).playerFrame, 0)
        XCTAssertEqual(TelenokProgressiveAudioFile.seekFrames(seconds: .nan, fileSampleRate: 48000).playerFrame, 0)
        let half = TelenokProgressiveAudioFile.seekFrames(seconds: 1.5, fileSampleRate: 48000)
        XCTAssertEqual(half.fileFrame, 72000)
        XCTAssertEqual(half.playerFrame, 66150)
        let same = TelenokProgressiveAudioFile.seekFrames(seconds: 2.0, fileSampleRate: 44100)
        XCTAssertEqual(same.fileFrame, 88200)
        XCTAssertEqual(same.playerFrame, 88200)
    }

    func testStereoWavAtThePlayersRateIsCopiedAsIs() {
        let file = self.wav(sampleRate: 44100, channels: 2, frames: 10000)
        guard let audio = TelenokProgressiveAudioFile(size: Int64(file.count), fileTypeHint: kAudioFileWAVEType, read: { offset, count in
            return file.subdata(in: Int(offset) ..< Int(offset) + count)
        }) else {
            return XCTFail("not opened")
        }
        XCTAssertEqual(audio.fileSampleRate, 44100)
        XCTAssertEqual(audio.estimatedDuration, 10000.0 / 44100.0, accuracy: 0.001)
        var pcm = Data()
        while let chunk = audio.read(maxFrames: 2048), !chunk.isEmpty {
            pcm.append(chunk)
        }
        XCTAssertEqual(pcm, file.subdata(in: 44 ..< file.count))
        XCTAssertEqual(audio.position, 10000)
    }

    func testMonoIsDoubledAndResampled() {
        let file = self.wav(sampleRate: 22050, channels: 1, frames: 22050)
        guard let audio = TelenokProgressiveAudioFile(size: Int64(file.count), fileTypeHint: kAudioFileWAVEType, read: { offset, count in
            return file.subdata(in: Int(offset) ..< Int(offset) + count)
        }) else {
            return XCTFail("not opened")
        }
        var pcm = Data()
        while let chunk = audio.read(maxFrames: 2048), !chunk.isEmpty {
            pcm.append(chunk)
        }
        let values = self.samples(pcm)
        XCTAssertEqual(Double(values.count / 2), 44100, accuracy: 64)
        for index in stride(from: 0, to: values.count - 1, by: 2) {
            XCTAssertEqual(values[index], values[index + 1])
        }
    }

    func testReadsOnlyWhatPlaysAndSeeks() {
        let frames = 44100 * 20
        let file = self.wav(sampleRate: 44100, channels: 2, frames: frames)
        var highest: Int64 = 0
        guard let audio = TelenokProgressiveAudioFile(size: Int64(file.count), fileTypeHint: kAudioFileWAVEType, read: { offset, count in
            highest = max(highest, offset + Int64(count))
            return file.subdata(in: Int(offset) ..< Int(offset) + count)
        }) else {
            return XCTFail("not opened")
        }
        XCTAssertEqual(audio.read(maxFrames: 2048)?.count, 2048 * 4)
        // Playing the first chunk of 3.5 MB touched far less than the file: it plays while the rest downloads.
        XCTAssertLessThan(highest, 1024 * 1024)
        XCTAssertEqual(audio.seek(seconds: 10.0), 441000)
        let chunk = audio.read(maxFrames: 4)
        XCTAssertEqual(chunk, file.subdata(in: (44 + 441000 * 4) ..< (44 + 441004 * 4)))
        XCTAssertEqual(audio.position, 441004)
    }

    func testAFailedReadEndsTheStream() {
        let file = self.wav(sampleRate: 44100, channels: 2, frames: 44100 * 5)
        guard let audio = TelenokProgressiveAudioFile(size: Int64(file.count), fileTypeHint: kAudioFileWAVEType, read: { offset, count in
            if offset + Int64(count) > 200_000 {
                return nil
            }
            return file.subdata(in: Int(offset) ..< Int(offset) + count)
        }) else {
            return XCTFail("not opened")
        }
        var total = 0
        var ended = false
        for _ in 0 ..< 1000 {
            guard let chunk = audio.read(maxFrames: 2048) else {
                ended = true
                break
            }
            total += chunk.count
        }
        XCTAssertTrue(ended)
        XCTAssertLessThanOrEqual(total, 200_000)
    }

    func testFlacThroughCallbacks() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("telenok-progressive-\(UUID().uuidString).flac")
        defer {
            try? FileManager.default.removeItem(at: url)
        }
        var flacFormat = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatFLAC, mFormatFlags: kAppleLosslessFormatFlag_16BitSourceData, mBytesPerPacket: 0, mFramesPerPacket: 0, mBytesPerFrame: 0, mChannelsPerFrame: 2, mBitsPerChannel: 0, mReserved: 0)
        var fileRef: ExtAudioFileRef?
        guard ExtAudioFileCreateWithURL(url as CFURL, kAudioFileFLACType, &flacFormat, nil, AudioFileFlags.eraseFile.rawValue, &fileRef) == noErr, let output = fileRef else {
            throw XCTSkip("no FLAC encoder on this host")
        }
        var clientFormat = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatLinearPCM, mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked, mBytesPerPacket: 4, mFramesPerPacket: 1, mBytesPerFrame: 4, mChannelsPerFrame: 2, mBitsPerChannel: 16, mReserved: 0)
        XCTAssertEqual(ExtAudioFileSetProperty(output, kExtAudioFileProperty_ClientDataFormat, UInt32(MemoryLayout<AudioStreamBasicDescription>.size), &clientFormat), noErr)
        var source = [Int16](repeating: 0, count: 48000 * 2 * 2)
        for index in 0 ..< source.count {
            source[index] = Int16(truncatingIfNeeded: (index * 91) % 16000 - 8000)
        }
        source.withUnsafeMutableBytes { bytes in
            var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: 2, mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
            XCTAssertEqual(ExtAudioFileWrite(output, UInt32(48000 * 2), &list), noErr)
        }
        ExtAudioFileDispose(output)

        let file = try Data(contentsOf: url)
        XCTAssertEqual(TelenokProgressiveAudioFile.fileTypeHint(head: file), kAudioFileFLACType)
        guard let audio = TelenokProgressiveAudioFile(size: Int64(file.count), fileTypeHint: kAudioFileFLACType, read: { offset, count in
            return file.subdata(in: Int(offset) ..< Int(offset) + count)
        }) else {
            return XCTFail("not opened")
        }
        XCTAssertEqual(audio.fileSampleRate, 48000)
        XCTAssertEqual(audio.estimatedDuration, 2.0, accuracy: 0.05)
        var pcm = Data()
        while let chunk = audio.read(maxFrames: 2048), !chunk.isEmpty {
            pcm.append(chunk)
        }
        XCTAssertEqual(Double(pcm.count / 4), 88200, accuracy: 128)
        XCTAssertEqual(audio.seek(seconds: 1.0), 44100)
        XCTAssertNotNil(audio.read(maxFrames: 2048))
    }
}
