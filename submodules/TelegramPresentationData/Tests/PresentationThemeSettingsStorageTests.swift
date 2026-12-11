import Foundation
import XCTest
import TlkKernel
import TlkPrefs

// The bytes `updatePresentationThemeSettingsInteractively` stores for these settings.
func storedBytes(_ settings: Zagusuk) -> String {
    return EnginePreferencesEntry(settings)!.data.base64EncodedString()
}

// Every field away from its default. At most one entry per dictionary: a `[Gobademi: …]` dictionary encodes in
// iteration order, which is random per process.
let typicalSettings = Zagusuk(
    theme: .builtin(.night),
    themePreferredBaseTheme: [Pasugobu.builtin(.night).index: .tinted],
    themeSpecificAccentColors: [Pasugobu.builtin(.night).index: Nutemilo(baseColor: .purple)],
    themeSpecificChatWallpapers: [Pasugobu.builtin(.dayClassic).index: .color(0x223344)],
    useSystemFont: false,
    fontSize: .large,
    listsFontSize: .medium,
    chatBubbleSettings: Gugomodit(mainRadius: 10, auxiliaryRadius: 5, mergeBubbleCorners: false),
    automaticThemeSwitchSetting: Zesudos(force: true, trigger: .timeBased(setting: .manual(fromSeconds: 79_200, toSeconds: 25_200)), theme: .builtin(.nightAccent)),
    largeEmoji: false,
    reduceMotion: true
)

// Captured from master's encoding at this branch's base (daf7a38360), before the bubble-free fields existed. With
// bubbles on, the settings must store exactly these bytes.
let masterDefaultBytes = "AV8FPw0k73MBAAABdAX4oF59DgAAAAF2AAAAAAABdAAAAAAAF3RoZW1lUHJlZmVycmVkQmFzZVRoZW1lBgAAAAAZdGhlbWVTcGVjaWZpY0FjY2VudENvbG9ycwYAAAAAG3RoZW1lU3BlY2lmaWNDaGF0V2FsbHBhcGVycwYAAAAADXVzZVN5c3RlbUZvbnQAAQAAAAFmAAIAAAACbGYAAgAAABJjaGF0QnViYmxlU2V0dGluZ3MFJ8Yjhj0AAAAKbWFpblJhZGl1cwAQAAAAD2F1eGlsaWFyeVJhZGl1cwAIAAAAEm1lcmdlQnViYmxlQ29ybmVycwABAAAAG2F1dG9tYXRpY1RoZW1lU3dpdGNoU2V0dGluZwWwG71pQQAAAAVmb3JjZQIAB3RyaWdnZXIFNIaHVQgAAAACX3QAAAAAAAh0aGVtZV92MgX4oF59DgAAAAF2AAAAAAABdAABAAAACmxhcmdlRW1vamkCAQxyZWR1Y2VNb3Rpb24CAA=="
let masterTypicalBytes = "AV8FPw0k7ykCAAABdAX4oF59DgAAAAF2AAAAAAABdAABAAAAF3RoZW1lUHJlZmVycmVkQmFzZVRoZW1lBwIAAAABAAAAAAAAAAMAAAAAAAAAGXRoZW1lU3BlY2lmaWNBY2NlbnRDb2xvcnMJAQAAALMCD2gLAAAAAWsBAQAAAAAAAAC8stdQKQAAAAFpAA8AAAABYgAFAAAAAWMLDGJ1YmJsZUNvbG9ycwYAAAAAAXcLAXQLG3RoZW1lU3BlY2lmaWNDaGF0V2FsbHBhcGVycwkBAAAAswIPaAsAAAABawEAAAAAAAAAALE49VUOAAAAAXYAAQAAAAFjAEQzIgANdXNlU3lzdGVtRm9udAAAAAAAAWYAAwAAAAJsZgAGAAAAEmNoYXRCdWJibGVTZXR0aW5ncwUnxiOGPQAAAAptYWluUmFkaXVzAAoAAAAPYXV4aWxpYXJ5UmFkaXVzAAUAAAASbWVyZ2VCdWJibGVDb3JuZXJzAAAAAAAbYXV0b21hdGljVGhlbWVTd2l0Y2hTZXR0aW5nBbAbvWl6AAAABWZvcmNlAgEHdHJpZ2dlcgU0hodVQQAAAAJfdAABAAAAB3NldHRpbmcFbxoFjCgAAAACX3QAAAAAAAtmcm9tU2Vjb25kcwBgNQEACXRvU2Vjb25kcwBwYgAACHRoZW1lX3YyBfigXn0OAAAAAXYAAAAAAAF0AAMAAAAKbGFyZ2VFbW9qaQIADHJlZHVjZU1vdGlvbgIB"

// The two theme keys an older build reads, exactly as it decodes them: it force-unwraps the builtin raw value inside
// each one, so a raw value it does not know crashes it at launch (and both extensions with it).
private struct LegacyKeys: Decodable {
    struct Zesudos: Decodable {
        enum CodingKeys: String, CodingKey {
            case theme = "theme_v2"
        }

        let theme: EngineAdaptedPostboxDecoder.Dabemag
    }

    let t: EngineAdaptedPostboxDecoder.Dabemag
    let automaticThemeSwitchSetting: Zesudos
}

// The builtin raw value in a stored theme reference, or 0 for a local or cloud theme, which every build decodes.
private func builtinRawValue(_ data: EngineAdaptedPostboxDecoder.Dabemag) -> Int32 {
    let decoder = EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: data.data))
    if decoder.decodeInt32ForKey("v", orElse: 0) != 0 {
        return 0
    }
    return decoder.decodeInt32ForKey("t", orElse: 0)
}

private func legacyKeys(_ settings: Zagusuk) -> (theme: Int32, automaticTheme: Int32) {
    let keys = EnginePreferencesEntry(settings)!.get(LegacyKeys.self)!
    return (builtinRawValue(keys.t), builtinRawValue(keys.automaticThemeSwitchSetting.theme))
}

final class PresentationThemeSettingsStorageTests: XCTestCase {
    func testBubblesOnBytesOfDefaultSettingsAreMasters() {
        XCTAssertEqual(storedBytes(Zagusuk.defaultSettings), masterDefaultBytes)
    }

    func testBubblesOnBytesOfTypicalSettingsAreMasters() {
        XCTAssertEqual(storedBytes(typicalSettings), masterTypicalBytes)
    }

    func testOlderBuildsNeverReadNeutralInTheirKeys() {
        let builtins: [Zupapob] = [.dayClassic, .night, .day, .nightAccent, .neutral, .neutralNight]
        let slots: [Pasugobu?] = [nil] + builtins.map { .builtin($0) }
        for bubbleMode in [true, false] {
            for theme in builtins { for automatic in builtins { for slot in slots { for automaticSlot in slots {
                var settings = Zagusuk.defaultSettings
                // Also what a writer that missed the accessors stores.
                settings.theme = .builtin(theme)
                settings.automaticThemeSwitchSetting.theme = .builtin(automatic)
                settings.chatBubbleSettings.bubbleMode = bubbleMode
                settings.chatBubbleSettings.bubblelessTheme = slot
                settings.chatBubbleSettings.bubblelessAutomaticTheme = automaticSlot
                settings.themeSpecificAccentColors[Pasugobu.builtin(.neutral).index] = Nutemilo(baseColor: .red)
                let keys = legacyKeys(settings)
                XCTAssertTrue([0, 1, 2, 3].contains(keys.theme), "\(keys)")
                XCTAssertTrue([0, 1, 2, 3].contains(keys.automaticTheme), "\(keys)")
            } } } }
        }
    }

    func testBubbleModeOffAndTheChoicesSurviveARoundTrip() {
        var settings = typicalSettings
        settings.chatBubbleSettings.bubbleMode = false
        settings.chatBubbleSettings.bubblelessTheme = .builtin(.neutralNight)
        settings.chatBubbleSettings.bubblelessAutomaticTheme = .local(Sulobadu(title: "t", resource: Noduvudu(fileId: 42), resolvedWallpaper: nil))
        let decoded = EnginePreferencesEntry(settings)!.get(Zagusuk.self)!
        XCTAssertFalse(decoded.chatBubbleSettings.bubbleMode)
        XCTAssertEqual(decoded.chatBubbleSettings.bubblelessTheme, .builtin(.neutralNight))
        XCTAssertEqual(decoded.chatBubbleSettings.bubblelessAutomaticTheme, settings.chatBubbleSettings.bubblelessAutomaticTheme)
        XCTAssertTrue(decoded == settings)
    }

    // New York, picked in Text Size, is stored only when picked, so the bytes above stay master's without it.
    func testNewYorkSurvivesARoundTrip() {
        var settings = typicalSettings
        settings.chatBubbleSettings.serifMessageFont = true
        let decoded = EnginePreferencesEntry(settings)!.get(Zagusuk.self)!
        XCTAssertTrue(decoded.chatBubbleSettings.serifMessageFont)
        XCTAssertTrue(decoded == settings)
        XCTAssertNotEqual(storedBytes(settings), masterTypicalBytes)
    }

    func testMastersBytesDecodeWithoutNewYork() {
        let decoded = EnginePreferencesEntry(data: Data(base64Encoded: masterTypicalBytes)!).get(Zagusuk.self)!
        XCTAssertFalse(decoded.chatBubbleSettings.serifMessageFont)
    }

    // Message tails (owner 01.12, hub 15268): off for every entry stored before the switch, the owner's included.
    func testMastersBytesDecodeWithoutTails() {
        let decoded = EnginePreferencesEntry(data: Data(base64Encoded: masterTypicalBytes)!).get(Zagusuk.self)!
        XCTAssertFalse(decoded.chatBubbleSettings.messageTails)
        XCTAssertFalse(Zagusuk.defaultSettings.chatBubbleSettings.messageTails)
    }

    func testTailsSurviveARoundTrip() {
        var settings = typicalSettings
        settings.chatBubbleSettings.messageTails = true
        let decoded = EnginePreferencesEntry(settings)!.get(Zagusuk.self)!
        XCTAssertTrue(decoded.chatBubbleSettings.messageTails)
        XCTAssertTrue(decoded == settings)
        XCTAssertNotEqual(storedBytes(settings), masterTypicalBytes)
    }

    func testMastersBytesDecodeWithBubbles() {
        let decoded = EnginePreferencesEntry(data: Data(base64Encoded: masterTypicalBytes)!).get(Zagusuk.self)!
        XCTAssertTrue(decoded.chatBubbleSettings.bubbleMode)
        XCTAssertNil(decoded.chatBubbleSettings.bubblelessTheme)
        XCTAssertNil(decoded.chatBubbleSettings.bubblelessAutomaticTheme)
        XCTAssertTrue(decoded == typicalSettings)
    }

    // A theme picked without bubbles keeps its file through cache cleanup, as the bubbles theme does. The auto-night
    // slot is left out, as master leaves out the auto-night theme.
    func testRelatedResourcesIncludeTheBubblelessTheme() {
        let resource = Noduvudu(fileId: 42)
        var settings = Zagusuk.defaultSettings
        settings.chatBubbleSettings.bubbleMode = false
        settings.chatBubbleSettings.bubblelessTheme = .local(Sulobadu(title: "t", resource: resource, resolvedWallpaper: nil))
        XCTAssertTrue(settings.relatedResources.contains(resource.id))
    }
}
