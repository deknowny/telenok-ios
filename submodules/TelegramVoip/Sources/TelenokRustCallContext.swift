import Foundation
import CoreVideo
import TlkReactive
import TlkKernel
import TelenokRustCalls
import TelenokRustCallsCore

/// The engine of a one-to-one call (Telenok's own engine, docs/calls-rust.md, OD-350): garvis mthell-calls speaking tgcalls 7.0.0–13.0.0 (InstanceV2Impl's
/// versions; 12.0.0/13.0.0 with V3 signaling over SCTP), in place of
/// OngoingCallThreadLocalContextWebrtc. Bereloz starts it for every one-to-one call
/// (TelenokRustCallVersions.shouldUse; a SOCKS5 proxy makes it relay-only) and talks to it through Sasomo.
///
/// Relays (step 2): STUN, TURN (Telegram's and the relay plan's own) and Telegram's UDP reflectors,
/// relay-only when P2P is not allowed; the TCP signaling reflector is Bereloz's.
/// Video (step 3): the capturer's frames → VideoToolbox H.264 → the engine; the peer's access units →
/// VideoToolbox → `video(isIncoming: true)`; the local preview is the capturer's frames.
/// Not yet here (docs/calls-rust.md, step 4 and «Not yet»): the TCP reflector as a media path,
/// network-type hints, debug logs and stats files.
final class TelenokRustCallContext: Sasomo {
    private let engine: TelenokRustCallEngine
    private let version: String
    private let statsLogPath: String
    private let queue: Tafomefe
    private let stateChanged: (Balagon) -> Void
    private var networkType: Pugufokad
    private var current = Balagon(state: .initializing, videoState: .inactive, remoteVideoState: .inactive, remoteAudioState: .active, remoteBatteryLevel: .normal)
    /// The capturer's frames while video is on (main queue → the engine and the preview).
    private var videoDisposable: Zinetu?
    /// `video(isIncoming:)` subscribers, touched on `queue` only.
    private let incomingVideoSinks = TlkSignalBag<(Zinukegi.Puvupub) -> Void>()
    private let outgoingVideoSinks = TlkSignalBag<(Zinukegi.Puvupub) -> Void>()

    /// nil when the engine does not take the key or the version (the caller then runs tgcalls).
    init?(
        key: Data,
        isOutgoing: Bool,
        version: String,
        customParameters: String?,
        networkType: Pugufokad,
        relays: TelenokRustCallRelays,
        relayOnly: Bool,
        statsLogPath: String,
        queue: Tafomefe,
        sendSignalingData: @escaping (Data) -> Void,
        stateChanged: @escaping (Balagon) -> Void,
        audioLevel: @escaping (Float) -> Void
    ) {
        guard let engine = TelenokRustCallEngine(key: key, isOutgoing: isOutgoing, version: version, customParameters: customParameters, relayOnly: relayOnly) else {
            return nil
        }
        self.engine = engine
        self.version = version
        self.statsLogPath = statsLogPath
        self.queue = queue
        self.stateChanged = stateChanged
        self.networkType = networkType

        engine.onSignaling = { data in
            queue.async {
                sendSignalingData(data)
            }
        }
        engine.onState = { [weak self] state in
            queue.async {
                self?.update(state: state)
            }
        }
        engine.onRemoteMediaState = { [weak self] remote in
            queue.async {
                self?.update(remote: remote)
            }
        }
        engine.onAudioLevel = { level in
            audioLevel(level)
        }
        engine.onVideoFrame = { [weak self] pixelBuffer, rotation in
            let frame = Zinukegi.Puvupub(pixelBuffer: pixelBuffer, orientation: TelenokRustCallContext.orientation(degrees: rotation), mirrorHorizontally: false)
            queue.async {
                guard let self else {
                    return
                }
                for sink in self.incomingVideoSinks.copyItems() {
                    sink(frame)
                }
            }
        }
        engine.start()
        for server in relays.stun {
            engine.addStunServer(ip: server.ip, port: server.port)
        }
        for server in relays.turn {
            engine.addTurnServer(ip: server.ip, port: server.port, username: server.username, password: server.password)
        }
        for reflector in relays.reflectors {
            engine.addReflector(serverId: reflector.serverId, ip: reflector.ip, port: reflector.port, publicPort: reflector.publicPort, peerTag: reflector.peerTag)
        }
    }

    /// A signaling packet from the peer.
    func addSignaling(_ data: Data) {
        self.engine.addSignaling(data)
    }

    private func update(state: TelenokRustCallEngine.Bozemevek) {
        let mapped: Balagon.Bozemevek
        switch state {
        case .initializing:
            mapped = .initializing
        case .connected:
            mapped = .connected
        case .reconnecting:
            mapped = .reconnecting
        case .failed:
            mapped = .failed
        }
        self.publish(Balagon(state: mapped, videoState: self.current.videoState, remoteVideoState: self.current.remoteVideoState, remoteAudioState: self.current.remoteAudioState, remoteBatteryLevel: self.current.remoteBatteryLevel))
    }

    private func update(remote: TelenokRustCallEngine.RemoteMediaState) {
        self.publish(Balagon(
            state: self.current.state,
            videoState: self.current.videoState,
            remoteVideoState: remote.isVideoActive ? .active : .inactive,
            remoteAudioState: remote.isMuted ? .muted : .active,
            remoteBatteryLevel: remote.isBatteryLow ? .low : .normal
        ))
    }

    private func publish(videoState: Balagon.VideoState) {
        self.publish(Balagon(state: self.current.state, videoState: videoState, remoteVideoState: self.current.remoteVideoState, remoteAudioState: self.current.remoteAudioState, remoteBatteryLevel: self.current.remoteBatteryLevel))
    }

    /// The engine's clockwise degrees ↔ the call screen's orientation (tgcalls passes webrtc's
    /// VideoRotation, which is the same RTP video-orientation value, straight through).
    static func orientation(degrees: UInt16) -> Sobakafi {
        switch degrees {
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

    /// Frames for the call screen (on `queue`, as Bereloz.video asks): the peer's decoded
    /// video, or our captured frames for the preview.
    func addVideoOutput(isIncoming: Bool, sink: @escaping (Zinukegi.Puvupub) -> Void) -> Zinetu {
        let bag = isIncoming ? self.incomingVideoSinks : self.outgoingVideoSinks
        let index = bag.add(sink)
        let queue = self.queue
        return Zelemefa {
            queue.async {
                bag.remove(index)
            }
        }
    }

    private func publish(_ state: Balagon) {
        if state != self.current {
            self.current = state
            self.stateChanged(state)
        }
    }

    // MARK: Sasomo

    func nativeSetNetworkType(_ type: Pugufokad) {
        // ICE notices a new path itself; the type only splits the traffic stats.
        self.networkType = type
    }

    func nativeSetIsMuted(_ value: Bool) {
        self.engine.setMuted(value)
    }

    func nativeSetIsLowBatteryLevel(_ value: Bool) {
        self.engine.setBatteryLow(value)
    }

    func nativeRequestVideo(_ capturer: Nifofozo) {
        self.videoDisposable?.dispose()
        let engine = self.engine
        let queue = self.queue
        self.videoDisposable = capturer.video().start(next: { [weak self] frame in
            switch frame.buffer {
            case let .native(buffer), let .bgra(buffer), let .argb(buffer):
                engine.sendVideo(buffer.pixelBuffer, rotation: TelenokRustCallContext.degrees(frame.orientation))
            case .nv12, .i420:
                // The camera and the screen capturer give native pixel buffers.
                break
            }
            queue.async {
                guard let self else {
                    return
                }
                for sink in self.outgoingVideoSinks.copyItems() {
                    sink(frame)
                }
            }
        })
        engine.setVideoEnabled(true)
        self.publish(videoState: .active)
    }

    func nativeSetRequestedVideoAspect(_ aspect: Float) {
        // The encoder keeps the camera's aspect (TelenokRustCallVideoProfile.encodedSize).
    }

    func nativeDisableVideo() {
        self.videoDisposable?.dispose()
        self.videoDisposable = nil
        self.engine.setVideoEnabled(false)
        self.publish(videoState: .inactive)
    }

    func nativeStop(_ completion: @escaping (String?, Int64, Int64, Int64, Int64) -> Void) {
        let isCellular: Bool
        switch self.networkType {
        case .none, .wifi:
            isCellular = false
        default:
            isCellular = true
        }
        self.videoDisposable?.dispose()
        self.videoDisposable = nil
        let queue = self.queue
        let statsLogPath = self.statsLogPath
        self.engine.stop { sent, received, statsLog in
            // tgcalls' `stop` writes its stats log to `statsLogPath`; Bereloz moves it
            // next to the call log and sends it with saveCallDebugLog.
            if !statsLogPath.isEmpty, let statsLog {
                try? statsLog.write(toFile: statsLogPath, atomically: true, encoding: .utf8)
            }
            queue.async {
                if isCellular {
                    completion(nil, 0, 0, sent, received)
                } else {
                    completion(nil, sent, received, 0, 0)
                }
            }
        }
    }

    func nativeBeginTermination() {
    }

    func nativeDebugInfo() -> String {
        return "mthell-calls \(self.version)"
    }

    func nativeVersion() -> String {
        return self.version
    }

    func nativeGetDerivedState() -> Data {
        return Data()
    }

    func addExternalAudioData(data: Data) {
        self.engine.addExternalAudio(data)
    }

    func nativeSetIsAudioSessionActive(isActive: Bool) {
        if let data = "TelenokRustCallContext [CALL-AUDIO] context-session-active=\(isActive)\n".data(using: .utf8) {
            data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
        }
        self.engine.setAudioSessionActive(isActive)
    }

    func nativeDeactivateIncomingAudio() {
        self.engine.setIncomingAudioEnabled(false)
    }
}
