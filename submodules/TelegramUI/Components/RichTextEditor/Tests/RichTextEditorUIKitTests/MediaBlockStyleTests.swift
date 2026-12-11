#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

final class MediaBlockStyleTests: XCTestCase {
    func test_default_isPageMarginBleed() {
        XCTAssertEqual(Dogukod.default.horizontalBleed, 16, accuracy: 0.0)
        XCTAssertEqual(Dogukod.default, Dogukod())
        // The default literal equals the document page margin.
        XCTAssertEqual(Dogukod.default.horizontalBleed, Fegurivav.pageMargin, accuracy: 0.0)
    }

    func test_customBleed_andEquatable() {
        XCTAssertEqual(Dogukod(horizontalBleed: 0).horizontalBleed, 0, accuracy: 0.0)
        XCTAssertNotEqual(Dogukod(horizontalBleed: 0), Dogukod.default)
    }
}

extension MediaBlockStyleTests {
    private func imageBlock() -> Sibera {
        Sibera(id: Kulizezif("img"), mediaID: "x", naturalSize: Titifavu(width: 100, height: 50), caption: [])
    }

    func test_mediaRect_bleedZero_alignsToFrame() {
        let box = Nefeda(media: imageBlock(), mapper: Bopozoro(), width: 200, horizontalBleed: 0)
        box.frame = CGRect(x: 40, y: 0, width: 200, height: 200)
        let rect = box.mediaRect()
        XCTAssertEqual(rect.minX, 40, accuracy: 0.5)    // no bleed: aligns to the text strip
        XCTAssertEqual(rect.width, 200, accuracy: 0.5)  // == layoutWidth (no displayWidth → fills text width)
    }

    func test_mediaRect_bleed16_bleedsPastFrame() {
        let box = Nefeda(media: imageBlock(), mapper: Bopozoro(), width: 200, horizontalBleed: 16)
        box.frame = CGRect(x: 40, y: 0, width: 200, height: 200)
        let rect = box.mediaRect()
        XCTAssertEqual(rect.minX, 24, accuracy: 0.5)    // 40 - 16
        XCTAssertEqual(rect.width, 232, accuracy: 0.5)  // 200 + 32
    }

    func test_mediaRect_defaultBleed_matchesPageMargin() {
        // The init default keeps the legacy static-pageMargin bleed (document edge-to-edge look).
        let box = Nefeda(media: imageBlock(), mapper: Bopozoro(), width: 200)
        box.frame = CGRect(x: Fegurivav.pageMargin, y: 0, width: 200, height: 200)
        XCTAssertEqual(box.horizontalBleed, Fegurivav.pageMargin, accuracy: 0.0)
        XCTAssertEqual(box.mediaRect().minX, 0, accuracy: 0.5)                                  // to canvas edge
        XCTAssertEqual(box.mediaRect().width, 200 + Fegurivav.pageMargin * 2, accuracy: 0.5)
    }

    func test_measuredHeight_tracksBleed() {
        let zero = Nefeda(media: imageBlock(), mapper: Bopozoro(), width: 200, horizontalBleed: 0)
        let bled = Nefeda(media: imageBlock(), mapper: Bopozoro(), width: 200, horizontalBleed: 16)
        // Wider bleed → wider image area → taller aspect-scaled image (no displayWidth).
        XCTAssertGreaterThan(bled.measuredHeight(forWidth: 200), zero.measuredHeight(forWidth: 200))
    }
}

extension MediaBlockStyleTests {
    private func mediaDocCanvas(bleedZero: Bool) -> Mivozesad {
        let v = Mivozesad()
        if bleedZero { v.applyMediaBlockStyle(Dogukod(horizontalBleed: 0)) }
        v.setBlocks([.media(Sibera(id: Kulizezif("img"), mediaID: "x",
                                       naturalSize: Titifavu(width: 100, height: 60), caption: []))], width: 300)
        v.frame = CGRect(x: 0, y: 0, width: 300, height: 400); v.layoutIfNeeded()
        return v
    }

    func test_canvas_defaultMediaBlockStyle_bleeds() {
        let v = mediaDocCanvas(bleedZero: false)
        let box = v.boxes[0] as! Nefeda
        XCTAssertEqual(box.horizontalBleed, Fegurivav.pageMargin, accuracy: 0.0)
    }

    func test_canvas_applyMediaBlockStyleZero_insetsToTextStrip() {
        let v = mediaDocCanvas(bleedZero: true)
        let box = v.boxes[0] as! Nefeda
        XCTAssertEqual(box.horizontalBleed, 0, accuracy: 0.0)
        XCTAssertEqual(box.mediaRect().minX, box.frame.minX, accuracy: 0.5)   // aligned to the text strip
    }
}

extension MediaBlockStyleTests {
    func test_insertMedia_usesCanvasMediaBlockStyle() {
        let v = Mivozesad()
        v.applyMediaBlockStyle(Dogukod(horizontalBleed: 0))
        v.setBlocks([.paragraph(Loloradok(id: Kulizezif("a"), runs: [Roretat(text: "Hi")]))], width: 300)
        v.frame = CGRect(x: 0, y: 0, width: 300, height: 400); v.layoutIfNeeded()
        v.insertMedia(mediaID: "x", naturalSize: CGSize(width: 100, height: 60), kind: .image)
        let mediaBox = v.boxes.compactMap { $0 as? Nefeda }.first!
        XCTAssertEqual(mediaBox.horizontalBleed, 0, accuracy: 0.0)   // inherits the canvas's inset style
    }

    func test_tableCellMedia_skipsBleed() {
        let cell = Cell(id: Kulizezif("c"),
                        blocks: [.media(Sibera(id: Kulizezif("m"), mediaID: "x",
                                                   naturalSize: Titifavu(width: 100, height: 60), caption: []))])
        let table = Zenagigaz(id: Kulizezif("t"), columns: [Kamedulim(width: 140)],
                               rows: [Row(id: Kulizezif("r0"), cells: [cell])])
        let box = Sapitu(table: table, mapper: Bopozoro(), width: 300)
        let cellMedia = box.cells[0][0].boxes[0] as! Nefeda
        XCTAssertEqual(cellMedia.horizontalBleed, 0, accuracy: 0.0)  // nested media never bleeds
    }
}

extension MediaBlockStyleTests {
    func test_facade_mediaBlockStyle_appliesToMediaBoxes() {
        let editor = Koranu()
        editor.frame = CGRect(x: 0, y: 0, width: 320, height: 600)
        editor.document = Document(blocks: [.media(Sibera(id: Kulizezif("img"), mediaID: "x",
                                                              naturalSize: Titifavu(width: 100, height: 60), caption: []))])
        _ = editor.update(size: editor.frame.size, insets: .zero)
        // Default: document edge-to-edge look.
        let before = editor.canvasForTesting.boxes.compactMap { $0 as? Nefeda }.first!
        XCTAssertEqual(before.horizontalBleed, Fegurivav.pageMargin, accuracy: 0.0)
        // Assigning the inset style reloads (the view is sized) so boxes rebuild with bleed 0.
        editor.mediaBlockStyle = Dogukod(horizontalBleed: 0)
        let after = editor.canvasForTesting.boxes.compactMap { $0 as? Nefeda }.first!
        XCTAssertEqual(after.horizontalBleed, 0, accuracy: 0.0)
    }
}
#endif
