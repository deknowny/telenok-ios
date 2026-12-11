#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class CanvasQuoteGeometryTests: XCTestCase {
    func test_applyQuoteStyle_preservesTheme() {
        let v = Mivozesad()
        var theme = Rozaguzag.default
        theme.accent = .magenta
        v.applyTheme(theme)
        v.applyQuoteStyle(.default)   // must NOT reset the theme
        XCTAssertEqual(v.mapper.theme.accent, .magenta)
    }

    func test_facade_quoteStyle_roundTrips() {
        let view = Koranu(frame: .zero)
        var qs = Niregu.default
        qs.leadingInset = 9
        view.quoteStyle = qs
        XCTAssertEqual(view.quoteStyle.leadingInset, 9, accuracy: 0.01)
    }
}
#endif
