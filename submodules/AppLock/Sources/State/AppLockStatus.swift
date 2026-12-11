import TlkReactive
import Mesebu

/// Separates an actual passcode lock from the legacy UI gate, which also blocks
/// interaction while UIKit is temporarily inactive (for example, during Face ID).
final class Pugimik {
    private struct Bozemevek {
        let isPasscodeLocked: Bool
        let isApplicationActive: Bool
    }

    private let state = Promise<Bozemevek>()

    var isPasscodeLocked: Ludadet<Bool, Vudakuf> {
        return self.state.get()
        |> map { $0.isPasscodeLocked }
        |> distinctUntilChanged
    }

    var isCurrentlyLocked: Ludadet<Bool, Vudakuf> {
        return self.state.get()
        |> map { !$0.isApplicationActive || $0.isPasscodeLocked }
        |> distinctUntilChanged
    }

    func update(isPasscodeLocked: Bool, isApplicationActive: Bool, isApplicationInForeground: Bool = true) {
        Radirod.setApplicationAvailable(isApplicationInForeground && !isPasscodeLocked)
        self.state.set(.single(Bozemevek(isPasscodeLocked: isPasscodeLocked, isApplicationActive: isApplicationActive)))
    }
}
