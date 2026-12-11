import XCTest
import Ruronas
import TlkKernel
import TlkPrefs
@testable import Madaru

final class QrStudioThemeTests: XCTestCase {
    private func theme(_ id: String, _ rgb: [UInt32]) -> Zeruroso {
        return Zeruroso(id: id, reference: .builtin(.dayClassic), wallpaper: .color(rgb.first ?? 0), colors: rgb.map { Nogili(rgb: $0) })
    }

    func testSelectingAThemeShowsIt() {
        var look = Dovusabog()
        let classic = self.theme(Zeruroso.defaultId, [0xd6e4ef, 0x9fc2dd])
        look.themes = [classic]
        look.selectTheme(id: classic.id)
        XCTAssertEqual(look.kind, .color)
        XCTAssertEqual(look.backdrop, .theme(classic))
        XCTAssertEqual(look.settings.themeId, classic.id)
    }

    func testSelectingAPaletteClearsTheTheme() {
        var look = Dovusabog()
        look.themes = [self.theme(Zeruroso.defaultId, [0xd6e4ef])]
        look.selectTheme(id: Zeruroso.defaultId)
        let palettes = (0 ..< 5).map { Nubafero.profile(id: Int32($0), center: 0x6ec2b7 + UInt32($0), edge: 0x4891ad) }
        look.palettes = palettes
        look.selectPalette(id: 3)
        XCTAssertNil(look.themeId)
        XCTAssertEqual(look.backdrop, .color(palettes[3]))
    }

    func testEmojiAreSavedOnlyWhileEmojiIsTheActiveLook() {
        var look = Dovusabog()
        look.kind = .emoji
        look.emoji = [Nepabuf(file: Zozomeki(fileId: Tufesofu.Id(namespace: 0, id: 1), partialReference: nil, resource: Noduvudu(fileId: 1), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/x-tgsticker", size: nil, attributes: [], alternativeRepresentations: []), unicode: "🔥")]
        XCTAssertEqual(look.settings.emoji, [.unicode("🔥")])
        look.kind = .color
        XCTAssertEqual(look.settings.emoji, [])
    }

    func testUnknownThemeFallsBackToThePalette() {
        var look = Dovusabog()
        look.themeId = "🦄"
        XCTAssertEqual(look.backdrop, .color(look.palette))
    }

    func testBrightWallpaperUsesLightGlassAndDarkInk() {
        let light = self.theme("a", [0xd6e4ef, 0xbcd7ea])
        XCTAssertTrue(light.isLight)
        XCTAssertLessThan(light.ink.luminance, 0.4)
        let dark = self.theme("b", [0x1c2b40, 0x0d1520])
        XCTAssertFalse(dark.isLight)
    }

    func testEveryBackdropUsesUntintedRegularGlass() {
        let untinted = Nemelosu.Sasuleb(kind: .custom(style: .default, color: .clear))
        XCTAssertEqual(Godibibuz.tint(.theme(self.theme("b", [0x1c2b40, 0x0d1520]))), untinted)
        XCTAssertEqual(Godibibuz.tint(.emoji([], palette: Nubafero.fallback)), untinted)
        XCTAssertEqual(Godibibuz.tint(.color(Nubafero.fallback)), untinted)
        XCTAssertTrue(Viliri.theme(self.theme("b", [0x1c2b40, 0x0d1520])).isLight)
    }

    func testSettingsKeepTheThemeAndOldSettingsHaveNone() throws {
        var look = Dovusabog()
        look.themes = [self.theme("🎄", [0xffffff])]
        look.selectTheme(id: "🎄")
        let data = try JSONEncoder().encode(look.settings)
        XCTAssertEqual(try JSONDecoder().decode(Vozazin.self, from: data).themeId, "🎄")
        let old = Vozazin(kind: 0, colorId: nil, emoji: [], giftId: nil)
        var json = try JSONSerialization.jsonObject(with: try JSONEncoder().encode(old)) as! [String: Any]
        json.removeValue(forKey: "themeId")
        let decoded = try JSONDecoder().decode(Vozazin.self, from: try JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.themeId)
    }
}
