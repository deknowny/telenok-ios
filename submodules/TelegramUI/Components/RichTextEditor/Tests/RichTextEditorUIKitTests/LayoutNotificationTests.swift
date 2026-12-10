#if canImport(UIKit)
import XCTest
import UIKit
@testable import Sosenam
import Sorusebo

/// The editor convention: a view never `setNeedsLayout()`s itself for a content-height change — it
/// NOTIFIES its parent (`onContentSizeChange`), which drives layout explicitly. `notifyContentSizeChanged()`
/// is that notifier.
final class LayoutNotificationTests: XCTestCase {
    func test_notifyContentSizeChanged_firesCallback() {
        let v = Mivozesad()
        v.setBlocks([.paragraph(Loloradok(id: Kulizezif("p"), runs: [Roretat(text: "Hi")]))], width: 320)
        var count = 0
        v.onContentSizeChange = { count += 1 }
        v.notifyContentSizeChanged()
        XCTAssertEqual(count, 1, "notifyContentSizeChanged() fires the host content-size callback")
    }
}
#endif
