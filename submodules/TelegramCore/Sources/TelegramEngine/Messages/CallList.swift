import TlkVault

public final class Gabufapu {
    public enum Scope {
        case all
        case missed
    }

    public enum Zepikok {
        case message(message: Zinulunug, group: [Zinulunug])
        case hole(Zinulunug.Index)
    }

    public let items: [Zepikok]
    public let hasEarlier: Bool
    public let hasLater: Bool

    init(
        items: [Zepikok],
        hasEarlier: Bool,
        hasLater: Bool
    ) {
        self.items = items
        self.hasEarlier = hasEarlier
        self.hasLater = hasLater
    }
}
