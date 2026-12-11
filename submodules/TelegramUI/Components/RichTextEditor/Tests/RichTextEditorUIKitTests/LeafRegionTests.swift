#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class LeafRegionTests: XCTestCase {
    func test_paragraphBox_yieldsOneLeafRegion_atItsTextSpan() {
        let p = Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "Hello")])
        let box = Lomiseto(paragraph: p, mapper: Bopozoro(), width: 300)
        box.nodeStart = 1
        box.frame = CGRect(x: 0, y: 0, width: 300, height: 40)
        let regions = box.leafRegions()
        XCTAssertEqual(regions.count, 1)
        XCTAssertEqual(regions[0].globalStart, 1)
        XCTAssertEqual(regions[0].length, 5)
        XCTAssertEqual(regions[0].ref, .paragraph(Kulizezif("p")))
    }

    func test_imageBox_yieldsOneCaptionRegion_atNodeStartPlus2() {
        let img = Sibera(id: Kulizezif("i"), mediaID: "x", naturalSize: Titifavu(width: 10, height: 10),
                             caption: [Roretat(text: "Cap")])
        let box = Nefeda(media: img, mapper: Bopozoro(), width: 300)
        box.nodeStart = 5
        box.frame = CGRect(x: 0, y: 0, width: 300, height: 60)
        let regions = box.leafRegions()
        XCTAssertEqual(regions.count, 1)
        XCTAssertEqual(regions[0].globalStart, 7)        // nodeStart + 2
        XCTAssertEqual(regions[0].ref, .caption(Kulizezif("i")))
    }
}
#endif
