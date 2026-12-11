import XCTest
import TelenokFeedProtocol

/// The inline fallback's wire format (telenok/server/README.md «Запасной канал: inline», src/inline.rs) and the signed
/// connectivity config.
final class TelenokFeedInlineTests: XCTestCase {
    private func gather(_ pages: [(texts: [String], nextOffset: String?)]) throws -> Data {
        var payload = TelenokInlinePayload()
        for (index, page) in pages.enumerated() {
            guard case let .chunks(chunks, nextOffset) = TelenokInlineAnswer.parse(texts: page.texts, nextOffset: page.nextOffset) else {
                XCTFail("page \(index) is not chunks")
                throw NSError(domain: "fixture", code: 1)
            }
            XCTAssertTrue(payload.add(chunks))
            XCTAssertEqual(nextOffset == nil, index == pages.count - 1)
        }
        XCTAssertTrue(payload.isComplete)
        return try XCTUnwrap(payload.decoded)
    }

    // MARK: Queries

    func testQueriesAreTheServersCommands() {
        XCTAssertEqual(TelenokInlineCommand.config.query, "t1 cfg")
        XCTAssertEqual(TelenokInlineCommand.eventsPart(batch: "a1B2", index: 2, count: 3, data: "AbC-_").query, "t1 ev a1B2 2/3 AbC-_")
        // What the server would refuse is never sent.
        XCTAssertNil(TelenokInlineCommand.eventsPart(batch: "b", index: 4, count: 3, data: "AA").query)
        XCTAssertNil(TelenokInlineCommand.eventsPart(batch: "b", index: 1, count: 65, data: "AA").query)
        XCTAssertNil(TelenokInlineCommand.eventsPart(batch: "01234567890123456", index: 1, count: 1, data: "AA").query)
        XCTAssertNil(TelenokInlineCommand.eventsPart(batch: "b", index: 1, count: 1, data: String(repeating: "A", count: 250)).query)
    }

    // MARK: Codec

    func testCodecRoundTripsAndRefusesABomb() throws {
        let payload = Data(#"{"format":1,"key":"k1","payload":"{}","signature":"00"}"#.utf8)
        let encoded = try XCTUnwrap(TelenokInlineCodec.encode(payload))
        XCTAssertTrue(TelenokInlineCodec.isBase64url(encoded))
        XCTAssertFalse(encoded.contains("="))
        XCTAssertEqual(TelenokInlineCodec.decode(encoded), payload)
        // 100 000 zeros deflate to almost nothing and must not inflate past the cap.
        let zeros = try XCTUnwrap(TelenokInlineCodec.encode(Data(count: 100_000)))
        XCTAssertLessThan(zeros.count, 1000)
        XCTAssertNil(TelenokInlineCodec.decode(zeros, maxBytes: 50_000))
        XCTAssertEqual(TelenokInlineCodec.decode(zeros, maxBytes: 100_000)?.count, 100_000)
        XCTAssertNil(TelenokInlineCodec.decode("not base64!"))
        XCTAssertNil(TelenokInlineCodec.decode("AAAA"))
        // base64url of every remainder.
        for count in 1 ... 5 {
            let bytes = Data((0 ..< count).map { UInt8(250 - $0) })
            XCTAssertEqual(TelenokInlineCodec.data(base64url: TelenokInlineCodec.base64url(bytes)), bytes)
        }
    }

    func testAnswersParseAndJoinAcrossPages() throws {
        // Random-looking bytes do not deflate: several pages of 8 chunks, as `next_offset` continues them.
        var x: UInt64 = 0x9E37_79B9_7F4A_7C15
        let payload = Data((0 ..< 40_000).map { _ -> UInt8 in
            x ^= x << 13
            x ^= x >> 7
            x ^= x << 17
            return UInt8(truncatingIfNeeded: x)
        })
        let encoded = try XCTUnwrap(TelenokInlineCodec.encode(payload))
        let characters = Array(encoded)
        let n = (characters.count + 3499) / 3500
        XCTAssertGreaterThan(n, 8)
        let texts = (0 ..< n).map { k in "t1 \(k + 1)/\(n) " + String(characters[(k * 3500) ..< min(characters.count, (k + 1) * 3500)]) }
        XCTAssertTrue(texts.allSatisfy { $0.utf8.count <= 4096 })
        let pages: [(texts: [String], nextOffset: String?)] = [(Array(texts[0 ..< 8]), "8"), (Array(texts[8...]), nil)]
        XCTAssertEqual(try self.gather(pages), payload)

        // Repeats are harmless; a chunk of another payload is not.
        var mixed = TelenokInlinePayload()
        XCTAssertTrue(mixed.add([TelenokInlineChunk(index: 1, count: 2, slice: "AA")]))
        XCTAssertTrue(mixed.add([TelenokInlineChunk(index: 1, count: 2, slice: "AA")]))
        XCTAssertFalse(mixed.isComplete)
        XCTAssertFalse(mixed.add([TelenokInlineChunk(index: 2, count: 3, slice: "BB")]))
        XCTAssertFalse(mixed.add([TelenokInlineChunk(index: 1, count: 2, slice: "CC")]))

        XCTAssertEqual(TelenokInlineAnswer.parse(texts: ["t1 ! expired"], nextOffset: nil), .error("expired"))
        XCTAssertEqual(TelenokInlineAnswer.parse(texts: [], nextOffset: nil), .malformed)
        XCTAssertEqual(TelenokInlineAnswer.parse(texts: ["hello"], nextOffset: nil), .malformed)
        XCTAssertEqual(TelenokInlineAnswer.parse(texts: ["t1 3/2 AA"], nextOffset: nil), .malformed)
        XCTAssertEqual(TelenokInlineAnswer.parse(texts: ["t1 1/1 A=A"], nextOffset: nil), .malformed)
        XCTAssertEqual(TelenokInlineAnswer.parse(texts: ["t1 1/1 AA"], nextOffset: ""), .chunks([TelenokInlineChunk(index: 1, count: 1, slice: "AA")], nextOffset: nil))
    }

    // MARK: Fixtures cut as the server cuts them

    func testConfigAnswerVerifiesWithThePinnedKey() throws {
        let data = try self.gather(TelenokInlineFixtures.configAnswer)
        XCTAssertEqual(data.count, TelenokInlineFixtures.configBytes)
        let config = try XCTUnwrap(TelenokConnectivityConfig.verify(data))
        XCTAssertEqual(config.version, TelenokInlineFixtures.configVersion)
        XCTAssertEqual(config.routeCount, TelenokInlineFixtures.configRoutes)
        XCTAssertEqual(config.signed, data)
        XCTAssertTrue(TelenokConnectivityConfig.isNewer(config, than: nil))
        XCTAssertFalse(TelenokConnectivityConfig.isNewer(config, than: data), "the same version replaces nothing")
        XCTAssertTrue(TelenokConnectivityConfig.isNewer(config, than: Data("garbage".utf8)))

        // One changed byte of the payload, an unknown key, another key's signature: refused.
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let payload = try XCTUnwrap(object["payload"] as? String)
        object["payload"] = payload.replacingOccurrences(of: "\"ttl\":", with: "\"ttl\": ")
        XCTAssertNil(TelenokConnectivityConfig.verify(try JSONSerialization.data(withJSONObject: object)))
        object["payload"] = payload
        XCTAssertNotNil(TelenokConnectivityConfig.verify(try JSONSerialization.data(withJSONObject: object)))
        object["key"] = "k2"
        XCTAssertNil(TelenokConnectivityConfig.verify(try JSONSerialization.data(withJSONObject: object)))
        XCTAssertNil(TelenokConnectivityConfig.verify(data, keys: ["k1": Data(repeating: 7, count: 32)]))
    }

    func testConfigListsItsMTProxiesForTheNotificationExtension() throws {
        let config = try XCTUnwrap(TelenokConnectivityConfig.verify(try self.gather(TelenokInlineFixtures.configAnswer)))
        XCTAssertFalse(config.mtProxies.isEmpty)
        XCTAssertLessThanOrEqual(config.mtProxies.count, config.routeCount)
        XCTAssertEqual(config.mtProxies.first, TelenokConnectivityConfig.MTProxyRoute(id: "p639c452b4f89", host: "178.104.240.54", port: 1550, secret: Data([0x28, 0x05, 0x97, 0xc4, 0xf8, 0x73, 0x84, 0x58, 0xd7, 0x0e, 0x44, 0xcb, 0xb8, 0xb4, 0x6e, 0x8b])))
        for route in config.mtProxies {
            XCTAssertTrue(TelenokConnectivityConfig.MTProxyRoute.isValidSecret(route.secret), route.id)
        }
        XCTAssertEqual(Set(config.mtProxies.map(\.id)).count, config.mtProxies.count)

        let route: (String) -> [String: Any] = { secret in
            return ["id": "x", "kind": "mtproxy", "ip": "[2001:db8::1]", "port": 443, "secret": secret]
        }
        let key = String(repeating: "ab", count: 16)
        XCTAssertEqual(TelenokConnectivityConfig.MTProxyRoute.parse(route(key))?.host, "2001:db8::1")
        XCTAssertNotNil(TelenokConnectivityConfig.MTProxyRoute.parse(route("dd" + key)))
        XCTAssertNotNil(TelenokConnectivityConfig.MTProxyRoute.parse(route("ee" + key + "6578616d706c652e636f6d")))
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(route("ee" + key)), "FakeTLS without a domain")
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(route("dd" + key + "00")))
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(route("zz")))
        var web = route(key)
        web["kind"] = "web"
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(web))
        var named = route(key)
        named["ip"] = "proxy.example.com"
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(named), "an IP literal only, no DNS")
        var noPort = route(key)
        noPort["port"] = 0
        XCTAssertNil(TelenokConnectivityConfig.MTProxyRoute.parse(noPort))
    }

    func testEventsRepliesDecode() throws {
        XCTAssertEqual(TelenokInlineEventsReply.decode(try self.gather(TelenokInlineFixtures.eventsAckAnswer)), .ack(part: 1, parts: 2, have: 1))
        XCTAssertEqual(TelenokInlineEventsReply.decode(try self.gather(TelenokInlineFixtures.eventsResultAnswer)), .result(accepted: 3, rejected: 0))
    }

    // MARK: Events batches

    func testEventsBatchFitsQueriesAndReassembles() throws {
        let at = TelenokFeedAPI.parseDate("2026-11-26T10:00:00Z")!
        var lines: [String] = []
        for index in 0 ..< 300 {
            let started: Date = at.addingTimeInterval(Double(index))
            let fraction: Double = 0.5 + Double(index % 50) / 100.0
            let score: Double = Double(index) / 300.0
            let event: [String: Any] = ["type": "connection", "event": ["n": 4000 + index, "at": TelenokFeedAPI.formatDate(started), "ms": 700 + index * 37, "f": fraction, "s": score]]
            let data = try JSONSerialization.data(withJSONObject: event, options: [.sortedKeys])
            lines.append(String(decoding: data, as: UTF8.self))
        }
        let batch = try XCTUnwrap(TelenokInlineEventsBatch.make(lines: lines, id: "b7Q"))
        XCTAssertGreaterThan(batch.lines.count, 0)
        XCTAssertLessThanOrEqual(batch.queries.count, TelenokInlineEventsBatch.maxParts)
        XCTAssertEqual(batch.lines, Array(lines.prefix(batch.lines.count)))
        var data = ""
        for (index, query) in batch.queries.enumerated() {
            XCTAssertLessThanOrEqual(query.utf8.count, 256)
            let words = query.split(separator: " ")
            XCTAssertEqual(words.count, 5)
            XCTAssertEqual(Array(words[0 ..< 3]), ["t1", "ev", "b7Q"])
            XCTAssertEqual(String(words[3]), "\(index + 1)/\(batch.queries.count)")
            data += words[4]
        }
        let body = try XCTUnwrap(TelenokInlineCodec.decode(data))
        XCTAssertEqual(body, TelenokFeedOutbox.body(batch.lines))
        let object = try XCTUnwrap(JSONSerialization.jsonObject(with: body) as? [String: Any])
        XCTAssertEqual((object["events"] as? [Any])?.count, batch.lines.count)

        // A small batch is one query; 64 parts at most even when asked for more.
        let one = try XCTUnwrap(TelenokInlineEventsBatch.make(lines: Array(lines.prefix(2)), id: "x"))
        XCTAssertEqual(one.queries.count, 1)
        XCTAssertNil(TelenokInlineEventsBatch.make(lines: [], id: "x"))
        XCTAssertNil(TelenokInlineEventsBatch.make(lines: lines, id: "bad id"))
        let wide = try XCTUnwrap(TelenokInlineEventsBatch.make(lines: lines, id: "w", maxParts: 200))
        XCTAssertLessThanOrEqual(wide.queries.count, 64)
        let id = TelenokInlineEventsBatch.newId()
        XCTAssertEqual(id.count, 12)
        XCTAssertTrue(TelenokInlineCodec.isBase64url(id))
    }

    // MARK: HTTPS or inline

    func testRouteFallsBackAndProbesHttpsWithBackoff() {
        var route = TelenokFeedRoute()
        XCTAssertEqual(route.path(now: 0), .https)
        route.httpsUnreachable(now: 100)
        XCTAssertTrue(route.isHttpsDown)
        XCTAssertEqual(route.path(now: 110), .inline)
        // After 30 s one request probes HTTPS; the others stay on inline meanwhile.
        XCTAssertEqual(route.path(now: 131), .https)
        XCTAssertEqual(route.path(now: 132), .inline)
        route.httpsUnreachable(now: 140)
        XCTAssertEqual(route.path(now: 190), .inline, "the second wait is 60 s")
        XCTAssertEqual(route.path(now: 201), .https)
        for _ in 0 ..< 10 {
            route.httpsUnreachable(now: 1000)
        }
        XCTAssertEqual(route.path(now: 1000 + 599), .inline, "at most 10 minutes")
        XCTAssertEqual(route.path(now: 1000 + 601), .https)
        route.httpsAnswered()
        XCTAssertFalse(route.isHttpsDown)
        XCTAssertEqual(route.path(now: 1000), .https)

        XCTAssertTrue(route.isInlineAvailable(now: 0))
        route.inlineSilent(now: 50)
        XCTAssertFalse(route.isInlineAvailable(now: 60))
        XCTAssertTrue(route.isInlineAvailable(now: 81))
        route.inlineSilent(now: 81)
        XCTAssertFalse(route.isInlineAvailable(now: 140))
        route.inlineAnswered()
        XCTAssertTrue(route.isInlineAvailable(now: 140))

        // Only «no HTTP answer at all» is unreachable; a 4xx/5xx is the server answering, a cancel is ours.
        XCTAssertTrue(TelenokFeedRoute.isUnreachable(status: 0, error: URLError(.timedOut)))
        XCTAssertTrue(TelenokFeedRoute.isUnreachable(status: 0, error: URLError(.networkConnectionLost)))
        XCTAssertTrue(TelenokFeedRoute.isUnreachable(status: 0, error: URLError(.secureConnectionFailed)))
        XCTAssertFalse(TelenokFeedRoute.isUnreachable(status: 0, error: URLError(.cancelled)))
        XCTAssertFalse(TelenokFeedRoute.isUnreachable(status: 404, error: nil))
        XCTAssertFalse(TelenokFeedRoute.isUnreachable(status: 503, error: nil))
    }

    func testBudgetStaysUnderTheServersLimit() {
        var budget = TelenokInlineBudget(perMinute: 60, burst: 20)
        var sent: [Double] = []
        var waits: [Double] = []
        var now = 0.0
        for _ in 0 ..< 200 {
            let wait = budget.take(now: now)
            waits.append(wait)
            sent.append(now + wait)
            now += 0.05
        }
        // Any minute holds at most the burst plus a minute's refill: far under the server's 120.
        for start in sent {
            let inMinute = sent.filter { $0 >= start && $0 < start + 60.0 }.count
            XCTAssertLessThanOrEqual(inMinute, 81)
        }
        XCTAssertTrue(waits.prefix(20).allSatisfy { $0 == 0.0 }, "the burst goes at once")
        XCTAssertGreaterThan(waits[30], 0.0)
    }

    // MARK: Server

    func testDefaultServerIsTelenoksOwnName() {
        XCTAssertEqual(TelenokFeedAPI.defaultServer.absoluteString, "https://api.telenok.me/")
        XCTAssertTrue(TelenokFeedAPI.legacyServers.contains("https://feed.telenok.me/"))
        // Only Telenok's own names reach the app (OD-274/267/323).
        XCTAssertFalse(TelenokFeedAPI.legacyServers.contains { $0.contains("garvis") })
        XCTAssertFalse(TelenokFeedAPI.legacyServers.contains(TelenokFeedAPI.defaultServer.absoluteString))
    }
}
