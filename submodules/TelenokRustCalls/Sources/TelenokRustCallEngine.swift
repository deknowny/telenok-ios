import Foundation
import CoreVideo
import MTHellCallsFFI
import TelenokRustCallsCore

/// Telenok's own call engine (garvis mthell-calls through `mthell_calls.h`; docs/calls-rust.md):
/// tgcalls' protocol in Rust, with this wrapper owning the sockets, the timer and the audio.
///
/// Everything runs on one private serial queue; the public methods can be called from anywhere and
/// the callbacks come on that queue.
public final class TelenokRustCallEngine {
    public enum Bozemevek: Equatable {
        case initializing
        case connected
        case reconnecting
        case failed
    }

    public struct RemoteMediaState: Equatable {
        public let isMuted: Bool
        public let isVideoActive: Bool
        public let isBatteryLow: Bool
    }

    /// The tgcalls versions the engine runs (`mthell_call_versions`).
    public static var versions: [String] {
        return TelenokRustCallVersions.parseVersions(String(cString: mthell_call_versions()))
    }

    public var onSignaling: ((Data) -> Void)?
    public var onState: ((Bozemevek) -> Void)?
    public var onRemoteMediaState: ((RemoteMediaState) -> Void)?
    public var onAudioLevel: ((Float) -> Void)?
    /// A decoded frame of the peer's video and its rotation (degrees clockwise), on the engine's queue.
    public var onVideoFrame: ((CVPixelBuffer, UInt16) -> Void)?

    private let queue: DispatchQueue
    private var handle: OpaquePointer?
    private let socket: TelenokRustCallSocket
    private let audio: TelenokRustCallAudio
    private let videoEncoder: TelenokRustCallVideoEncoder
    private let videoDecoder: TelenokRustCallVideoDecoder
    private var isVideoEnabled = false
    private var timer: DispatchSourceTimer?
    private var started = false

    /// nil when the key is not 256 bytes or the version is not one of `versions`. `relayOnly`:
    /// tgcalls' `allowP2P == false` (the peer's privacy settings, or the relay plan's «Always») —
    /// only relayed candidates (TURN, the network's reflectors). `customParameters`: the call's
    /// `custom_parameters` JSON from the server, as tgcalls gets it — 12.0.0/13.0.0 signaling rides
    /// an SCTP association unless `network_signaling_nosctp`, `network_kcp_experiment` makes any
    /// version's signaling V3, `network_sctp_*` set its timers.
    public init?(key: Data, isOutgoing: Bool, version: String, customParameters: String?, relayOnly: Bool) {
        let now = TelenokRustCallEngine.nowMs()
        let handle: OpaquePointer? = key.withUnsafeBytes { raw in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress else {
                return nil
            }
            return mthell_call_new_with_parameters(base, raw.count, isOutgoing, version, customParameters ?? "", now)
        }
        guard let handle else {
            return nil
        }
        mthell_call_set_relay_only(handle, relayOnly)
        let queue = DispatchQueue(label: "telenok.calls.rust")
        self.queue = queue
        self.handle = handle
        self.socket = TelenokRustCallSocket(queue: queue)
        self.audio = TelenokRustCallAudio(queue: queue)
        self.videoEncoder = TelenokRustCallVideoEncoder(queue: queue)
        self.videoDecoder = TelenokRustCallVideoDecoder(queue: queue)
    }

    deinit {
        self.timer?.cancel()
        self.socket.close()
        if let handle = self.handle {
            mthell_call_free(handle)
        }
    }

    static func nowMs() -> Int64 {
        return Int64(DispatchTime.now().uptimeNanoseconds / 1_000_000)
    }

    /// Opens the sockets, hands the engine its host candidates and starts the clock. The caller's
    /// first signaling comes out right away.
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
                    mthell_call_send_audio(handle, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, samples, TelenokRustCallEngine.nowMs())
                }
                self.drain()
            }
            self.audio.onLevel = { [weak self] level in
                self?.onAudioLevel?(level)
            }
            self.videoEncoder.onAccessUnit = { [weak self] unit, rtpTime, rotation in
                guard let self, let handle = self.handle, self.isVideoEnabled else {
                    return
                }
                unit.withUnsafeBytes { raw in
                    mthell_call_send_video(handle, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, rtpTime, rotation, TelenokRustCallEngine.nowMs())
                }
                self.drain()
            }
            self.videoDecoder.onFrame = { [weak self] pixelBuffer, rotation in
                self?.onVideoFrame?(pixelBuffer, rotation)
            }
            self.videoDecoder.onNeedKeyframe = { [weak self] in
                guard let self, let handle = self.handle else {
                    return
                }
                mthell_call_request_keyframe(handle, TelenokRustCallEngine.nowMs())
                // May come from inside drain() (a frame before the first keyframe): drain after it.
                self.queue.async { [weak self] in
                    self?.drain()
                }
            }
            let bound = self.socket.open(TelenokRustCallAddresses.candidates(TelenokRustCallSocket.systemInterfaces()))
            let now = TelenokRustCallEngine.nowMs()
            for (ip, port) in bound {
                mthell_call_add_local_candidate(handle, ip, port, MTHELL_CALL_CANDIDATE_HOST, nil, 0, now)
            }
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.setEventHandler { [weak self] in
                self?.tick()
            }
            self.timer = timer
            timer.schedule(deadline: .now())
            timer.resume()
            self.drain()
        }
    }

    /// A STUN server of the call (Telegram's connection with `stun`): the engine asks it for each
    /// socket's public address (server-reflexive candidates). IP literal only.
    public func addStunServer(ip: String, port: UInt16) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            mthell_call_add_stun_server(handle, ip, port, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// A TURN server of the call (Telegram's connection with `turn`, or our UDP TURN from the relay
    /// plan): the engine allocates a relayed address through it. IP literal only.
    public func addTurnServer(ip: String, port: UInt16, username: String, password: String) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            mthell_call_add_turn_server(handle, ip, port, username, password, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// A Telegram UDP reflector (`phoneConnection` with `peer_tag`): `serverId` is its 1-based index
    /// among the call's reflectors sorted by id (`reflectorIdMapping`), `peerTag` its 16 bytes,
    /// `publicPort` its own port when `ip:port` is the relay plan's local stand-in for it (else 0).
    public func addReflector(serverId: UInt8, ip: String, port: UInt16, publicPort: UInt16, peerTag: Data) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            peerTag.withUnsafeBytes { raw in
                mthell_call_add_reflector(handle, serverId, ip, port, publicPort, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, TelenokRustCallEngine.nowMs())
            }
            self.drain()
        }
    }

    /// A signaling packet from the peer (`updatePhoneCallSignalingData`).
    public func addSignaling(_ data: Data) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            data.withUnsafeBytes { raw in
                mthell_call_receive_signaling(handle, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, TelenokRustCallEngine.nowMs())
            }
            self.drain()
        }
    }

    public func setMuted(_ muted: Bool) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            mthell_call_set_muted(handle, muted, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// tgcalls `addExternalAudioSamples`: the screencast's system audio (48 kHz mono 16-bit), mixed
    /// into what we send.
    public func addExternalAudio(_ data: Data) {
        self.queue.async {
            self.audio.addExternalSamples(data)
        }
    }

    public func setBatteryLow(_ low: Bool) {
        self.queue.async {
            guard let handle = self.handle else {
                return
            }
            mthell_call_set_battery_low(handle, low, TelenokRustCallEngine.nowMs())
            self.drain()
        }
    }

    /// Starts or stops sending video (the peer sees `MediaState` video active/inactive).
    public func setVideoEnabled(_ enabled: Bool) {
        self.queue.async {
            guard let handle = self.handle, self.isVideoEnabled != enabled else {
                return
            }
            self.isVideoEnabled = enabled
            mthell_call_set_video_enabled(handle, enabled, TelenokRustCallEngine.nowMs())
            if enabled {
                self.videoEncoder.requestKeyframe()
            }
            self.drain()
        }
    }

    /// A captured frame, `rotation` degrees clockwise (any angle; normalized to a right angle).
    /// Dropped while video is off or the call is not connected yet (the engine drops those too).
    public func sendVideo(_ pixelBuffer: CVPixelBuffer, rotation: Int) {
        let seconds = Double(DispatchTime.now().uptimeNanoseconds) / 1_000_000_000
        let normalized = TelenokRustCallVideoRotation.normalized(rotation)
        self.queue.async {
            guard self.isVideoEnabled else {
                return
            }
            self.videoEncoder.encode(pixelBuffer, rotation: normalized, seconds: seconds)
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

    /// Ends the call; `completion` gets the bytes sent and received (on the engine's queue).
    /// Ends the call; `statsLog` is tgcalls' stats log JSON (`mthell_call_stats_log`).
    public func stop(_ completion: @escaping (_ sent: Int64, _ received: Int64, _ statsLog: String?) -> Void) {
        self.queue.async {
            var statsLog: String?
            if let handle = self.handle {
                mthell_call_stop(handle, TelenokRustCallEngine.nowMs())
                self.drain()
                if let text = mthell_call_stats_log(handle) {
                    statsLog = String(cString: text)
                }
            }
            self.timer?.cancel()
            self.timer = nil
            self.audio.stop()
            self.videoEncoder.stop()
            self.videoDecoder.stop()
            let sent = self.socket.bytesSent
            let received = self.socket.bytesReceived
            self.socket.close()
            completion(sent, received, statsLog)
        }
    }

    // MARK: on the queue

    private func receive(sourceIP: String, sourcePort: UInt16, localIP: String, localPort: UInt16, data: Data) {
        guard let handle = self.handle else {
            return
        }
        data.withUnsafeBytes { raw in
            mthell_call_receive_datagram(handle, sourceIP, sourcePort, localIP, localPort, raw.bindMemory(to: UInt8.self).baseAddress, raw.count, TelenokRustCallEngine.nowMs())
        }
        self.drain()
    }

    private func tick() {
        guard let handle = self.handle else {
            return
        }
        mthell_call_handle_timeout(handle, TelenokRustCallEngine.nowMs())
        self.drain()
    }

    /// Takes every output, then sets the timer for the engine's next deadline.
    private func drain() {
        guard let handle = self.handle else {
            return
        }
        var output = MthellCallOutput()
        while true {
            let kind = mthell_call_poll_output(handle, &output)
            if kind == MTHELL_CALL_OUTPUT_NONE {
                break
            }
            let data: Data
            if let pointer = output.data, output.len > 0 {
                data = Data(bytes: pointer, count: output.len)
            } else {
                data = Data()
            }
            switch kind {
            case MTHELL_CALL_OUTPUT_SIGNALING:
                self.onSignaling?(data)
            case MTHELL_CALL_OUTPUT_TRANSMIT:
                let source = TelenokRustCallEngine.text(output.source_ip)
                let destination = TelenokRustCallEngine.text(output.destination_ip)
                self.socket.send(fromIP: source, fromPort: output.source_port, toIP: destination, toPort: output.destination_port, data: data)
            case MTHELL_CALL_OUTPUT_STATE:
                self.onState?(TelenokRustCallEngine.state(output.state))
            case MTHELL_CALL_OUTPUT_REMOTE_MEDIA_STATE:
                self.onRemoteMediaState?(RemoteMediaState(isMuted: output.remote_muted, isVideoActive: output.remote_video_state == 2, isBatteryLow: output.remote_battery_low))
            case MTHELL_CALL_OUTPUT_AUDIO:
                self.audio.received(data, rtpTime: output.rtp_time)
            case MTHELL_CALL_OUTPUT_VIDEO:
                // For video outputs remote_video_rotation is the frame's own (RTP video orientation).
                self.videoDecoder.decode(data, rotation: TelenokRustCallVideoRotation.normalized(Int(output.remote_video_rotation)))
            case MTHELL_CALL_OUTPUT_KEYFRAME_REQUEST:
                self.videoEncoder.requestKeyframe()
            default:
                break
            }
        }
        let deadline = mthell_call_poll_timeout(handle)
        let delay = max(0, min(deadline - TelenokRustCallEngine.nowMs(), 1_000))
        self.timer?.schedule(deadline: .now() + .milliseconds(Int(delay)))
    }

    private static func state(_ code: Int32) -> Bozemevek {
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
