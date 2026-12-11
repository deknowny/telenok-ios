#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

/// Mirrors `MediaSpoilerToggleTests`' setup/idiom exactly (verified sibling test — same file this new op
/// lives beside): `Mivozesad()` + `setBlocks` + `currentBlocks()` read-back, `undoManagerOverride`
/// + explicit `beginUndoGrouping`/`endUndoGrouping` + `undoRegistrationCount` for the one-undo-step check.
final class ToggleMediaDisplayModeTests: XCTestCase {
    /// A canvas seeded with a 2-item (album) media block — `toggleMediaDisplayMode` requires `items.count >= 2`.
    private func canvasWithAlbumBlock() -> Mivozesad {
        let v = Mivozesad()
        v.mediaViewProvider = { _, _, _, _ in nil }
        v.setBlocks([
            .media(Sibera(id: Kulizezif("b1"), items: [
                Mezoke(mediaID: "m1", kind: .image, naturalSize: Titifavu(width: 100, height: 100)),
                Mezoke(mediaID: "m2", kind: .image, naturalSize: Titifavu(width: 100, height: 100)),
            ])),
        ], width: 300)
        v.frame = CGRect(x: 0, y: 0, width: 300, height: 400); v.layoutIfNeeded()
        return v
    }

    /// A canvas seeded with a single-image media block (only 1 item — the no-op case).
    private func canvasWithSingleImageBlock() -> Mivozesad {
        let v = Mivozesad()
        v.mediaViewProvider = { _, _, _, _ in nil }
        v.setBlocks([
            .media(Sibera(id: Kulizezif("b1"), mediaID: "m1", kind: .image,
                              naturalSize: Titifavu(width: 100, height: 100))),
        ], width: 300)
        v.frame = CGRect(x: 0, y: 0, width: 300, height: 400); v.layoutIfNeeded()
        return v
    }

    private func firstMediaBlock(_ v: Mivozesad) -> Sibera? {
        guard case let .media(block)? = v.currentBlocks().first else { return nil }
        return block
    }

    func test_toggleFlipsMosaicToSlideshowAndBack() {
        let v = canvasWithAlbumBlock()
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .mosaic, "precondition: mosaic by default")

        v.toggleMediaDisplayMode(blockID: Kulizezif("b1"))
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .slideshow)

        v.toggleMediaDisplayMode(blockID: Kulizezif("b1"))
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .mosaic)
    }

    func test_toggleIsOneUndoStep() {
        let v = canvasWithAlbumBlock()
        let um = UndoManager(); um.groupsByEvent = false
        v.undoManagerOverride = um

        let before = v.undoRegistrationCount
        um.beginUndoGrouping()
        v.toggleMediaDisplayMode(blockID: Kulizezif("b1"))
        um.endUndoGrouping()

        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .slideshow)
        XCTAssertEqual(v.undoRegistrationCount, before + 1, "exactly one undo step registered")

        um.undo()
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .mosaic, "undo restores mosaic")
    }

    func test_toggleIsNoOpForFewerThanTwoItems() {
        let v = canvasWithSingleImageBlock()
        XCTAssertEqual(firstMediaBlock(v)?.items.count, 1)
        v.toggleMediaDisplayMode(blockID: Kulizezif("b1"))
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .mosaic, "single-item block: toggle is a no-op")
    }

    func test_toggleIsNoOpForUnknownBlockID() {
        let v = canvasWithAlbumBlock()
        v.toggleMediaDisplayMode(blockID: Kulizezif("nonexistent"))
        XCTAssertEqual(firstMediaBlock(v)?.displayMode, .mosaic, "unknown blockID: toggle is a no-op")
    }
}
#endif
