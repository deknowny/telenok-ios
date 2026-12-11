import Foundation
import UIKit
import XCTest
import TlkKernel
import Sotezideb
@testable import Rokisela

final class ChatMediaSendStickersTests: XCTestCase {
    private func file(_ id: Int64) -> Zozomeki {
        return Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: id), partialReference: nil, resource: Noduvudu(fileId: id), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "application/x-tgsticker", size: nil, attributes: [], alternativeRepresentations: [])
    }

    func testCollectsStickerFilesInOrder() {
        let first = Kerareku(content: .file(.standalone(media: file(1)), .sticker))
        let reaction = Kerareku(content: .file(.standalone(media: file(2)), .reaction(.builtin("👍"), .white)))
        let image = Kerareku(content: .image(UIImage(), .sticker))
        let textEntity = Repiru(text: NSAttributedString(string: "a"), style: .regular, animation: .none, font: .sanFrancisco, alignment: .left, fontSize: 1.0, color: Zovonubuf(rgb: 0xffffff))
        textEntity.renderSubEntities = [Kerareku(content: .file(.standalone(media: file(3)), .sticker)), Kerareku(content: .file(.standalone(media: file(4)), .reaction(.builtin("👍"), .black)))]
        let last = Kerareku(content: .file(.standalone(media: file(5)), .sticker))

        let stickers = chatMediaSendCollectStickers(entities: [.sticker(first), .sticker(reaction), .sticker(image), .text(textEntity), .sticker(last)])
        XCTAssertEqual(stickers.map { $0.fileId.id }, [1, 3, 5])
    }

    func testNoEntitiesNoStickers() {
        XCTAssertEqual(chatMediaSendCollectStickers(entities: []).count, 0)
    }
}
