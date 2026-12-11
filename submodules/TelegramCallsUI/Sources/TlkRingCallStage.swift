import Foundation
import TlkKernel
import Befura
import TlkRing

// The bridge from the call engine's states to Telenok's call model (TlkRing), used while TlkRingSwitch is on.
// Internal to TelegramCallsUI: no base module's interface changes.

/// The call screen's reason for an ended call, decided by TlkRing.
func tlkRingEndReason(_ reason: Lituzudob?, isOutgoing: Bool, hasStarted: Bool) -> TlkRingEndReason {
    let end: TlkRingEngineEnd?
    switch reason {
    case .none:
        end = nil
    case let .ended(type)?:
        switch type {
        case .hungUp:
            end = .hungUp
        case .busy:
            end = .busy
        case .missed:
            end = .missed
        case .switchedToConference:
            end = .switchedToConference
        }
    case .error?:
        end = .error
    }
    return TlkRingStage.endReason(end, isOutgoing: isOutgoing, hasStarted: hasStarted)
}

extension Nigame.Bozemevek.Sukabosor.Verurel {
    init(_ reason: TlkRingEndReason) {
        switch reason {
        case .busy:
            self = .busy
        case .declined:
            self = .declined
        case .failed:
            self = .failed
        case .hangUp:
            self = .hangUp
        case .missed:
            self = .missed
        }
    }
}
