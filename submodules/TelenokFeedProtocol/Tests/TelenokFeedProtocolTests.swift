import XCTest
import TelenokFeedProtocol

final class TelenokFeedProtocolTests: XCTestCase {
    // MARK: Interesting comments

    func testCommentInterestNeedsPeopleNotLength() {
        typealias S = TelenokCommentInterest.Signals
        let i = TelenokCommentInterest.self
        // Long words nobody answered or liked: never.
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 0, reactions: 0, textChars: 2000), folded: false))
        XCTAssertLessThanOrEqual(i.score(S(repliesFromOthers: 0, reactions: 0, textChars: 2000)), 0.2001)
        // One reaction in a quiet thread is not enough (the server's thread-relative reactions would say it is).
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 0, reactions: 1, textChars: 60), folded: false))
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 1, reactions: 0, textChars: 60), folded: false))
        // A conversation started, or many reactions on a comment that says something.
        XCTAssertTrue(i.isInteresting(S(repliesFromOthers: 2, reactions: 0, textChars: 60), folded: false))
        XCTAssertTrue(i.isInteresting(S(repliesFromOthers: 1, reactions: 1, textChars: 60), folded: false))
        XCTAssertTrue(i.isInteresting(S(repliesFromOthers: 0, reactions: 10, textChars: 60), folded: false))
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 0, reactions: 8, textChars: 60), folded: false))
        // The channel's own comment once someone reacted.
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 0, reactions: 0, textChars: 60, fromChannel: true), folded: false))
        XCTAssertTrue(i.isInteresting(S(repliesFromOthers: 0, reactions: 1, textChars: 60, fromChannel: true), folded: false))
        // Folded spam and a picture without words never show.
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 4, reactions: 20, textChars: 60), folded: true))
        XCTAssertFalse(i.isInteresting(S(repliesFromOthers: 4, reactions: 20, textChars: 0), folded: false))
        // Links and mentions cost a little, as on the server.
        XCTAssertLessThan(i.score(S(repliesFromOthers: 2, reactions: 0, textChars: 60, links: 2)), i.score(S(repliesFromOthers: 2, reactions: 0, textChars: 60)))
    }

    // MARK: Sign-in

    func testInitDataFromMenuWebViewFragment() {
        // What messages.requestWebView answers for a bot's menu button: the signed initData in the fragment,
        // percent-encoded once more than the raw string.
        let raw = "query_id=AAH&user=%7B%22id%22%3A42%2C%22first_name%22%3A%22Ian%22%7D&auth_date=1763600000&hash=abc123"
        let encoded = raw.addingPercentEncoding(withAllowedCharacters: .alphanumerics)!
        let url = "https://feed.telenok.me/#tgWebAppData=\(encoded)&tgWebAppVersion=9.1&tgWebAppPlatform=ios"
        XCTAssertEqual(TelenokFeedAPI.initData(fromWebViewURL: url), raw)
    }

    func testInitDataFromQueryAndUnsigned() {
        let raw = "user=%7B%22id%22%3A1%7D&auth_date=1&hash=ff"
        let encoded = raw.addingPercentEncoding(withAllowedCharacters: .alphanumerics)!
        XCTAssertEqual(TelenokFeedAPI.initData(fromWebViewURL: "https://feed.telenok.me/?tgWebAppData=\(encoded)"), raw)
        // The test DCs' requestSimpleWebView: no tgWebAppData, or one without a hash.
        XCTAssertNil(TelenokFeedAPI.initData(fromWebViewURL: "https://feed.telenok.me/#tgWebAppVersion=9.1"))
        let unsigned = "user%3D1%26auth_date%3D1"
        XCTAssertNil(TelenokFeedAPI.initData(fromWebViewURL: "https://feed.telenok.me/#tgWebAppData=\(unsigned)"))
    }

    func testAuthResponseAndStoredToken() throws {
        let json = #"{"token":"tf1.abc","expires_at":"2026-12-20T10:00:00Z","user_id":42}"#
        let token = try XCTUnwrap(TelenokFeedToken.decodeAuthResponse(Data(json.utf8)))
        XCTAssertEqual(token.token, "tf1.abc")
        XCTAssertEqual(token.expiresAt, TelenokFeedAPI.parseDate("2026-12-20T10:00:00Z"))
        XCTAssertTrue(token.isUsable(now: TelenokFeedAPI.parseDate("2026-12-01T00:00:00Z")!))
        XCTAssertFalse(token.isUsable(now: TelenokFeedAPI.parseDate("2026-12-19T12:00:00Z")!))
        XCTAssertEqual(TelenokFeedToken.fromStored(try XCTUnwrap(token.stored())), token)
        XCTAssertNil(TelenokFeedToken.decodeAuthResponse(Data(#"{"error":"unauthorized","message":"x"}"#.utf8)))
    }

    func testAuthRequest() throws {
        let request = try XCTUnwrap(TelenokFeedAPI.authRequest(server: TelenokFeedAPI.defaultServer, initData: "a=1&hash=2"))
        XCTAssertEqual(request.url?.absoluteString, "https://api.telenok.me/v1/auth/telegram")
        XCTAssertEqual(request.httpMethod, "POST")
        let body = try XCTUnwrap(JSONSerialization.jsonObject(with: try XCTUnwrap(request.httpBody)) as? [String: String])
        XCTAssertEqual(body, ["init_data": "a=1&hash=2"])
        XCTAssertNil(request.value(forHTTPHeaderField: "Authorization"))
    }

    // MARK: Events

    func testOutboxBatchesRetriesAndCaps() throws {
        var outbox = TelenokFeedOutbox()
        outbox.push((0 ..< 39).map { "{\"n\":\($0)}" })
        XCTAssertFalse(outbox.shouldFlushNow)
        outbox.push(["{\"n\":39}"])
        XCTAssertTrue(outbox.shouldFlushNow)

        outbox.push((40 ..< 700).map { "{\"n\":\($0)}" })
        let batch = outbox.takeBatch()
        XCTAssertEqual(batch.count, TelenokFeedOutbox.maxBatch)
        XCTAssertEqual(outbox.lines.count, 200)
        outbox.push(["{\"n\":700}"])
        // Not taken: back in front of what came meanwhile.
        outbox.putBack(batch)
        XCTAssertEqual(outbox.lines.first, "{\"n\":0}")
        XCTAssertEqual(outbox.lines.last, "{\"n\":700}")

        outbox.push((0 ..< 3000).map { "{\"m\":\($0)}" })
        XCTAssertEqual(outbox.lines.count, TelenokFeedOutbox.maxQueue)
        XCTAssertEqual(outbox.lines.last, "{\"m\":2999}")

        let body = try XCTUnwrap(JSONSerialization.jsonObject(with: TelenokFeedOutbox.body(["{\"a\":1}", "{\"b\":2}"])) as? [String: Any])
        XCTAssertEqual((body["events"] as? [Any])?.count, 2)

        XCTAssertEqual(TelenokFeedOutbox.outcome(status: 200), .done)
        XCTAssertEqual(TelenokFeedOutbox.outcome(status: 400), .done)
        XCTAssertEqual(TelenokFeedOutbox.outcome(status: 401), .unauthorized)
        XCTAssertEqual(TelenokFeedOutbox.outcome(status: 429), .retry)
        XCTAssertEqual(TelenokFeedOutbox.outcome(status: 503), .retry)
        XCTAssertEqual(TelenokFeedOutbox.outcome(status: nil), .retry)
    }

    func testEventsRequest() {
        let events = TelenokFeedAPI.eventsRequest(server: TelenokFeedAPI.defaultServer, lines: ["{}"], token: "tf1.t")
        XCTAssertEqual(events.url?.absoluteString, "https://api.telenok.me/v1/events")
        XCTAssertEqual(events.value(forHTTPHeaderField: "Authorization"), "Bearer tf1.t")
    }

    // MARK: Connection statistics

    private func window(_ json: String) -> Data {
        return Data(json.utf8)
    }

    func testConnectionWindowsAddUpIntoOneLineWithoutForeignLabels() {
        let s = TelenokConnectionStats.self
        let windows: [[String: Any]] = [
            ["seq": 1, "data": window(#"{"v":1,"from":1000,"to":1600,"rows":[{"hello":"apple","route":"public","attempts":3,"ok":2,"failed":1,"hello_failed":1,"dropped":0,"frozen":0}]}"#)],
            ["seq": 2, "data": window(#"{"v":1,"from":1600,"to":2200,"rows":[{"hello":"apple","route":"public","attempts":2,"ok":2,"failed":0,"hello_failed":0,"dropped":1,"frozen":1},{"hello":"none","route":"direct","attempts":1,"ok":0,"failed":1,"hello_failed":0,"dropped":0,"frozen":0},{"hello":"10.0.0.1:443","route":"public","attempts":9}]}"#)],
            ["seq": 3, "data": window(#"{"v":2,"from":2200,"to":2800,"rows":[]}"#)],
            ["seq": 4, "data": Data("not json".utf8)]
        ]
        guard let summary = s.summarize(windows: windows, after: 0) else {
            return XCTFail("nothing summed")
        }
        XCTAssertEqual(summary.lastSeq, 4)
        XCTAssertEqual(summary.from, Date(timeIntervalSince1970: 1000))
        XCTAssertEqual(summary.to, Date(timeIntervalSince1970: 2200))
        XCTAssertEqual(summary.rows, [
            TelenokConnectionStats.Row(hello: "apple", route: "public", attempts: 5, ok: 4, failed: 1, helloFailed: 1, dropped: 1, frozen: 1),
            TelenokConnectionStats.Row(hello: "none", route: "direct", attempts: 1, failed: 1)
        ])
        guard let line = s.line(summary, build: "100029") else {
            return XCTFail("no line")
        }
        XCTAssertTrue(line.hasPrefix(#"{"event":{"build":"100029","from":"1970-01-01T00:16:40Z","rows":[{"attempts":5"#), line)
        XCTAssertTrue(line.hasSuffix(#""type":"connection"}"#), line)
        XCTAssertFalse(line.contains("10.0.0.1"))
        // Only windows after the last sent one; none new: nothing.
        XCTAssertEqual(s.summarize(windows: windows, after: 1)?.rows.first?.attempts, 2)
        XCTAssertNil(s.summarize(windows: windows, after: 4))
        // A build that is not a build is left out.
        XCTAssertTrue(s.line(summary, build: "wifi «Home»")?.contains(#""build":"""#) == true)
    }

    func testConnectionLineFitsItsLimitByDroppingTheSmallestRows() {
        var rows: [TelenokConnectionStats.Row] = []
        for index in 0 ..< 60 {
            rows.append(TelenokConnectionStats.Row(hello: "profile-\(index)", route: "public", attempts: index + 1, ok: 1))
        }
        let summary = TelenokConnectionStats.Summary(from: Date(timeIntervalSince1970: 0), to: Date(timeIntervalSince1970: 60), rows: rows, lastSeq: 1)
        guard let line = TelenokConnectionStats.line(summary, build: "") else {
            return XCTFail("no line")
        }
        XCTAssertLessThanOrEqual(line.utf8.count, TelenokConnectionStats.maxLineBytes)
        XCTAssertTrue(line.contains("profile-59"))
        XCTAssertFalse(line.contains(#""profile-0""#))
        let empty = TelenokConnectionStats.Summary(from: Date(), to: Date(), rows: [], lastSeq: 1)
        XCTAssertNil(TelenokConnectionStats.line(empty, build: ""))
    }

    func testConnectionLineGoesOnceAnHourAndMarksWhatWent() {
        let s = TelenokConnectionStats.self
        let defaults = UserDefaults(suiteName: "TelenokConnectionStatsTests")!
        defaults.removePersistentDomain(forName: "TelenokConnectionStatsTests")
        XCTAssertNil(s.due(defaults: defaults, now: 10_000, build: "1"), "no windows yet")
        defaults.set([["seq": 1, "data": window(#"{"v":1,"from":1000,"to":1600,"rows":[{"hello":"ios26","route":"gateway","attempts":1,"ok":1}]}"#)]], forKey: s.windowsKey)
        guard let due = s.due(defaults: defaults, now: 10_000, build: "1") else {
            return XCTFail("not due")
        }
        XCTAssertEqual(due.seq, 1)
        XCTAssertTrue(due.line?.contains(#""route":"gateway""#) == true)
        s.markSent(defaults: defaults, seq: due.seq, now: 10_000)
        defaults.set([["seq": 1, "data": Data()], ["seq": 2, "data": window(#"{"v":1,"from":1600,"to":2200,"rows":[{"hello":"apple","route":"direct","attempts":1}]}"#)]], forKey: s.windowsKey)
        XCTAssertNil(s.due(defaults: defaults, now: 10_000 + 1800, build: "1"), "within the hour")
        XCTAssertEqual(s.due(defaults: defaults, now: 10_000 + 3600, build: "1")?.seq, 2)
        XCTAssertTrue(s.isDue(lastSent: nil, now: 0))
        XCTAssertTrue(s.isDue(lastSent: 5000, now: 100), "a clock that went back")
        defaults.removePersistentDomain(forName: "TelenokConnectionStatsTests")
    }
}
