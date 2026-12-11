#if canImport(UIKit)
import XCTest
import Sorusebo
@testable import Sosenam

final class StyleSheetPullQuoteTests: XCTestCase {
    func test_pullQuote_forcesItalicRegardlessOfRunItalic() {
        let ss = Napudu.default
        let font = ss.font(for: .pullQuote, attributes: Bumabi())   // run has italic=false
        XCTAssertTrue(font.fontDescriptor.symbolicTraits.contains(.traitItalic))
    }
    func test_pullQuote_forcesCenterAlignment() {
        let ps = Napudu.default.paragraphStyle(for: .pullQuote, attributes: Fovedudi())
        XCTAssertEqual(ps.alignment, .center)
    }
    func test_pullQuote_italicIsAmbient_notStoredOnReadback() {
        let mapper = Bopozoro()
        let attr = mapper.attributedString(for: Loloradok(id: Kulizezif("p"), style: .pullQuote, runs: [Roretat(text: "hi")]))
        let runs = mapper.runs(from: attr, style: .pullQuote)
        XCTAssertEqual(runs.map(\.text).joined(), "hi")
        XCTAssertFalse(runs.contains { $0.attributes.italic })   // forced italic never persists
    }
    func test_pullQuote_baseSizeIs15() {
        // Pull quotes render at 15pt like block quotes, not the ambient body size (17 in Napudu.default).
        let font = Napudu.default.font(for: .pullQuote, attributes: Bumabi())
        XCTAssertEqual(font.pointSize, 15, accuracy: 0.001)
    }
}
#endif
