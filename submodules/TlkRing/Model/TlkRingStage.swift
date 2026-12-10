import Foundation

/// Why a call ended, as the call screen says it.
public enum TlkRingEndReason: Equatable, Sendable {
    case busy
    case declined
    case failed
    case hangUp
    case missed
}

/// How the call engine says a call ended (before the screen decides what to call it).
public enum TlkRingEngineEnd: Equatable, Sendable {
    case missed
    case busy
    case hungUp
    case switchedToConference
    case error
}

/// Where a one-to-one call stands on its screen.
public enum TlkRingStage: Equatable, Sendable {
    case requesting
    case ringing
    case connecting
    case reconnecting
    /// `startTime` — seconds since 1970; `quality` — the signal, 0…1.
    case active(startTime: Double, quality: Double)
    case ended(reason: TlkRingEndReason, duration: Double)

    /// The call screen's reason for an ended call: an unanswered outgoing call is just «ended», a call hung up before
    /// it started is «declined».
    public static func endReason(_ end: TlkRingEngineEnd?, isOutgoing: Bool, hasStarted: Bool) -> TlkRingEndReason {
        guard let end else {
            return .hangUp
        }
        switch end {
        case .missed:
            return isOutgoing ? .hangUp : .missed
        case .busy:
            return .busy
        case .hungUp, .switchedToConference:
            return hasStarted ? .hangUp : .declined
        case .error:
            return .failed
        }
    }

    /// A lost connection: still the running call (with no signal) once it has started, otherwise still connecting.
    public static func afterLostConnection(startTime: Double, hasStarted: Bool) -> TlkRingStage {
        if hasStarted {
            return .active(startTime: startTime, quality: 0.0)
        }
        return .connecting
    }

    public var isEnded: Bool {
        if case .ended = self {
            return true
        }
        return false
    }

    /// The video button works only while the call runs.
    public var allowsVideo: Bool {
        switch self {
        case .active, .reconnecting:
            return true
        default:
            return false
        }
    }

    /// The background's colour set: 0 — waiting or ended, 1 — talking, 2 — talking with a weak signal.
    public var backgroundIndex: Int {
        switch self {
        case .requesting, .ringing, .connecting, .reconnecting, .ended:
            return 0
        case let .active(_, quality):
            return quality <= 0.2 ? 2 : 1
        }
    }
}

/// The status line under the name on the call screen.
public enum TlkRingStatus: Equatable, Sendable {
    public enum Waiting: Equatable, Sendable {
        case requesting
        case ringing
        case connecting
        case reconnecting
    }

    /// Animated dots after the text.
    case waiting(Waiting)
    /// A running clock and the signal bars.
    case talking(startTime: Double, quality: Double)
    /// The call's length, or nothing for a call that never started.
    case ended(duration: Double)

    public init(_ stage: TlkRingStage) {
        switch stage {
        case .requesting:
            self = .waiting(.requesting)
        case .ringing:
            self = .waiting(.ringing)
        case .connecting:
            self = .waiting(.connecting)
        case .reconnecting:
            self = .waiting(.reconnecting)
        case let .active(startTime, quality):
            self = .talking(startTime: startTime, quality: quality)
        case let .ended(_, duration):
            self = .ended(duration: duration)
        }
    }

    /// «m:ss», or «h:mm:ss» from an hour.
    public static func clock(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = seconds / 60 % 60
        let rest = seconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, rest)
        }
        return String(format: "%d:%02d", minutes, rest)
    }

    /// The text of a talking or ended status (`now` — seconds since 1970); nil while waiting (its text is a word).
    /// An ended call that never started shows a single space, so the line keeps its height.
    public func clockText(now: Double) -> String? {
        switch self {
        case .waiting:
            return nil
        case let .talking(startTime, _):
            return TlkRingStatus.clock(Int(now - startTime))
        case let .ended(duration):
            if Int(duration) == 0 {
                return " "
            }
            return TlkRingStatus.clock(Int(duration))
        }
    }
}

/// The call screen's control panel: which buttons, which work, which notices show.
public struct TlkRingPanelPlan: Equatable, Sendable {
    public enum Button: Equatable, Sendable {
        case flipCamera
        case speaker
        case video
        case microphone
        case end
    }

    public enum Notice: Equatable, Sendable {
        case selfMuted
        case peerMuted
        case cameraOff
        case peerBatteryLow
    }

    public struct Slot: Equatable, Sendable {
        public let button: Button
        public let isEnabled: Bool
    }

    public let slots: [Slot]
    public let notices: [Notice]

    /// `hasOwnVideo` — the own camera is on screen (the first button flips it instead of choosing the speaker).
    public init(stage: TlkRingStage, hasOwnVideo: Bool, canSwitchAudioOutput: Bool, isSelfMuted: Bool, isPeerMuted: Bool, showsCameraOffNotice: Bool, isPeerBatteryLow: Bool) {
        let isEnded = stage.isEnded
        var slots: [Slot] = [
            Slot(button: .video, isEnabled: stage.allowsVideo && !isEnded),
            Slot(button: .microphone, isEnabled: !isEnded),
            Slot(button: .end, isEnabled: !isEnded),
        ]
        if hasOwnVideo {
            slots.insert(Slot(button: .flipCamera, isEnabled: !isEnded), at: 0)
        } else {
            slots.insert(Slot(button: .speaker, isEnabled: !isEnded && canSwitchAudioOutput), at: 0)
        }
        self.slots = slots

        var notices: [Notice] = []
        if !isEnded {
            if isSelfMuted {
                notices.append(.selfMuted)
            }
            if isPeerMuted {
                notices.append(.peerMuted)
            }
            if showsCameraOffNotice {
                notices.append(.cameraOff)
            }
            if isPeerBatteryLow {
                notices.append(.peerBatteryLow)
            }
        }
        self.notices = notices
    }

    public func isEnabled(_ button: Button) -> Bool {
        return self.slots.first(where: { $0.button == button })?.isEnabled ?? false
    }
}
