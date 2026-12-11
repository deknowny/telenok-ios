#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class BlockBoxTests: XCTestCase {
    func test_buildsAndRoundTripsParagraph() {
        let p = Loloradok(id: Kulizezif("p1"), style: .heading2, runs: [
            Roretat(text: "Hi "),
            Roretat(text: "bold", attributes: Bumabi(bold: true)),
        ])
        let box = Lomiseto(paragraph: p, mapper: Bopozoro(), width: 300)
        XCTAssertEqual(box.length, 7)
        XCTAssertGreaterThan(box.height, 0)
        let out = box.currentParagraph()
        XCTAssertEqual(out.style, .heading2)
        XCTAssertEqual(out.runs.map(\.text).joined(), "Hi bold")
        XCTAssertTrue(out.runs.last?.attributes.bold ?? false)
    }
}

extension BlockBoxTests {
    private func boldBox(text: String) -> Lomiseto {
        let mapper = Bopozoro()
        let p = Loloradok(id: Kulizezif("p"), runs: [Roretat(text: text)])
        return Lomiseto(paragraph: p, mapper: mapper, width: 200)
    }

    func test_applyDisplayOverride_setsParagraphAlignmentOnDisplayOnly() {
        let box = boldBox(text: "Hi")
        box.applyDisplayOverride(alignment: .center, forceBold: false, mapper: Bopozoro())
        // Display layout reflects center alignment...
        let ps = box.layout.attributedString.attribute(.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle
        XCTAssertEqual(ps?.alignment, .center)
        // ...but the model's own paragraph alignment is unchanged (round-trip clean).
        XCTAssertEqual(box.currentParagraph().paragraph.alignment, .natural)
    }

    func test_applyDisplayOverride_forceBoldAddsBoldTraitOnDisplay() {
        let box = boldBox(text: "Hi")
        box.applyDisplayOverride(alignment: .left, forceBold: true, mapper: Bopozoro())
        let font = box.layout.attributedString.attribute(.font, at: 0, effectiveRange: nil) as! UIFont
        XCTAssertTrue(font.fontDescriptor.symbolicTraits.contains(.traitBold))
    }

    func test_applyDisplayOverride_nonBoldLeavesFontUntouched() {
        let box = boldBox(text: "Hi")
        let before = box.layout.attributedString.attribute(.font, at: 0, effectiveRange: nil) as! UIFont
        box.applyDisplayOverride(alignment: .left, forceBold: false, mapper: Bopozoro())
        let after = box.layout.attributedString.attribute(.font, at: 0, effectiveRange: nil) as! UIFont
        XCTAssertFalse(after.fontDescriptor.symbolicTraits.contains(.traitBold))
        XCTAssertEqual(before.pointSize, after.pointSize)
    }
}
#endif
