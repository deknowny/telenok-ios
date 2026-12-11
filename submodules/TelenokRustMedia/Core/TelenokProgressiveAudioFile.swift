import Foundation
import AudioToolbox

/// A streamed audio file that is not MP4 (MP3, FLAC, WAV, AIFF, CAF, AAC ADTS, AMR) played while it downloads, OD-350
/// group 11: AudioToolbox's AudioFile over read callbacks (each read waits for its bytes, as avformat's AVIO read did)
/// and ExtAudioFile to the player's format (TelenokPlaybackPCM: 44.1 kHz stereo s16). Replaced avformat/avcodec/swr in
/// FFMpegMediaFrameSourceContext for these files, old: submodules/MediaPlayer/Sources/FFMpegMediaFrameSourceContext.swift
/// @591d0d8f40 (telenok-main). Ogg is not here: mthell-media plays it once fetched (TelenokAudioFileFrameSource).
///
/// Not thread-safe: open, read and seek on one thread (the frame source's own), the read callback runs on it.
public final class TelenokProgressiveAudioFile {
    public typealias Read = (_ offset: Int64, _ count: Int) -> Data?

    /// What the read callbacks reach through AudioFile's client data.
    private final class Reader {
        let read: Read
        let size: Int64
        var failed = false

        init(read: @escaping Read, size: Int64) {
            self.read = read
            self.size = size
        }
    }

    private let reader: Reader
    private var audioFile: AudioFileID?
    private var file: ExtAudioFileRef?
    private let channels: Int
    /// The file's own sample rate (ExtAudioFileSeek counts in it).
    public let fileSampleRate: Double
    /// AudioFile's estimate (exact for WAV/FLAC/CAF, from the Xing/VBRI header or the bitrate for MP3); 0 if unknown.
    public let estimatedDuration: Double
    /// The next frame read, in the player's rate (44.1 kHz).
    public private(set) var position: Int64 = 0

    /// The container from the file's first bytes; nil for what AudioFile is not given here (Ogg, MP4, unknown).
    public static func fileTypeHint(head: Data) -> AudioFileTypeID? {
        let bytes = [UInt8](head.prefix(12))
        func ascii(_ range: Range<Int>) -> String? {
            guard bytes.count >= range.upperBound else {
                return nil
            }
            return String(bytes: bytes[range], encoding: .ascii)
        }
        if ascii(0 ..< 3) == "ID3" {
            return kAudioFileMP3Type
        }
        if ascii(0 ..< 4) == "fLaC" {
            return kAudioFileFLACType
        }
        if ascii(0 ..< 4) == "RIFF", ascii(8 ..< 12) == "WAVE" {
            return kAudioFileWAVEType
        }
        if ascii(0 ..< 4) == "FORM", let kind = ascii(8 ..< 12) {
            if kind == "AIFF" {
                return kAudioFileAIFFType
            }
            if kind == "AIFC" {
                return kAudioFileAIFCType
            }
            return nil
        }
        if ascii(0 ..< 4) == "caff" {
            return kAudioFileCAFType
        }
        if ascii(0 ..< 5) == "#!AMR" {
            return kAudioFileAMRType
        }
        if bytes.count >= 2 && bytes[0] == 0xFF {
            // ADTS: 12 sync bits, layer 00. MPEG audio: 11 sync bits, a layer other than the reserved 00.
            if bytes[1] & 0xF6 == 0xF0 {
                return kAudioFileAAC_ADTSType
            }
            if bytes[1] & 0xE0 == 0xE0 && bytes[1] & 0x06 != 0 {
                return kAudioFileMP3Type
            }
        }
        return nil
    }

    /// Opens the file through `read` (`size` bytes; reads past it are cut). Nil when AudioToolbox cannot open it.
    public init?(size: Int64, fileTypeHint: AudioFileTypeID, read: @escaping Read) {
        let reader = Reader(read: read, size: size)
        self.reader = reader

        var audioFileRef: AudioFileID?
        let clientData = Unmanaged.passUnretained(reader).toOpaque()
        let readProc: AudioFile_ReadProc = { clientData, position, requestCount, buffer, actualCount in
            let reader = Unmanaged<Reader>.fromOpaque(clientData).takeUnretainedValue()
            actualCount.pointee = 0
            if reader.failed {
                return kAudioFileUnspecifiedError
            }
            let count = Int(min(Int64(requestCount), max(0, reader.size - position)))
            if count <= 0 {
                return kAudioFileEndOfFileError
            }
            guard let data = reader.read(position, count) else {
                reader.failed = true
                return kAudioFileUnspecifiedError
            }
            let copied = min(count, data.count)
            data.copyBytes(to: buffer.assumingMemoryBound(to: UInt8.self), count: copied)
            actualCount.pointee = UInt32(copied)
            return copied == 0 ? kAudioFileEndOfFileError : noErr
        }
        let getSizeProc: AudioFile_GetSizeProc = { clientData in
            return Unmanaged<Reader>.fromOpaque(clientData).takeUnretainedValue().size
        }
        guard AudioFileOpenWithCallbacks(clientData, readProc, nil, getSizeProc, nil, fileTypeHint, &audioFileRef) == noErr, let audioFile = audioFileRef else {
            return nil
        }
        self.audioFile = audioFile

        var estimated: Float64 = 0.0
        var estimatedSize = UInt32(MemoryLayout<Float64>.size)
        if AudioFileGetProperty(audioFile, kAudioFilePropertyEstimatedDuration, &estimatedSize, &estimated) != noErr || !estimated.isFinite || estimated < 0.0 {
            estimated = 0.0
        }
        self.estimatedDuration = estimated

        var fileRef: ExtAudioFileRef?
        guard ExtAudioFileWrapAudioFileID(audioFile, false, &fileRef) == noErr, let file = fileRef else {
            AudioFileClose(audioFile)
            self.audioFile = nil
            return nil
        }
        self.file = file

        var fileFormat = AudioStreamBasicDescription()
        var formatSize = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        guard ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &formatSize, &fileFormat) == noErr, fileFormat.mSampleRate > 0.0 else {
            ExtAudioFileDispose(file)
            AudioFileClose(audioFile)
            self.file = nil
            self.audioFile = nil
            return nil
        }
        self.fileSampleRate = fileFormat.mSampleRate
        // Mono stays mono through the converter and is doubled after, as TelenokPlaybackPCM.decodeFile does.
        let channels = fileFormat.mChannelsPerFrame == 1 ? 1 : 2
        self.channels = channels
        var clientFormat = AudioStreamBasicDescription(
            mSampleRate: Float64(TelenokPlaybackPCM.sampleRate),
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(2 * channels),
            mFramesPerPacket: 1,
            mBytesPerFrame: UInt32(2 * channels),
            mChannelsPerFrame: UInt32(channels),
            mBitsPerChannel: 16,
            mReserved: 0
        )
        // Every property is set here: a failure below is closed by deinit.
        guard ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, UInt32(MemoryLayout<AudioStreamBasicDescription>.size), &clientFormat) == noErr else {
            return nil
        }
    }

    deinit {
        if let file = self.file {
            ExtAudioFileDispose(file)
        }
        if let audioFile = self.audioFile {
            AudioFileClose(audioFile)
        }
    }

    /// Up to `maxFrames` frames from `position` in the player's format (stereo s16, 44.1 kHz); empty at the end, nil
    /// when a read failed (the source went away, the preload cap, a broken file).
    public func read(maxFrames: Int) -> Data? {
        guard let file = self.file, maxFrames > 0, !self.reader.failed else {
            return nil
        }
        let channels = self.channels
        var block = [UInt8](repeating: 0, count: maxFrames * 2 * channels)
        var frames = UInt32(maxFrames)
        let status = block.withUnsafeMutableBytes { bytes -> OSStatus in
            var list = AudioBufferList(mNumberBuffers: 1, mBuffers: AudioBuffer(mNumberChannels: UInt32(channels), mDataByteSize: UInt32(bytes.count), mData: bytes.baseAddress))
            return ExtAudioFileRead(file, &frames, &list)
        }
        if status != noErr || self.reader.failed {
            // What was read before a failed read is still played; the end comes with the next call.
            if frames == 0 {
                return nil
            }
        }
        let pcm = Data(block[0 ..< Int(frames) * 2 * channels])
        self.position += Int64(frames)
        return channels == 1 ? TelenokPlaybackPCM.monoToStereo(pcm) : pcm
    }

    /// Moves to `seconds` (clamped at 0); returns the frame reading continues from, in the player's rate.
    @discardableResult
    public func seek(seconds: Double) -> Int64? {
        guard let file = self.file else {
            return nil
        }
        let target = TelenokProgressiveAudioFile.seekFrames(seconds: seconds, fileSampleRate: self.fileSampleRate)
        guard ExtAudioFileSeek(file, target.fileFrame) == noErr else {
            return nil
        }
        self.position = target.playerFrame
        return target.playerFrame
    }

    /// The seek target in the file's frames (what ExtAudioFileSeek takes: the file data format's time base) and the
    /// same moment in the player's 44.1 kHz frames.
    public static func seekFrames(seconds: Double, fileSampleRate: Double) -> (fileFrame: Int64, playerFrame: Int64) {
        guard seconds.isFinite, seconds > 0.0, fileSampleRate > 0.0 else {
            return (0, 0)
        }
        let fileFrame = Int64((seconds * fileSampleRate).rounded(.down))
        let playerFrame = Int64((Double(fileFrame) * Double(TelenokPlaybackPCM.sampleRate) / fileSampleRate).rounded(.down))
        return (fileFrame, playerFrame)
    }
}
