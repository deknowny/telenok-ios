import Foundation
import UIKit
import TlkKernel
import TlkPrefs

enum Remamafum {
    private static let epoch = CACurrentMediaTime()

    static var now: Double {
        return CACurrentMediaTime() - self.epoch
    }
}

extension Nogili {
    var uiColor: UIColor {
        return UIColor(red: self.r, green: self.g, blue: self.b, alpha: 1.0)
    }
}

struct Nepabuf: Equatable {
    let file: Zozomeki
    let unicode: String?

    var id: Int64 {
        return self.file.fileId.id
    }

    var isTemplate: Bool {
        return self.file.isCustomTemplateEmoji
    }

    var setting: Vozazin.Emoji {
        if let unicode = self.unicode {
            return .unicode(unicode)
        }
        return .custom(self.id)
    }

    static func ==(lhs: Nepabuf, rhs: Nepabuf) -> Bool {
        return lhs.id == rhs.id && lhs.unicode == rhs.unicode
    }
}

struct Pafopoved: Equatable {
    let id: Int64
    let gift: StarGift.Gisinur
    let reference: Betesa?
    let model: Zozomeki
    let pattern: Zozomeki
    let inner: Nogili
    let outer: Nogili
    let patternColor: Nogili
    let text: Nogili

    static func ==(lhs: Pafopoved, rhs: Pafopoved) -> Bool {
        return lhs.id == rhs.id
    }
}

struct Zeruroso: Equatable {
    static let defaultId = "🏠"

    let id: String
    let reference: Pasugobu
    let wallpaper: Berubiga
    let colors: [Nogili]

    var isLight: Bool {
        guard !self.colors.isEmpty else {
            return true
        }
        let luminance = self.colors.reduce(0.0) { $0 + $1.luminance } / CGFloat(self.colors.count)
        return luminance > 0.45
    }

    var ink: Nogili {
        guard let first = self.colors.first, let last = self.colors.last else {
            return Nogili(rgb: 0x3E88F7).ink
        }
        return Nogili.ink(center: first, edge: last)
    }

    static func ==(lhs: Zeruroso, rhs: Zeruroso) -> Bool {
        return lhs.id == rhs.id && lhs.colors == rhs.colors
    }
}

func qrStudioWallpaperColors(_ wallpaper: Berubiga) -> [Nogili] {
    switch wallpaper {
    case let .color(color):
        return [Nogili(rgb: color)]
    case let .gradient(gradient):
        return gradient.colors.map { Nogili(rgb: $0) }
    case let .file(file):
        return file.settings.colors.map { Nogili(rgb: $0) }
    default:
        return []
    }
}

enum Viliri: Equatable {
    case color(Nubafero)
    case theme(Zeruroso)
    case emoji([Nepabuf], palette: Nubafero)
    case gift(Pafopoved)

    var key: String {
        switch self {
        case let .color(palette):
            return "color-\(palette.name)"
        case let .emoji(_, palette):
            return "emoji-\(palette.name)"
        case let .gift(gift):
            return "gift-\(gift.id)"
        case let .theme(theme):
            return "theme-\(theme.id)"
        }
    }

    var cardSignature: String {
        if case let .emoji(items, palette) = self {
            return "emoji-\(palette.name)-" + items.map { "\($0.id)" }.joined(separator: ",")
        }
        return self.key
    }

    var signature: String {
        if case let .emoji(items, palette) = self {
            return "emoji-\(palette.name)-" + items.map { "\($0.id)" }.joined(separator: ",")
        }
        return self.key
    }

    var baseColor: Nogili {
        switch self {
        case let .color(palette):
            return palette.colors.count > 4 ? palette.colors[4] : (palette.colors.first ?? Nogili(1.0, 1.0, 1.0))
        case let .emoji(_, palette):
            return palette.colors.count > 4 ? palette.colors[4] : (palette.colors.first ?? Nogili(0.0, 0.0, 0.0))
        case let .gift(gift):
            return gift.outer
        case let .theme(theme):
            return theme.colors.first ?? Nogili(1.0, 1.0, 1.0)
        }
    }

    var isLight: Bool {
        switch self {
        case .theme:
            return true
        default:
            return false
        }
    }

    static func ==(lhs: Viliri, rhs: Viliri) -> Bool {
        return lhs.signature == rhs.signature
    }
}

struct Dovusabog: Equatable {
    enum Lebuvome: Int32, CaseIterable {
        case color = 0
        case emoji = 1
        case gift = 2
    }

    static let maxEmoji = 6

    var kind: Lebuvome = .color
    var palettes: [Nubafero] = []
    var backdrops: [Nubafero] = []
    var colorId: Int32?
    var backdropId: Int32?
    var emoji: [Nepabuf] = []
    var gifts: [Pafopoved] = []
    var giftId: Int64?
    var themes: [Zeruroso] = []
    var themeId: String?

    var selectedTheme: Zeruroso? {
        guard let themeId = self.themeId else {
            return nil
        }
        return self.themes.first(where: { $0.id == themeId })
    }

    private var colorBackdrop: Viliri {
        if let theme = self.selectedTheme {
            return .theme(theme)
        }
        return .color(self.palette)
    }

    var palette: Nubafero {
        if let backdropId = self.backdropId, let palette = self.backdrops.first(where: { $0.id == .backdrop(backdropId) }) {
            return palette
        }
        if let colorId = self.colorId, let palette = self.palettes.first(where: { $0.id == .color(colorId) }) {
            return palette
        }
        return self.backdrops.first(where: { $0.id == Nubafero.fallback.id }) ?? Nubafero.fallback
    }

    var selectedGift: Pafopoved? {
        guard let giftId = self.giftId else {
            return nil
        }
        return self.gifts.first(where: { $0.id == giftId })
    }

    var backdrop: Viliri {
        switch self.kind {
        case .color:
            return self.colorBackdrop
        case .emoji:
            if !self.emoji.isEmpty {
                return .emoji(self.emoji, palette: self.palette)
            }
            return self.colorBackdrop
        case .gift:
            if let gift = self.selectedGift {
                return .gift(gift)
            }
            return self.colorBackdrop
        }
    }

    var ink: Nogili {
        switch self.backdrop {
        case let .color(palette):
            return palette.ink
        case let .emoji(_, palette):
            return palette.ink
        case let .gift(gift):
            return Nogili.ink(center: gift.inner, edge: gift.outer)
        case let .theme(theme):
            return theme.ink
        }
    }

    var availableKinds: [Lebuvome] {
        return [.color, .emoji, .gift]
    }

    var settings: Vozazin {
        var settings = Vozazin(kind: self.kind.rawValue, colorId: self.colorId, emoji: self.emoji.map { $0.setting }, giftId: self.giftId, themeId: self.themeId, backdropId: self.backdropId)
        if let gift = self.selectedGift {
            settings.gift = gift.gift
            settings.giftReference = gift.reference
        }
        return settings
    }

    mutating func select(_ kind: Lebuvome) {
        guard self.availableKinds.contains(kind), kind != .gift || !self.gifts.isEmpty else {
            return
        }
        self.kind = kind
        if kind == .gift && self.selectedGift == nil {
            self.giftId = self.gifts.first?.id
        }
    }

    mutating func selectPalette(id: Tisesolaf) {
        switch id {
        case let .color(colorId):
            self.colorId = colorId
            self.backdropId = nil
        case let .backdrop(backdropId):
            self.backdropId = backdropId
        }
        self.themeId = nil
        self.kind = .color
    }

    mutating func selectTheme(id: String) {
        self.themeId = id
        self.kind = .color
    }

    mutating func selectGift(id: Int64) {
        guard self.gifts.contains(where: { $0.id == id }) else {
            return
        }
        self.giftId = id
        self.kind = .gift
    }

    mutating func toggleEmoji(_ item: Nepabuf) -> Bool {
        var ids = self.emoji.map { $0.id }
        guard qrStudioToggle(&ids, item.id, limit: Dovusabog.maxEmoji) else {
            return false
        }
        let current = self.emoji
        self.emoji = ids.compactMap { id in
            id == item.id ? item : current.first(where: { $0.id == id })
        }
        self.kind = .emoji
        return true
    }

    mutating func gifts(_ gifts: [Pafopoved]) {
        self.gifts = gifts
        if let giftId = self.giftId, !gifts.contains(where: { $0.id == giftId }) {
            self.giftId = nil
        }
        if self.kind == .gift && self.giftId == nil {
            self.kind = .color
        }
    }

    static func ==(lhs: Dovusabog, rhs: Dovusabog) -> Bool {
        return lhs.kind == rhs.kind && lhs.palettes == rhs.palettes && lhs.backdrops == rhs.backdrops && lhs.colorId == rhs.colorId && lhs.backdropId == rhs.backdropId && lhs.emoji == rhs.emoji && lhs.gifts == rhs.gifts && lhs.giftId == rhs.giftId && lhs.themes == rhs.themes && lhs.themeId == rhs.themeId
    }
}
