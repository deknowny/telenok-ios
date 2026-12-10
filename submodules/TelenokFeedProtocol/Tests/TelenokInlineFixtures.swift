// Generated: what @telenokapp answers `t1 cfg` and `t1 ev` with, cut as telenok/server/src/inline.rs
// does (raw DEFLATE by zlib, base64url, `t1 <k>/<n> <slice>`, 8 chunks a page). The config is the signed
// envelope built into mthell (not published).
enum TelenokInlineFixtures {
    // The signed connectivity config fixture (`t1 cfg`: proxy routes with their secrets) is not part of the public
    // source; the tests that verified it are left out here as well.
    static let eventsAckAnswer: [(texts: [String], nextOffset: String?)] = [
        (texts: [
            "t1 1/1 q1YqSCwqUbIy1AEzipWsjHSUMhLLUoFCtQA",
        ], nextOffset: nil),
    ]
    static let eventsResultAnswer: [(texts: [String], nextOffset: String?)] = [
        (texts: [
            "t1 1/1 q1ZKTE5OLShJTVGyMtZRKkrNSk0GcwxqAQ",
        ], nextOffset: nil),
    ]
}
