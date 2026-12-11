import Foundation
import CoreVideo
import MTHellCallsFFI
import TelenokRustCallsCore

/// A group or conference call on Telenok's own engine (garvis mthell-calls' `mthell_group_call_*`;
/// docs/calls-rust.md «Group calls», steps 1–2: the join, the transport to Telegram's SFU and
/// audio; step 3: video). This wrapper owns the sockets, the timers, the microphone, one player per
/// speaker, one decoder per participant's video (VideoToolbox's H.264, or our VP8 when the sender is
/// on VP8) and one encoder per simulcast layer of ours.
///
/// The order: `joinPayload` → `phone.joinGroupCall`'s params; `updateGroupCallConnection`'s
/// params → `setJoinResponse`; `start` opens the sockets. Opus from an SSRC the engine does not know
/// comes as `onUnknownSsrc`: the app finds the participant with that audio source and answers with
/// `resolveAudioSsrc`.
///
/// Everything runs on one private serial queue; the public methods can be called from anywhere and
/// the callbacks come on that queue.
public final class TelenokRustGroupCallEngine {
    /// The app's frame encrypt/decrypt for a conference (tgcalls' `e2eEncryptDecrypt`, what
    /// GroupCallContext builds from the call's tde2e state): `(data, userId, isEncrypt,
    /// plaintextPrefixLength)` → the result, nil on failure.
    public typealias E2ETransform = (_ data: Data, _ userId: Int64, _ isEncrypt: Bool, _ plaintextPrefixLength: Int32) -> Data?

    public enum VideoContent {
        case none
        case camera
        case screencast
    }

    public var onState: ((TelenokRustCallEngine.Bozemevek) -> Void)?
    public var onDataChannelState: ((Bool) -> Void)?
    /// colibri's JSON from the SFU (`SenderVideoConstraints`, `DebugMessage`, …).
    public var onDataChannelMessage: ((String) -> Void)?
    public var onUnknownSsrc: ((UInt32) -> Void)?
    /// Every 100 ms: each speaker heard since the last report, then ours as SSRC 0 (tgcalls'
    /// `audioLevelsUpdated`).
    public var onAudioLevels: (([TelenokRustGroupLevels.Update]) -> Void)?
    /// tgcalls' `onMutedSpeechActivityDetected`: the system's voice processing hears speech while
    /// we are muted (only with `enableSystemMute`, as the stock).
    public var onMutedSpeech: ((Bool) -> Void)?
    /// A decoded frame of the participant `endpointId`'s video and its rotation (degrees clockwise).
    public var onVideoFrame: ((_ endpointId: String, CVPixelBuffer, UInt16) -> Void)?
    /// The participant's video is no longer received (no longer requested).
    public var onVideoRemoved: ((_ endpointId: String) -> Void)?
    /// The SFU's `DebugMessage` stats: per endpoint, the height received and the one available.
    public var onVideoStats: (([(endpointId: String, receiving: Int, available: Int)]) -> Void)?

    private let queue: DispatchQueue
    private var handle: OpaquePointer?
    private let socket: TelenokRustCallSocket
    private let audio: TelenokRustCallAudio
    private var timer: DispatchSourceTimer?
    private var levelsTimer: DispatchSourceTimer?
    private var started = false
    private var isMuted = false
    private var levels = TelenokRustGroupLevels.Collector()
    /// Our microphone's RNNoise (garvis mthell-calls `mthell_capture_*`, tgcalls'
    /// `AudioCapturePostProcessor`): noise suppression while `setNoiseSuppression(true)`, our level
    /// and speech.
    private let capture: OpaquePointer?
    private var captureFrames = TelenokRustGroupLevels.CaptureFrames()
    private var ownLevel = TelenokRustGroupLevels.Taretam(level: 0, voice: false)
    /// What our packets carry in the RTP audio level, set at each report as tgcalls does.
    private var outgoingLevel: UInt8 = 127
    private var outgoingVoice = false
    private let isConference: Bool
    private let videoContent: VideoContent
    private var decoders: [String: TelenokRustGroupVideoDecoding] = [:]
    /// Whether `decoders[endpoint]` is the VP8 one (a sender may change codec: the decoder follows).
    private var decoderIsVp8: [String: Bool] = [:]
    /// Our layers' encoders, lowest first; nil for a layer the SFU's height turns off.
    private var encoders: [TelenokRustCallVideoEncoder?] = []
    /// The height the SFU lets us send (tgcalls' `_outgoingVideoConstraint` starts at 720).
    private var outgoingConstraint: Int32 = 720
    /// Kept alive for the engine's callback (its `ctx`).
    private var e2eBox: TelenokRustGroupE2EBox?

    /// nil only when the engine could not start.
    /// `noiseSuppression`: the call's switch at the start (`initialEnableNoiseSuppression`).
    /// `enableSystemMute`: tgcalls' system mute (the app's experimental call mute), which the
    /// muted-speech detector needs.
    public init?(isConference: Bool, video: VideoContent, noiseSuppression: Bool, enableSystemMute: Bool) {
        let code: Int32
        switch video {
        case .none:
            code = MTHELL_GROUP_VIDEO_NONE
        case .camera:
            code = MTHELL_GROUP_VIDEO_CAMERA
        case .screencast:
            code = MTHELL_GROUP_VIDEO_SCREENCAST
        }
        guard let handle = mthell_group_call_new(isConference, code, TelenokRustCallEngine.nowMs()) else {
            return nil
        }
        let queue = DispatchQueue(label: "telenok.calls.rust.group")
        self.queue = queue
        self.handle = handle
        self.socket = TelenokRustCallSocket(queue: queue)
        self.audio = TelenokRustCallAudio(queue: queue)
        self.isConference = isConference
        self.videoContent = video
        self.capture = mthell_capture_new(noiseSuppression)
        self.audio.enableSystemMute = enableSystemMute
    }

    deinit {
        self.timer?.cancel()
        self.levelsTimer?.cancel()
        self.socket.close()
        if let handle = self.handle {
            mthell_group_call_free(handle)
        }
        if let capture = self.capture {
            mthell_capture_free(capture)
        }
    }

    /// The JSON for `phone.joinGroupCall`'s params and our audio SSRC (the call's `source`).
    public func joinPayload(_ completion: @escaping (_ json: String, _ audioSsrc: UInt32) -> Void) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            var ssrc: UInt32 = 0
            guard let text = mthell_group_call_join_payload(handle, &ssrc) else {
                return
            }
            completion(String(cString: text), ssrc)
        }
    }

    /// The server's answer (`updateGroupCallConnection`'s params); `completion(false)` when it is
    /// not a transport tgcalls would take.
    public func setJoinResponse(_ json: String, completion: ((Bool) -> Void)? = nil) {
        self.queue.async {
            guard let handle = self.handle else {
                completion?(false)
                return
            }
            let taken = mthell_group_call_set_join_response(handle, json, TelenokRustCallEngine.nowMs())
            self.drain()
            completion?(taken)
        }
    }

    /// Opens the sockets, hands the engine its host candidates and starts the clocks.
    public func start() {
        self.queue.async { [self] in
            guard !self.started, let handle = self.handle else {
                return
            }
            self.started = true
            self.socket.onDatagram = { [weak self] sourceIP, sourcePort, localIP, localPort, data in
                self?.receive(sourceIP: sourceIP, sourcePort: sourcePort, localIP: localIP, localPort: localPort, data: data)
            }
            self.audio.onEncodedPacket = { [weak self] packet, samples in
                guard let self, let handle = self.handle else {
                    return
                }
                packet.withUnsafeBytes { raw in
                    mthell_group_call_send_audio(handle, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, samples, self.outgoingLevel, self.outgoingVoice, TelenokRustCallEngine.nowMs())
                }
                self.drain()
            }
            self.audio.onMutedSpeech = { [weak self] value in
                self?.onMutedSpeech?(value)
            }
            self.audio.onPacketSamples = { [weak self] samples, count in
                self?.processCapture(samples, count: count)
            }
            let bound = self.socket.open(TelenokRustCallAddresses.candidates(TelenokRustCallSocket.systemInterfaces()))
            let now = TelenokRustCallEngine.nowMs()
            for (ip, port) in bound {
                mthell_group_call_add_local_candidate(handle, ip, port, now)
            }
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.setEventHandler { [weak self] in
                self?.tick()
            }
            self.timer = timer
            timer.schedule(deadline: .now())
            timer.resume()
            let levelsTimer = DispatchSource.makeTimerSource(queue: self.queue)
            levelsTimer.setEventHandler { [weak self] in
                self?.reportLevels()
            }
            self.levelsTimer = levelsTimer
            let interval = DispatchTimeInterval.milliseconds(TelenokRustGroupLevels.reportIntervalMs)
            levelsTimer.schedule(deadline: .now() + interval, repeating: interval)
            levelsTimer.resume()
            self.drain()
        }
    }

    /// The app's answer to `onUnknownSsrc`: `isParticipant` when a participant's audio source is
    /// `ssrc` (then it is heard, unless 11 speakers are all active), else a later packet asks again.
    /// `userId` is the participant's (E2E decrypts their frames under it).
    public func resolveAudioSsrc(_ ssrc: UInt32, isParticipant: Bool, userId: Int64 = 0) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            if isParticipant {
                _ = mthell_group_call_add_incoming_audio_user(handle, ssrc, userId, TelenokRustCallEngine.nowMs())
            } else {
                mthell_group_call_ssrc_unknown(handle, ssrc)
            }
            self.drain()
        }
    }

    /// E2E for a conference: from now on every frame both ways goes through `transform` (ours as
    /// user 0, a participant's under their user id; garvis mthell-calls' `group_frame`, tgcalls'
    /// `GroupFrameTransformer`). Called on the engine's queue.
    public func setE2E(_ transform: @escaping E2ETransform) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            let box = TelenokRustGroupE2EBox(transform)
            self.e2eBox = box
            mthell_group_call_set_e2e(handle, telenokRustGroupE2E, Unmanaged.passUnretained(box).toOpaque())
        }
    }

    /// tgcalls `setIsNoiseSuppressionEnabled`: RNNoise's output replaces our microphone while on.
    public func setNoiseSuppression(_ enabled: Bool) {
        self.queue.async {
            if let capture = self.capture {
                mthell_capture_set_noise_suppression(capture, enabled)
            }
        }
    }

    /// 20 ms of our microphone before Opus, on `queue`: RNNoise in place, 10 ms at a time.
    private func processCapture(_ samples: UnsafeMutablePointer<Float>, count: Int) {
        guard let capture = self.capture else {
            return
        }
        self.captureFrames.process(samples, count: count) { frame in
            var level: Float = 0
            var voice = false
            if mthell_capture_process(capture, frame.baseAddress, frame.count, &level, &voice) == 1 {
                self.ownLevel = TelenokRustGroupLevels.Taretam(level: level, voice: voice)
            }
        }
    }

    public func setMuted(_ muted: Bool) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            self.isMuted = muted
            self.audio.setInputMuted(muted)
            mthell_group_call_set_muted(handle, muted)
        }
    }

    /// A colibri message to the SFU; dropped while the data channel is closed.
    public func sendDataChannelMessage(_ text: String) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            _ = mthell_group_call_send_data_channel_message(handle, text, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// tgcalls `setRequestedVideoChannels`: the participants' videos to receive and in what quality
    /// (the engine tells the SFU; a video no longer asked for goes with `onVideoRemoved`).
    public func setRequestedVideo(_ requests: [TelenokRustGroupVideo.Request]) {
        let json = TelenokRustGroupVideo.requestsJSON(requests)
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            _ = mthell_group_call_set_requested_video(handle, json, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// One captured frame of our camera or screen, `rotation` degrees clockwise, captured at
    /// `seconds` (host clock): each active simulcast layer encodes it at its own size.
    public func sendVideoFrame(_ pixelBuffer: CVPixelBuffer, rotation: UInt16, seconds: Double) {
        self.queue.async {
            guard self.videoContent != .none, self.handle != nil else {
                return
            }
            if self.encoders.isEmpty {
                self.makeEncoders()
            }
            let normalized = TelenokRustCallVideoRotation.normalized(Int(rotation))
            for encoder in self.encoders {
                encoder?.encode(pixelBuffer, rotation: normalized, seconds: seconds)
            }
        }
    }

    public func setAudioSessionActive(_ active: Bool) {
        self.queue.async {
            self.audio.setSessionActive(active)
        }
    }

    public func setIncomingAudioEnabled(_ enabled: Bool) {
        self.queue.async {
            self.audio.setPlaybackEnabled(enabled)
        }
    }

    /// tgcalls `setVolumeForSsrc`: a speaker's volume (0...2), kept for a speaker heard later.
    public func setVolume(ssrc: UInt32, volume: Double) {
        self.queue.async {
            self.audio.setVolume(volume, speaker: ssrc)
        }
    }

    /// tgcalls `removeSsrcs`: the participants left; their players go at once (the engine drops
    /// their channels when they stay silent for 1 s).
    public func removeSpeakers(_ ssrcs: [UInt32]) {
        self.queue.async {
            for ssrc in ssrcs {
                self.audio.removeSpeaker(ssrc)
            }
        }
    }

    /// tgcalls `addExternalAudioSamples`: the screencast's system audio (48 kHz mono 16-bit), mixed
    /// into what we send.
    public func addExternalAudio(_ data: Data) {
        self.queue.async {
            self.audio.addExternalSamples(data)
        }
    }

    /// tgcalls `setTone`: 16-bit mono samples mixed into the output, nil stops the tone.
    public func setTone(samples: Data?, sampleRate: Int, loopCount: Int) {
        self.queue.async {
            if let samples {
                self.audio.setTone(samples: samples, sampleRate: sampleRate, loopCount: loopCount)
            } else {
                self.audio.clearTone()
            }
        }
    }

    /// Leaves the call; `completion` gets the bytes sent and received (on the engine's queue).
    public func stop(_ completion: @escaping (_ sent: Int64, _ received: Int64) -> Void) {
        self.queue.async {
            if let handle = self.handle {
                mthell_group_call_stop(handle, TelenokRustCallEngine.nowMs())
                self.drain()
            }
            self.timer?.cancel()
            self.timer = nil
            self.levelsTimer?.cancel()
            self.levelsTimer = nil
            self.audio.stop()
            for encoder in self.encoders {
                encoder?.stop()
            }
            self.encoders = []
            for decoder in self.decoders.values {
                decoder.stop()
            }
            self.decoders = [:]
            self.decoderIsVp8 = [:]
            let sent = self.socket.bytesSent
            let received = self.socket.bytesReceived
            self.socket.close()
            completion(sent, received)
        }
    }

    // MARK: on the queue

    private func receive(sourceIP: String, sourcePort: UInt16, localIP: String, localPort: UInt16, data: Data) {
        guard let handle = self.handle else {
            return
        }
        data.withUnsafeBytes { raw in
            mthell_group_call_receive_datagram(handle, sourceIP, sourcePort, localIP, localPort, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, TelenokRustCallEngine.nowMs())
        }
        self.drain()
    }

    private func tick() {
        guard let handle = self.handle else {
            return
        }
        mthell_group_call_handle_timeout(handle, TelenokRustCallEngine.nowMs())
        self.drain()
    }

    /// One encoder per layer under the SFU's height (`mthell_group_call_layer_params`, tgcalls'
    /// `adjustVideoSendParams`); a change of height makes them again (an IDR on each).
    private func makeEncoders() {
        for encoder in self.encoders {
            encoder?.stop()
        }
        let count = TelenokRustGroupVideo.layerCount(isConference: self.isConference, isScreencast: self.videoContent == .screencast)
        var raw = [MthellGroupLayerParams](repeating: MthellGroupLayerParams(), count: count)
        let written = raw.withUnsafeMutableBufferPointer { buffer in
            return mthell_group_call_layer_params(self.videoContent == .screencast, UInt32(count), self.outgoingConstraint, buffer.baseAddress, buffer.count)
        }
        var encoders: [TelenokRustCallVideoEncoder?] = []
        for index in 0 ..< written {
            let item = raw[index]
            let params = TelenokRustGroupVideo.LayerParams(minBitrate: Int(item.min_bitrate_bps), maxBitrate: Int(item.max_bitrate_bps), scaleDownBy: item.scale_down_by, isActive: item.active)
            guard let profile = TelenokRustGroupVideo.profile(for: params) else {
                encoders.append(nil)
                continue
            }
            let encoder = TelenokRustCallVideoEncoder(queue: self.queue, profile: profile)
            let layer = UInt32(index)
            encoder.onAccessUnit = { [weak self] unit, rtpTime, rotation in
                guard let self, let handle = self.handle else {
                    return
                }
                unit.withUnsafeBytes { bytes in
                    mthell_group_call_send_video(handle, layer, bytes.bindMemory(to: UInt8.self).baseAddress, bytes.count, rtpTime, rotation, TelenokRustCallEngine.nowMs())
                }
                self.drain()
            }
            encoders.append(encoder)
        }
        self.encoders = encoders
    }

    private func decoder(for endpointId: String, vp8: Bool) -> TelenokRustGroupVideoDecoding {
        if let decoder = self.decoders[endpointId] {
            if self.decoderIsVp8[endpointId] == vp8 {
                return decoder
            }
            decoder.stop()
        }
        let decoder: TelenokRustGroupVideoDecoding
        if vp8 {
            decoder = TelenokRustVp8VideoDecoder(queue: self.queue)
        } else {
            decoder = TelenokRustCallVideoDecoder(queue: self.queue)
        }
        self.decoderIsVp8[endpointId] = vp8
        decoder.onFrame = { [weak self] pixelBuffer, rotation in
            self?.onVideoFrame?(endpointId, pixelBuffer, rotation)
        }
        decoder.onNeedKeyframe = { [weak self] in
            guard let self, let handle = self.handle else {
                return
            }
            mthell_group_call_request_video_keyframe(handle, endpointId, TelenokRustCallEngine.nowMs())
            self.drain()
        }
        self.decoders[endpointId] = decoder
        return decoder
    }

    /// The `DebugMessage` stats' JSON from the engine: `[{"endpoint", "receiving", "available"}]`.
    private static func videoStats(_ data: Data) -> [(endpointId: String, receiving: Int, available: Int)] {
        guard let items = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else {
            return []
        }
        var stats: [(endpointId: String, receiving: Int, available: Int)] = []
        for item in items {
            guard let endpoint = item["endpoint"] as? String else {
                continue
            }
            stats.append((endpointId: endpoint, receiving: (item["receiving"] as? NSNumber)?.intValue ?? 0, available: (item["available"] as? NSNumber)?.intValue ?? 0))
        }
        return stats
    }

    /// tgcalls' `beginLevelsTimer(100)`: the report, and our packets' level until the next one.
    private func reportLevels() {
        let own = self.ownLevel
        let updates = self.levels.report(own: own, isMuted: self.isMuted)
        self.outgoingLevel = TelenokRustGroupLevels.rtpLevel(linear: own.level)
        self.outgoingVoice = own.voice && !self.isMuted
        self.onAudioLevels?(updates)
    }

    /// Takes every output, then sets the timer for the engine's next deadline.
    private func drain() {
        guard let handle = self.handle else {
            return
        }
        var output = MthellGroupCallOutput()
        while true {
            let kind = mthell_group_call_poll_output(handle, &output)
            if kind == MTHELL_GROUP_OUTPUT_NONE {
                break
            }
            let data: Data
            if let pointer = output.data, output.len > 0 {
                data = Data(bytes: pointer, count: output.len)
            } else {
                data = Data()
            }
            switch kind {
            case MTHELL_GROUP_OUTPUT_TRANSMIT:
                let source = TelenokRustGroupCallEngine.text(output.source_ip)
                let destination = TelenokRustGroupCallEngine.text(output.destination_ip)
                self.socket.send(fromIP: source, fromPort: output.source_port, toIP: destination, toPort: output.destination_port, data: data)
            case MTHELL_GROUP_OUTPUT_STATE:
                self.onState?(TelenokRustGroupCallEngine.state(output.state))
            case MTHELL_GROUP_OUTPUT_DATA_CHANNEL_STATE:
                self.onDataChannelState?(output.data_channel_open)
            case MTHELL_GROUP_OUTPUT_DATA_CHANNEL_MESSAGE:
                self.onDataChannelMessage?(String(decoding: data, as: UTF8.self))
            case MTHELL_GROUP_OUTPUT_UNKNOWN_SSRC:
                self.onUnknownSsrc?(output.ssrc)
            case MTHELL_GROUP_OUTPUT_AUDIO:
                if output.audio_level >= 0 {
                    self.levels.add(ssrc: output.ssrc, rtpLevel: UInt8(min(output.audio_level, 127)), voice: output.voice)
                }
                self.audio.received(data, rtpTime: output.rtp_time, speaker: output.ssrc)
            case MTHELL_GROUP_OUTPUT_AUDIO_REMOVED:
                self.audio.removeSpeaker(output.ssrc)
            case MTHELL_GROUP_OUTPUT_VIDEO:
                if let pointer = output.endpoint {
                    let endpoint = String(cString: pointer)
                    self.decoder(for: endpoint, vp8: output.codec == MTHELL_VIDEO_CODEC_VP8).decode(data, rotation: TelenokRustCallVideoRotation.normalized(Int(output.rotation)))
                }
            case MTHELL_GROUP_OUTPUT_VIDEO_REMOVED:
                if let pointer = output.endpoint {
                    let endpoint = String(cString: pointer)
                    self.decoders.removeValue(forKey: endpoint)?.stop()
                    self.decoderIsVp8.removeValue(forKey: endpoint)
                    self.onVideoRemoved?(endpoint)
                }
            case MTHELL_GROUP_OUTPUT_OUTGOING_VIDEO_CONSTRAINT:
                if self.outgoingConstraint != output.constraint {
                    self.outgoingConstraint = output.constraint
                    if !self.encoders.isEmpty {
                        self.makeEncoders()
                    }
                }
            case MTHELL_GROUP_OUTPUT_VIDEO_STATS:
                self.onVideoStats?(TelenokRustGroupCallEngine.videoStats(data))
            default:
                break
            }
        }
        let deadline = mthell_group_call_poll_timeout(handle)
        let delay = max(0, min(deadline - TelenokRustCallEngine.nowMs(), 1_000))
        self.timer?.schedule(deadline: .now() + .milliseconds(Int(delay)))
    }

    private static func state(_ code: Int32) -> TelenokRustCallEngine.Bozemevek {
        switch code {
        case MTHELL_CALL_STATE_CONNECTED:
            return .connected
        case MTHELL_CALL_STATE_RECONNECTING:
            return .reconnecting
        case MTHELL_CALL_STATE_FAILED:
            return .failed
        default:
            return .initializing
        }
    }

    /// A NUL-terminated `char[MTHELL_CALL_IP_LEN]` (imported as a tuple).
    private static func text<T>(_ tuple: T) -> String {
        return withUnsafeBytes(of: tuple) { raw in
            let bytes = raw.bindMemory(to: UInt8.self)
            let end = bytes.firstIndex(of: 0) ?? bytes.count
            return String(decoding: bytes[0 ..< end], as: UTF8.self)
        }
    }
}

/// The E2E transform behind the engine's `ctx` pointer.
private final class TelenokRustGroupE2EBox {
    let transform: TelenokRustGroupCallEngine.E2ETransform

    init(_ transform: @escaping TelenokRustGroupCallEngine.E2ETransform) {
        self.transform = transform
    }
}

/// `MthellGroupE2eFn`: the result's length (0 on failure); one above `capacity` makes the engine
/// call again with that much room.
private func telenokRustGroupE2E(ctx: UnsafeMutableRawPointer?, data: UnsafePointer<UInt8>?, len: Int, userId: Int64, isEncrypt: Bool, prefix: Int32, out: UnsafeMutablePointer<UInt8>?, capacity: Int) -> Int {
    guard let ctx, let data, let out else {
        return 0
    }
    let box = Unmanaged<TelenokRustGroupE2EBox>.fromOpaque(ctx).takeUnretainedValue()
    guard let result = box.transform(Data(bytes: data, count: len), userId, isEncrypt, prefix), !result.isEmpty else {
        return 0
    }
    if result.count > capacity {
        return result.count
    }
    result.copyBytes(to: out, count: result.count)
    return result.count
}
