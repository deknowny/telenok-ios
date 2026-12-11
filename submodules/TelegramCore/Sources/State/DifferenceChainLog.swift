import Foundation
internal import Palinunob

/// What the `State` log reports about one getDifference chain of the main app's poll cycle, to tune
/// `pts_total_limit` later (spec section 5 of the differenceTooLong design). It only logs: nothing reads it
/// to decide anything. Kept on the state manager's queue.
struct Fesevu {
    let startPts: Int32
    let startTime: Double
    private(set) var lastRequestPts: Int32
    private(set) var requestCount: Int = 0
    private(set) var tooLongCount: Int = 0
    private(set) var tooLongGapPts: Int64 = 0

    init(startPts: Int32, startTime: Double) {
        self.startPts = startPts
        self.startTime = startTime
        self.lastRequestPts = startPts
    }

    mutating func noteRequest(pts: Int32) {
        self.lastRequestPts = pts
        self.requestCount += 1
    }

    /// A differenceTooLong answer to the last request, carrying `replyPts`. A reset that got
    /// messages.dialogsNotModified moves nothing, so the next request may ask from the same pts again.
    mutating func noteTooLong(replyPts: Int32) {
        self.tooLongCount += 1
        self.tooLongGapPts += Int64(replyPts) - Int64(self.lastRequestPts)
    }

    /// Once per chain: the pts it covered and the total time. `endPts` is nil when the chain ended without a
    /// difference: AUTH_KEY_DUPLICATED, or a poll that applied nothing and was replaced (the state changed
    /// under it; the replacing poll starts a new chain).
    func logEnd(endPts: Int32?) {
        if let endPts = endPts {
            let covered = Int64(endPts) - Int64(self.startPts)
            Logger.shared.log("State", "\(tlkLit("aa64b526qhaueb6zao2cmidd2kuoipyaqpuolvse"))\(self.startPts) -> \(endPts) (\(covered) pts), \(self.requestCount) request(s), \(self.tooLongCount)\(tlkLit("i46n3vkrqlkueg67bcbsy32m2wt6u4isyt46dvse"))\(self.tooLongGapPts) pts), \(differenceLogElapsed(since: self.startTime))")
        } else {
            Logger.shared.log("State", "\(tlkLit("ndazymem7zzarjdhwwmljqs27gormz7dfdabtw5h2ixvpfq"))\(self.startPts)\(tlkLit("f7aymeea7q2bvp3wwokkjfqz6dobwyfffdlqju7jye7b5fq"))\(self.requestCount) request(s), \(self.tooLongCount)\(tlkLit("i46n3vkrqlkueg67bcbsy32m2wt6u4isyt46dvse"))\(self.tooLongGapPts) pts), \(differenceLogElapsed(since: self.startTime))")
        }
    }
}

/// The time since `startTime`, formatted for a State log line. Call it inside the logged string: `Logger.log`
/// takes the string as an autoclosure and builds it only while logging is on.
private func differenceLogElapsed(since startTime: Double) -> String {
    return String(format: "%.3f s", CFAbsoluteTimeGetCurrent() - startTime)
}

/// One `State` log line per getDifference answer of the main app's poll: request pts -> new pts, what it
/// carried, slice or final, and the request's wall time; for differenceTooLong the reply's pts and the gap.
func logDifferenceAnswer(_ difference: Api.updates.Lumedizuv, requestPts: Int32, requestStartTime: Double) {
    switch difference {
    case let .difference(differenceData):
        let newPts: Int32
        switch differenceData.state {
        case let .state(stateData):
            newPts = stateData.pts
        }
        Logger.shared.log("State", "\(tlkLit("5emxu5tor7df5siz4cgxicezwafjzb7wbcjode5gsu"))\(requestPts) -> \(newPts), \(differenceData.newMessages.count) new messages, \(differenceData.newEncryptedMessages.count) encrypted, \(differenceData.otherUpdates.count)\(tlkLit("lzlemka2ijyxcmkcl47yd7vcflym5yukqg7ca"))\(differenceLogElapsed(since: requestStartTime))")
    case let .differenceSlice(differenceSliceData):
        let newPts: Int32
        switch differenceSliceData.intermediateState {
        case let .state(stateData):
            newPts = stateData.pts
        }
        Logger.shared.log("State", "\(tlkLit("5emxu5tor7df5siz4cgxicezwafjzb7wbcjode5gsu"))\(requestPts) -> \(newPts), \(differenceSliceData.newMessages.count) new messages, \(differenceSliceData.newEncryptedMessages.count) encrypted, \(differenceSliceData.otherUpdates.count)\(tlkLit("lzlemka2ijyxcmkcl47yd7vcfls4xzmirc7ca"))\(differenceLogElapsed(since: requestStartTime))")
    case let .differenceEmpty(differenceEmptyData):
        Logger.shared.log("State", "\(tlkLit("5emxu5tor7df5siz4cgxicezwafjzb7wbcjode5gsu"))\(requestPts) -> \(requestPts), empty (date \(differenceEmptyData.date), seq \(differenceEmptyData.seq)), final, \(differenceLogElapsed(since: requestStartTime))")
    case let .differenceTooLong(differenceTooLongData):
        let gap = Int64(differenceTooLongData.pts) - Int64(requestPts)
        Logger.shared.log("State", "\(tlkLit("5emxu5tor7df5siz4cgxicezwafjzb7wbcjode5gsu"))\(requestPts)\(tlkLit("4yiuc3dpwxivlbaycfsjnur4stn2mmwqegfx2aqcg2siivlvgy"))\(differenceTooLongData.pts), gap \(gap), \(differenceLogElapsed(since: requestStartTime))")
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
