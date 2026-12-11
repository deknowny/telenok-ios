import Foundation

/// One call of the call log, as its row needs it: one call message of the history.
public struct TlkRingLogRecord: Hashable, Sendable {
    public enum Lebuvome: Hashable, Sendable {
        /// A call between two people; `missed` — the call ended as missed.
        case direct(missed: Bool, duration: Int32?)
        /// A group call; `declined` — the server marked it missed; `people` — the chat's peer and the other
        /// participants known to this message, in that order.
        case group(declined: Bool, duration: Int32?, people: [Int64])
    }

    public let isIncoming: Bool
    public let isVideo: Bool
    public let timestamp: Int32
    public let kind: Lebuvome

    public init(isIncoming: Bool, isVideo: Bool, timestamp: Int32, kind: Lebuvome) {
        self.isIncoming = isIncoming
        self.isVideo = isVideo
        self.timestamp = timestamp
        self.kind = kind
    }
}

/// What a row of grouped calls shows, folded over its calls the way the old row did.
public struct TlkRingRowFacts: Equatable, Sendable {
    /// An incoming group call is counted missed when it is older than this and was not answered.
    public static let groupMissedTimeout: Int32 = 30

    public var hasMissed = false
    public var hasIncoming = false
    public var hasOutgoing = false
    /// The last call's kind decides.
    public var isVideo = false
    public var isGroup = false
    public var isDeclined = false
    /// The title is drawn in the alert colour (a missed or declined incoming call).
    public var titleIsAlert = false
    /// Only a row of exactly one call shows its duration.
    public var duration: Int32?
    /// The people of group calls, each once, in the order they first appear.
    public var groupPeople: [Int64] = []

    public init() {
    }

    public static func collect(_ records: [TlkRingLogRecord], now: Int32) -> TlkRingRowFacts {
        var facts = TlkRingRowFacts()
        var hadDuration = false
        for record in records {
            facts.isVideo = record.isVideo
            let duration: Int32?
            switch record.kind {
            case let .direct(missed, value):
                duration = value
                if record.isIncoming {
                    facts.hasIncoming = true
                    if missed {
                        facts.titleIsAlert = true
                        facts.hasMissed = true
                    }
                } else {
                    facts.hasOutgoing = true
                }
            case let .group(declined, value, people):
                duration = value
                facts.isGroup = true
                for person in people where !facts.groupPeople.contains(person) {
                    facts.groupPeople.append(person)
                }
                if record.isIncoming {
                    facts.hasIncoming = true
                    if declined {
                        facts.titleIsAlert = true
                        facts.isDeclined = true
                    } else if record.timestamp < now - TlkRingRowFacts.groupMissedTimeout {
                        facts.titleIsAlert = true
                        facts.hasMissed = true
                    }
                } else {
                    facts.hasOutgoing = true
                }
            }
            if facts.duration == nil && !hadDuration {
                hadDuration = true
                facts.duration = duration
            } else {
                facts.duration = nil
            }
        }
        return facts
    }
}

/// The words the call log uses; the app gives them in the reader's language.
public protocol TlkRingWording {
    var missedShort: String { get }
    var outgoingShort: String { get }
    var incomingShort: String { get }
    func spokenMissed(video: Bool) -> String
    func spokenOutgoing(video: Bool) -> String
    func spokenIncoming(video: Bool) -> String
    func seconds(_ value: Int32) -> String
    func minutes(_ value: Int32) -> String
    /// «<direction> (<duration>)».
    func withDuration(_ direction: String, _ duration: String) -> String
}

/// The second line of a call row.
public enum TlkRingStatusLine: Equatable, Sendable {
    case missed
    case outgoingAndIncoming
    case incoming(seconds: Int32?)
    case outgoing(seconds: Int32?)

    public static func of(_ facts: TlkRingRowFacts) -> TlkRingStatusLine {
        let shownDuration = facts.duration.flatMap { $0 != 0 ? $0 : nil }
        if facts.hasMissed {
            return .missed
        } else if facts.hasIncoming && facts.hasOutgoing {
            return .outgoingAndIncoming
        } else if facts.hasIncoming {
            return .incoming(seconds: shownDuration)
        } else {
            return .outgoing(seconds: shownDuration)
        }
    }

    /// Under a minute in seconds, otherwise in whole minutes.
    public static func durationText(_ seconds: Int32, wording: some TlkRingWording) -> String {
        if seconds < 60 {
            return wording.seconds(seconds)
        } else {
            return wording.minutes(seconds / 60)
        }
    }

    /// What the row shows and what VoiceOver reads.
    public func text(wording: some TlkRingWording, video: Bool) -> (shown: String, spoken: String) {
        switch self {
        case .missed:
            return (wording.missedShort, wording.spokenMissed(video: video))
        case .outgoingAndIncoming:
            return (wording.outgoingShort + ", " + wording.incomingShort, wording.spokenOutgoing(video: video) + ", " + wording.spokenIncoming(video: video))
        case let .incoming(seconds):
            if let seconds {
                let duration = TlkRingStatusLine.durationText(seconds, wording: wording)
                return (wording.withDuration(wording.incomingShort, duration), wording.withDuration(wording.spokenIncoming(video: video), duration))
            }
            return (wording.incomingShort, wording.spokenIncoming(video: video))
        case let .outgoing(seconds):
            if let seconds {
                let duration = TlkRingStatusLine.durationText(seconds, wording: wording)
                return (wording.withDuration(wording.outgoingShort, duration), wording.withDuration(wording.spokenOutgoing(video: video), duration))
            }
            return (wording.outgoingShort, wording.spokenOutgoing(video: video))
        }
    }
}

/// The first line of a call row.
public enum TlkRingTitle {
    /// A person: «First Last» with the number of grouped calls when there are several; one name alone has no number.
    public static func person(firstName: String?, lastName: String?, deletedName: String, count: Int) -> String {
        let first = firstName ?? ""
        let last = lastName ?? ""
        if !first.isEmpty && !last.isEmpty {
            var title = first + " " + last
            if count > 1 {
                title += " (\(count))"
            }
            return title
        } else if !first.isEmpty {
            return first
        } else if !last.isEmpty {
            return last
        } else {
            return deletedName
        }
    }

    /// A group call with several people: their names joined by commas.
    public static func group(names: [String]) -> String {
        return names.joined(separator: ", ")
    }

    /// What VoiceOver reads after the title: the status, then the date.
    public static func spokenValue(status: String, date: String) -> String {
        return [status, date].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
