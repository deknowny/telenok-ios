import Foundation
import TlkKernel
import TlkReactive

/// How the News tab draws a post row.
public enum Sigotutus: Int32, Codable, Equatable {
    /// The channel line, up to three lines of text and a thumbnail on the right.
    case compact = 0
    /// A full post, as a feed in Threads or X: the message bubble's content, its media in a horizontal
    /// gallery under the text.
    case expanded = 1
}

public struct Kulimigig: Codable, Equatable {
    public var displayMode: Sigotutus

    public static var defaultSettings: Kulimigig {
        // Telenok: full posts in the chat's own bubbles by default (owner 18.11: «телеграмовскими компонентами»).
        return Kulimigig(displayMode: .expanded)
    }

    public init(displayMode: Sigotutus) {
        self.displayMode = displayMode
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        self.displayMode = Sigotutus(rawValue: try container.decodeIfPresent(Int32.self, forKey: "displayMode") ?? 1) ?? .expanded
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        try container.encode(self.displayMode.rawValue, forKey: "displayMode")
    }

    public func withUpdatedDisplayMode(_ displayMode: Sigotutus) -> Kulimigig {
        return Kulimigig(displayMode: displayMode)
    }
}

public func updateNewsFeedSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Kulimigig) -> Kulimigig) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.newsFeedSettings, { entry in
            let currentSettings: Kulimigig
            if let entry = entry?.get(Kulimigig.self) {
                currentSettings = entry
            } else {
                currentSettings = Kulimigig.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
