import XCTest
@testable import TelenokRustCallsCore

final class TelenokRustCallsCoreTests: XCTestCase {
    func testVersionsAndTheChoice() {
        let versions = TelenokRustCallVersions.parseVersions("9.0.0, 7.0.0,8.0.0,")
        XCTAssertEqual(versions, ["9.0.0", "7.0.0", "8.0.0"])
        XCTAssertEqual(TelenokRustCallVersions.advertised(engineVersions: versions).map { $0.version }, ["7.0.0", "8.0.0", "9.0.0"])
        XCTAssertTrue(TelenokRustCallVersions.advertised(engineVersions: versions).allSatisfy { $0.supportsVideo })
        XCTAssertTrue(TelenokRustCallVersions.shouldUse(version: "9.0.0", engineVersions: versions))
        XCTAssertFalse(TelenokRustCallVersions.shouldUse(version: "13.0.0", engineVersions: versions))
        // The engine's list since V3 signaling (garvis mthell-calls): numeric order, 12/13 after 9.
        let engine = TelenokRustCallVersions.parseVersions("7.0.0,8.0.0,9.0.0,12.0.0,13.0.0")
        XCTAssertEqual(TelenokRustCallVersions.advertised(engineVersions: engine.reversed()).map { $0.version }, ["7.0.0", "8.0.0", "9.0.0", "12.0.0", "13.0.0"])
        XCTAssertTrue(TelenokRustCallVersions.shouldUse(version: "13.0.0", engineVersions: engine))
        XCTAssertFalse(TelenokRustCallVersions.shouldUse(version: "14.0.0", engineVersions: engine))
    }

    func testProxyMakesTheCallRelayOnlyAsTgcallsDid() {
        // tgcalls NativeNetworkingImpl.cpp: `_proxy || !_enableP2P` -> no UDP host, no STUN, no reflexive.
        XCTAssertTrue(TelenokRustCallProxyRule.forcesRelayOnly(.socks5))
        XCTAssertFalse(TelenokRustCallProxyRule.forcesRelayOnly(.none))
        XCTAssertFalse(TelenokRustCallProxyRule.forcesRelayOnly(.mtproto))
        XCTAssertFalse(TelenokRustCallProxyRule.forcesRelayOnly(.web))
        XCTAssertFalse(TelenokRustCallProxyRule.allowP2P(requested: true, proxy: .socks5))
        XCTAssertTrue(TelenokRustCallProxyRule.allowP2P(requested: true, proxy: .mtproto))
        XCTAssertTrue(TelenokRustCallProxyRule.allowP2P(requested: true, proxy: .none))
        XCTAssertFalse(TelenokRustCallProxyRule.allowP2P(requested: false, proxy: .none))
    }

    func testRelaysFromTheCallsServers() {
        let tag = "0102030405060708090a0b0c0d0e0f10"
        let servers = [
            // the network's reflectors (OngoingCallContext: username "reflector", the peer tag in hex).
            TelenokRustCallServer(reflectorId: 1, hasStun: false, hasTurn: true, hasTcp: false, ip: "149.154.167.50", port: 599, username: "reflector", password: tag),
            TelenokRustCallServer(reflectorId: 1, hasStun: false, hasTurn: true, hasTcp: false, ip: "2001:67c:4e8:f002::a", port: 599, username: "reflector", password: tag),
            // The relay plan's local stand-in for reflector 3 (stage B): its own port goes along.
            TelenokRustCallServer(reflectorId: 3, hasStun: false, hasTurn: true, hasTcp: false, ip: "127.0.0.1", port: 61000, username: "reflector", password: tag, publicPort: 599),
            // The TCP one is the signaling reflector: not the engine's.
            TelenokRustCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: true, ip: "149.154.167.51", port: 443, username: "reflector", password: tag),
            // phoneConnectionWebrtc: STUN and TURN on one address.
            TelenokRustCallServer(reflectorId: 0, hasStun: true, hasTurn: true, hasTcp: false, ip: "91.108.9.1", port: 1400, username: "u", password: "p"),
            TelenokRustCallServer(reflectorId: 0, hasStun: true, hasTurn: false, hasTcp: false, ip: "91.108.9.1", port: 1400, username: "", password: ""),
            // Not usable: a hostname, a bad port, a short tag, reflector id 0.
            TelenokRustCallServer(reflectorId: 0, hasStun: true, hasTurn: false, hasTcp: false, ip: "stun.example", port: 3478, username: "", password: ""),
            TelenokRustCallServer(reflectorId: 0, hasStun: true, hasTurn: false, hasTcp: false, ip: "1.2.3.4", port: 70000, username: "", password: ""),
            TelenokRustCallServer(reflectorId: 2, hasStun: false, hasTurn: true, hasTcp: false, ip: "149.154.167.52", port: 599, username: "reflector", password: "0102"),
            TelenokRustCallServer(reflectorId: 0, hasStun: false, hasTurn: true, hasTcp: false, ip: "149.154.167.53", port: 599, username: "reflector", password: tag),
        ]
        let relays = TelenokRustCallRelays.plan(servers)
        XCTAssertEqual(relays.reflectors.map { $0.ip }, ["149.154.167.50", "2001:67c:4e8:f002::a", "127.0.0.1"])
        XCTAssertEqual(relays.reflectors.map { $0.publicPort }, [0, 0, 599])
        XCTAssertEqual(relays.reflectors.first?.serverId, 1)
        XCTAssertEqual(relays.reflectors.first?.peerTag, Data((1 ... 16).map { UInt8($0) }))
        XCTAssertEqual(relays.turn, [TelenokRustCallRelays.Turn(ip: "91.108.9.1", port: 1400, username: "u", password: "p")])
        XCTAssertEqual(relays.stun, [TelenokRustCallRelays.Endpoint(ip: "91.108.9.1", port: 1400)])
        XCTAssertEqual(TelenokRustCallRelays.hexData("0A0b"), Data([0x0a, 0x0b]))
        XCTAssertNil(TelenokRustCallRelays.hexData("0g"))
    }

    func testAnnexBRoundTrip() {
        let sps = Data([0x67, 0x42, 0xe0, 0x1f])
        let pps = Data([0x68, 0xce, 0x3c, 0x80])
        let idr = Data([0x65, 0x88, 0x84, 0x00, 0x33])
        var avcc = Data()
        for unit in [sps, pps, idr] {
            var length = UInt32(unit.count).bigEndian
            withUnsafeBytes(of: &length) { avcc.append(contentsOf: $0) }
            avcc.append(unit)
        }
        let annexB = TelenokRustCallAnnexB.annexB(fromAVCC: avcc)!
        XCTAssertEqual(TelenokRustCallAnnexB.nalUnits(inAnnexB: annexB), [sps, pps, idr])
        XCTAssertEqual(TelenokRustCallAnnexB.parameterSets(inAnnexB: annexB)?.sps, sps)
        // Back to AVCC for the decoder: SPS/PPS go to the format description instead.
        var idrOnly = Data([0, 0, 0, 5])
        idrOnly.append(idr)
        XCTAssertEqual(TelenokRustCallAnnexB.avcc(fromAnnexB: annexB), idrOnly)
        // 3-byte start codes too; a length past the end is refused.
        XCTAssertEqual(TelenokRustCallAnnexB.nalUnits(inAnnexB: Data([0, 0, 1, 0x41, 0x9a, 0, 0, 1, 0x41, 0x9b])), [Data([0x41, 0x9a]), Data([0x41, 0x9b])])
        XCTAssertNil(TelenokRustCallAnnexB.annexB(fromAVCC: Data([0, 0, 0, 9, 1, 2])))
    }

    func testJitterBufferOrdersAndDropsLatePackets() {
        var buffer = TelenokRustCallJitterBuffer(depth: 2)
        let p = { (t: UInt64) in TelenokRustCallJitterBuffer.Packet(rtpTime: t, data: Data([UInt8(t / 960)])) }
        buffer.push(p(1920))
        XCTAssertNil(buffer.pop(), "waits for depth")
        buffer.push(p(960))
        buffer.push(p(960))
        XCTAssertEqual(buffer.count, 2, "a repeat is dropped")
        XCTAssertEqual(buffer.pop()?.rtpTime, 960)
        buffer.push(p(0))
        XCTAssertEqual(buffer.count, 1, "older than what was played")
        XCTAssertEqual(buffer.pop(draining: true)?.rtpTime, 1920)
        XCTAssertNil(buffer.pop(draining: true))
    }

    func testCandidateAddresses() {
        typealias I = TelenokRustCallAddresses.Interface
        let list = [
            I(name: "lo0", address: "127.0.0.1", isIPv6: false, isUp: true, isLoopback: true),
            I(name: "pdp_ip0", address: "10.1.2.3", isIPv6: false, isUp: true, isLoopback: false),
            I(name: "en0", address: "fe80::1", isIPv6: true, isUp: true, isLoopback: false),
            I(name: "en0", address: "2001:db8::5", isIPv6: true, isUp: true, isLoopback: false),
            I(name: "en0", address: "192.168.1.7", isIPv6: false, isUp: true, isLoopback: false),
            I(name: "en0", address: "192.168.1.8", isIPv6: false, isUp: true, isLoopback: false),
            I(name: "utun3", address: "10.8.0.2", isIPv6: false, isUp: true, isLoopback: false),
            I(name: "en1", address: "169.254.3.3", isIPv6: false, isUp: true, isLoopback: false),
        ]
        XCTAssertEqual(TelenokRustCallAddresses.candidates(list).map { $0.address }, ["192.168.1.7", "2001:db8::5", "10.1.2.3"])
    }

    func testVideoRotationIsARightAngle() {
        XCTAssertEqual([0, 90, 180, 270, 360, 450, -90, 100].map(TelenokRustCallVideoRotation.normalized), [0, 90, 180, 270, 0, 90, 270, 90])
    }

    func testVideoClockStartsAtZeroAndNeverGoesBack() {
        var clock = TelenokRustCallVideoClock()
        XCTAssertEqual(clock.rtpTime(seconds: 100.0), 0)
        XCTAssertEqual(clock.rtpTime(seconds: 100.5), 45_000)
        // The capture clock jumps back or repeats: one 30 fps frame after the last.
        XCTAssertEqual(clock.rtpTime(seconds: 100.2), 48_000)
        XCTAssertEqual(clock.rtpTime(seconds: 100.2), 51_000)
        XCTAssertEqual(clock.rtpTime(seconds: 101.0), 90_000)
    }

    func testVideoProfileScalesDownToEvenSides() {
        let profile = TelenokRustCallVideoProfile.standard
        XCTAssertEqual(profile.maxLongSide, 1280)
        XCTAssertEqual(profile.framesPerSecond, 30)
        let full = profile.encodedSize(width: 1920, height: 1080)
        XCTAssertEqual(full.width, 1280)
        XCTAssertEqual(full.height, 720)
        let portrait = profile.encodedSize(width: 1080, height: 1920)
        XCTAssertEqual(portrait.width, 720)
        XCTAssertEqual(portrait.height, 1280)
        let small = profile.encodedSize(width: 641, height: 479)
        XCTAssertEqual(small.width, 640)
        XCTAssertEqual(small.height, 478)
        XCTAssertEqual(profile.encodedSize(width: 0, height: 480).width, 0)
    }

    func testDecodeGateWaitsForAKeyframe() {
        let sps = Data([0x67, 0x42, 0xe0, 0x1f, 0x8d])
        let pps = Data([0x68, 0xce, 0x3c, 0x80])
        let start = Data([0, 0, 0, 1])
        let keyframe = start + sps + start + pps + start + Data([0x65, 0x88, 0x84])
        let pFrame = start + Data([0x41, 0x9a, 0x02])
        var gate = TelenokRustCallDecodeGate()
        XCTAssertEqual(gate.accept(pFrame), .dropAndRequestKeyframe)
        XCTAssertEqual(gate.accept(keyframe), .configureAndDecode(sps: sps, pps: pps))
        XCTAssertEqual(gate.accept(pFrame), .decode)
        // The same parameter sets again: no new format description.
        XCTAssertEqual(gate.accept(keyframe), .decode)
        gate.decodeFailed()
        XCTAssertEqual(gate.accept(pFrame), .dropAndRequestKeyframe)
        XCTAssertEqual(gate.accept(keyframe), .decode)
        XCTAssertEqual(gate.accept(pFrame), .decode)
        // A new resolution brings new parameter sets.
        let sps2 = Data([0x67, 0x42, 0xe0, 0x1f, 0x9d])
        XCTAssertEqual(gate.accept(start + sps2 + start + pps + start + Data([0x65, 0x01])), .configureAndDecode(sps: sps2, pps: pps))
    }

    // The call camera: values equal tgcalls' (submodules/TgVoipWebrtc/tgcalls @ e1f104a4e2,
    // tgcalls/platform/darwin/VideoCapturerInterfaceImpl.mm and VideoCameraCapturer.mm).

    func testCameraConstantsAreTgcalls() {
        XCTAssertEqual(TelenokCallCameraRules.framesPerSecond, 30)
        XCTAssertEqual(TelenokCallCameraRules.preferredWidth, 1280)
        XCTAssertEqual(TelenokCallCameraRules.preferredHeight, 720)
        XCTAssertEqual(TelenokCallCameraRules.preferredMinimumFieldOfView, 60.0)
        XCTAssertEqual(TelenokCallCameraRules.preferredMaxFrameRate, 30.0)
        XCTAssertEqual(TelenokCallCameraRules.fallbackMinimumSides, [720, 640])
        XCTAssertEqual(TelenokCallCameraRules.excludedSubtype, 0x78343230) // 'x420'
        XCTAssertEqual(TelenokCallCameraRules.deviceRelativeRotation, 90)
        XCTAssertEqual(TelenokCallCameraRules.initialRotation, 90)
        XCTAssertEqual(TelenokCallCameraWarmup.initialCount, 100)
        XCTAssertEqual(TelenokCallCameraWarmup.minimumCount, 12)
    }

    func testCameraFormatChoice() {
        let nv12: UInt32 = 0x34323066 // '420f'
        let x420: UInt32 = 0x78343230
        func format(_ width: Int32, _ height: Int32, fov: Float = 70.0, fps: Double = 30.0, subtype: UInt32 = nv12) -> TelenokCallCameraRules.Format {
            return TelenokCallCameraRules.Format(width: width, height: height, fieldOfView: fov, lastRangeMaxFrameRate: fps, mediaSubtype: subtype)
        }
        // The 720p one with a wide field of view at 30 fps, wherever it is listed.
        let formats = [format(1920, 1080), format(1280, 720, fov: 55.0), format(640, 480), format(1280, 720), format(1280, 720, subtype: x420)]
        XCTAssertEqual(TelenokCallCameraRules.chooseFormat(formats), 3)
        // 720p only at 60 fps: the first (narrowest) with both sides ≥ 720.
        XCTAssertEqual(TelenokCallCameraRules.chooseFormat([format(3840, 2160), format(1280, 720, fps: 60.0), format(1920, 1080)]), 1)
        // Nothing ≥ 720 on both sides: ≥ 640.
        XCTAssertEqual(TelenokCallCameraRules.chooseFormat([format(1280, 640), format(640, 640), format(352, 288)]), 1)
        // Nothing big enough: the narrowest.
        XCTAssertEqual(TelenokCallCameraRules.chooseFormat([format(480, 360), format(352, 288)]), 1)
        // «x420» never.
        XCTAssertEqual(TelenokCallCameraRules.chooseFormat([format(1280, 720, subtype: x420), format(1920, 1080)]), 1)
        XCTAssertNil(TelenokCallCameraRules.chooseFormat([format(1280, 720, subtype: x420)]))
        XCTAssertNil(TelenokCallCameraRules.chooseFormat([]))
    }

    func testCameraRotation() {
        typealias Rules = TelenokCallCameraRules
        XCTAssertEqual(Rules.rotation(orientation: .portrait, isFront: true, current: 0), 90)
        XCTAssertEqual(Rules.rotation(orientation: .portrait, isFront: false, current: 0), 90)
        XCTAssertEqual(Rules.rotation(orientation: .portraitUpsideDown, isFront: true, current: 0), 270)
        XCTAssertEqual(Rules.rotation(orientation: .landscapeLeft, isFront: true, current: 90), 180)
        XCTAssertEqual(Rules.rotation(orientation: .landscapeLeft, isFront: false, current: 90), 0)
        XCTAssertEqual(Rules.rotation(orientation: .landscapeRight, isFront: true, current: 90), 0)
        XCTAssertEqual(Rules.rotation(orientation: .landscapeRight, isFront: false, current: 90), 180)
        XCTAssertEqual(Rules.rotation(orientation: .faceUp, isFront: true, current: 270), 270)
        XCTAssertEqual(Rules.rotation(orientation: .faceDown, isFront: false, current: 180), 180)
        XCTAssertEqual(Rules.rotation(orientation: .unknown, isFront: true, current: 0), 0)
        // The status bar's orientation at start: the landscape sides swap, unknown is portrait.
        XCTAssertEqual(Rules.deviceOrientation(interface: .landscapeLeft), .landscapeRight)
        XCTAssertEqual(Rules.deviceOrientation(interface: .landscapeRight), .landscapeLeft)
        XCTAssertEqual(Rules.deviceOrientation(interface: .portraitUpsideDown), .portraitUpsideDown)
        XCTAssertEqual(Rules.deviceOrientation(interface: .unknown), .portrait)
    }

    func testCameraPreviewMirroringAndAspect() {
        typealias Rules = TelenokCallCameraRules
        XCTAssertTrue(Rules.previewMirroring(isFront: true, rotation: 0) == (true, false))
        XCTAssertTrue(Rules.previewMirroring(isFront: true, rotation: 180) == (true, false))
        XCTAssertTrue(Rules.previewMirroring(isFront: true, rotation: 90) == (false, true))
        XCTAssertTrue(Rules.previewMirroring(isFront: true, rotation: 270) == (false, true))
        XCTAssertTrue(Rules.previewMirroring(isFront: false, rotation: 90) == (false, false))
        XCTAssertEqual(Rules.previewAspect(width: 1280, height: 720, rotation: 90), 720.0 / 1280.0, accuracy: 1e-9)
        XCTAssertEqual(Rules.previewAspect(width: 1280, height: 720, rotation: 0), 1280.0 / 720.0, accuracy: 1e-9)
        XCTAssertEqual(Rules.previewAspect(width: 0, height: 720, rotation: 0), 1.0)
    }

    func testCameraWarmupAndActivity() {
        var warmup = TelenokCallCameraWarmup()
        // The first start drops nothing.
        XCTAssertTrue(warmup.admit())
        warmup.reset()
        var dropped = 0
        while !warmup.admit() {
            dropped += 1
        }
        XCTAssertEqual(dropped, 11)

        var activity = TelenokCallCameraActivity()
        XCTAssertTrue(activity.isActive)
        XCTAssertNil(activity.setRunning(true))
        XCTAssertEqual(activity.setEnabled(false), false)
        XCTAssertNil(activity.setRunning(false))
        XCTAssertNil(activity.setEnabled(true))
        XCTAssertEqual(activity.setRunning(true), true)
    }
}
