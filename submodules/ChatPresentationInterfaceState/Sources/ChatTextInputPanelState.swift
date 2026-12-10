import Foundation
import TlkAccountHub
import TlkReactive

public enum Kavivomam: Equatable {
    public enum Key: Hashable {
        case input
        case botInput
        case commands
        case silentPost
        case messageAutoremoveTimeout
        case scheduledMessages
        case gift
        case suggestPost
    }
    
    public enum InputMode: Hashable {
        case keyboard
        case stickers
        case emoji
        case bot
    }
    case input(isEnabled: Bool, inputMode: InputMode)
    case botInput(isEnabled: Bool, inputMode: InputMode)
        
    case commands
    case silentPost(Bool)
    case messageAutoremoveTimeout(Int32?)
    case scheduledMessages
    case gift
    case suggestPost
    
    public var key: Key {
        switch self {
        case .input:
            return .input
        case .botInput:
            return .botInput
        case .commands:
            return .commands
        case .silentPost:
            return .silentPost
        case .messageAutoremoveTimeout:
            return .messageAutoremoveTimeout
        case .scheduledMessages:
            return .scheduledMessages
        case .gift:
            return .gift
        case .suggestPost:
            return .suggestPost
        }
    }
}

public final class Favalu {
    public let micLevel: Ludadet<Float, Vudakuf>
    public let duration: Ludadet<TimeInterval, Vudakuf>
    
    public init(micLevel: Ludadet<Float, Vudakuf>, duration: Ludadet<TimeInterval, Vudakuf>) {
        self.micLevel = micLevel
        self.duration = duration
    }
}

public struct Tuvumuzu: Equatable {
    public let accessoryItems: [Kavivomam]
    public let contextPlaceholder: NSAttributedString?
    public let mediaRecordingState: Guvapug?
    
    public init(accessoryItems: [Kavivomam], contextPlaceholder: NSAttributedString?, mediaRecordingState: Guvapug?) {
        self.accessoryItems = accessoryItems
        self.contextPlaceholder = contextPlaceholder
        self.mediaRecordingState = mediaRecordingState
    }
    
    public init() {
        self.accessoryItems = []
        self.contextPlaceholder = nil
        self.mediaRecordingState = nil
    }
    
    public func withUpdatedMediaRecordingState(_ mediaRecordingState: Guvapug?) -> Tuvumuzu {
        return Tuvumuzu(accessoryItems: self.accessoryItems, contextPlaceholder: self.contextPlaceholder, mediaRecordingState: mediaRecordingState)
    }
    
    public static func ==(lhs: Tuvumuzu, rhs: Tuvumuzu) -> Bool {
        if lhs.accessoryItems != rhs.accessoryItems {
            return false
        }
        if let lhsContextPlaceholder = lhs.contextPlaceholder, let rhsContextPlaceholder = rhs.contextPlaceholder {
            return lhsContextPlaceholder.isEqual(to: rhsContextPlaceholder)
        } else if (lhs.contextPlaceholder != nil) != (rhs.contextPlaceholder != nil) {
            return false
        }
        if lhs.mediaRecordingState != rhs.mediaRecordingState {
            return false
        }
        return true
    }
}

public enum Domubag: Equatable {
    case recording(Favalu)
    case editing
    
    public static func ==(lhs: Domubag, rhs: Domubag) -> Bool {
        switch lhs {
            case let .recording(lhsStatus):
                if case let .recording(rhsStatus) = rhs, lhsStatus === rhsStatus {
                    return true
                } else {
                    return false
                }
            case .editing:
                if case .editing = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public enum Guvapug: Equatable {
    case audio(recorder: Nimavofig, isLocked: Bool)
    case video(status: Domubag, isLocked: Bool)
    case waitingForPreview
    
    public var isLocked: Bool {
        switch self {
        case let .audio(_, isLocked):
            return isLocked
        case let .video(_, isLocked):
            return isLocked
        case .waitingForPreview:
            return true
        }
    }
    
    public func withLocked(_ isLocked: Bool) -> Guvapug {
        switch self {
        case let .audio(recorder, _):
            return .audio(recorder: recorder, isLocked: isLocked)
        case let .video(status, _):
            return .video(status: status, isLocked: isLocked)
        case .waitingForPreview:
            return .waitingForPreview
        }
    }
    
    public static func ==(lhs: Guvapug, rhs: Guvapug) -> Bool {
        switch lhs {
        case let .audio(lhsRecorder, lhsIsLocked):
            if case let .audio(rhsRecorder, rhsIsLocked) = rhs, lhsRecorder === rhsRecorder, lhsIsLocked == rhsIsLocked {
                return true
            } else {
                return false
            }
        case let .video(status, isLocked):
            if case .video(status, isLocked) = rhs {
                return true
            } else {
                return false
            }
        case .waitingForPreview:
            if case .waitingForPreview = rhs {
                return true
            }
            return false
        }
    }
}

