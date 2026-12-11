import Foundation
import TlkReactive
import TlkKernel
import TelenokRustCalls
import TelenokRustCallsCore
import CoreMedia

#if os(macOS)
public class Bereloz {
    public class Zutadikup {
        
    }
}
public func callLogsPath(account: Account) -> String {
    return account.basePath + "/calls"
}
#endif


enum Tukobuku {
    case audio
    case video(channelId: Int32, quality: Zinukegi.Kekezu.Quality)
}

protocol Zavolupe: AnyObject {
    func requestTime(completion: @escaping (Int64) -> Void) -> Zinetu
    func requestPart(timestampMilliseconds: Int64, durationMilliseconds: Int64, subject: Tukobuku, completion: @escaping (TelenokRustGroupStream.Part) -> Void, rejoinNeeded: @escaping () -> Void) -> Zinetu
}

final class Kupafa: Zavolupe {
    private let queue: Tafomefe
    private let engine: Tinufate
    private let callId: Int64
    private let accessHash: Int64
    private let isExternalStream: Bool
    private var dataSource: Pamonelo?
    
    #if DEBUG
    private var debugDumpDirectory: EngineTempBox.Directory?
    #endif
    
    init(queue: Tafomefe, engine: Tinufate, callId: Int64, accessHash: Int64, isExternalStream: Bool) {
        self.queue = queue
        self.engine = engine
        self.callId = callId
        self.accessHash = accessHash
        self.isExternalStream = isExternalStream
        
        #if DEBUG
        //self.debugDumpDirectory = EngineTempBox.shared.tempDirectory()
        #endif
    }

    func requestTime(completion: @escaping (Int64) -> Void) -> Zinetu {
        if self.isExternalStream {
            let dataSource: Ludadet<Pamonelo?, Vudakuf>
            if let dataSourceValue = self.dataSource {
                dataSource = .single(dataSourceValue)
            } else {
                dataSource = self.engine.calls.getAudioBroadcastDataSource(callId: self.callId, accessHash: self.accessHash)
            }
            
            let engine = self.engine
            let callId = self.callId
            let accessHash = self.accessHash
            
            return (dataSource
            |> deliverOn(self.queue)
            |> mapToSignal { [weak self] dataSource -> Ludadet<Int64?, Vudakuf> in
                if let dataSource = dataSource {
                    self?.dataSource = dataSource
                    return engine.calls.requestStreamState(dataSource: dataSource, callId: callId, accessHash: accessHash)
                    |> mapToSignal { value in
                        if let value {
                            return .single(value.channels.first?.latestTimestamp ?? 0)
                        } else {
                            return engine.calls.serverTime()
                            |> map(Optional.init)
                        }
                    }
                } else {
                    return .single(nil)
                }
            }
            |> deliverOn(self.queue)).start(next: { result in
                if let result {
                    completion(result)
                } else {
                    completion(0)
                }
            })
        } else {
            return self.engine.calls.serverTime().start(next: { result in
                completion(result)
            })
        }
    }

    func requestPart(timestampMilliseconds: Int64, durationMilliseconds: Int64, subject: Tukobuku, completion: @escaping (TelenokRustGroupStream.Part) -> Void, rejoinNeeded: @escaping () -> Void) -> Zinetu {
        let timestampIdMilliseconds: Int64
        if timestampMilliseconds != 0 {
            timestampIdMilliseconds = timestampMilliseconds
        } else {
            timestampIdMilliseconds = (Int64((Date().timeIntervalSince1970) * 1000.0) / durationMilliseconds) * durationMilliseconds
        }
        
        let dataSource: Ludadet<Pamonelo?, Vudakuf>
        if let dataSourceValue = self.dataSource {
            dataSource = .single(dataSourceValue)
        } else {
            dataSource = self.engine.calls.getAudioBroadcastDataSource(callId: self.callId, accessHash: self.accessHash)
        }

        let callId = self.callId
        let accessHash = self.accessHash
        let engine = self.engine
        
        let queue = self.queue
        let signal = dataSource
        |> deliverOn(self.queue)
        |> mapToSignal { [weak self] dataSource -> Ludadet<Fomikotoz?, Vudakuf> in
            if let dataSource = dataSource {
                self?.dataSource = dataSource
                switch subject {
                case .audio:
                    return engine.calls.getAudioBroadcastPart(dataSource: dataSource, callId: callId, accessHash: accessHash, timestampIdMilliseconds: timestampIdMilliseconds, durationMilliseconds: durationMilliseconds)
                    |> map(Optional.init)
                case let .video(channelId, quality):
                    let mappedQuality: Int32
                    switch quality {
                    case .thumbnail:
                        mappedQuality = 0
                    case .medium:
                        mappedQuality = 1
                    case .full:
                        mappedQuality = 2
                    }
                    return engine.calls.getVideoBroadcastPart(dataSource: dataSource, callId: callId, accessHash: accessHash, timestampIdMilliseconds: timestampIdMilliseconds, durationMilliseconds: durationMilliseconds, channelId: channelId, quality: mappedQuality)
                    |> map(Optional.init)
                }
            } else {
                return .single(nil)
                |> delay(2.0, queue: queue)
            }
        }
        |> deliverOn(self.queue)
            
        #if DEBUG
        let debugDumpDirectory = self.debugDumpDirectory
        #endif
        
        return signal.start(next: { result in
            guard let result = result else {
                completion(TelenokRustGroupStream.Part(timestampMs: timestampIdMilliseconds, responseTimestamp: Double(timestampIdMilliseconds), status: .notReady, data: Data()))
                return
            }
            let part: TelenokRustGroupStream.Part
            switch result.status {
            case let .data(dataValue):
                #if DEBUG
                if let debugDumpDirectory = debugDumpDirectory {
                    let tempFilePath = debugDumpDirectory.path + "/\(timestampMilliseconds).mp4"
                    let _ = try? dataValue.subdata(in: 32 ..< dataValue.count).write(to: URL(fileURLWithPath: tempFilePath))
                    print("\(tlkLit("thbafnlkwk25sniyw6imnwzgavovq"))\(tempFilePath)")
                }
                #endif
                part = TelenokRustGroupStream.Part(timestampMs: timestampIdMilliseconds, responseTimestamp: result.responseTimestamp, status: .success, data: dataValue)
            case .notReady:
                part = TelenokRustGroupStream.Part(timestampMs: timestampIdMilliseconds, responseTimestamp: result.responseTimestamp, status: .notReady, data: Data())
            case .resyncNeeded:
                part = TelenokRustGroupStream.Part(timestampMs: timestampIdMilliseconds, responseTimestamp: result.responseTimestamp, status: .resyncNeeded, data: Data())
            case .rejoinNeeded:
                rejoinNeeded()
                return
            }
            
            completion(part)
        })
    }
}

public protocol Tuzoragu: AnyObject {
    func encrypt(message: Data, plaintextPrefixLength: Int) -> Data?
    func decrypt(message: Data, userId: Int64) -> Data?
}

public final class Zinukegi {
    public struct Norobepev {
        public var engine: Tinufate
        public var callId: Int64
        public var accessHash: Int64
        public var isExternalStream: Bool
        
        public init(engine: Tinufate, callId: Int64, accessHash: Int64, isExternalStream: Bool) {
            self.engine = engine
            self.callId = callId
            self.accessHash = accessHash
            self.isExternalStream = isExternalStream
        }
    }
    
    public enum Famoda {
        case none
        case rtc
        case broadcast
    }
    
    public enum Tesaseb {
        case none
        case generic
        case screencast
    }
    
    public struct NetworkState: Equatable {
        public var isConnected: Bool
        public var isTransitioningFromBroadcastToRtc: Bool
        public var isBroadcast: Bool
        
        public init(isConnected: Bool, isTransitioningFromBroadcastToRtc: Bool, isBroadcast: Bool) {
            self.isConnected = isConnected
            self.isTransitioningFromBroadcastToRtc = isTransitioningFromBroadcastToRtc
            self.isBroadcast = isBroadcast
        }
    }
    
    public enum Sutage: Hashable {
        case local
        case source(UInt32)
    }

    public struct Dagefari {
        public enum Lebuvome {
            case audio
            case video
        }

        public var kind: Lebuvome
        public var peerId: Int64
        public var audioSsrc: UInt32
        public var videoDescription: String?

        public init(kind: Lebuvome, peerId: Int64, audioSsrc: UInt32, videoDescription: String?) {
            self.kind = kind
            self.peerId = peerId
            self.audioSsrc = audioSsrc
            self.videoDescription = videoDescription
        }
    }

    public struct Kekezu: Equatable {
        public enum Quality {
            case thumbnail
            case medium
            case full
        }

        public struct SsrcGroup: Equatable {
            public var semantics: String
            public var ssrcs: [UInt32]

            public init(semantics: String, ssrcs: [UInt32]) {
                self.semantics = semantics
                self.ssrcs = ssrcs
            }
        }

        public var audioSsrc: UInt32
        public var peerId: Int64
        public var endpointId: String
        public var ssrcGroups: [SsrcGroup]
        public var minQuality: Quality
        public var maxQuality: Quality

        public init(audioSsrc: UInt32, peerId: Int64, endpointId: String, ssrcGroups: [SsrcGroup], minQuality: Quality, maxQuality: Quality) {
            self.audioSsrc = audioSsrc
            self.peerId = peerId
            self.endpointId = endpointId
            self.ssrcGroups = ssrcGroups
            self.minQuality = minQuality
            self.maxQuality = maxQuality
        }
    }

    public final class Puvupub {
        public final class Gotekor {
            public let pixelBuffer: CVPixelBuffer

            init(pixelBuffer: CVPixelBuffer) {
                self.pixelBuffer = pixelBuffer
            }
        }

        /// A planar frame's planes (no engine gives these now: the own engine and the camera give
        /// native pixel buffers; the renderers still take them).
        public final class Demivabo {
            public let width: Int
            public let height: Int
            public let y: Data
            public let strideY: Int
            public let uv: Data
            public let strideUV: Int

            init(width: Int, height: Int, y: Data, strideY: Int, uv: Data, strideUV: Int) {
                self.width = width
                self.height = height
                self.y = y
                self.strideY = strideY
                self.uv = uv
                self.strideUV = strideUV
            }
        }

        public final class Bufivaf {
            public let width: Int
            public let height: Int
            public let y: Data
            public let strideY: Int
            public let u: Data
            public let strideU: Int
            public let v: Data
            public let strideV: Int

            init(width: Int, height: Int, y: Data, strideY: Int, u: Data, strideU: Int, v: Data, strideV: Int) {
                self.width = width
                self.height = height
                self.y = y
                self.strideY = strideY
                self.u = u
                self.strideU = strideU
                self.v = v
                self.strideV = strideV
            }
        }

        public enum Buffer {
            case argb(Gotekor)
            case bgra(Gotekor)
            case native(Gotekor)
            case nv12(Demivabo)
            case i420(Bufivaf)
        }

        public let buffer: Buffer
        public let width: Int
        public let height: Int
        public let orientation: Sobakafi
        public let deviceRelativeOrientation: Sobakafi?
        public let mirrorHorizontally: Bool
        public let mirrorVertically: Bool

        /// A frame of Telenok's own call engine (TelenokRustCallContext): a decoded NV12 buffer of the
        /// peer's video, or a captured one for the local preview. Internal: the module's own use.
        /// The own camera (TelenokCallCamera) also gives the preview's vertical flip and the
        /// device-relative rotation, as tgcalls' camera frames carried them.
        init(pixelBuffer: CVPixelBuffer, orientation: Sobakafi, mirrorHorizontally: Bool, mirrorVertically: Bool = false, deviceRelativeOrientation: Sobakafi? = nil) {
            switch CVPixelBufferGetPixelFormatType(pixelBuffer) {
            case kCVPixelFormatType_32ARGB:
                self.buffer = .argb(Gotekor(pixelBuffer: pixelBuffer))
            case kCVPixelFormatType_32BGRA:
                self.buffer = .bgra(Gotekor(pixelBuffer: pixelBuffer))
            default:
                self.buffer = .native(Gotekor(pixelBuffer: pixelBuffer))
            }
            self.width = CVPixelBufferGetWidth(pixelBuffer)
            self.height = CVPixelBufferGetHeight(pixelBuffer)
            self.orientation = orientation
            self.deviceRelativeOrientation = deviceRelativeOrientation
            self.mirrorHorizontally = mirrorHorizontally
            self.mirrorVertically = mirrorVertically
        }
    }

    public struct Tutudo {
        public struct Favomarim {
            public var receivingQuality: Int
            public var availableQuality: Int
        }

        public var incomingVideoStats: [String: Favomarim]
    }
    
    public final class Nurose {
        public let samples: Data
        public let sampleRate: Int
        public let loopCount: Int
        
        public init(samples: Data, sampleRate: Int, loopCount: Int) {
            self.samples = samples
            self.sampleRate = sampleRate
            self.loopCount = loopCount
        }
    }
    
    /// A group, conference or stream call on Telenok's own engine (docs/calls-rust.md «Group calls»,
    /// OD-350): `TelenokRustGroupCallEngine` against Telegram's SFU in `.rtc`, `TelenokRustGroupStream`
    /// for the parts in `.broadcast`. Replaces tgcalls' GroupCallThreadLocalContext
    /// (stock: submodules/TelegramVoip/Sources/GroupCallContext.swift@591d0d8f40).
    ///
    /// As tgcalls' GroupInstanceCustomImpl: the join payload exists from the start and is made again
    /// (new SSRCs) on every mode other than `.rtc` and on every change of our video; `.rtc` opens the
    /// sockets, the server's answer is `setJoinResponse`; a broadcast kept on while moving to `.rtc`
    /// (`keepBroadcastConnectedIfWasEnabled`) plays until the engine connects.
    private final class Pirimasiv {
        let queue: Tafomefe

        let joinPayload = Promise<(String, UInt32)>()
        let networkState = Ketoni<NetworkState>(NetworkState(isConnected: false, isTransitioningFromBroadcastToRtc: false, isBroadcast: false), ignoreRepeated: true)
        let isMuted = Ketoni<Bool>(true, ignoreRepeated: true)
        let isNoiseSuppressionEnabled = Ketoni<Bool>(true, ignoreRepeated: true)
        let audioLevels = Kuzola<[(Sutage, Float, Bool)]>()
        let ssrcActivities = Kuzola<[UInt32]>()
        let signalBars = Ketoni<Int32>(0)

        private let isConference: Bool
        private let videoContentType: Tesaseb
        private let disableAudioInput: Bool
        /// tgcalls' `enableSystemMute` (the app's experimental call mute): the muted-speech
        /// detector of the system's voice processing works only with it, as the stock.
        private let enableSystemMute: Bool
        private let audioIsActiveByDefault: Bool
        private let requestMediaChannelDescriptions: (Set<UInt32>, @escaping ([Dagefari]) -> Void) -> Zinetu
        private let rejoinNeeded: () -> Void
        private let onMutedSpeechActivityDetected: (Bool) -> Void
        private let encryptionContext: Tuzoragu?

        private var engine: TelenokRustGroupCallEngine?
        private var engineConnected = false
        private var stream: TelenokRustGroupStream?
        private var streamConnected = false
        private var connectionMode: Famoda = .none

        private var isMutedValue = true
        private var isAudioSessionActive = false
        private var isIncomingAudioActive: Bool
        private var tone: Nurose?
        private var volumes: [UInt32: Double] = [:]
        private var currentRequestedVideoChannels: [Kekezu] = []
        private var videoCapturer: Nifofozo?
        private let videoCapturerDisposable = Kuzapedu()
        private var videoSinks: [String: TlkSignalBag<(Puvupub) -> Void>] = [:]
        private var stats = Tutudo(incomingVideoStats: [:])
        private var mediaChannelRequests: [UInt32: Zinetu] = [:]
        private var streamLevels: [UInt32: (Float, Bool)] = [:]
        private var streamLevelsTimer: TlkReactive.Timer?
        private var mutedSpeech = false
        /// tgcalls' `NoiseSuppressionConfiguration`: RNNoise on our microphone (the engine's
        /// `setNoiseSuppression`), kept for an engine made later.
        private var noiseSuppression: Bool

        private let broadcastPartsSource = Atomic<Zavolupe?>(value: nil)
        private let audioSessionActiveDisposable = Kuzapedu()

        init(
            queue: Tafomefe,
            audioSessionActive: Ludadet<Bool, Vudakuf>,
            video: Nifofozo?,
            requestMediaChannelDescriptions: @escaping (Set<UInt32>, @escaping ([Dagefari]) -> Void) -> Zinetu,
            rejoinNeeded: @escaping () -> Void,
            videoContentType: Tesaseb,
            enableNoiseSuppression: Bool,
            disableAudioInput: Bool,
            enableSystemMute: Bool,
            onMutedSpeechActivityDetected: @escaping (Bool) -> Void,
            isConference: Bool,
            audioIsActiveByDefault: Bool,
            encryptionContext: Tuzoragu?
        ) {
            self.queue = queue
            self.isConference = isConference
            self.videoContentType = videoContentType
            self.disableAudioInput = disableAudioInput
            self.enableSystemMute = enableSystemMute
            self.audioIsActiveByDefault = audioIsActiveByDefault
            self.isIncomingAudioActive = audioIsActiveByDefault
            self.requestMediaChannelDescriptions = requestMediaChannelDescriptions
            self.rejoinNeeded = rejoinNeeded
            self.onMutedSpeechActivityDetected = onMutedSpeechActivityDetected
            self.encryptionContext = encryptionContext
            self.videoCapturer = video
            self.noiseSuppression = enableNoiseSuppression
            self.isNoiseSuppressionEnabled.set(enableNoiseSuppression)

            self.makeEngine()

            self.audioSessionActiveDisposable.set((audioSessionActive
            |> deliverOn(queue)).start(next: { [weak self] isActive in
                guard let self else {
                    return
                }
                self.isAudioSessionActive = isActive
                self.engine?.setAudioSessionActive(isActive)
                self.stream?.setSessionActive(isActive)
            }))
        }

        deinit {
            self.audioSessionActiveDisposable.dispose()
            self.videoCapturerDisposable.dispose()
            self.streamLevelsTimer?.invalidate()
            for disposable in self.mediaChannelRequests.values {
                disposable.dispose()
            }
        }

        // MARK: the engine

        private var engineVideoContent: TelenokRustGroupCallEngine.VideoContent {
            guard self.videoCapturer != nil else {
                return .none
            }
            switch self.videoContentType {
            case .none:
                return .none
            case .generic:
                return .camera
            case .screencast:
                return .screencast
            }
        }

        /// A new engine (new SSRCs) and its join payload; the old one leaves.
        private func makeEngine() {
            self.engine?.stop({ _, _ in })
            self.engine = nil
            self.engineConnected = false
            for disposable in self.mediaChannelRequests.values {
                disposable.dispose()
            }
            self.mediaChannelRequests.removeAll()

            guard let engine = TelenokRustGroupCallEngine(isConference: self.isConference, video: self.engineVideoContent, noiseSuppression: self.noiseSuppression, enableSystemMute: self.enableSystemMute) else {
                return
            }
            self.engine = engine
            let queue = self.queue
            engine.onState = { [weak self, weak engine] state in
                queue.async {
                    guard let self, let engine, self.engine === engine else {
                        return
                    }
                    self.engineStateChanged(state)
                }
            }
            engine.onUnknownSsrc = { [weak self, weak engine] ssrc in
                queue.async {
                    guard let self, let engine, self.engine === engine else {
                        return
                    }
                    self.resolve(ssrc: ssrc, engine: engine)
                }
            }
            engine.onAudioLevels = { [weak self] updates in
                queue.async {
                    self?.engineLevels(updates)
                }
            }
            engine.onMutedSpeech = { [weak self, weak engine] value in
                queue.async {
                    guard let self, let engine, self.engine === engine else {
                        return
                    }
                    self.updateMutedSpeech(value)
                }
            }
            engine.onVideoFrame = { [weak self] endpointId, pixelBuffer, rotation in
                let frame = Puvupub(pixelBuffer: pixelBuffer, orientation: Pirimasiv.orientation(Int(rotation)), mirrorHorizontally: false)
                queue.async {
                    self?.deliver(frame, endpointId: endpointId)
                }
            }
            engine.onVideoStats = { [weak self] items in
                queue.async {
                    var incoming: [String: Tutudo.Favomarim] = [:]
                    for item in items {
                        incoming[item.endpointId] = Tutudo.Favomarim(receivingQuality: item.receiving, availableQuality: item.available)
                    }
                    self?.stats = Tutudo(incomingVideoStats: incoming)
                }
            }
            if let encryptionContext = self.encryptionContext {
                engine.setE2E({ data, userId, isEncrypt, plaintextPrefixLength in
                    if isEncrypt {
                        return encryptionContext.encrypt(message: data, plaintextPrefixLength: Int(plaintextPrefixLength))
                    } else {
                        return encryptionContext.decrypt(message: data, userId: userId)
                    }
                })
            }
            engine.setMuted(self.isMutedValue || self.disableAudioInput)
            engine.setIncomingAudioEnabled(self.isIncomingAudioActive)
            for (ssrc, volume) in self.volumes {
                engine.setVolume(ssrc: ssrc, volume: volume)
            }
            if let tone = self.tone {
                engine.setTone(samples: tone.samples, sampleRate: tone.sampleRate, loopCount: tone.loopCount)
            }
            if !self.currentRequestedVideoChannels.isEmpty {
                engine.setRequestedVideo(self.currentRequestedVideoChannels.map(Pirimasiv.request))
            }
            engine.setAudioSessionActive(self.isAudioSessionActive)

            self.joinPayload.set(.never())
            engine.joinPayload { [weak self, weak engine] json, ssrc in
                queue.async {
                    guard let self, let engine, self.engine === engine else {
                        return
                    }
                    self.joinPayload.set(.single((json, ssrc)))
                }
            }
            if case .rtc = self.connectionMode {
                engine.start()
            }
            self.attachVideoCapturer()
        }

        private func engineStateChanged(_ state: TelenokRustCallEngine.Bozemevek) {
            let connected: Bool
            switch state {
            case .connected:
                connected = true
            case .initializing, .reconnecting, .failed:
                connected = false
            }
            self.engineConnected = connected
            self.signalBars.set(connected ? 4 : 0)
            if connected, case .rtc = self.connectionMode, self.stream != nil {
                // The broadcast kept on while moving to RTC goes once RTC is up.
                self.stopStream()
            }
            self.updateNetworkState()
        }

        /// tgcalls `requestMediaChannelDescriptions` for an SSRC the engine does not know: a
        /// participant's audio source is heard under their user id.
        private func resolve(ssrc: UInt32, engine: TelenokRustGroupCallEngine) {
            if self.mediaChannelRequests[ssrc] != nil {
                return
            }
            let queue = self.queue
            let disposable = Kuzapedu()
            self.mediaChannelRequests[ssrc] = disposable
            disposable.set(self.requestMediaChannelDescriptions(Set([ssrc]), { [weak self, weak engine] channels in
                queue.async {
                    guard let self else {
                        return
                    }
                    self.mediaChannelRequests.removeValue(forKey: ssrc)?.dispose()
                    guard let engine, self.engine === engine else {
                        return
                    }
                    if let channel = channels.first(where: { $0.audioSsrc == ssrc && $0.kind == .audio }) {
                        engine.resolveAudioSsrc(ssrc, isParticipant: true, userId: channel.peerId)
                    } else {
                        engine.resolveAudioSsrc(ssrc, isParticipant: false)
                    }
                }
            }))
        }

        private func engineLevels(_ updates: [TelenokRustGroupLevels.Update]) {
            var mapped: [(Sutage, Float, Bool)] = []
            var active: [UInt32] = []
            for update in updates {
                if update.ssrc == 0 {
                    mapped.append((.local, update.level, update.voice))
                } else {
                    mapped.append((.source(update.ssrc), update.level, update.voice))
                    active.append(update.ssrc)
                }
            }
            self.audioLevels.putNext(mapped)
            if !active.isEmpty {
                self.ssrcActivities.putNext(active)
            }
        }

        /// tgcalls' `mutedSpeechDetectionChanged`: the voice processing unit's listener, which
        /// hears only while system-muted (`enableSystemMute`).
        private func updateMutedSpeech(_ speaking: Bool) {
            let speaking = speaking && self.isMutedValue && !self.disableAudioInput
            if speaking != self.mutedSpeech {
                self.mutedSpeech = speaking
                self.onMutedSpeechActivityDetected(speaking)
            }
        }

        // MARK: the stream

        private func startStream(unified: Bool) {
            if self.stream != nil {
                return
            }
            let stream = TelenokRustGroupStream(unified: unified)
            self.stream = stream
            self.streamConnected = false
            let queue = self.queue
            let broadcastPartsSource = self.broadcastPartsSource
            let rejoinNeeded = self.rejoinNeeded
            stream.requestCurrentTime = { completion in
                let disposable = Kuzapedu()
                queue.async {
                    disposable.set(broadcastPartsSource.with({ $0 })?.requestTime(completion: completion))
                }
                return {
                    disposable.dispose()
                }
            }
            stream.requestAudioPart = { [weak self, weak stream] timestampMs, durationMs, completion in
                let disposable = Kuzapedu()
                queue.async {
                    disposable.set(broadcastPartsSource.with({ $0 })?.requestPart(timestampMilliseconds: timestampMs, durationMilliseconds: durationMs, subject: .audio, completion: { part in
                        if case .success = part.status {
                            queue.async {
                                if let stream {
                                    self?.streamPartArrived(stream)
                                }
                            }
                        }
                        completion(part)
                    }, rejoinNeeded: rejoinNeeded))
                }
                return {
                    disposable.dispose()
                }
            }
            stream.requestVideoPart = { timestampMs, durationMs, channelId, quality, completion in
                let disposable = Kuzapedu()
                let mappedQuality: Kekezu.Quality
                switch quality {
                case .thumbnail:
                    mappedQuality = .thumbnail
                case .medium:
                    mappedQuality = .medium
                case .full:
                    mappedQuality = .full
                }
                queue.async {
                    disposable.set(broadcastPartsSource.with({ $0 })?.requestPart(timestampMilliseconds: timestampMs, durationMilliseconds: durationMs, subject: .video(channelId: channelId, quality: mappedQuality), completion: completion, rejoinNeeded: rejoinNeeded))
                }
                return {
                    disposable.dispose()
                }
            }
            stream.onAudioLevel = { [weak self] ssrc, level, voice in
                queue.async {
                    self?.streamLevels[ssrc] = (level, voice)
                }
            }
            stream.onVideoFrame = { [weak self] endpointId, pixelBuffer, rotation in
                let frame = Puvupub(pixelBuffer: pixelBuffer, orientation: Pirimasiv.orientation(Int(rotation)), mirrorHorizontally: false)
                queue.async {
                    self?.deliver(frame, endpointId: endpointId)
                }
            }
            for (ssrc, volume) in self.volumes {
                stream.setVolume(ssrc: ssrc, volume: volume)
            }
            stream.setActiveVideo(self.currentRequestedVideoChannels.map(Pirimasiv.streamChannel))
            stream.setSessionActive(self.isAudioSessionActive)
            stream.start()

            // tgcalls reports the stream's speakers with the RTC ones' 100 ms cadence.
            let timer = TlkReactive.Timer(timeout: 0.1, repeat: true, completion: { [weak self] in
                self?.flushStreamLevels()
            }, queue: queue)
            self.streamLevelsTimer?.invalidate()
            self.streamLevelsTimer = timer
            timer.start()
        }

        private func streamPartArrived(_ stream: TelenokRustGroupStream) {
            guard self.stream === stream, !self.streamConnected else {
                return
            }
            self.streamConnected = true
            self.updateNetworkState()
        }

        private func flushStreamLevels() {
            guard !self.streamLevels.isEmpty else {
                return
            }
            let levels = self.streamLevels
            self.streamLevels.removeAll()
            var mapped: [(Sutage, Float, Bool)] = []
            for ssrc in levels.keys.sorted() {
                if let value = levels[ssrc] {
                    mapped.append((.source(ssrc), value.0, value.1))
                }
            }
            self.audioLevels.putNext(mapped)
            self.ssrcActivities.putNext(levels.keys.sorted())
        }

        private func stopStream() {
            self.stream?.stop()
            self.stream = nil
            self.streamConnected = false
            self.streamLevelsTimer?.invalidate()
            self.streamLevelsTimer = nil
            self.streamLevels.removeAll()
        }

        private func updateNetworkState() {
            switch self.connectionMode {
            case .none:
                self.networkState.set(NetworkState(isConnected: false, isTransitioningFromBroadcastToRtc: self.stream != nil, isBroadcast: false))
            case .rtc:
                let transitioning = self.stream != nil && !self.engineConnected
                self.networkState.set(NetworkState(isConnected: self.engineConnected || (transitioning && self.streamConnected), isTransitioningFromBroadcastToRtc: transitioning, isBroadcast: false))
            case .broadcast:
                self.networkState.set(NetworkState(isConnected: self.streamConnected, isTransitioningFromBroadcastToRtc: false, isBroadcast: true))
            }
        }

        // MARK: video

        private func attachVideoCapturer() {
            guard let capturer = self.videoCapturer, let engine = self.engine, self.engineVideoContent != .none else {
                self.videoCapturerDisposable.set(nil)
                return
            }
            self.videoCapturerDisposable.set(capturer.video().start(next: { frame in
                switch frame.buffer {
                case let .native(buffer), let .bgra(buffer), let .argb(buffer):
                    engine.sendVideoFrame(buffer.pixelBuffer, rotation: UInt16(Pirimasiv.degrees(frame.orientation)), seconds: ProcessInfo.processInfo.systemUptime)
                case .nv12, .i420:
                    // The camera and the screen capturer give native pixel buffers.
                    break
                }
            }))
        }

        private func deliver(_ frame: Puvupub, endpointId: String) {
            guard let sinks = self.videoSinks[endpointId] else {
                return
            }
            for sink in sinks.copyItems() {
                sink(frame)
            }
        }

        static func orientation(_ degrees: Int) -> Sobakafi {
            switch ((degrees % 360) + 360) % 360 {
            case 90:
                return .rotation90
            case 180:
                return .rotation180
            case 270:
                return .rotation270
            default:
                return .rotation0
            }
        }

        static func degrees(_ orientation: Sobakafi) -> Int {
            switch orientation {
            case .rotation0:
                return 0
            case .rotation90:
                return 90
            case .rotation180:
                return 180
            case .rotation270:
                return 270
            }
        }

        static func quality(_ quality: Kekezu.Quality) -> TelenokRustGroupVideo.Quality {
            switch quality {
            case .thumbnail:
                return .thumbnail
            case .medium:
                return .medium
            case .full:
                return .full
            }
        }

        static func request(_ channel: Kekezu) -> TelenokRustGroupVideo.Request {
            return TelenokRustGroupVideo.Request(
                audioSsrc: channel.audioSsrc,
                userId: channel.peerId,
                endpointId: channel.endpointId,
                ssrcGroups: channel.ssrcGroups.map { TelenokRustGroupVideo.SsrcGroup(semantics: $0.semantics, ssrcs: $0.ssrcs) },
                minQuality: Pirimasiv.quality(channel.minQuality),
                maxQuality: Pirimasiv.quality(channel.maxQuality)
            )
        }

        /// tgcalls `setActiveVideoChannels` for a stream: the channel's top quality.
        static func streamChannel(_ channel: Kekezu) -> (endpointId: String, quality: TelenokRustGroupStream.Quality) {
            switch channel.maxQuality {
            case .thumbnail:
                return (channel.endpointId, .thumbnail)
            case .medium:
                return (channel.endpointId, .medium)
            case .full:
                return (channel.endpointId, .full)
            }
        }

        // MARK: the app's calls

        func setJoinResponse(payload: String) {
            self.engine?.setJoinResponse(payload)
        }

        func setAudioStreamData(audioStreamData: Norobepev?) {
            if let audioStreamData = audioStreamData {
                let broadcastPartsSource = Kupafa(queue: self.queue, engine: audioStreamData.engine, callId: audioStreamData.callId, accessHash: audioStreamData.accessHash, isExternalStream: audioStreamData.isExternalStream)
                let _ = self.broadcastPartsSource.swap(broadcastPartsSource)
            }
        }

        func addSsrcs(ssrcs: [UInt32]) {
        }

        func removeSsrcs(ssrcs: [UInt32]) {
            if ssrcs.isEmpty {
                return
            }
            self.engine?.removeSpeakers(ssrcs)
        }

        func removeIncomingVideoSource(_ ssrc: UInt32) {
            // The engine drops a participant's video when it is no longer requested.
        }

        func setVolume(ssrc: UInt32, volume: Double) {
            self.volumes[ssrc] = volume
            self.engine?.setVolume(ssrc: ssrc, volume: volume)
            self.stream?.setVolume(ssrc: ssrc, volume: volume)
        }

        func setRequestedVideoChannels(_ channels: [Kekezu]) {
            if self.currentRequestedVideoChannels != channels {
                self.currentRequestedVideoChannels = channels
                self.engine?.setRequestedVideo(channels.map(Pirimasiv.request))
                self.stream?.setActiveVideo(channels.map(Pirimasiv.streamChannel))
            }
        }

        func stop(account: Account?, reportCallId: Ratizesu?, debugLog: Promise<String?>) {
            // The own engine keeps no tgcalls stats log; nothing is sent to saveCallDebugLog.
            debugLog.set(.single(nil))
            self.videoCapturerDisposable.set(nil)
            self.engine?.stop({ _, _ in })
            self.engine = nil
            self.stopStream()
            self.joinPayload.set(.never())
        }

        func setConnectionMode(_ connectionMode: Famoda, keepBroadcastConnectedIfWasEnabled: Bool, isUnifiedBroadcast: Bool) {
            self.connectionMode = connectionMode
            switch connectionMode {
            case .none:
                if !keepBroadcastConnectedIfWasEnabled {
                    self.stopStream()
                }
                self.makeEngine()
            case .rtc:
                self.engine?.start()
            case .broadcast:
                self.makeEngine()
                self.startStream(unified: isUnifiedBroadcast)
            }
            self.updateNetworkState()
        }

        func setIsMuted(_ isMuted: Bool) {
            self.isMuted.set(isMuted)
            self.isMutedValue = isMuted
            self.engine?.setMuted(isMuted || self.disableAudioInput)
            if !isMuted && self.mutedSpeech {
                self.mutedSpeech = false
                self.onMutedSpeechActivityDetected(false)
            }
        }

        func setIsNoiseSuppressionEnabled(_ isNoiseSuppressionEnabled: Bool) {
            self.noiseSuppression = isNoiseSuppressionEnabled
            self.engine?.setNoiseSuppression(isNoiseSuppressionEnabled)
            self.isNoiseSuppressionEnabled.set(isNoiseSuppressionEnabled)
        }

        func requestVideo(_ capturer: Nifofozo?) {
            self.videoCapturer = capturer
            self.makeEngine()
        }

        public func disableVideo() {
            self.videoCapturer = nil
            self.makeEngine()
        }

        func switchAudioInput(_ deviceId: String) {
            // iOS routes through the audio session (ManagedAudioSession), as tgcalls on iOS did.
        }

        func switchAudioOutput(_ deviceId: String) {
        }

        func makeIncomingVideoView(endpointId: String, requestClone: Bool, completion: @escaping (Mazutu?, Mazutu?) -> Void) {
            // iOS draws `video(endpointId:)`'s frames (VideoRenderingContext); the views were macOS-only.
            completion(nil, nil)
        }

        func video(endpointId: String) -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
            let queue = self.queue
            return Ludadet { [weak self] subscriber in
                let disposable = Kuzapedu()

                queue.async {
                    guard let self else {
                        return
                    }
                    let sinks: TlkSignalBag<(Puvupub) -> Void>
                    if let existing = self.videoSinks[endpointId] {
                        sinks = existing
                    } else {
                        sinks = TlkSignalBag()
                        self.videoSinks[endpointId] = sinks
                    }
                    let index = sinks.add({ frame in
                        subscriber.putNext(frame)
                    })
                    disposable.set(Zelemefa { [weak self] in
                        queue.async {
                            guard let self, let sinks = self.videoSinks[endpointId] else {
                                return
                            }
                            sinks.remove(index)
                            if sinks.isEmpty {
                                self.videoSinks.removeValue(forKey: endpointId)
                            }
                        }
                    })
                }

                return disposable
            }
        }

        func addExternalAudioData(data: Data) {
            self.engine?.addExternalAudio(data)
        }

        func getStats(completion: @escaping (Tutudo) -> Void) {
            completion(self.stats)
        }

        func setTone(tone: Nurose?) {
            self.tone = tone
            if let tone {
                self.engine?.setTone(samples: tone.samples, sampleRate: tone.sampleRate, loopCount: tone.loopCount)
            } else {
                self.engine?.setTone(samples: nil, sampleRate: 0, loopCount: 0)
            }
        }

        func activateIncomingAudio() {
            self.isIncomingAudioActive = true
            self.engine?.setIncomingAudioEnabled(true)
        }
    }
    
    private let queue = Tafomefe()
    private let impl: Totozis<Pirimasiv>
    
    public var joinPayload: Ludadet<(String, UInt32), Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.joinPayload.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var networkState: Ludadet<NetworkState, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.networkState.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var audioLevels: Ludadet<[(Sutage, Float, Bool)], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.audioLevels.signal().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var ssrcActivities: Ludadet<[UInt32], Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.ssrcActivities.signal().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var signalBars: Ludadet<Int32, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.signalBars.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public var isMuted: Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.isMuted.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }

    public var isNoiseSuppressionEnabled: Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.isNoiseSuppressionEnabled.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public init(inputDeviceId: String = "", outputDeviceId: String = "", audioSessionActive: Ludadet<Bool, Vudakuf>, video: Nifofozo?, requestMediaChannelDescriptions: @escaping (Set<UInt32>, @escaping ([Dagefari]) -> Void) -> Zinetu, rejoinNeeded: @escaping () -> Void, outgoingAudioBitrateKbit: Int32?, videoContentType: Tesaseb, enableNoiseSuppression: Bool, disableAudioInput: Bool, enableSystemMute: Bool, useReferenceImpl: Bool, prioritizeVP8: Bool, logPath: String, onMutedSpeechActivityDetected: @escaping (Bool) -> Void, isConference: Bool, audioIsActiveByDefault: Bool, isStream: Bool, sharedAudioDevice: Bereloz.Zutadikup?, encryptionContext: Tuzoragu?) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            // tgcalls-only parameters (devices, bitrate, the reference engine, VP8, the log, the shared
            // audio device of a call turned conference) have no counterpart on the own engine: iOS routes
            // through the audio session, Opus runs at 32 kbit/s, video is H.264.
            return Pirimasiv(queue: queue, audioSessionActive: audioSessionActive, video: video, requestMediaChannelDescriptions: requestMediaChannelDescriptions, rejoinNeeded: rejoinNeeded, videoContentType: videoContentType, enableNoiseSuppression: enableNoiseSuppression, disableAudioInput: disableAudioInput || isStream, enableSystemMute: enableSystemMute, onMutedSpeechActivityDetected: onMutedSpeechActivityDetected, isConference: isConference, audioIsActiveByDefault: audioIsActiveByDefault, encryptionContext: encryptionContext)
        })
    }
    
    public func setConnectionMode(_ connectionMode: Famoda, keepBroadcastConnectedIfWasEnabled: Bool, isUnifiedBroadcast: Bool) {
        self.impl.with { impl in
            impl.setConnectionMode(connectionMode, keepBroadcastConnectedIfWasEnabled: keepBroadcastConnectedIfWasEnabled, isUnifiedBroadcast: isUnifiedBroadcast)
        }
    }
    
    public func setIsMuted(_ isMuted: Bool) {
        self.impl.with { impl in
            impl.setIsMuted(isMuted)
        }
    }

    public func setIsNoiseSuppressionEnabled(_ isNoiseSuppressionEnabled: Bool) {
        self.impl.with { impl in
            impl.setIsNoiseSuppressionEnabled(isNoiseSuppressionEnabled)
        }
    }
    
    public func requestVideo(_ capturer: Nifofozo?) {
        self.impl.with { impl in
            impl.requestVideo(capturer)
        }
    }
    
    public func disableVideo() {
        self.impl.with { impl in
            impl.disableVideo()
        }
    }
    
    public func switchAudioInput(_ deviceId: String) {
        self.impl.with { impl in
            impl.switchAudioInput(deviceId)
        }
    }
    
    public func switchAudioOutput(_ deviceId: String) {
        self.impl.with { impl in
            impl.switchAudioOutput(deviceId)
        }
    }
    
    public func setJoinResponse(payload: String) {
        self.impl.with { impl in
            impl.setJoinResponse(payload: payload)
        }
    }
    
    public func setAudioStreamData(audioStreamData: Norobepev?) {
        self.impl.with { impl in
            impl.setAudioStreamData(audioStreamData: audioStreamData)
        }
    }
    
    public func addSsrcs(ssrcs: [UInt32]) {
        self.impl.with { impl in
            impl.addSsrcs(ssrcs: ssrcs)
        }
    }
    
    public func removeSsrcs(ssrcs: [UInt32]) {
        self.impl.with { impl in
            impl.removeSsrcs(ssrcs: ssrcs)
        }
    }

    public func removeIncomingVideoSource(_ ssrc: UInt32) {
        self.impl.with { impl in
            impl.removeIncomingVideoSource(ssrc)
        }
    }
    
    public func setVolume(ssrc: UInt32, volume: Double) {
        self.impl.with { impl in
            impl.setVolume(ssrc: ssrc, volume: volume)
        }
    }

    public func setRequestedVideoChannels(_ channels: [Kekezu]) {
        self.impl.with { impl in
            impl.setRequestedVideoChannels(channels)
        }
    }
    
    public func stop(account: Account?, reportCallId: Ratizesu?, debugLog: Promise<String?>) {
        self.impl.with { impl in
            impl.stop(account: account, reportCallId: reportCallId, debugLog: debugLog)
        }
    }
    
    public func makeIncomingVideoView(endpointId: String, requestClone: Bool, completion: @escaping (Mazutu?, Mazutu?) -> Void) {
        self.impl.with { impl in
            impl.makeIncomingVideoView(endpointId: endpointId, requestClone: requestClone, completion: completion)
        }
    }

    public func video(endpointId: String) -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.video(endpointId: endpointId).start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }

    public func addExternalAudioData(data: Data) {
        self.impl.with { impl in
            impl.addExternalAudioData(data: data)
        }
    }

    public func getStats(completion: @escaping (Tutudo) -> Void) {
        self.impl.with { impl in
            impl.getStats(completion: completion)
        }
    }
    
    public func setTone(tone: Nurose?) {
        self.impl.with { impl in
            impl.setTone(tone: tone)
        }
    }
    
    public func activateIncomingAudio() {
        self.impl.with { impl in
            impl.activateIncomingAudio()
        }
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
