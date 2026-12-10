import Foundation
import UIKit
import os
import TlkReactive
import TlkKernel
import TlkAccountHub
import HarnessAppContext
import TelenokBenchStats

/// The benchmark's only screen: boots the offline harness account (no login, no network), builds the scenario's chat,
/// opens it in the chosen engine, measures, publishes the result (`TKBench.publish`).
final class TelenokBenchViewController: UIViewController {
    private let scenario: TelenokBenchScenario
    private let engineName: String
    private let recorder = TelenokBenchRecorder()
    private var context: AccountContext?
    private var list: TelenokBenchList?
    private var fixture: TelenokBenchFixture?
    private let statusLabel = UILabel()
    private var started = false
    private var accountDisposable: Zinetu?

    /// The screen's insets as the chat has them: navigation bar above, input panel below.
    private let topInset: CGFloat = 100.0
    private let bottomInset: CGFloat = 80.0

    init() {
        self.scenario = TKBench.scenario ?? .open
        self.engineName = TKBench.engineName
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .white
        self.statusLabel.text = "tkbench \(self.scenario.rawValue) / \(self.engineName)"
        self.statusLabel.font = UIFont.monospacedSystemFont(ofSize: 11.0, weight: .regular)
        self.statusLabel.textColor = .gray
        self.view.addSubview(self.statusLabel)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.statusLabel.frame = CGRect(x: 12.0, y: self.view.safeAreaInsets.top, width: self.view.bounds.width - 24.0, height: 16.0)
        self.list?.updateLayout(size: self.view.bounds.size, topInset: self.topInset, bottomInset: self.bottomInset)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !self.started else {
            return
        }
        self.started = true
        guard let engine = TelenokBenchEngines.engine(named: self.engineName) else {
            self.fail("unknown engine \(self.engineName); known: \(TelenokBenchEngines.all.map(\.name).joined(separator: ","))")
            return
        }
        self.accountDisposable = (HarnessAccount.make()
        |> deliverOnMainQueue).start(next: { [weak self] account in
            guard let self else {
                return
            }
            let context = HarnessAccountContext(account: account, settings: HarnessSettings())
            self.context = context
            Task { @MainActor in
                await self.run(engine: engine, context: context)
            }
        })
    }

    private func fail(_ message: String) {
        NSLog("[tkbench] error: %@", message)
        TKBench.publish(["scenario": self.scenario.rawValue, "engine": self.engineName, "error": message])
    }

    // MARK: - The run

    @MainActor
    private func run(engine: TelenokBenchEngine, context: AccountContext) async {
        let fixture = TelenokBenchFixture(context: context, seed: 20261201)
        self.fixture = fixture
        let messages: [EngineRawMessage]
        switch self.scenario {
        case .media:
            messages = fixture.mediaChat(count: TKBench.count ?? 2000)
        case .open:
            // The chat opens on its newest messages (its first history window), not the whole history.
            let all = fixture.mixedChat(count: TKBench.count ?? 10000, replies: TKBench.includesReplies)
            messages = Array(all.suffix(100))
        default:
            messages = fixture.mixedChat(count: TKBench.count ?? 10000, replies: TKBench.includesReplies)
        }
        self.recorder.start()

        // Open: the list's creation and the chat's load to the first frame on screen.
        let signpostId = OSSignpostID(log: TKBench.log)
        os_signpost(.begin, log: TKBench.log, name: "open", signpostID: signpostId, "%{public}s", engine.name)
        self.recorder.reset()
        let openStart = CACurrentMediaTime()
        let list = engine.make(context)
        self.list = list
        self.view.insertSubview(list.view, at: 0)
        list.updateLayout(size: self.view.bounds.size, topInset: self.topInset, bottomInset: self.bottomInset)
        list.load(messages)
        let openMainMs = (CACurrentMediaTime() - openStart) * 1000.0
        let firstFrame: CFTimeInterval = await withCheckedContinuation { continuation in
            self.recorder.nextFrame { time in
                continuation.resume(returning: time)
            }
        }
        os_signpost(.end, log: TKBench.log, name: "open", signpostID: signpostId)
        let ttffMs = (firstFrame - openStart) * 1000.0
        var openReport: [String: Any] = [:]
        if self.scenario == .open {
            await self.sleep(2.0)
            openReport = self.recorder.report()
        } else {
            await self.sleep(1.0)
        }

        // The scenario's window.
        let scenarioId = OSSignpostID(log: TKBench.log)
        os_signpost(.begin, log: TKBench.log, name: "scenario", signpostID: scenarioId, "%{public}s %{public}s", self.scenario.rawValue, engine.name)
        self.recorder.reset()
        let scroller = TelenokBenchScroller(list: list)
        var moved: CGFloat = 0.0
        switch self.scenario {
        case .open:
            break
        case .fling:
            moved += await scroller.play([.flings(velocity: 24000.0, rethrowBelow: 1500.0), .flings(velocity: -24000.0, rethrowBelow: 1500.0)])
        case .slow:
            let screen = self.view.bounds.height
            moved += await scroller.play([.run(speed: 600.0, distance: screen * 8.0), .run(speed: -600.0, distance: screen * 8.0)])
        case .media:
            let screen = self.view.bounds.height
            moved += await scroller.play([.run(speed: 2500.0, distance: screen * 40.0), .run(speed: -5000.0, distance: screen * 40.0)])
        case .live:
            for _ in 0 ..< 40 {
                await self.sleep(0.5)
                list.receive(fixture.liveMessage())
            }
            await self.sleep(0.5)
        case .send:
            for _ in 0 ..< 40 {
                await self.sleep(0.2)
                let pending = fixture.sendingMessage()
                list.receive(pending)
                await self.sleep(0.3)
                list.update(fixture.sent(pending))
            }
            await self.sleep(0.5)
        }
        var result = self.scenario == .open ? openReport : self.recorder.report()
        os_signpost(.end, log: TKBench.log, name: "scenario", signpostID: scenarioId)

        result["scenario"] = self.scenario.rawValue
        result["engine"] = engine.name
        result["engineSummary"] = engine.summary
        result["messages"] = messages.count
        result["ttffMs"] = TelenokBenchFrameStats.round(ttffMs, 10.0)
        result["openMainMs"] = TelenokBenchFrameStats.round(openMainMs, 10.0)
        result["scrolledPoints"] = Int(moved)
        result["repliesInChat"] = TKBench.includesReplies
        for (key, value) in list.counters() {
            result["engine." + key] = value
        }
        self.recorder.stop()
        TKBench.publish(result)
    }

    @MainActor
    private func sleep(_ seconds: Double) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                continuation.resume()
            }
        }
    }
}

// MARK: - Scripted scrolling

/// Moves the list on a display link, as a finger would: `run` at a constant speed for a distance (or to the edge);
/// `flings` decelerate as UIScrollView does (0.998 per ms) and are thrown again below `rethrowBelow` until the edge (a
/// reader racing through the history). Positive speeds go to older messages.
final class TelenokBenchScroller: NSObject {
    enum Move {
        case run(speed: CGFloat, distance: CGFloat)
        case flings(velocity: CGFloat, rethrowBelow: CGFloat)
    }

    private let list: TelenokBenchList
    private var moves: [Move] = []
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0.0
    private var velocity: CGFloat = 0.0
    private var travelled: CGFloat = 0.0
    private var total: CGFloat = 0.0
    private var stuckFrames = 0
    private var done: (() -> Void)?

    init(list: TelenokBenchList) {
        self.list = list
    }

    /// Plays `moves` in order; returns the points moved.
    @MainActor
    func play(_ moves: [Move]) async -> CGFloat {
        guard !moves.isEmpty else {
            return 0.0
        }
        self.moves = moves
        self.total = 0.0
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            self.done = {
                continuation.resume()
            }
            self.begin()
            let link = CADisplayLink(target: self, selector: #selector(self.tick(_:)))
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 30.0, maximum: 120.0, preferred: 120.0)
            link.add(to: .main, forMode: .common)
            self.link = link
        }
        return self.total
    }

    private func begin() {
        self.last = 0.0
        self.travelled = 0.0
        self.stuckFrames = 0
        if case let .flings(velocity, _)? = self.moves.first {
            self.velocity = velocity
        }
    }

    private func next() {
        self.moves.removeFirst()
        if self.moves.isEmpty {
            self.link?.invalidate()
            self.link = nil
            let done = self.done
            self.done = nil
            done?()
        } else {
            self.begin()
        }
    }

    @objc private func tick(_ link: CADisplayLink) {
        guard let move = self.moves.first else {
            return
        }
        if self.last == 0.0 {
            self.last = link.timestamp
            return
        }
        let dt = CGFloat(link.timestamp - self.last)
        self.last = link.timestamp
        var step: CGFloat
        switch move {
        case let .run(speed, distance):
            step = speed * dt
            let left = distance - self.travelled
            if abs(step) > left {
                step = step < 0.0 ? -left : left
            }
        case let .flings(_, rethrowBelow):
            step = self.velocity * dt
            self.velocity = CGFloat(telenokBenchDecelerate(velocity: Double(self.velocity), dtMs: Double(dt) * 1000.0))
            if abs(self.velocity) < rethrowBelow, case let .flings(initial, _) = move {
                self.velocity = initial
            }
        }
        let didMove = abs(step) > 0.01 && self.list.scroll(by: step)
        if didMove {
            self.travelled += abs(step)
            self.total += abs(step)
            self.stuckFrames = 0
        } else {
            self.stuckFrames += 1
        }
        switch move {
        case let .run(_, distance):
            // Done at the distance, or at an edge (no movement for a few frames).
            if self.travelled >= distance - 0.5 || self.stuckFrames >= 3 {
                self.next()
            }
        case .flings:
            if self.stuckFrames >= 3 {
                self.next()
            }
        }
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
