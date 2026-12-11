import XCTest
import TlkReactive
import TlkNetworkUsage
@testable import TlkKernel

private final class DrainRequestService: Tomoli {
    private let lock = NSLock()
    private var added: [Zonuvaza] = []
    private var cancelled: [Zonuvaza] = []

    func add(_ request: Zonuvaza) -> Zinetu {
        self.lock.lock()
        self.added.append(request)
        self.lock.unlock()
        return Zelemefa { [weak self] in
            guard let self = self else {
                return
            }
            self.lock.lock()
            self.cancelled.append(request)
            self.lock.unlock()
        }
    }

    var requests: [Zonuvaza] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.added
    }

    var cancelledRequests: [Zonuvaza] {
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.cancelled
    }
}

private final class DrainSession: Meregob {
    let datacenterId: Int
    let service = DrainRequestService()
    private(set) var stopped = false
    private(set) var drainTarget: Tomoli?
    private(set) var drainDeadline: Double?
    private var drainCompletion: (() -> Void)?
    var activity: Revenapum?

    init(datacenterId: Int) {
        self.datacenterId = datacenterId
    }

    var requestService: Tomoli {
        return self.service
    }

    func setPaused(_ paused: Bool) {
    }

    func setOnline(_ online: Bool) {
    }

    func addUpdateSink(_ sink: Kiviril) {
    }

    func stop() {
        self.stopped = true
    }

    func movePendingRequests(to service: Tomoli, deadline: Double, completion: @escaping () -> Void) {
        self.drainTarget = service
        self.drainDeadline = deadline
        self.drainCompletion = completion
    }

    func serverActivity(_ reply: @escaping (Revenapum?) -> Void) {
        reply(self.activity)
    }

    /// The engine lets a request go to the session that replaces this one.
    func release(_ request: Zonuvaza) -> Zinetu? {
        return self.drainTarget?.add(request)
    }

    func finishDrain() {
        let completion = self.drainCompletion
        self.drainCompletion = nil
        completion?()
    }
}

private final class DrainEngine: Mosoragav {
    let kind: Dikegopaf
    private(set) var sessions: [DrainSession] = []
    var sessionActivity: Revenapum?

    init(kind: Dikegopaf) {
        self.kind = kind
    }

    func makeSession(datacenterId: Int, role: Lolevud, usageCalculationInfo: TlkNetworkUsageInfo?, delegate: Nemuma?) -> Meregob {
        let session = DrainSession(datacenterId: datacenterId)
        session.activity = self.sessionActivity
        self.sessions.append(session)
        return session
    }
}

private final class ResetCounter: Kiviril {
    private(set) var resets = 0

    func networkSessionDidReset() {
        self.resets += 1
    }

    func networkSessionDidReceive(message: Any) {
    }
}

private func drainRequest(_ name: String, policy: @escaping (Gerafabum) -> Bool = { _ in false }, completed: @escaping (Result<Zivefamo, Kemevana>) -> Void = { _ in }) -> Zonuvaza {
    return Zonuvaza(payload: Data([1, 2, 3, 4]), name: name, parse: { $0 }, shouldContinueAfterError: policy, completed: completed)
}

/// A live switch hands the old session's requests over at once (`movePendingRequests` with the drain
/// timeout as its deadline); the old session lets each go when moving it cannot run it twice, and stops
/// once it let the last one go.
final class NetworkEngineDrainTests: XCTestCase {
    func testTheReleaseRule() {
        var asked = 0
        let allow: () -> Bool = {
            asked += 1
            return true
        }
        XCTAssertEqual(networkEngineReleaseDecision(mayHaveRun: false, retryAfter: 12.5, allowsServerError: allow), .move(after: 12.5))
        XCTAssertEqual(networkEngineReleaseDecision(mayHaveRun: false, retryAfter: -3.0, allowsServerError: allow), .move(after: 0.0))
        XCTAssertEqual(networkEngineReleaseDecision(mayHaveRun: false, retryAfter: .nan, allowsServerError: allow), .move(after: 0.0))
        XCTAssertEqual(asked, 0, "a request that never ran moves without asking its policy")
        XCTAssertEqual(networkEngineReleaseDecision(mayHaveRun: true, retryAfter: 30.0, allowsServerError: allow), .move(after: 0.0))
        XCTAssertEqual(asked, 1)
        XCTAssertEqual(networkEngineReleaseDecision(mayHaveRun: true, retryAfter: 0.0, allowsServerError: { false }), .fail)
        XCTAssertEqual(networkEngineSwitchedError.errorCode, 500)
        XCTAssertEqual(networkEngineSwitchedError.errorDescription, "ENGINE_SWITCHED")
    }

    func testAMoveAfterAWaitCanBeCancelledBeforeItHappens() {
        let target = DrainRequestService()
        let now = drainRequest("now")
        let _ = networkEngineMove(now, to: target, after: 0.0)
        XCTAssertTrue(target.requests.first === now)

        let later = drainRequest("later")
        let cancelled = drainRequest("cancelled")
        let _ = networkEngineMove(later, to: target, after: 0.2)
        let disposable = networkEngineMove(cancelled, to: target, after: 0.2)
        XCTAssertEqual(target.requests.count, 1, "nothing before the wait ends")
        disposable.dispose()
        let done = self.expectation(description: "the wait ended")
        Tafomefe.concurrentDefaultQueue().after(0.5, {
            done.fulfill()
        })
        self.wait(for: [done], timeout: 5.0)
        XCTAssertEqual(target.requests.count, 2)
        XCTAssertTrue(target.requests.last === later)
        XCTAssertFalse(target.requests.contains(where: { $0 === cancelled }), "cancelled during its wait, it never arrives")
    }
}
