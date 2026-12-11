import Foundation
import UIKit
import QuartzCore
import os
import TlkReactive
import TlkKernel
import TelenokBenchStats

/// The normal app's launch, under `-tkbenchColdStart 1` (the app itself runs as usual: this only watches). Measures
/// from the kernel's process start (dyld and everything before `main` included) to:
/// - the first frame of a visible key window with a root view controller (`processStartToFirstFrameMs`);
/// - the root screen ready — the app's own `AuthorizedApplicationContext.isReady`, the chat list with its content
///   (`processStartToReadyMs`), reported by the app delegate through `watch(ready:updating:)`;
/// - the account caught up — `Titizin.isUpdating` true and back to false, the difference since the last
///   run fetched (`processStartToSyncedMs`; after a long time offline it is the catch-up).
/// The result is scenario `coldstart`, engine `app`, published once all three are known (at least 1.5 s after the first
/// frame, at most 30 s after it; with no account 5 s after it). The runner kills the app afterwards; `-tkbenchExit 1`
/// quits by itself.
///
/// With `-tkbenchChatList 1` as well, once the root is ready and has rested 2 s, the start screen's list (the biggest
/// visible vertical scroll view: the chat list on a logged-in account) is scrolled down 15 screens at 3,000 pt/s and
/// back, and the result is scenario `chatlist` with that window's frames, CPU and memory (`TelenokBenchRecorder`).
/// Both apps of a Telenok-vs-Telegram run measure this the same way: nothing here knows a screen of either.
public final class TelenokBenchColdStart: NSObject {
    private static var shared: TelenokBenchColdStart?

    private let didFinishLaunchingAt = Date().timeIntervalSince1970
    private let didFinishLaunchingMedia = CACurrentMediaTime()
    private let processStart = TelenokBenchProcess.processStartUnixTime()
    private var link: CADisplayLink?
    private var frames = 0
    private let mainThread = mach_thread_self()
    private var result: [String: Any] = [:]
    private var firstFrameAt: Double?
    private var contextAt: Double?
    private var readyAt: Double?
    private var updatingAt: Double?
    private var syncedAt: Double?
    private var published = false
    private var timer: Foundation.Timer?
    private var disposables = Dobapapi()
    private var recorder: TelenokBenchRecorder?
    private var scroller: TelenokBenchScroller?

    public static var isRequested: Bool {
        return UserDefaults.standard.bool(forKey: "tkbenchColdStart")
    }

    static var scrollsChatList: Bool {
        return UserDefaults.standard.bool(forKey: "tkbenchChatList")
    }

    /// Called first thing in `application(_:didFinishLaunchingWithOptions:)`; does nothing without the argument.
    public static func startIfRequested() {
        guard self.isRequested, self.shared == nil else {
            return
        }
        let probe = TelenokBenchColdStart()
        self.shared = probe
        os_signpost(.event, log: TKBench.log, name: "didFinishLaunching")
        let link = CADisplayLink(target: probe, selector: #selector(probe.frame(_:)))
        link.add(to: .main, forMode: .common)
        probe.link = link
    }

    /// Called by the app delegate when the account's UI context exists: `ready` is the context's `isReady` (the root
    /// screen loaded), `updating` the account's `stateManager.isUpdating`. Does nothing unless the probe runs.
    public static func watch(ready: Ludadet<Bool, Vudakuf>, updating: Ludadet<Bool, Vudakuf>) {
        guard let probe = self.shared, probe.contextAt == nil else {
            return
        }
        probe.contextAt = Date().timeIntervalSince1970
        probe.disposables.add((ready |> deliverOnMainQueue).start(next: { [weak probe] value in
            guard let probe, value, probe.readyAt == nil else {
                return
            }
            probe.readyAt = Date().timeIntervalSince1970
            os_signpost(.event, log: TKBench.log, name: "ready")
        }))
        probe.disposables.add((updating |> deliverOnMainQueue).start(next: { [weak probe] value in
            guard let probe else {
                return
            }
            let now = Date().timeIntervalSince1970
            if value {
                if probe.updatingAt == nil {
                    probe.updatingAt = now
                }
            } else if probe.updatingAt != nil, probe.syncedAt == nil {
                probe.syncedAt = now
                os_signpost(.event, log: TKBench.log, name: "synced")
            }
        }))
    }

    private static func hasVisibleWindow() -> Bool {
        return self.keyWindow() != nil
    }

    private static func keyWindow() -> UIWindow? {
        for scene in UIApplication.shared.connectedScenes {
            guard let scene = scene as? UIWindowScene else {
                continue
            }
            for window in scene.windows where window.isKeyWindow && !window.isHidden && window.rootViewController != nil {
                return window
            }
        }
        return nil
    }

    @objc private func frame(_ link: CADisplayLink) {
        self.frames += 1
        guard TelenokBenchColdStart.hasVisibleWindow() else {
            return
        }
        link.invalidate()
        self.link = nil
        let now = Date().timeIntervalSince1970
        let nowMedia = CACurrentMediaTime()
        self.firstFrameAt = now
        os_signpost(.event, log: TKBench.log, name: "firstFrame")
        let mainCPUms = TelenokBenchProcess.threadCPUms(self.mainThread)
        let processCPUms = TelenokBenchProcess.processCPUms()
        self.result = [
            "scenario": "coldstart",
            "engine": "app",
            "engineSummary": "the normal app launch (accounts as on this simulator)",
            "didFinishLaunchingToFirstFrameMs": TelenokBenchFrameStats.round((nowMedia - self.didFinishLaunchingMedia) * 1000.0, 10.0),
            "framesBeforeWindow": self.frames - 1,
            "mainCpuToFirstFrameMs": TelenokBenchFrameStats.round(mainCPUms, 10.0),
            "processCpuToFirstFrameMs": TelenokBenchFrameStats.round(processCPUms, 10.0)
        ]
        if let start = self.processStart {
            self.result["processStartToFirstFrameMs"] = self.ms(now, since: start)
            self.result["processStartToDidFinishLaunchingMs"] = self.ms(self.didFinishLaunchingAt, since: start)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            let memory = TelenokBenchProcess.footprintMB()
            self.result["memAfterLaunchMB"] = TelenokBenchFrameStats.round(memory.now, 10.0)
            self.result["memLifetimePeakMB"] = TelenokBenchFrameStats.round(memory.peak, 10.0)
            let timer = Foundation.Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
                self?.poll()
            }
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
            self.poll()
        }
    }

    private func ms(_ time: Double, since start: Double) -> Double {
        return TelenokBenchFrameStats.round((time - start) * 1000.0, 10.0)
    }

    /// Publishes (or starts the chat-list scroll) once the launch is complete or the waits run out.
    private func poll() {
        guard !self.published, let firstFrameAt = self.firstFrameAt else {
            return
        }
        let waited = Date().timeIntervalSince1970 - firstFrameAt
        let noAccount = self.contextAt == nil && waited >= 5.0
        let complete = self.readyAt != nil && self.syncedAt != nil
        guard complete || noAccount || waited >= 30.0 else {
            return
        }
        self.published = true
        self.timer?.invalidate()
        self.timer = nil
        let start = self.processStart ?? self.didFinishLaunchingAt
        self.result["hasAccount"] = self.contextAt != nil
        if let readyAt = self.readyAt {
            self.result["processStartToReadyMs"] = self.ms(readyAt, since: start)
        }
        if let updatingAt = self.updatingAt {
            self.result["processStartToUpdatingMs"] = self.ms(updatingAt, since: start)
        }
        if let syncedAt = self.syncedAt {
            self.result["processStartToSyncedMs"] = self.ms(syncedAt, since: start)
        }
        if TelenokBenchColdStart.scrollsChatList {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.scrollChatList()
            }
        } else {
            self.disposables.dispose()
            TKBench.publish(self.result)
        }
    }

    // MARK: - The chat list

    private func scrollChatList() {
        self.disposables.dispose()
        var launch = self.result
        launch["scenario"] = "chatlist"
        launch["engineSummary"] = "the start screen's list of the normal app (accounts as on this simulator)"
        guard let window = TelenokBenchColdStart.keyWindow(), let scrollView = TelenokBenchScrollViewList.mainScrollView(in: window) else {
            launch["error"] = "no vertical list on the start screen"
            TKBench.publish(launch)
            return
        }
        let list = TelenokBenchScrollViewList(scrollView: scrollView)
        let recorder = TelenokBenchRecorder()
        let scroller = TelenokBenchScroller(list: list)
        self.recorder = recorder
        self.scroller = scroller
        recorder.start()
        let screen = window.bounds.height
        let scenarioId = OSSignpostID(log: TKBench.log)
        os_signpost(.begin, log: TKBench.log, name: "scenario", signpostID: scenarioId, "chatlist")
        let base = launch
        Task { @MainActor in
            let moved = await scroller.play([.run(speed: 3000.0, distance: screen * 15.0), .run(speed: -3000.0, distance: screen * 15.0)])
            os_signpost(.end, log: TKBench.log, name: "scenario", signpostID: scenarioId)
            var result = base
            for (key, value) in recorder.report() {
                result[key] = value
            }
            recorder.stop()
            result["scrolledPoints"] = Int(moved)
            for (key, value) in list.counters() {
                result["engine." + key] = value
            }
            TKBench.publish(result)
        }
    }
}

/// A plain vertical scroll view as a `TelenokBenchList`, for scrolling a screen of the normal app (the chat list) the
/// way the scenarios scroll the chat: content offset moved on the display link, the owner's `scrollViewDidScroll` does
/// the rest. Only `scroll(by:)` and `counters()` do anything.
final class TelenokBenchScrollViewList: TelenokBenchList {
    let scrollView: UIScrollView
    private let initialContentHeight: CGFloat

    var view: UIView {
        return self.scrollView
    }

    init(scrollView: UIScrollView) {
        self.scrollView = scrollView
        self.initialContentHeight = scrollView.contentSize.height
    }

    /// The screen's main list: the biggest visible, enabled, vertically scrolling scroll view at least 80% of the
    /// window wide (not a text view, not a horizontal pager), in the key window.
    static func mainScrollView(in window: UIWindow) -> UIScrollView? {
        var best: (UIScrollView, CGFloat)?
        func visit(_ view: UIView) {
            if view.isHidden || view.alpha < 0.01 {
                return
            }
            if let scrollView = view as? UIScrollView, !(scrollView is UITextView), scrollView.isScrollEnabled {
                let frame = scrollView.convert(scrollView.bounds, to: window).intersection(window.bounds)
                let vertical = scrollView.contentSize.width <= scrollView.bounds.width * 1.5
                if !frame.isNull, vertical, frame.width >= window.bounds.width * 0.8 {
                    let area = frame.width * frame.height
                    if best == nil || area > best!.1 {
                        best = (scrollView, area)
                    }
                }
            }
            for subview in view.subviews {
                visit(subview)
            }
        }
        visit(window)
        return best?.0
    }

    func load(_ messages: [EngineRawMessage]) {
    }

    func receive(_ message: EngineRawMessage) {
    }

    func updateLayout(size: CGSize, topInset: CGFloat, bottomInset: CGFloat) {
    }

    /// Positive goes down the list (older chats).
    func scroll(by distance: CGFloat) -> Bool {
        let initial = self.scrollView.contentOffset
        let minY = -self.scrollView.adjustedContentInset.top
        let maxY = max(minY, self.scrollView.contentSize.height + self.scrollView.adjustedContentInset.bottom - self.scrollView.bounds.height)
        var target = initial
        target.y = max(minY, min(initial.y + distance, maxY))
        guard abs(target.y - initial.y) > 0.01 else {
            return false
        }
        self.scrollView.setContentOffset(target, animated: false)
        return true
    }

    func counters() -> [String: Any] {
        return [
            "scrollView": String(describing: type(of: self.scrollView)),
            "contentHeightStart": Int(self.initialContentHeight),
            "contentHeightEnd": Int(self.scrollView.contentSize.height),
            "viewportHeight": Int(self.scrollView.bounds.height)
        ]
    }
}
