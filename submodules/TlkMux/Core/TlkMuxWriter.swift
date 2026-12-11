import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

public struct TlkMuxError: Error, Equatable, CustomStringConvertible {
    public let message: String

    public init(_ message: String) {
        self.message = message
    }

    public var description: String {
        return self.message
    }
}

/// Telenok's MP4 writer for a story's or a chat video's export while it uploads (replaces FFmpeg's mp4 muxer behind
/// `FFMpegMP4StreamWriter`). The file is laid out head first:
///
///     ftyp | free (reservedMoovSize bytes) | mdat header (16 bytes) | samples ...
///
/// `headerEnd` is the end of the mdat header. Everything after it is final the moment it is written, so the file can
/// be uploaded while it grows; `finish()` writes only the head: `moov` into the reserved space (the rest of it stays a
/// `free` box) and the mdat size. A `moov` larger than the reservation goes to the end of the file instead and the
/// reservation stays a `free` box (`wroteMoovAtEnd`): a valid file, only not head first.
///
/// Samples are written in runs of 0.5 s per track, each run one chunk, as AVAssetWriter does, so `stco`/`stsc` stay
/// small. A track that stops early holds the others back for at most 10 s of buffered samples.
///
/// Not thread-safe: one queue calls it.
public final class TlkMuxWriter {
    public static let mdatHeaderSize: Int64 = 16
    static let chunkDuration: Double = 0.5
    static let maxBufferedDuration: Double = 10.0

    struct Sample {
        let data: Data
        let pts: Int64
        let dts: Int64
        let duration: Int64
        let isKeyframe: Bool
    }

    public private(set) var headerEnd: Int64 = 0
    public private(set) var wroteMoovAtEnd = false
    public private(set) var lastError: String?
    /// Called after every write with the file's size and whether `finish()` is writing.
    public var writeObserver: ((Int64, Bool) -> Void)?

    private let reservedMoovSize: Int64
    private var fd: Int32
    private var size: Int64 = 0
    private var tracks: [TlkMuxTrackTable] = []
    private var queued: [[Sample]] = []
    private var lastDts: [Int64?] = []
    private var chunkEnd = TlkMuxWriter.chunkDuration
    private var headerWritten = false
    private var finished = false
    private var finalizing = false
    private var reservationStart: Int64 = 0

    /// `reservedMoovSize` below 8 (the smallest `free` box) reserves nothing: `moov` goes to the end.
    public init?(path: String, reservedMoovSize: Int64) {
        self.reservedMoovSize = reservedMoovSize >= 8 ? reservedMoovSize : 0
        self.fd = open(path, O_RDWR | O_CREAT | O_TRUNC, 0o644)
        if self.fd < 0 {
            return nil
        }
    }

    deinit {
        if self.fd >= 0 {
            close(self.fd)
        }
    }

    var trackTables: [TlkMuxTrackTable] {
        return self.tracks
    }

    /// Returns the track's index, or -1 after the header.
    public func addTrack(kind: TlkMuxTrackKind, timescale: Int32, configuration: Data) -> Int {
        guard !self.headerWritten, timescale > 0 else {
            self.lastError = "a track is added before the header, with a positive timescale"
            return -1
        }
        self.tracks.append(TlkMuxTrackTable(kind: kind, timescale: timescale, configuration: configuration))
        self.queued.append([])
        self.lastDts.append(nil)
        return self.tracks.count - 1
    }

    public func addVideoTrack(codec: TlkMuxVideoCodec, width: Int32, height: Int32, configuration: Data, timescale: Int32) -> Int {
        return self.addTrack(kind: .video(codec: codec, width: width, height: height), timescale: timescale, configuration: configuration)
    }

    /// AAC with `priming` samples of encoder delay at the start (negative PTS), trimmed by the edit list.
    public func addAudioTrack(sampleRate: Int32, channels: Int32, bitrate: Int32, priming: Int32, configuration: Data) -> Int {
        return self.addTrack(kind: .audio(sampleRate: sampleRate, channels: channels, bitrate: bitrate, priming: priming), timescale: sampleRate, configuration: configuration)
    }

    public func writeHeader() -> Bool {
        guard !self.headerWritten else {
            self.lastError = "the header is already written"
            return false
        }
        guard !self.tracks.isEmpty else {
            self.lastError = "no tracks"
            return false
        }
        var head = TlkMuxMovie.fileType()
        self.reservationStart = Int64(head.count)
        if self.reservedMoovSize > 0 {
            var reservation = TlkMuxBytes()
            reservation.u32(UInt32(clamping: self.reservedMoovSize))
            reservation.fourCC("free")
            reservation.zeros(Int(self.reservedMoovSize) - 8)
            head.append(reservation.data)
        }
        var mdat = TlkMuxBytes()
        mdat.u32(1)
        mdat.fourCC("mdat")
        mdat.u64(UInt64(TlkMuxWriter.mdatHeaderSize))
        head.append(mdat.data)
        guard self.write(head, at: 0) else {
            return false
        }
        self.headerEnd = Int64(head.count)
        self.headerWritten = true
        return true
    }

    /// Times are in the track's timescale. DTS must grow strictly within a track and not pass the PTS.
    public func writePacket(track index: Int, data: Data, pts: Int64, dts: Int64, duration: Int64, isKeyframe: Bool) -> Bool {
        guard self.headerWritten, !self.finished else {
            self.lastError = "a packet outside the header and the end"
            return false
        }
        guard index >= 0, index < self.tracks.count else {
            self.lastError = tlkLit("g3k2s2g3xpbebxeo2tb5yyrtqhiwgm2b")
            return false
        }
        if let last = self.lastDts[index], dts <= last {
            self.lastError = "track \(index): DTS \(dts) after \(last) does not grow"
            return false
        }
        if dts > pts {
            self.lastError = "track \(index): DTS \(dts) after PTS \(pts)"
            return false
        }
        self.lastDts[index] = dts
        self.queued[index].append(Sample(data: data, pts: pts, dts: dts, duration: duration, isKeyframe: isKeyframe))
        return self.writeChunks(final: false)
    }

    public func finish() -> Bool {
        guard self.headerWritten else {
            self.lastError = tlkLit("mnixsgtualpzexyd7ie4umhkbba6n2r2xqyq")
            return false
        }
        guard !self.finished else {
            self.lastError = tlkLit("boyaydttvqca44tnyvxmdpwq6u")
            return false
        }
        guard self.writeChunks(final: true) else {
            return false
        }
        self.finished = true
        self.finalizing = true

        let movie = TlkMuxMovie.movie(tracks: self.tracks)
        let moovSize = Int64(movie.count)
        let reserved = self.reservedMoovSize
        if reserved > 0 && (moovSize == reserved || moovSize + 8 <= reserved) {
            var head = movie
            if moovSize < reserved {
                var free = TlkMuxBytes()
                free.u32(UInt32(reserved - moovSize))
                free.fourCC("free")
                head.append(free.data)
            }
            guard self.write(head, at: self.reservationStart) else {
                return false
            }
        } else {
            guard self.write(movie, at: self.size) else {
                return false
            }
            self.wroteMoovAtEnd = true
        }

        let mdatStart = self.headerEnd - TlkMuxWriter.mdatHeaderSize
        let mdatEnd = self.wroteMoovAtEnd ? self.size - moovSize : self.size
        var mdatSize = TlkMuxBytes()
        mdatSize.u64(UInt64(mdatEnd - mdatStart))
        guard self.write(mdatSize.data, at: mdatStart + 8) else {
            return false
        }
        if fsync(self.fd) != 0 {
            self.lastError = "fsync: \(errno)"
            return false
        }
        return true
    }

    private func seconds(_ ticks: Int64, track index: Int) -> Double {
        return Double(ticks) / Double(self.tracks[index].timescale)
    }

    private func writeChunks(final: Bool) -> Bool {
        while true {
            var hasSamples = false
            var ready = true
            var oldest = Double.infinity
            var newest = -Double.infinity
            for index in 0 ..< self.tracks.count {
                guard let first = self.queued[index].first, let last = self.queued[index].last else {
                    ready = false
                    continue
                }
                hasSamples = true
                let firstTime = self.seconds(first.dts, track: index)
                let lastTime = self.seconds(last.dts, track: index)
                oldest = min(oldest, firstTime)
                newest = max(newest, lastTime)
                if lastTime < self.chunkEnd {
                    ready = false
                }
            }
            if !hasSamples {
                return true
            }
            if !ready && !final && newest - oldest < TlkMuxWriter.maxBufferedDuration {
                return true
            }
            if oldest >= self.chunkEnd {
                self.chunkEnd += ((oldest - self.chunkEnd) / TlkMuxWriter.chunkDuration).rounded(.up) * TlkMuxWriter.chunkDuration
                if oldest >= self.chunkEnd {
                    self.chunkEnd += TlkMuxWriter.chunkDuration
                }
            }
            for index in 0 ..< self.tracks.count {
                var count = 0
                while count < self.queued[index].count && self.seconds(self.queued[index][count].dts, track: index) < self.chunkEnd {
                    count += 1
                }
                if count == 0 {
                    continue
                }
                let run = self.queued[index].prefix(count)
                var bytes = Data()
                for sample in run {
                    bytes.append(sample.data)
                }
                let offset = self.size
                guard self.write(bytes, at: offset) else {
                    return false
                }
                self.tracks[index].chunks.append((offset, count))
                for sample in run {
                    self.tracks[index].sizes.append(UInt32(sample.data.count))
                    self.tracks[index].dts.append(sample.dts)
                    self.tracks[index].pts.append(sample.pts)
                    self.tracks[index].durations.append(sample.duration)
                    self.tracks[index].keyframes.append(sample.isKeyframe)
                }
                self.queued[index].removeFirst(count)
            }
            self.chunkEnd += TlkMuxWriter.chunkDuration
        }
    }

    private func write(_ data: Data, at offset: Int64) -> Bool {
        let ok = data.withUnsafeBytes { buffer -> Bool in
            guard let base = buffer.baseAddress else {
                return true
            }
            var written = 0
            while written < buffer.count {
                let result = pwrite(self.fd, base.advanced(by: written), buffer.count - written, off_t(offset) + off_t(written))
                if result <= 0 {
                    return false
                }
                written += result
            }
            return true
        }
        guard ok else {
            self.lastError = "write at \(offset): \(errno)"
            return false
        }
        self.size = max(self.size, offset + Int64(data.count))
        self.writeObserver?(self.size, self.finalizing)
        return true
    }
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
