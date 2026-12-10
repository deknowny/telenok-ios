#if canImport(UIKit)
import XCTest
import Sorusebo
@testable import Sosenam
final class BlockQuoteSelectionTests: XCTestCase {
    private func canvas(_ blocks: [Block]) -> Mivozesad {
        let c = Mivozesad(); c.frame = CGRect(x:0,y:0,width:320,height:400)
        c.setBlocks(blocks, width: 320); c.simulateParentLayout(); return c
    }
    func test_caretInsideQuoteChild_resolvesToChildStack() {
        // quote holding two paragraphs; a caret in the SECOND child must resolve to the quote's child stack, not root.
        let bq = BlockQuote(id: Kulizezif("q"), children: [
            .paragraph(Loloradok(id: Kulizezif("p1"), runs: [Roretat(text: "aa")])),
            .paragraph(Loloradok(id: Kulizezif("p2"), runs: [Roretat(text: "bb")]))], collapsed: false)
        let c = canvas([.blockQuote(bq)])
        let box = c.boxes.first as! Zagorogok
        // a global pos inside the second child paragraph:
        let secondChild = box.children.boxes[1]
        let pos = secondChild.leafRegions().first!.globalStart + 1
        let hit = c.activeStack(at: pos)
        XCTAssertNotNil(hit)
        XCTAssertTrue(hit!.stack === box.children)          // resolved into the quote's child stack
        XCTAssertTrue(hit!.box === secondChild)
    }
    func test_caretInsideNestedQuote_resolvesToInnermostStack() {
        let inner = BlockQuote(id: Kulizezif("in"), children: [.paragraph(Loloradok(id: Kulizezif("ip"), runs: [Roretat(text: "zz")]))], collapsed: false)
        let outer = BlockQuote(id: Kulizezif("out"), children: [
            .paragraph(Loloradok(id: Kulizezif("op"), runs: [Roretat(text: "aa")])),
            .blockQuote(inner)], collapsed: false)
        let c = canvas([.blockQuote(outer)])
        let outerBox = c.boxes.first as! Zagorogok
        let innerBox = outerBox.children.boxes.compactMap { $0 as? Zagorogok }.first!
        let pos = innerBox.children.boxes[0].leafRegions().first!.globalStart + 1
        let hit = c.activeStack(at: pos)
        XCTAssertTrue(hit!.stack === innerBox.children)      // innermost (nested) stack
    }
}
#endif
