import Foundation
import AVFoundation
import AudioToolbox
import TelenokRustCallsCore

/// The call's audio on Apple's frameworks only (OD-350): AVAudioEngine with the system's voice
/// processing (echo cancellation, noise suppression, gain), Opus through AVAudioConverter
/// (AudioToolbox's kAudioFormatOpus), 20 ms packets at 48 kHz mono.
///
/// The audio session (category, activation, route) stays ManagedAudioSession's, as for tgcalls: the
/// engine starts once `setSessionActive(true)` comes.
final class TelenokRustCallAudio {
    static let sampleRate: Double = 48_000
    static let packetFrames: AVAudioFrameCount = 960

    private let queue: DispatchQueue
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let pcmFormat: AVAudioFormat
    private let opusFormat: AVAudioFormat?
    private var encoder: AVAudioConverter?
    private var decoder: AVAudioConverter?
    /// Decoders for packets whose duration is not `packetFrames` (Telegram's peers send up to 120 ms per
    /// packet): AudioToolbox's Opus decoder takes the packet duration from the source format, like the voice
    /// message decoder (RustOggOpusDecoder) does.
    private var sizedDecoders: [UInt32: AVAudioConverter] = [:]
    private var startRetries = 0
    private var sessionWanted = false
    private var inputConverter: AVAudioConverter?
    private var pending: AVAudioPCMBuffer?
    private var jitter = TelenokRustCallJitterBuffer(depth: 2)
    private var isRunning = false
    private var isPlaybackEnabled = true
    /// A group call's speakers (`received(_:rtpTime:speaker:)`): a player, a decoder and a jitter
    /// buffer each; AVAudioEngine's main mixer mixes them (docs/calls-rust.md, group calls step 2).
    private var speakers: [UInt32: Speaker] = [:]
    /// tgcalls `setVolumeForSsrc`: a speaker's volume 0...2 (the app's per-participant slider),
    /// kept for a speaker heard later.
    private var volumes: [UInt32: Float] = [:]
    /// tgcalls `setTone`: the call's tone mixed into the output (a conference's ringing, …).
    private let tonePlayer = AVAudioPlayerNode()
    /// tgcalls `addExternalAudioSamples`: the screencast's system audio (the broadcast extension's
    /// 48 kHz mono 16-bit), mixed into our microphone before Opus; at most 1 s waits.
    private var external = TelenokRustExternalAudio()
    private var tone: (buffer: AVAudioPCMBuffer, loopCount: Int)?

    // [CALL-AUDIO] Diagnostics for the "no sound in calls" report. Written straight to stderr (devicectl --console
    // sees it in a release build), mirroring [CIRCLE-AUDIO]. Counters name the failing stage: captured==0 → the mic
    // tap never fired (nothing to send); received==0 → the Rust engine delivers no incoming Opus; received>0 but
    // decoded==0 → AVAudioConverter Opus→PCM failed or playback/engine was off; scheduled>0 yet silent → the output
    // route / VPIO / session, not the data path.
    private var callAudioCapturedCount = 0
    private var callAudioReceivedCount = 0
    private var callAudioDecodedCount = 0
    private var callAudioScheduledCount = 0
    private var callAudioLastLog: Double = 0.0
    private var callAudioCaptureFailCount = 0
    /// AVAudioEngineConfigurationChange: AVAudioEngine stops itself when the session's configuration or route
    /// changes under it (CallKit activating the session after we started, a route change) and only tells us
    /// through this notification — the tap and the player then go silent for the rest of the call. tgcalls'
    /// audio unit restarted on such changes; we restart the engine.
    private var configurationChangeObserver: NSObjectProtocol?

    private func logCallAudio(_ message: @autoclosure () -> String) {
        if let data = ("TelenokRustCallAudio [CALL-AUDIO] " + message() + "\n").data(using: .utf8) {
            data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
        }
    }

    private func logCallAudioTickIfNeeded(_ tag: String) {
        let now = CFAbsoluteTimeGetCurrent()
        if now - self.callAudioLastLog >= 1.0 {
            self.callAudioLastLog = now
            let session = AVAudioSession.sharedInstance()
            let route = session.currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ",")
            self.logCallAudio("\(tag) running=\(self.isRunning) playback=\(self.isPlaybackEnabled) captured=\(self.callAudioCapturedCount) received=\(self.callAudioReceivedCount) decoded=\(self.callAudioDecodedCount) scheduled=\(self.callAudioScheduledCount) playerPlaying=\(self.player.isPlaying) speakers=\(self.speakers.count) category=\(session.category.rawValue) route=[\(route)] outputVolume=\(session.outputVolume)")
        }
    }

    private final class Speaker {
        let player = AVAudioPlayerNode()
        let decoder: AVAudioConverter?
        var jitter = TelenokRustCallJitterBuffer(depth: 2)

        init(decoder: AVAudioConverter?) {
            self.decoder = decoder
        }
    }

    /// An encoded packet and its sample count, on `queue`.
    var onEncodedPacket: ((Data, UInt32) -> Void)?
    /// The microphone level 0...1, on `queue` (for the call screen's level meter).
    var onLevel: ((Float) -> Void)?
    /// Each 20 ms of the microphone (48 kHz, −1...1, after voice processing and the screencast's
    /// audio) right before Opus, on `queue`; may change it in place (a group call's RNNoise:
    /// noise suppression, our level and speech).
    var onPacketSamples: ((UnsafeMutablePointer<Float>, Int) -> Void)?
    /// tgcalls' `enableSystemMute` (the app's experimental call mute): muting mutes the voice
    /// processing input (`kAUVoiceIOProperty_MuteOutput`), whose muted-speech listener then tells
    /// `onMutedSpeech`. Set before the engine starts.
    var enableSystemMute = false
    /// `mutedSpeechDetectionChanged`: speech heard while system-muted (true) or no longer (false), on
    /// `queue`.
    var onMutedSpeech: ((Bool) -> Void)?
    private var isInputMuted = false
    /// The muted-speech block handed to the VPIO audio unit, held for the unit's lifetime (the unit
    /// copies it; we keep our own strong reference and drop it on `stop()`). Typed `Any?` so the
    /// iOS 15+ block type need not widen the whole class's availability. Set only after the engine —
    /// and therefore the VPIO unit — has started and initialized.
    private var mutedSpeechListener: Any?

    init(queue: DispatchQueue) {
        self.queue = queue
        self.pcmFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: TelenokRustCallAudio.sampleRate, channels: 1, interleaved: false)!
        var description = AudioStreamBasicDescription(
            mSampleRate: TelenokRustCallAudio.sampleRate,
            mFormatID: kAudioFormatOpus,
            mFormatFlags: 0,
            mBytesPerPacket: 0,
            mFramesPerPacket: TelenokRustCallAudio.packetFrames,
            mBytesPerFrame: 0,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 0,
            mReserved: 0
        )
        self.opusFormat = AVAudioFormat(streamDescription: &description)
        if let opusFormat = self.opusFormat {
            self.encoder = AVAudioConverter(from: self.pcmFormat, to: opusFormat)
            self.encoder?.bitRate = 32_000
            self.decoder = AVAudioConverter(from: opusFormat, to: self.pcmFormat)
        }
    }

    deinit {
        if let observer = self.configurationChangeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        self.stop()
    }

    /// The engine stopped itself on a configuration/route change (on `queue`): restart it while the call wants
    /// audio, re-reading the input format (it may change with the route).
    private func engineConfigurationChanged() {
        let session = AVAudioSession.sharedInstance()
        let route = session.currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ",")
        self.logCallAudio("engine-config-change running=\(self.isRunning) engineRunning=\(self.engine.isRunning) wanted=\(self.sessionWanted) category=\(session.category.rawValue) inputs=\(session.currentRoute.inputs.count) route=[\(route)]")
        guard self.sessionWanted else {
            return
        }
        self.stop()
        self.startRetries = 0
        self.start()
    }

    func setSessionActive(_ active: Bool) {
        self.logCallAudio("session-active=\(active) running=\(self.isRunning) encoder=\(self.encoder != nil)")
        self.sessionWanted = active
        self.startRetries = 0
        if active {
            self.start()
        } else {
            self.stop()
        }
    }

    func setPlaybackEnabled(_ enabled: Bool) {
        self.isPlaybackEnabled = enabled
        self.player.volume = enabled ? 1.0 : 0.0
        for (ssrc, speaker) in self.speakers {
            speaker.player.volume = self.speakerVolume(ssrc)
        }
    }

    private func speakerVolume(_ ssrc: UInt32) -> Float {
        return self.isPlaybackEnabled ? (self.volumes[ssrc] ?? 1.0) : 0.0
    }

    /// tgcalls `setVolumeForSsrc` (on `queue`).
    func setVolume(_ volume: Double, speaker ssrc: UInt32) {
        self.volumes[ssrc] = Float(max(0.0, volume))
        self.speakers[ssrc]?.player.volume = self.speakerVolume(ssrc)
    }

    /// tgcalls `setTone` (on `queue`): 16-bit mono samples at `sampleRate`, played `loopCount`
    /// times (0: until replaced), nil stops it. tgcalls mixes it into the playout as is.
    func setTone(samples: Data, sampleRate: Int, loopCount: Int) {
        self.tonePlayer.stop()
        guard let buffer = TelenokCallTonePlayer.buffer(samples: samples, sampleRate: sampleRate) else {
            self.tone = nil
            return
        }
        self.tone = (buffer, loopCount)
        self.playTone()
    }

    /// The screencast's system audio (on `queue`): 48 kHz mono 16-bit samples.
    func addExternalSamples(_ data: Data) {
        self.external.push(data)
    }

    func clearTone() {
        self.tone = nil
        self.tonePlayer.stop()
    }

    private func playTone() {
        guard self.isRunning, let tone = self.tone else {
            return
        }
        if self.tonePlayer.engine == nil {
            self.engine.attach(self.tonePlayer)
        }
        self.engine.connect(self.tonePlayer, to: self.engine.mainMixerNode, format: tone.buffer.format)
        // The app passes 1 000 000 for «until replaced» (PresentationCall): loop the buffer.
        if tone.loopCount <= 0 || tone.loopCount > 100 {
            self.tonePlayer.scheduleBuffer(tone.buffer, at: nil, options: .loops, completionHandler: nil)
        } else {
            for _ in 0 ..< tone.loopCount {
                self.tonePlayer.scheduleBuffer(tone.buffer, completionHandler: nil)
            }
        }
        self.tonePlayer.play()
    }

    private func start() {
        guard !self.isRunning, self.encoder != nil else {
            self.logCallAudio("start-skipped running=\(self.isRunning) encoder=\(self.encoder != nil) opusFormat=\(self.opusFormat != nil)")
            return
        }
        let input = self.engine.inputNode
        do {
            try input.setVoiceProcessingEnabled(true)
        } catch {
            // Without voice processing the call still works, with the speaker's echo.
        }
        if self.enableSystemMute {
            input.isVoiceProcessingInputMuted = self.isInputMuted
        }
        // The engine now follows the real session activation, so start() also runs again after a stop()
        // (CallKit hold/interruption → didDeactivate → didActivate), when the player is still attached:
        // attaching an attached node raises in AVAudioEngine. Attach only a detached player (as playTone does).
        if self.player.engine == nil {
            self.engine.attach(self.player)
        }
        self.engine.connect(self.player, to: self.engine.mainMixerNode, format: self.pcmFormat)
        let inputFormat = input.outputFormat(forBus: 0)
        guard inputFormat.sampleRate > 0, inputFormat.channelCount > 0 else {
            self.logCallAudio("start-no-input rate=\(inputFormat.sampleRate) ch=\(inputFormat.channelCount) category=\(AVAudioSession.sharedInstance().category.rawValue) inputs=\(AVAudioSession.sharedInstance().currentRoute.inputs.count) retry=\(self.startRetries)")
            // The context is told «active» once, when it is made — before CallKit activates the
            // session (the real activation only reaches the tones device). Retry until the session's
            // input appears, instead of staying silent for the whole call.
            // Nobody put the session into the call configuration (seen on device: SoloAmbient for the
            // whole call, no inputs) — the call's own engine needs play-and-record, as tgcalls' audio
            // device set it.
            let session = AVAudioSession.sharedInstance()
            if session.category != .playAndRecord {
                do {
                    try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.allowBluetoothHFP, .allowBluetoothA2DP, .mixWithOthers])
                    try session.setActive(true)
                    self.logCallAudio("session-configured playAndRecord inputs=\(session.currentRoute.inputs.count)")
                } catch {
                    self.logCallAudio("session-configure-failed error=\(error)")
                }
            }
            if self.startRetries < 50 {
                self.startRetries += 1
                self.engine.detach(self.player)
                self.queue.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                    guard let self, self.sessionWanted else {
                        return
                    }
                    self.start()
                }
            }
            return
        }
        self.startRetries = 0
        self.inputConverter = AVAudioConverter(from: inputFormat, to: self.pcmFormat)
        input.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
            self?.queue.async {
                self?.captured(buffer)
            }
        }
        do {
            try self.engine.start()
            self.player.play()
            for speaker in self.speakers.values {
                speaker.player.play()
            }
            self.isRunning = true
            if self.configurationChangeObserver == nil {
                self.configurationChangeObserver = NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: self.engine, queue: nil) { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.queue.async {
                        self.engineConfigurationChanged()
                    }
                }
            }
            self.logCallAudio("engine-started inputRate=\(inputFormat.sampleRate) inputCh=\(inputFormat.channelCount) playback=\(self.isPlaybackEnabled) opusFormat=\(self.opusFormat != nil) decoder=\(self.decoder != nil) playerPlaying=\(self.player.isPlaying)")
            // Only now has AVAudioEngine initialized the VPIO audio unit; handing the muted-speech
            // block to an uninitialized/invalid unit before this point crashed (SIGBUS in
            // libsystem_blocks on Block_copy). Install only against the live, initialized unit.
            // The muted-speech listener (a «you are muted» hint) is not installed: handing its block to the
            // VPIO unit crashes inside libEmbeddedSystemAUs (SIGBUS in libsystem_blocks) even after the engine
            // started — 100070 and the debug build of 08.12 13:48Z. Call audio does not depend on it.
            self.playTone()
        } catch {
            input.removeTap(onBus: 0)
            self.logCallAudio("engine-start-failed error=\(error)")
        }
    }

    /// tgcalls `VoiceProcessingAudioUnit::setIsMicrophoneMuted`: with system mute on, the voice
    /// processing input is muted as well (`kAUVoiceIOProperty_MuteOutput`).
    func setInputMuted(_ muted: Bool) {
        self.isInputMuted = muted
        if self.enableSystemMute && self.isRunning {
            self.engine.inputNode.isVoiceProcessingInputMuted = muted
        }
    }

    /// tgcalls `VoiceProcessingAudioUnit::Init` (iOS 15+): the voice processing unit's
    /// `kAUVoiceIOProperty_MutedSpeechActivityEventListener` on the input bus (1), started → true,
    /// ended → false.
    private func installMutedSpeechListener(_ input: AVAudioInputNode) {
        guard #available(iOS 15.0, *) else {
            return
        }
        // Gate the whole thing behind a live, initialized unit: `isRunning` is set only after
        // `AVAudioEngine.start()` succeeded (which initializes the VPIO unit), and `audioUnit` must
        // hand back a non-null handle. Under lowPowerMode the engine may fail or defer start — then
        // `isRunning` is false and we no-op rather than touch a freed/uninitialized unit. The
        // listener is not essential to call audio, so no-op is the safe behavior here.
        guard self.isRunning, let unit = input.audioUnit else {
            return
        }
        let queue = self.queue
        let listener: AUVoiceIOMutedSpeechActivityEventListener = { [weak self] event in
            let value: Bool
            if event == .hasStarted {
                value = true
            } else if event == .hasEnded {
                value = false
            } else {
                return
            }
            queue.async {
                self?.onMutedSpeech?(value)
            }
        }
        // Retain the block for the unit's lifetime: the unit copies it, but we also keep our own
        // strong reference (dropped in `stop()`) so nothing races the copy/release.
        self.mutedSpeechListener = listener
        // The property takes the address of the block reference; a block-typed variable is stored as that reference.
        var block = listener
        let status = withUnsafePointer(to: &block) { pointer in
            AudioUnitSetProperty(unit, kAUVoiceIOProperty_MutedSpeechActivityEventListener, kAudioUnitScope_Global, 1, UnsafeRawPointer(pointer), UInt32(MemoryLayout<AUVoiceIOMutedSpeechActivityEventListener>.size))
        }
        if status != noErr {
            // Failed to set (e.g. unit not ready): drop our reference and carry on — the call's
            // audio does not depend on this listener.
            self.mutedSpeechListener = nil
            print("TelenokRustCallAudio: muted-speech listener not installed (OSStatus \(status))")
        }
    }

    func stop() {
        guard self.isRunning else {
            return
        }
        self.isRunning = false
        // Drop the muted-speech block before the engine tears the VPIO unit down.
        self.mutedSpeechListener = nil
        self.engine.inputNode.removeTap(onBus: 0)
        self.player.stop()
        self.tonePlayer.stop()
        for speaker in self.speakers.values {
            speaker.player.stop()
        }
        self.engine.stop()
    }

    // MARK: microphone → Opus

    private func captured(_ buffer: AVAudioPCMBuffer) {
        guard let converter = self.inputConverter else {
            return
        }
        let ratio = self.pcmFormat.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio) + 32
        guard let converted = AVAudioPCMBuffer(pcmFormat: self.pcmFormat, frameCapacity: capacity) else {
            return
        }
        var supplied = false
        var error: NSError?
        _ = converter.convert(to: converted, error: &error) { _, status in
            if supplied {
                status.pointee = .noDataNow
                return nil
            }
            supplied = true
            status.pointee = .haveData
            return buffer
        }
        if error != nil || converted.frameLength == 0 {
            self.callAudioCaptureFailCount += 1
            if self.callAudioCaptureFailCount <= 3 || self.callAudioCaptureFailCount % 100 == 0 {
                self.logCallAudio("capture-convert-failed count=\(self.callAudioCaptureFailCount) error=\(String(describing: error)) inFrames=\(buffer.frameLength) inRate=\(buffer.format.sampleRate) inCh=\(buffer.format.channelCount)")
            }
            return
        }
        if let samples = converted.floatChannelData?[0] {
            self.external.mix(into: samples, count: Int(converted.frameLength))
        }
        self.reportLevel(converted)
        self.append(converted)
        self.callAudioCapturedCount += 1
        self.logCallAudioTickIfNeeded("capture")
    }

    private func reportLevel(_ buffer: AVAudioPCMBuffer) {
        guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else {
            return
        }
        var peak: Float = 0
        for i in 0 ..< Int(buffer.frameLength) {
            peak = max(peak, abs(samples[i]))
        }
        self.onLevel?(min(1, peak))
    }

    /// Collects 20 ms and encodes each full packet.
    private func append(_ buffer: AVAudioPCMBuffer) {
        guard let source = buffer.floatChannelData?[0] else {
            return
        }
        var offset = 0
        let total = Int(buffer.frameLength)
        while offset < total {
            if self.pending == nil {
                self.pending = AVAudioPCMBuffer(pcmFormat: self.pcmFormat, frameCapacity: TelenokRustCallAudio.packetFrames)
            }
            guard let pending = self.pending, let target = pending.floatChannelData?[0] else {
                return
            }
            let room = Int(TelenokRustCallAudio.packetFrames - pending.frameLength)
            let count = min(room, total - offset)
            (target + Int(pending.frameLength)).update(from: source + offset, count: count)
            pending.frameLength += AVAudioFrameCount(count)
            offset += count
            if pending.frameLength == TelenokRustCallAudio.packetFrames {
                self.pending = nil
                self.onPacketSamples?(target, Int(pending.frameLength))
                self.encode(pending)
            }
        }
    }

    private func encode(_ buffer: AVAudioPCMBuffer) {
        guard let encoder = self.encoder, let opusFormat = self.opusFormat else {
            return
        }
        let maximum = max(encoder.maximumOutputPacketSize, 1500)
        let output = AVAudioCompressedBuffer(format: opusFormat, packetCapacity: 1, maximumPacketSize: maximum)
        var supplied = false
        var error: NSError?
        _ = encoder.convert(to: output, error: &error) { _, status in
            if supplied {
                status.pointee = .noDataNow
                return nil
            }
            supplied = true
            status.pointee = .haveData
            return buffer
        }
        guard error == nil, output.packetCount > 0, output.byteLength > 0 else {
            return
        }
        let packet = Data(bytes: output.data, count: Int(output.byteLength))
        self.onEncodedPacket?(packet, UInt32(TelenokRustCallAudio.packetFrames))
    }

    // MARK: Opus → speaker

    /// A packet from the peer (on `queue`).
    func received(_ packet: Data, rtpTime: UInt64) {
        self.jitter.push(TelenokRustCallJitterBuffer.Packet(rtpTime: rtpTime, data: packet))
        while let next = self.jitter.pop() {
            self.play(next.data)
        }
    }

    /// A packet of the group call's speaker `ssrc` (on `queue`): its own player is made on the
    /// first one.
    func received(_ packet: Data, rtpTime: UInt64, speaker ssrc: UInt32) {
        let speaker: Speaker
        if let existing = self.speakers[ssrc] {
            speaker = existing
        } else {
            guard let opusFormat = self.opusFormat else {
                return
            }
            speaker = Speaker(decoder: AVAudioConverter(from: opusFormat, to: self.pcmFormat))
            self.engine.attach(speaker.player)
            self.engine.connect(speaker.player, to: self.engine.mainMixerNode, format: self.pcmFormat)
            speaker.player.volume = self.speakerVolume(ssrc)
            if self.isRunning {
                speaker.player.play()
            }
            self.speakers[ssrc] = speaker
        }
        speaker.jitter.push(TelenokRustCallJitterBuffer.Packet(rtpTime: rtpTime, data: packet))
        while let next = speaker.jitter.pop() {
            guard self.isRunning, let decoder = speaker.decoder, let pcm = self.decode(next.data, with: decoder), self.isPlaybackEnabled else {
                continue
            }
            speaker.player.scheduleBuffer(pcm, completionHandler: nil)
        }
    }

    /// The speaker `ssrc` left (silent, or no room): its player goes.
    func removeSpeaker(_ ssrc: UInt32) {
        guard let speaker = self.speakers.removeValue(forKey: ssrc) else {
            return
        }
        speaker.player.stop()
        self.engine.disconnectNodeOutput(speaker.player)
        self.engine.detach(speaker.player)
    }

    private func play(_ packet: Data) {
        self.callAudioReceivedCount += 1
        defer {
            self.logCallAudioTickIfNeeded("play engineRunning=\(self.engine.isRunning)")
        }
        // Decoded even while playback is off: the decoder's state follows the stream.
        guard self.isRunning, let decoder = self.decoder, let pcm = self.decode(packet, with: decoder) else {
            return
        }
        self.callAudioDecodedCount += 1
        guard self.isPlaybackEnabled else {
            return
        }
        self.player.scheduleBuffer(pcm, completionHandler: nil)
        self.callAudioScheduledCount += 1
    }

    /// Samples at 48 kHz in an Opus packet, from its TOC byte (RFC 6716 §3.1).
    static func opusPacketSamples(_ packet: Data) -> UInt32 {
        guard let toc = packet.first else {
            return 0
        }
        let config = Int(toc >> 3)
        let frameSamples: UInt32
        if config < 12 {
            frameSamples = [480, 960, 1920, 2880][config & 3]
        } else if config < 16 {
            frameSamples = [480, 960][config & 1]
        } else {
            frameSamples = [120, 240, 480, 960][config & 3]
        }
        let frames: UInt32
        switch toc & 3 {
        case 0:
            frames = 1
        case 1, 2:
            frames = 2
        default:
            frames = packet.count > 1 ? UInt32(packet[packet.startIndex + 1] & 0x3F) : 0
        }
        return frameSamples * frames
    }

    private func decode(_ packet: Data, with defaultDecoder: AVAudioConverter) -> AVAudioPCMBuffer? {
        guard var opusFormat = self.opusFormat, !packet.isEmpty else {
            return nil
        }
        var decoder = defaultDecoder
        let samples = TelenokRustCallAudio.opusPacketSamples(packet)
        if samples > 0 && samples <= 5760 && samples != TelenokRustCallAudio.packetFrames {
            if let sized = self.sizedDecoders[samples], let format = self.sizedFormat(samples) {
                decoder = sized
                opusFormat = format
            } else if let format = self.sizedFormat(samples), let sized = AVAudioConverter(from: format, to: self.pcmFormat) {
                self.sizedDecoders[samples] = sized
                self.logCallAudio("sized-decoder samples=\(samples) bytes=\(packet.count) toc=\(packet.first ?? 0)")
                decoder = sized
                opusFormat = format
            }
        }
        let compressed = AVAudioCompressedBuffer(format: opusFormat, packetCapacity: 1, maximumPacketSize: packet.count)
        packet.withUnsafeBytes { raw in
            if let base = raw.baseAddress {
                compressed.data.copyMemory(from: base, byteCount: packet.count)
            }
        }
        compressed.byteLength = UInt32(packet.count)
        compressed.packetCount = 1
        compressed.packetDescriptions?.pointee = AudioStreamPacketDescription(mStartOffset: 0, mVariableFramesInPacket: 0, mDataByteSize: UInt32(packet.count))
        // Opus packets carry up to 120 ms.
        guard let pcm = AVAudioPCMBuffer(pcmFormat: self.pcmFormat, frameCapacity: 5760) else {
            return nil
        }
        var supplied = false
        var error: NSError?
        _ = decoder.convert(to: pcm, error: &error) { _, status in
            if supplied {
                status.pointee = .noDataNow
                return nil
            }
            supplied = true
            status.pointee = .haveData
            return compressed
        }
        guard error == nil, pcm.frameLength > 0 else {
            return nil
        }
        return pcm
    }

    private var sizedFormats: [UInt32: AVAudioFormat] = [:]

    private func sizedFormat(_ samples: UInt32) -> AVAudioFormat? {
        if let existing = self.sizedFormats[samples] {
            return existing
        }
        var description = AudioStreamBasicDescription(
            mSampleRate: TelenokRustCallAudio.sampleRate,
            mFormatID: kAudioFormatOpus,
            mFormatFlags: 0,
            mBytesPerPacket: 0,
            mFramesPerPacket: samples,
            mBytesPerFrame: 0,
            mChannelsPerFrame: 1,
            mBitsPerChannel: 0,
            mReserved: 0
        )
        guard let format = AVAudioFormat(streamDescription: &description) else {
            return nil
        }
        self.sizedFormats[samples] = format
        return format
    }
}
