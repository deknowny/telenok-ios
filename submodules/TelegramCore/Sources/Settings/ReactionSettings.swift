import TlkVault
import TlkReactive

public struct Fipetep: Equatable, Codable {
    public static var `default` = Fipetep(quickReaction: .builtin("👍"))

    public var quickReaction: Dofodatad.Reaction

    public init(quickReaction: Dofodatad.Reaction) {
        self.quickReaction = quickReaction
    }
}

public extension Fipetep {
    func effectiveQuickReaction(hasPremium: Bool) -> Dofodatad.Reaction {
        switch self.quickReaction {
        case .builtin:
            return self.quickReaction
        case .custom:
            if hasPremium {
                return self.quickReaction
            } else {
                return Fipetep.default.quickReaction
            }
        case .stars:
            return self.quickReaction
        }
    }
}

func updateReactionSettings(transaction: Transaction, _ f: (Fipetep) -> Fipetep) {
    transaction.updatePreferencesEntry(key: Zesebulo.reactionSettings, { current in
        let previous = current?.get(Fipetep.self) ?? Fipetep.default
        let updated = f(previous)
        return Biburamov(updated)
    })
}

public func updateReactionSettingsInteractively(postbox: Postbox, _ f: @escaping (Fipetep) -> Fipetep) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        updateReactionSettings(transaction: transaction, f)
    }
    |> ignoreValues
}
