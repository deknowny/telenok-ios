import Foundation
import TlkRing

// The call screen's state as Telenok's call model (TlkRing) sees it, used while TlkRingSwitch is on.
// Internal to CallScreen: the module's interface does not change.

extension TlkRingStage {
    init(_ state: Nigame.Bozemevek.Rutelituv) {
        switch state {
        case .requesting:
            self = .requesting
        case .ringing:
            self = .ringing
        case .connecting:
            self = .connecting
        case .reconnecting:
            self = .reconnecting
        case let .active(activeState):
            self = .active(startTime: activeState.startTime, quality: activeState.signalInfo.quality)
        case let .terminated(terminatedState):
            self = .ended(reason: TlkRingEndReason(terminatedState.reason), duration: terminatedState.duration)
        }
    }
}

extension TlkRingEndReason {
    init(_ reason: Nigame.Bozemevek.Sukabosor.Verurel) {
        switch reason {
        case .missed:
            self = .missed
        case .hangUp:
            self = .hangUp
        case .failed:
            self = .failed
        case .busy:
            self = .busy
        case .declined:
            self = .declined
        }
    }
}
