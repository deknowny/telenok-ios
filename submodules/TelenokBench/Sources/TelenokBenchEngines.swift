import Foundation
import UIKit
import TlkAccountHub
import TlkKernel

/// One feed the benchmark can measure: what a scenario needs from the list, whoever draws it. The built-in ones
/// host the chat's own history backends (`TelenokBenchChatList`); TKRender (task t-telenok-ui-m1-tkrender-text) adds
/// its own entry to `TelenokBenchEngines.all` and is measured by the same scenarios, data and recorder.
public protocol TelenokBenchList: AnyObject {
    /// What goes on screen; the runner sizes it to the screen and calls `updateLayout`.
    var view: UIView { get }
    /// Replaces the chat with `messages` (oldest first) and shows the newest end, synchronously.
    func load(_ messages: [EngineRawMessage])
    /// A new message arrives at the newest end, as the chat inserts one (animated).
    func receive(_ message: EngineRawMessage)
    /// The message with this stable id changes in place (the send scenario: pending → sent), as the chat updates an
    /// item. Has a do-nothing default below, so an engine without it still runs every other scenario.
    func update(_ message: EngineRawMessage)
    /// The list's size and the screen's top and bottom insets (navigation bar, input panel).
    func updateLayout(size: CGSize, topInset: CGFloat, bottomInset: CGFloat)
    /// Moves the content by `distance` points without animation, as a finger would: positive goes to older
    /// messages. False when it did not move (an edge).
    func scroll(by distance: CGFloat) -> Bool
    /// The engine's own numbers for the report (nodes built, layouts on and off the main thread, …); may be empty.
    func counters() -> [String: Any]
}

public extension TelenokBenchList {
    func update(_ message: EngineRawMessage) {
    }
}

/// Builds a feed for a context (the offline harness account's).
public struct TelenokBenchEngine {
    public let name: String
    /// One line for the report: what this engine is.
    public let summary: String
    public let make: (AccountContext) -> TelenokBenchList

    public init(name: String, summary: String, make: @escaping (AccountContext) -> TelenokBenchList) {
        self.name = name
        self.summary = summary
        self.make = make
    }
}

/// The engines `-tkbenchEngine` chooses from.
public enum TelenokBenchEngines {
    public static let defaultName = "corelist"

    /// The built-in feeds: the chat's default backend (CoreList) and, for reference, the one it replaced
    /// (`ListViewImpl`, what the `ios_killswitch_disable_corelist_chat_backend` switch brings back). Both show the real
    /// bubbles (`ChatMessageItemImpl`).
    /// TKRender registers itself by appending here (`TelenokBenchEngines.register`) before the runner starts, or by
    /// adding an entry to this list.
    public private(set) static var all: [TelenokBenchEngine] = [
        TelenokBenchEngine(name: "corelist", summary: "CoreList (the chat's default backend), ChatMessageItemImpl bubbles", make: { context in
            return TelenokBenchChatList(context: context, backend: .coreList)
        }),
        TelenokBenchEngine(name: "listview", summary: "ListViewImpl (the backend before CoreList), ChatMessageItemImpl bubbles", make: { context in
            return TelenokBenchChatList(context: context, backend: .listView)
        })
    ]

    public static func register(_ engine: TelenokBenchEngine) {
        self.all.removeAll { $0.name == engine.name }
        self.all.append(engine)
    }

    static func engine(named name: String) -> TelenokBenchEngine? {
        return self.all.first { $0.name == name }
    }
}
