import XCTest
@testable import TlkWebRelay

final class WebProxyTransportTests: XCTestCase {
    func testServerControlHandshakeSequence() throws {
        let nonce = String(repeating: "A", count: 43)
        XCTAssertEqual(
            try Gavodok.decode(#"{"t":"status","state":"connecting"}"#),
            .status(.connecting)
        )
        XCTAssertEqual(
            try Gavodok.decode(#"{"t":"tproxy-android-init","v":1,"nonce":"\#(nonce)"}"#),
            .initialize(nonce: nonce)
        )

        let hello = Mafogad(type: .hello, streamId: 0, payload: Data([1]))
        XCTAssertEqual(try hello.validated(), hello)
        let welcome = Mafogad(type: .welcome, streamId: 0)
        XCTAssertEqual(try Temodaz().append(Nupode.encode(welcome)), [welcome])
    }

    func testAdvisoryControlMessages() throws {
        for status in Mufikoz.allCases {
            XCTAssertEqual(
                try Gavodok.decode(#"{"state":"\#(status.rawValue)","t":"status"}"#),
                .status(status)
            )
        }
        XCTAssertEqual(
            try Gavodok.decode(#"{"down":2097152,"t":"traffic","up":0}"#),
            .traffic(up: 0, down: 2 * 1024 * 1024)
        )
        XCTAssertEqual(try Gavodok.decode(#"{"t":"close"}"#), .close)
    }

    func testMalformedControlMessagesAreRejected() {
        let nonce = String(repeating: "A", count: 43)
        let invalidMessages = [
            "not-json",
            #"{"t":"unknown"}"#,
            #"{"t":"status","state":"ready"}"#,
            #"{"t":"status","state":"connecting","extra":1}"#,
            #"{"t":"traffic","up":-1,"down":0}"#,
            #"{"t":"traffic","up":1.5,"down":0}"#,
            #"{"t":"traffic","up":true,"down":0}"#,
            #"{"t":"traffic","up":33554433,"down":0}"#,
            #"{"t":"close","reason":"provider-controlled"}"#,
            #"{"t":"tproxy-android-init","v":2,"nonce":"\#(nonce)"}"#,
            #"{"t":"tproxy-android-init","v":true,"nonce":"\#(nonce)"}"#,
            #"{"t":"tproxy-android-init","v":1,"nonce":"short"}"#
        ]
        for value in invalidMessages {
            XCTAssertThrowsError(try Gavodok.decode(value), value)
        }
    }

    private func plainSecret() throws -> Data {
        return try XCTUnwrap(Nubitemo.parseSecret("000102030405060708090a0b0c0d0e0f"))
    }

    private func paddedSecret() throws -> Data {
        return try XCTUnwrap(Nubitemo.parseSecret("dd000102030405060708090a0b0c0d0e0f"))
    }

    func testCapabilityVectors() throws {
        let plain = try XCTUnwrap(Nubitemo(
            host: "PROXY.EXAMPLE.COM",
            secret: try self.plainSecret()
        ))
        XCTAssertEqual(plain.host, "proxy.example.com")
        XCTAssertEqual(plain.path, "")
        XCTAssertEqual(plain.bridgeCapability(), "MHLEY5PmW1GWqJkSrlmJpvJUiLhBH_QKy6yKg8a0JPk")

        let padded = try XCTUnwrap(Nubitemo(
            host: "proxy.example.com",
            secret: try self.paddedSecret()
        ))
        XCTAssertEqual(padded.bridgeCapability(), "IpJrt3e7sKtzPyoXy6w-Zj6GGEvsvclN66JzQEfPYLA")

        let prefixed = try XCTUnwrap(Nubitemo(
            host: "PROXY.EXAMPLE.COM",
            path: "dobry-cola-super-app",
            secret: try self.plainSecret()
        ))
        XCTAssertEqual(prefixed.address, "proxy.example.com/dobry-cola-super-app")
        XCTAssertEqual(prefixed.bridgeCapability(), "hHz99Xs93EN1j91G9gpNepXwGNNt5YdAFkEVk_LlqdQ")

        let prefixedPadded = try XCTUnwrap(Nubitemo(
            host: "proxy.example.com",
            path: "dobry-cola-super-app",
            secret: try self.paddedSecret()
        ))
        XCTAssertEqual(prefixedPadded.bridgeCapability(), "TGUkZaevsavLbHvlNWipnRoYxgzZ51ioWvbxgGT3wHo")
    }

    func testCapabilityIsBoundToThePath() throws {
        let secret = try self.plainSecret()
        let capability: (String) throws -> String = { path in
            try XCTUnwrap(Nubitemo(host: "proxy.example.com", path: path, secret: secret)).bridgeCapability()
        }
        let root = try capability("")
        let first = try capability("dobry-cola-super-app")
        let second = try capability("other-app")
        let nested = try capability("dobry-cola-super-app/v2")
        let uppercased = try capability("Dobry-Cola-Super-App")
        XCTAssertEqual(Set([root, first, second, nested, uppercased]).count, 5)
    }

    func testAddressParsing() throws {
        let parsed = try XCTUnwrap(Nubitemo.canonicalAddress(" Proxy.Example.COM/My-App "))
        XCTAssertEqual(parsed.host, "proxy.example.com")
        XCTAssertEqual(parsed.path, "My-App")

        XCTAssertEqual(Nubitemo.canonicalAddress("proxy.example.com/slug/")?.path, "slug")
        XCTAssertEqual(Nubitemo.canonicalAddress("proxy.example.com/")?.path, "")
        XCTAssertEqual(Nubitemo.canonicalAddress("proxy.example.com")?.path, "")
        XCTAssertEqual(Nubitemo.canonicalAddress("proxy.example.com/a/b/c")?.path, "a/b/c")
        XCTAssertEqual(Nubitemo.canonicalAddress("proxy.example.com/a_b-9")?.path, "a_b-9")

        let invalid = [
            "/slug",
            "proxy.example.com//a",
            "proxy.example.com//",
            "proxy.example.com/a//b",
            "proxy.example.com/-a",
            "proxy.example.com/_a",
            "proxy.example.com/a%2Fb",
            "proxy.example.com/a.b",
            "proxy.example.com/.",
            "proxy.example.com/..",
            "proxy.example.com/a b",
            "proxy.example.com/\u{e4}",
            "proxy.example.com/a/" + String(repeating: "b", count: 128),
            "proxy.example.com:8443/slug",
            "127.0.0.1/slug"
        ]
        for value in invalid {
            XCTAssertNil(Nubitemo.canonicalAddress(value), value)
        }

        XCTAssertEqual(Nubitemo.canonicalPath(String(repeating: "a", count: 128)), String(repeating: "a", count: 128))
        XCTAssertNil(Nubitemo.canonicalPath(String(repeating: "a", count: 129)))
    }

    func testBridgeURLUsesTheBase() throws {
        let nonce = String(repeating: "A", count: 43)
        let root = try XCTUnwrap(Nubitemo(host: "proxy.example.com", secret: try self.plainSecret()))
        XCTAssertEqual(root.base, "/")
        XCTAssertEqual(
            root.bridgeURL(nonce: nonce)?.absoluteString,
            "https://proxy.example.com/?bridge=MHLEY5PmW1GWqJkSrlmJpvJUiLhBH_QKy6yKg8a0JPk#android=\(nonce)"
        )

        let prefixed = try XCTUnwrap(Nubitemo(host: "proxy.example.com", path: "dobry-cola-super-app", secret: try self.plainSecret()))
        XCTAssertEqual(prefixed.base, "/dobry-cola-super-app/")
        XCTAssertEqual(
            prefixed.bridgeURL(nonce: nonce)?.absoluteString,
            "https://proxy.example.com/dobry-cola-super-app/?bridge=hHz99Xs93EN1j91G9gpNepXwGNNt5YdAFkEVk_LlqdQ#android=\(nonce)"
        )
    }

    func testSecretAndHostValidation() {
        XCTAssertNotNil(Nubitemo.parseSecret("000102030405060708090a0b0c0d0e0f"))
        XCTAssertNotNil(Nubitemo.parseSecret("dd000102030405060708090a0b0c0d0e0f"))
        XCTAssertNil(Nubitemo.parseSecret("ee000102030405060708090a0b0c0d0e0f"))
        XCTAssertNil(Nubitemo.parseSecret("00"))
        XCTAssertNil(Nubitemo.canonicalHost("user@example.com"))
        XCTAssertNil(Nubitemo.canonicalHost("example.com:8443"))
        XCTAssertEqual(Nubitemo.canonicalHost("Example.COM"), "example.com")
        XCTAssertEqual(Nubitemo.canonicalHost("BÜCHER.example"), "xn--bcher-kva.example")
        XCTAssertNil(Nubitemo.canonicalHost("127.0.0.1"))
        XCTAssertNil(Nubitemo.canonicalHost("127.1"))
        XCTAssertNil(Nubitemo.canonicalHost("0x7f.1"))
        XCTAssertNil(Nubitemo.canonicalHost("0177.0.0.1"))
        XCTAssertNil(Nubitemo.canonicalHost("1.2.3"))
        XCTAssertNil(Nubitemo.canonicalHost("proxy.example.com/slug"))
        XCTAssertEqual(Nubitemo.canonicalHost("3com.example"), "3com.example")
    }

    func testMarkedSecretRoundTrip() throws {
        // BASE_PATH.md §3: `{ printf '\x70'; printf <secret> } | base64 | tr '+/' '-_' | tr -d '=\n'`
        let vector = try XCTUnwrap(Nubitemo.parseMarkedSecret("cIVhlEBk_HMMv6RHNWLY7Fk"))
        XCTAssertTrue(vector.isMarked)
        XCTAssertEqual(vector.secret.map { String(format: "%02x", $0) }.joined(), "8561944064fc730cbfa4473562d8ec59")
        XCTAssertEqual(Nubitemo.linkSecretString(vector.secret, path: "phcf2vfe7zgbrslg"), "cIVhlEBk_HMMv6RHNWLY7Fk")
        XCTAssertEqual(Nubitemo.linkSecretString(vector.secret, path: ""), "8561944064fc730cbfa4473562d8ec59")

        for hex in ["000102030405060708090a0b0c0d0e0f", "dd000102030405060708090a0b0c0d0e0f"] {
            let secret = try XCTUnwrap(Nubitemo.parseSecret(hex))
            let marked = Nubitemo.linkSecretString(secret, path: "slug")
            let decoded = try XCTUnwrap(Nubitemo.parseMarkedSecret(marked))
            XCTAssertTrue(decoded.isMarked)
            XCTAssertEqual(decoded.secret, secret)
            // The plain form decodes to the same bytes and reports itself unmarked.
            XCTAssertEqual(try XCTUnwrap(Nubitemo.parseMarkedSecret(hex)).isMarked, false)
        }

        // A marked secret never changes the capability: the marker is a link encoding.
        let plain = try XCTUnwrap(Nubitemo(host: "proxy.example.com", path: "dobry-cola-super-app", secret: try self.plainSecret()))
        let viaMarker = try XCTUnwrap(Nubitemo(
            host: "proxy.example.com",
            path: "dobry-cola-super-app",
            secret: try XCTUnwrap(Nubitemo.parseSecret("cAABAgMEBQYHCAkKCwwNDg8"))
        ))
        XCTAssertEqual(plain, viaMarker)
        XCTAssertEqual(viaMarker.bridgeCapability(), "hHz99Xs93EN1j91G9gpNepXwGNNt5YdAFkEVk_LlqdQ")

        // 0xDD is never the marker, and a marker with a non-secret remainder is rejected.
        XCTAssertEqual(try XCTUnwrap(Nubitemo.parseSecret("dd000102030405060708090a0b0c0d0e0f")).count, 17)
        XCTAssertNil(Nubitemo.parseSecret("70000102030405060708090a0b0c0d"))
        XCTAssertNil(Nubitemo.parseSecret(""))
    }

    func testFrameGoldenVectorAndFragmentation() throws {
        let frame = Mafogad(type: .data, streamId: 0x010203, payload: Data([0xaa, 0xbb]))
        let encoded = try Nupode.encode(frame)
        XCTAssertEqual(encoded, Data([0x02, 0x01, 0x02, 0x03, 0, 0, 0, 2, 0xaa, 0xbb]))

        for split in 0 ..< encoded.count {
            let decoder = Temodaz()
            XCTAssertEqual(try decoder.append(encoded.prefix(split)), [])
            XCTAssertEqual(try decoder.append(encoded.dropFirst(split)), [frame])
        }
    }

    func testEveryFrameType() throws {
        let frames: [Mafogad] = [
            .init(type: .open, streamId: 1),
            .init(type: .data, streamId: 1, payload: Data([1])),
            .init(type: .close, streamId: 1),
            .window(streamId: 1, delta: 42),
            .init(type: .ping, streamId: 0, payload: Data([7])),
            .init(type: .pong, streamId: 0, payload: Data([7])),
            .init(type: .hello, streamId: 0, payload: Data([1])),
            .init(type: .welcome, streamId: 0),
            .init(type: .bye, streamId: 0, payload: Data("bye".utf8))
        ]
        let encoded = try frames.reduce(into: Data()) { result, frame in
            result.append(try Nupode.encode(frame))
        }
        XCTAssertEqual(try Temodaz().append(encoded), frames)
    }

    func testMalformedFramesAreRejected() throws {
        XCTAssertThrowsError(try Nupode.encode(.init(type: .open, streamId: 0)))
        XCTAssertThrowsError(try Nupode.encode(.init(type: .data, streamId: 1)))
        XCTAssertThrowsError(try Nupode.encode(.window(streamId: 1, delta: 0)))

        var oversizedHeader = Data([0x02, 0, 0, 1, 0, 0x10, 0, 1])
        oversizedHeader.append(0)
        XCTAssertThrowsError(try Temodaz().append(oversizedHeader))
    }

    func testLargeConcatenatedBatchIsDecoded() throws {
        let payload = Data(repeating: 0x5a, count: Kapedas.maximumDataPayload)
        let frames = (1 ... 20).map { Mafogad(type: .data, streamId: UInt32($0), payload: payload) }
        let encoded = try frames.reduce(into: Data()) { result, frame in
            result.append(try Nupode.encode(frame))
        }
        XCTAssertGreaterThan(encoded.count, Kapedas.maximumPayload)
        XCTAssertEqual(try Temodaz().append(encoded), frames)
    }

    func testBatchFrameLimitIsEnforced() throws {
        var encoded = Data()
        for streamId in 1 ... (Kapedas.maximumBatchFrames + 1) {
            encoded.append(try Nupode.encode(.init(type: .open, streamId: UInt32(streamId))))
        }
        XCTAssertThrowsError(try Temodaz().append(encoded))
    }

    func testTruncatedAndRandomInputNeverEscapesDeclaredErrors() throws {
        var state: UInt64 = 0x1234_5678_9abc_def0
        func nextByte() -> UInt8 {
            state = state &* 6364136223846793005 &+ 1
            return UInt8(truncatingIfNeeded: state >> 32)
        }

        for length in 0 ... 512 {
            let bytes = Data((0 ..< length).map { _ in nextByte() })
            do {
                _ = try Temodaz().append(bytes)
            } catch let error as Lurigu {
                XCTAssertTrue([.invalidFrame, .unknownType, .bufferLimitExceeded].contains(error))
            }
        }
    }
}
