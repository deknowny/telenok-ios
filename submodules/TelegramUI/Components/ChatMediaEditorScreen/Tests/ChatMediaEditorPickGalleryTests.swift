import Foundation
import UIKit
import XCTest
import TlkReactive
import TlkMediaPick
import Rokisela
import Gobigez

private func makeImage() -> UIImage {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1.0
    return UIGraphicsImageRenderer(size: CGSize(width: 4.0, height: 4.0), format: format).image { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0.0, y: 0.0, width: 4.0, height: 4.0))
    }
}

// The media picker's gallery over ChatMediaPickSelection / ChatMediaPickEdits (plan O3.6, group 13); replaces
// ChatMediaEditorLegacyAdapterTests (TGMediaSelectionContext / TGMediaEditingContext adapters).
final class ChatMediaEditorPickGalleryTests: XCTestCase {
    func testGalleryItemFromPastedImage() {
        let image = makeImage()
        let picked = ChatMediaPickedItem.image(image, id: chatMediaPickedImageId(image))
        let item = chatMediaEditorGalleryItem(picked: picked)
        XCTAssertEqual(item?.uniqueId, picked.uniqueId)
        if case let .image(value)? = item?.source {
            XCTAssertTrue(value === image)
        } else {
            XCTFail()
        }
    }

    func testPastedImageIdIsStablePerImage() {
        let image = makeImage()
        XCTAssertEqual(chatMediaPickedImageId(image), chatMediaPickedImageId(image))
        XCTAssertNotEqual(chatMediaPickedImageId(image), chatMediaPickedImageId(makeImage()))
    }

    func testGalleryItemFromUnreadableVideoIsNil() {
        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("missing-\(UUID().uuidString).mp4")
        XCTAssertNil(chatMediaEditorGalleryItem(picked: .video(url)))
        XCTAssertEqual(ChatMediaPickedItem.video(url).uniqueId, url.absoluteString)
        XCTAssertTrue(ChatMediaPickedItem.video(url).isVideo)
    }

    func testGalleryDoneButton() {
        XCTAssertEqual(chatMediaEditorGalleryDoneButton(isScheduledMessages: false, isActionButtonDone: false), ChatMediaEditorDoneButton.send)
        XCTAssertEqual(chatMediaEditorGalleryDoneButton(isScheduledMessages: false, isActionButtonDone: true), ChatMediaEditorDoneButton.check)
        XCTAssertEqual(chatMediaEditorGalleryDoneButton(isScheduledMessages: true, isActionButtonDone: true), ChatMediaEditorDoneButton.schedule)
        XCTAssertEqual(chatMediaEditorGalleryDoneButton(isScheduledMessages: true, isActionButtonDone: false), ChatMediaEditorDoneButton.schedule)
    }

    func testSelectionAdapterSelectsLookedUpItemAndKeepsDeselected() {
        let selection = ChatMediaPickSelection(limit: 10)
        let image = makeImage()
        let picked = ChatMediaPickedItem.image(image, id: "a")
        let adapter = ChatMediaEditorPickSelectionAdapter(selection: selection, lookup: { id in
            return id == "a" ? picked : nil
        })
        XCTAssertTrue(adapter.setSelected("a", true, sender: nil))
        XCTAssertEqual(adapter.selectedIds(), ["a"])
        XCTAssertEqual(adapter.index(of: "a"), 0)
        XCTAssertTrue(adapter.setSelected("a", false, sender: nil))
        XCTAssertFalse(adapter.isSelected("a"))
        XCTAssertNotNil(selection.item(for: "a"))
        XCTAssertFalse(adapter.setSelected("unknown", true, sender: nil))
    }

    func testGalleryTransitionMapping() {
        let mapping = chatMediaEditorGalleryTransitionMapping(bounds: CGRect(x: 0.0, y: 0.0, width: 400.0, height: 800.0), mediaFrame: CGRect(x: 0.0, y: 100.0, width: 400.0, height: 300.0), targetFrame: CGRect(x: 10.0, y: 20.0, width: 100.0, height: 100.0))
        XCTAssertEqual(mapping.scale.x, 0.25, accuracy: 0.0001)
        XCTAssertEqual(mapping.scale.y, 1.0 / 3.0, accuracy: 0.0001)
        let mediaCenterAfter = CGPoint(x: mapping.position.x + (200.0 - 200.0) * mapping.scale.x, y: mapping.position.y + (250.0 - 400.0) * mapping.scale.y)
        XCTAssertEqual(mediaCenterAfter.x, 60.0, accuracy: 0.0001)
        XCTAssertEqual(mediaCenterAfter.y, 70.0, accuracy: 0.0001)
    }
}
