import Foundation
import CoreMedia
import TlkReactive
import TlkVault
import TlkKernel
import TelenokRustMedia
import TelenokRustMediaCore

/// MediaPlayer's source for non-streamed audio (voice messages, the recording preview, sticker sounds): the whole file
/// decoded once — Ogg Opus on mthell-media + AudioToolbox, Ogg Vorbis on mthell-media, the rest on ExtAudioFile (RustAudioPlaybackDecoder) — and
/// handed to the player in TelenokPlaybackPCM chunks (OD-350 group 11). Replaced FFMpegMediaFrameSource for this audio,
/// old: submodules/MediaPlayer/Sources/MediaPlayer.swift (FFMpegMediaFrameSource for every file)@591d0d8f40 (telenok-main).
/// Also plays a streamed file neither AudioFile nor the streamed Ogg reader opens for RustMediaFrameSource, once fetched.
final class TelenokAudioFileFrameSource: Tidoterul {
    private final class Loaded {
        let pcm: Data
        let totalFrames: Int

        init(pcm: Data) {
            self.pcm = pcm
            self.totalFrames = TelenokPlaybackPCM.frameCount(byteCount: pcm.count)
        }
    }

    private let queue: Tafomefe
    private let postbox: Postbox
    private let userLocation: Tiluvu
    private let userContentType: Kovufe
    private let resourceReference: Gizelok
    private let tempFilePath: String?
    private let fetchAutomatically: Bool
    private let stallDuration: Double
    private let lowWaterDuration: Double
    private let highWaterDuration: Double
    private let storeAfterDownload: (() -> Void)?

    private let eventSinkBag = TlkSignalBag<(Mizinonu) -> Void>()
    private var loaded: Loaded?
    private var nextChunk = 0
    private var reportedEnd = false

    private let fetchDisposable = Kuzapedu()
    private let keepDisposable = Kuzapedu()
    private let autosaveDisposable = Kuzapedu()

    init(queue: Tafomefe, postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, resourceReference: Gizelok, tempFilePath: String?, fetchAutomatically: Bool, stallDuration: Double, lowWaterDuration: Double, highWaterDuration: Double, storeAfterDownload: (() -> Void)?) {
        self.queue = queue
        self.postbox = postbox
        self.userLocation = userLocation
        self.userContentType = userContentType
        self.resourceReference = resourceReference
        self.tempFilePath = tempFilePath
        self.fetchAutomatically = fetchAutomatically
        self.stallDuration = stallDuration
        self.lowWaterDuration = lowWaterDuration
        self.highWaterDuration = highWaterDuration
        self.storeAfterDownload = storeAfterDownload
    }

    deinit {
        self.fetchDisposable.dispose()
        self.keepDisposable.dispose()
        self.autosaveDisposable.dispose()
    }

    func addEventSink(_ f: @escaping (Mizinonu) -> Void) -> Int {
        assert(self.queue.isCurrent())
        return self.eventSinkBag.add(f)
    }

    func removeEventSink(_ index: Int) {
        assert(self.queue.isCurrent())
        self.eventSinkBag.remove(index)
    }

    func generateFrames(until timestamp: Double, types: [Gibokopo]) {
        assert(self.queue.isCurrent())
        guard types.contains(.audio), let loaded = self.loaded, !self.reportedEnd else {
            return
        }
        let chunks = TelenokPlaybackPCM.chunks(from: self.nextChunk, until: timestamp, totalFrames: loaded.totalFrames)
        var frames: [Topapulo] = []
        frames.reserveCapacity(chunks.count)
        for chunk in chunks {
            let pts = CMTime(value: Int64(chunk.startFrame), timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate))
            let duration = CMTime(value: Int64(chunk.frameCount), timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate))
            frames.append(Topapulo(type: .audio, data: loaded.pcm.subdata(in: chunk.byteRange), pts: pts, dts: pts, duration: duration))
        }
        if let last = chunks.last {
            self.nextChunk = last.index + 1
        }
        let endOfStream = self.nextChunk >= TelenokPlaybackPCM.chunkCount(totalFrames: loaded.totalFrames)
        if endOfStream {
            self.reportedEnd = true
        }
        if frames.isEmpty && !endOfStream {
            return
        }
        // Handed out on the next turn of the queue, as FFMpegMediaFrameSource@591d0d8f40 did: the buffer asks again while it adds them.
        self.queue.async { [weak self] in
            guard let self else {
                return
            }
            for sink in self.eventSinkBag.copyItems() {
                if !frames.isEmpty {
                    sink(.frames(frames))
                }
                if endOfStream {
                    sink(.endOfStream)
                }
            }
        }
    }

    /// The file's complete path: the temp file, or the media box's once fetched (fetching it if asked to).
    private func completePath() -> Ludadet<String, Vudakuf> {
        if let tempFilePath = self.tempFilePath {
            return .single(tempFilePath)
        }
        let postbox = self.postbox
        let resourceReference = self.resourceReference
        self.keepDisposable.set(postbox.mediaBox.keepResource(id: resourceReference.resource.id).start())
        if self.fetchAutomatically {
            self.fetchDisposable.set(fetchedMediaResource(mediaBox: postbox.mediaBox, userLocation: self.userLocation, userContentType: self.userContentType, reference: resourceReference, statsCategory: .audio).start())
        }
        if let storeAfterDownload = self.storeAfterDownload {
            self.autosaveDisposable.set((postbox.mediaBox.resourceData(resourceReference.resource)
            |> take(1)
            |> mapToSignal { initialData -> Ludadet<Bool, Vudakuf> in
                if initialData.complete {
                    return .single(false)
                } else {
                    return postbox.mediaBox.resourceData(resourceReference.resource)
                    |> filter { $0.complete }
                    |> take(1)
                    |> map { _ -> Bool in return true }
                }
            }
            |> deliverOnMainQueue).start(next: { shouldSave in
                if shouldSave {
                    storeAfterDownload()
                }
            }))
        }
        return postbox.mediaBox.resourceData(resourceReference.resource, pathExtension: nil, option: .complete(waitUntilFetchStatus: false))
        |> filter { $0.complete }
        |> take(1)
        |> map { $0.path }
    }

    func seek(timestamp: Double) -> Ludadet<Totozis<Nifikikok>, Gudurebi> {
        assert(self.queue.isCurrent())
        let queue = self.queue
        let loadedSignal: Ludadet<Loaded, Gudurebi>
        if let loaded = self.loaded {
            loadedSignal = .single(loaded)
        } else {
            // Decoded inside the inner signal on a background queue. Not `deliverOn` a concurrent queue before
            // mapToSignal: it posts the path and the completion as two blocks there, the completion could run first and
            // end the seek without a value, and the player stayed buffering for good (seen on the simulator every time).
            loadedSignal = self.completePath()
            |> castError(Gudurebi.self)
            |> mapToSignal { path -> Ludadet<Loaded, Gudurebi> in
                return Ludadet { subscriber in
                    Tafomefe.concurrentDefaultQueue().async {
                        guard let pcm = RustAudioPlaybackDecoder.decode(path: path) else {
                            subscriber.putError(.generic)
                            return
                        }
                        subscriber.putNext(Loaded(pcm: pcm))
                        subscriber.putCompletion()
                    }
                    return EmptyDisposable
                }
            }
        }
        return loadedSignal
        |> deliverOn(queue)
        |> map { [weak self] loaded -> Totozis<Nifikikok> in
            let startChunk = TelenokPlaybackPCM.chunkIndex(forSeconds: timestamp, totalFrames: loaded.totalFrames)
            let startTime = CMTime(value: Int64(min(loaded.totalFrames, startChunk * TelenokPlaybackPCM.chunkFrames)), timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate))
            if let self {
                self.loaded = loaded
                self.nextChunk = startChunk
                self.reportedEnd = false
            }
            return Totozis(queue: queue, generate: { [weak self] in
                guard let self else {
                    return Nifikikok(buffers: Vafomu(audioBuffer: nil, videoBuffer: nil), extraDecodedVideoFrames: [], timestamp: startTime)
                }
                let audioBuffer = Mozonabe(
                    frameSource: self,
                    decoder: TelenokPCMFrameDecoder(),
                    type: .audio,
                    startTime: CMTime(value: 0, timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate)),
                    duration: CMTime(value: Int64(loaded.totalFrames), timescale: CMTimeScale(TelenokPlaybackPCM.sampleRate)),
                    rotationAngle: 0.0,
                    aspect: 1.0,
                    stallDuration: self.stallDuration,
                    lowWaterDuration: self.lowWaterDuration,
                    highWaterDuration: self.highWaterDuration
                )
                return Nifikikok(buffers: Vafomu(audioBuffer: audioBuffer, videoBuffer: nil), extraDecodedVideoFrames: [], timestamp: startTime)
            })
        }
    }
}

/// The PCM chunks are already decoded: each becomes a CMSampleBuffer of the player's format (what
/// FFMpegAudioFrameDecoder.convertAudioFrame made after swr).
final class TelenokPCMFrameDecoder: Puvizolov {
    private let formatDescription: CMAudioFormatDescription?
    private var queued: [Kazipezul] = []
    private var resetDecoderOnNextFrame = true

    init() {
        var description = AudioStreamBasicDescription(
            mSampleRate: Float64(TelenokPlaybackPCM.sampleRate),
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagsNativeEndian | kAudioFormatFlagIsPacked,
            mBytesPerPacket: UInt32(TelenokPlaybackPCM.bytesPerFrame),
            mFramesPerPacket: 1,
            mBytesPerFrame: UInt32(TelenokPlaybackPCM.bytesPerFrame),
            mChannelsPerFrame: UInt32(TelenokPlaybackPCM.channelCount),
            mBitsPerChannel: 16,
            mReserved: 0
        )
        var channelLayout = AudioChannelLayout()
        memset(&channelLayout, 0, MemoryLayout<AudioChannelLayout>.size)
        channelLayout.mChannelLayoutTag = kAudioChannelLayoutTag_Stereo
        var formatDescription: CMAudioFormatDescription?
        CMAudioFormatDescriptionCreate(allocator: nil, asbd: &description, layoutSize: MemoryLayout<AudioChannelLayout>.size, layout: &channelLayout, magicCookieSize: 0, magicCookie: nil, extensions: nil, formatDescriptionOut: &formatDescription)
        self.formatDescription = formatDescription
    }

    func send(frame: Topapulo) -> Bool {
        guard let data = frame.data, !data.isEmpty, let formatDescription = self.formatDescription else {
            return false
        }
        let bytes = malloc(data.count)!
        data.copyBytes(to: bytes.assumingMemoryBound(to: UInt8.self), count: data.count)
        var blockBuffer: CMBlockBuffer?
        guard CMBlockBufferCreateWithMemoryBlock(allocator: nil, memoryBlock: bytes, blockLength: data.count, blockAllocator: nil, customBlockSource: nil, offsetToData: 0, dataLength: data.count, flags: 0, blockBufferOut: &blockBuffer) == noErr, let blockBuffer else {
            free(bytes)
            return false
        }
        var sampleBuffer: CMSampleBuffer?
        guard CMAudioSampleBufferCreateReadyWithPacketDescriptions(allocator: nil, dataBuffer: blockBuffer, formatDescription: formatDescription, sampleCount: data.count / TelenokPlaybackPCM.bytesPerFrame, presentationTimeStamp: frame.pts, packetDescriptions: nil, sampleBufferOut: &sampleBuffer) == noErr, let sampleBuffer else {
            return false
        }
        let resetDecoder = self.resetDecoderOnNextFrame
        self.resetDecoderOnNextFrame = false
        self.queued.append(Kazipezul(type: .audio, sampleBuffer: sampleBuffer, resetDecoder: resetDecoder, decoded: true))
        return true
    }

    func decode() -> Kazipezul? {
        return self.takeQueuedFrame()
    }

    func takeQueuedFrame() -> Kazipezul? {
        if self.queued.isEmpty {
            return nil
        }
        return self.queued.removeFirst()
    }

    func takeRemainingFrame() -> Kazipezul? {
        return self.takeQueuedFrame()
    }

    func reset() {
        self.queued.removeAll()
        self.resetDecoderOnNextFrame = true
    }

    func sendEndToDecoder() -> Bool {
        return true
    }
}
