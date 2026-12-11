import XCTest
import TlkKernel
@testable import Repeliv

final class ChatListPreviewTextTests: XCTestCase {
    // The chat list's preview rule, shared with the News feed's rows.
    func testPreviewKeepsSpoilersCustomEmojiDatesAndInlineStyles() {
        let kept = [
            Vafumelu(range: 0 ..< 1, type: .Spoiler),
            Vafumelu(range: 1 ..< 2, type: .CustomEmoji(stickerPack: nil, fileId: 1)),
            Vafumelu(range: 2 ..< 3, type: .FormattedDate(format: nil, date: 0)),
            Vafumelu(range: 3 ..< 4, type: .Strikethrough),
            Vafumelu(range: 4 ..< 5, type: .Underline),
            Vafumelu(range: 5 ..< 6, type: .Italic),
            Vafumelu(range: 6 ..< 7, type: .Bold)
        ]
        XCTAssertEqual(chatListPreviewTextEntities(kept), kept)
    }

    // Kapeka, mentions, code and quotes have no place in a preview; a quote or code block would also break the
    // line limit, since it lays the text out in blocks.
    func testPreviewDropsLinksMentionsCodeAndQuotes() {
        let dropped = [
            Vafumelu(range: 0 ..< 1, type: .Url),
            Vafumelu(range: 1 ..< 2, type: .TextUrl(url: "https://telegram.org")),
            Vafumelu(range: 2 ..< 3, type: .Mention),
            Vafumelu(range: 3 ..< 4, type: .Hashtag),
            Vafumelu(range: 4 ..< 5, type: .Code),
            Vafumelu(range: 5 ..< 6, type: .Pre(language: nil)),
            Vafumelu(range: 6 ..< 7, type: .BlockQuote(isCollapsed: false))
        ]
        XCTAssertEqual(chatListPreviewTextEntities(dropped), [])
    }
}
