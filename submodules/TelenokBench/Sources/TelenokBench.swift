import Foundation
import UIKit
import os

/// The chat-feed benchmark (M0 of the UI plan, task t-telenok-ui-m0-bench). Built into the app on purpose, so it
/// measures the very build that ships (`build.sh sim-release`), and inert unless the app is launched with its
/// arguments; the app then shows nothing but the benchmark chat. CLAUDE.md beside this file is the manual;
/// `telenok-scripts/tkbench/tkbench.py` launches it and writes the report.
///
///     -tkbench open|fling|slow|live|media|send  the scenario (see `TelenokBenchScenario`)
///     -tkbenchEngine corelist|listview|…    who draws the feed (`TelenokBenchEngines`; default corelist, the chat's)
///     -tkbenchCount N                       messages in the chat (default 10000; the media chat 2000)
///     -tkbenchRunId ID                      the result's file name: Documents/tkbench/ID.json
///     -tkbenchExit 1                        quit once the result is written
///     -tkbenchReplies 0                     no reply headers in the mixed chat (default on)
///     -tkbenchColdStart 1                   not the bench: the normal app, timing process start → first frame, the
///                                           chat list ready and the account caught up (`TelenokBenchColdStart`)
///     -tkbenchChatList 1                    with -tkbenchColdStart: then scroll the start screen's list (scenario
///                                           `chatlist`)
public enum TKBench {
    private static let defaults = UserDefaults.standard

    /// The scenario of this launch, when the app was launched as the benchmark.
    public static var scenario: TelenokBenchScenario? {
        return self.defaults.string(forKey: "tkbench").flatMap(TelenokBenchScenario.init(rawValue:))
    }

    /// True when the app runs as the benchmark: the app delegate starts nothing of its own, the scene shows
    /// `makeRootViewController()`.
    public static var isRequested: Bool {
        return self.scenario != nil
    }

    static var engineName: String {
        return self.defaults.string(forKey: "tkbenchEngine") ?? TelenokBenchEngines.defaultName
    }

    static var count: Int? {
        return self.defaults.string(forKey: "tkbenchCount").flatMap { Int($0) }
    }

    static var runId: String {
        if let value = self.defaults.string(forKey: "tkbenchRunId"), !value.isEmpty {
            return value
        }
        return "run-\(Int(Date().timeIntervalSince1970))"
    }

    static var exitWhenDone: Bool {
        return self.defaults.bool(forKey: "tkbenchExit")
    }

    static var includesReplies: Bool {
        guard let value = self.defaults.string(forKey: "tkbenchReplies") else {
            return true
        }
        return value != "0"
    }

    /// The benchmark's only screen.
    public static func makeRootViewController() -> UIViewController {
        return TelenokBenchViewController()
    }

    // MARK: - Signposts

    /// Points of interest for Instruments: `open` (load to first frame) and `scenario` (the measured window).
    static let log = OSLog(subsystem: "me.telenok.tkbench", category: .pointsOfInterest)

    // MARK: - The result

    static var configuration: String {
        #if DEBUG
        return "Debug"
        #else
        return "Release"
        #endif
    }

    /// Where results go: the app's Documents/tkbench (the runner reads it through `simctl get_app_container`).
    static func resultsDirectory() -> URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let directory = documents.appendingPathComponent("tkbench", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    /// The device, OS and build every result carries, so the report can refuse a mixed comparison.
    static func environment() -> [String: Any] {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machine = withUnsafePointer(to: &systemInfo.machine) { pointer in
            pointer.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) }
        }
        let simulatorModel = ProcessInfo.processInfo.environment[tlkLit("3u2ugz2lvd2hj2jdyoqvk3nuqeyk7j6km355pluq44")]
        let screen = UIScreen.main
        return [
            "device": simulatorModel.map { "Simulator \($0)" } ?? machine,
            "os": UIDevice.current.systemVersion,
            "configuration": self.configuration,
            "screen": "\(Int(screen.bounds.width))x\(Int(screen.bounds.height))@\(Int(screen.scale))",
            "maxFPS": screen.maximumFramesPerSecond,
            "build": (Bundle.main.infoDictionary?["CFBundleVersion"] as? String) ?? "?",
            "cores": ProcessInfo.processInfo.activeProcessorCount
        ]
    }

    /// Writes the result as Documents/tkbench/<runId>.json (via a temporary file, so the runner never reads half
    /// of it), logs it as one `[tkbench]` line, and quits under `-tkbenchExit 1`.
    static func publish(_ result: [String: Any]) {
        var result = result
        for (key, value) in self.environment() where result[key] == nil {
            result[key] = value
        }
        result["runId"] = self.runId
        guard let data = try? JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]) else {
            NSLog("[tkbench] error: the result is not JSON")
            return
        }
        let directory = self.resultsDirectory()
        let file = directory.appendingPathComponent(self.runId + ".json")
        let temporary = directory.appendingPathComponent(self.runId + ".json.part")
        do {
            try data.write(to: temporary, options: .atomic)
            if FileManager.default.fileExists(atPath: file.path) {
                try FileManager.default.removeItem(at: file)
            }
            try FileManager.default.moveItem(at: temporary, to: file)
        } catch {
            NSLog("[tkbench] error: cannot write %@: %@", file.path, "\(error)")
        }
        NSLog("[tkbench] %@", String(data: data, encoding: .utf8) ?? "")
        if self.exitWhenDone {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                exit(0)
            }
        }
    }
}

/// What a run measures. Every bench run first opens the chat (its first frame), lets it settle for a second, then
/// measures the scenario's window.
public enum TelenokBenchScenario: String, CaseIterable {
    /// Opening a chat: the newest 100 messages of the mixed chat (the window the chat itself loads first) from the
    /// list's creation to its first frame, then 2 s at rest.
    case open
    /// Chained flings (24,000 pt/s, thrown again below 1,500 pt/s) from the newest message to the oldest of the mixed
    /// chat and back.
    case fling
    /// 600 pt/s up eight screens and back.
    case slow
    /// At the newest message, a new incoming message every 0.5 s for 20 s (the insertion animation).
    case live
    /// The media chat (photos, captions, text): up 40 screens at 2,500 pt/s and back at 5,000 pt/s.
    case media
    /// At the newest message, the account sends 40 messages (one every 0.5 s): each appears pending (the clock, inserted
    /// animated at the newest end) and 0.3 s later becomes sent (updated in place), as in a chat while typing away. The
    /// input panel and its send animation are not part of it (task t-telenok-ios-perf-vs-telegram).
    case send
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
