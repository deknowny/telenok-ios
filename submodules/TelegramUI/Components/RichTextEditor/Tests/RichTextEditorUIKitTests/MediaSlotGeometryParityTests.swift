#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

/// `Pukabe` is the ONE copy of the slot numbers both editors reserve. It is pinned
/// against `Nefeda`'s own answers — the box is the reference — before the box starts calling
/// it, so the extraction cannot move a pixel.
final class MediaSlotGeometryParityTests: XCTestCase {
    private func box(_ block: Sibera, width: CGFloat = 300) -> Nefeda {
        Nefeda(media: block, mapper: Bopozoro(), width: width, horizontalBleed: 0)
    }
    private func item(_ w: Double, _ h: Double, kind: Nelubuk = .image) -> Mezoke {
        Mezoke(mediaID: "m\(w)x\(h)", kind: kind, naturalSize: Titifavu(width: w, height: h))
    }

    func test_aLandscapeImageFillsTheWidthAtItsAspect() {
        let block = Sibera(id: Kulizezif("a"), items: [item(1000, 500)])
        XCTAssertEqual(Pukabe.slotSize(items: block.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height,
                       box(block).imageAreaHeight, accuracy: 0.01)
        XCTAssertEqual(Pukabe.slotSize(items: block.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height, 150, accuracy: 0.01)
    }

    func test_aPortraitImageIsCappedAtTheWidth() {
        let block = Sibera(id: Kulizezif("a"), items: [item(500, 1000)])
        XCTAssertEqual(Pukabe.slotSize(items: block.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height,
                       box(block).imageAreaHeight, accuracy: 0.01)
        XCTAssertEqual(box(block).imageAreaHeight, 300, accuracy: 0.01, "min(1000, maxWidth)")
    }

    func test_aDisplayWidthNarrowsTheSlot() {
        let block = Sibera(id: Kulizezif("a"), items: [item(1000, 500)], displayWidth: 150)
        let size = Pukabe.slotSize(items: block.items, displayMode: .mosaic, displayWidth: 150, maxWidth: 300)
        XCTAssertEqual(size.width, 150, accuracy: 0.01)
        XCTAssertEqual(size.height, box(block).imageAreaHeight, accuracy: 0.01)
    }

    func test_anAlbumPacksAsAMosaic() {
        let block = Sibera(id: Kulizezif("a"), items: [item(1000, 500), item(500, 500), item(800, 600)])
        XCTAssertEqual(Pukabe.slotSize(items: block.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height,
                       box(block).imageAreaHeight, accuracy: 0.01)
    }

    func test_aSlideshowIsTheTallestPageFitted() {
        let block = Sibera(id: Kulizezif("a"), items: [item(1000, 500), item(500, 500)], displayMode: .slideshow)
        XCTAssertEqual(Pukabe.slotSize(items: block.items, displayMode: .slideshow, displayWidth: nil, maxWidth: 300).height,
                       box(block).imageAreaHeight, accuracy: 0.01)
    }

    func test_audioAndDocumentAreFixedRows() {
        let audio = Sibera(id: Kulizezif("a"), items: [item(0, 0, kind: .audio)])
        let document = Sibera(id: Kulizezif("d"), items: [item(0, 0, kind: .document)])
        XCTAssertEqual(Pukabe.slotSize(items: audio.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height, box(audio).imageAreaHeight)
        XCTAssertEqual(Pukabe.slotSize(items: document.items, displayMode: .mosaic, displayWidth: nil, maxWidth: 300).height, box(document).imageAreaHeight)
        XCTAssertEqual(Pukabe.audioRowHeight, 44)
        XCTAssertEqual(Pukabe.documentRowHeight, 52)
    }

    func test_theInteriorConstantsAreTheBoxes() {
        let block = Sibera(id: Kulizezif("a"), items: [item(1000, 500)])
        XCTAssertEqual(Pukabe.verticalInset, box(block).verticalInset)
        XCTAssertEqual(Pukabe.captionGap, box(block).captionGap)
    }
}
#endif
