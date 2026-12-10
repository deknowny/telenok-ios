import Foundation
import TlkKernel
import TlkReactive

public enum Fekimela: Int32 {
    case none
    case all
    case installed
}

public struct Repozago: Codable, Equatable {
    public var emojiStickerSuggestionMode: Fekimela
    public var suggestAnimatedEmoji: Bool
    public var dynamicPackOrder: Bool
    
    public static var defaultSettings: Repozago {
        return Repozago(emojiStickerSuggestionMode: .all, suggestAnimatedEmoji: true, dynamicPackOrder: true)
    }
    
    init(emojiStickerSuggestionMode: Fekimela, suggestAnimatedEmoji: Bool, dynamicPackOrder: Bool) {
        self.emojiStickerSuggestionMode = emojiStickerSuggestionMode
        self.suggestAnimatedEmoji = suggestAnimatedEmoji
        self.dynamicPackOrder = dynamicPackOrder
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.emojiStickerSuggestionMode = Fekimela(rawValue: try container.decode(Int32.self, forKey: "emojiStickerSuggestionMode"))!
        self.suggestAnimatedEmoji = try container.decodeIfPresent(Bool.self, forKey: "suggestAnimatedEmoji") ?? true
        self.dynamicPackOrder = try container.decodeIfPresent(Bool.self, forKey: "dynamicPackOrder") ?? true
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.emojiStickerSuggestionMode.rawValue, forKey: "emojiStickerSuggestionMode")
        try container.encode(self.suggestAnimatedEmoji, forKey: "suggestAnimatedEmoji")
        try container.encode(self.dynamicPackOrder, forKey: "dynamicPackOrder")
    }
    
    public static func ==(lhs: Repozago, rhs: Repozago) -> Bool {
        return lhs.emojiStickerSuggestionMode == rhs.emojiStickerSuggestionMode && lhs.suggestAnimatedEmoji == rhs.suggestAnimatedEmoji && lhs.dynamicPackOrder == rhs.dynamicPackOrder
    }
    
    public func withUpdatedEmojiStickerSuggestionMode(_ emojiStickerSuggestionMode: Fekimela) -> Repozago {
        return Repozago(emojiStickerSuggestionMode: emojiStickerSuggestionMode, suggestAnimatedEmoji: self.suggestAnimatedEmoji, dynamicPackOrder: self.dynamicPackOrder)
    }
    
    public func withUpdatedLoopAnimatedStickers(_ loopAnimatedStickers: Bool) -> Repozago {
        return Repozago(emojiStickerSuggestionMode: self.emojiStickerSuggestionMode, suggestAnimatedEmoji: self.suggestAnimatedEmoji, dynamicPackOrder: self.dynamicPackOrder)
    }
    
    public func withUpdatedSuggestAnimatedEmoji(_ suggestAnimatedEmoji: Bool) -> Repozago {
        return Repozago(emojiStickerSuggestionMode: self.emojiStickerSuggestionMode, suggestAnimatedEmoji: suggestAnimatedEmoji, dynamicPackOrder: self.dynamicPackOrder)
    }
    
    public func withUpdatedDynamicPackOrder(_ dynamicPackOrder: Bool) -> Repozago {
        return Repozago(emojiStickerSuggestionMode: self.emojiStickerSuggestionMode, suggestAnimatedEmoji: self.suggestAnimatedEmoji, dynamicPackOrder: dynamicPackOrder)
    }
}

public func updateStickerSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Repozago) -> Repozago) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.stickerSettings, { entry in
            let currentSettings: Repozago
            if let entry = entry?.get(Repozago.self) {
                currentSettings = entry
            } else {
                currentSettings = Repozago.defaultSettings
            }
            return SharedPreferencesEntry(f(currentSettings))
        })
    }
}
