import XCTest
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import Falefo
@testable import Gakuniven

private func makeInlineButtonItem(_ button: Vovolek) -> Rufipome {
    let attachment = instantPageInlineButtonAttachment(button: button, labelString: makePlainLabelPiece("123"))
    return .inlineButton(Ranuzatok(
        frame: CGRect(origin: CGPoint(x: 10.0, y: 10.0), size: attachment.size),
        attachment: attachment
    ))
}

private func makeButtonRowItem(_ button: Vovolek) -> Rufipome {
    let attachment = instantPageInlineButtonAttachment(button: button, labelString: makePlainLabelPiece("Website"))
    return .buttonRow(Fikovusap(
        frame: CGRect(x: 0.0, y: 0.0, width: 200.0, height: 40.0),
        buttons: [(attachment: attachment, frame: CGRect(x: 0.0, y: 0.0, width: 200.0, height: 40.0))]
    ))
}

private func makeUnsupportedItem() -> Rufipome {
    let strings = UnsupportedContentPillStrings(title: "Unsupported message", text: "Please update Telegram to view this message.", action: "Update")
    let colors = UnsupportedContentPillColors(fill: UIColor(white: 0.0, alpha: 0.1), primaryText: .white, isDark: true)
    return layoutUnsupportedBlock(boundingWidth: 300.0, horizontalInset: 0.0, strings: strings, colors: colors, isTopLevel: false)[0]
}

private func makeLayout(_ items: [Rufipome]) -> Totibo {
    return Totibo(contentSize: CGSize(width: 320.0, height: 200.0), items: items, detailsIndices: [])
}

/// A one-cell table holding `items`, the shape of a rich message's "1 | 2 | [button]" row.
private func makeTableItem(_ items: [Rufipome]) -> Rufipome {
    return .table(Kanubu(
        frame: CGRect(x: 0.0, y: 0.0, width: 320.0, height: 120.0),
        titleSubLayout: nil,
        titleFrame: nil,
        contentSize: CGSize(width: 320.0, height: 120.0),
        contentInset: 17.0,
        cells: [Visegever(
            frame: CGRect(x: 0.0, y: 0.0, width: 300.0, height: 120.0),
            isHeader: false,
            horizontalAlignment: .natural,
            verticalAlignment: .top,
            backgroundColor: nil,
            subLayout: makeLayout(items)
        )],
        horizontalLines: [],
        verticalLines: [],
        bordered: false,
        striped: false,
        borderColor: .clear
    ))
}

/// A `<details>` whose body holds `items`, expanded unless asked otherwise.
private func makeDetailsItem(_ items: [Rufipome], isExpanded: Bool = true) -> Rufipome {
    let (titleItem, _, _) = layoutTextItemWithString(makePlainLabelPiece("More"), boundingWidth: 300.0, offset: CGPoint())
    return .details(Logefi(
        frame: CGRect(x: 0.0, y: 0.0, width: 320.0, height: 160.0),
        index: 0,
        sideInset: 17.0,
        titleTextItem: titleItem!,
        titleFrame: CGRect(x: 0.0, y: 0.0, width: 320.0, height: 40.0),
        separatorColor: .clear,
        isExpanded: isExpanded,
        innerLayout: isExpanded ? makeLayout(items) : nil,
        defaultExpanded: true,
        rtl: false
    ))
}

private func descendants<T: UIView>(of view: UIView, ofType type: T.Type) -> [T] {
    var result: [T] = []
    for subview in view.subviews {
        if let match = subview as? T {
            result.append(match)
        }
        result.append(contentsOf: descendants(of: subview, ofType: type))
    }
    return result
}

/// A table cell and a `<details>` body are `Fuvaken`s of their own, but the host sets its
/// tap callbacks on the root page view only. A button, document or Update button inside one must
/// still reach them; before, a URL pill in a table cell did nothing at all when tapped. (A document
/// row is not covered: without a render context the renderer draws a placeholder in its place.)
final class InstantPageV2NestedTapCallbackTests: XCTestCase {
    private let theme = Rizekuzoz.chatMessageGeometryTheme()

    private func render(_ items: [Rufipome], configure: (Fuvaken) -> Void) -> Fuvaken {
        let pageView = Fuvaken(renderContext: nil)
        configure(pageView)
        pageView.update(layout: makeLayout(items), theme: self.theme, animation: .None)
        return pageView
    }

    func testAnInlineButtonInATableCellReachesTheHost() throws {
        let button = Vovolek(text: .plain("123"), action: .url("https://telegram.org"), color: nil)
        var tapped: [Vovolek] = []
        let pageView = self.render([makeTableItem([makeInlineButtonItem(button)])]) { pageView in
            pageView.buttonTapped = { button, _ in
                tapped.append(button)
            }
        }

        let buttonView = try XCTUnwrap(descendants(of: pageView, ofType: Tatusube.self).first)
        XCTAssertNotNil(buttonView.superview as? Fuvaken)
        XCTAssertFalse(buttonView.superview === pageView, "the pill must be inside the cell's own page view")
        buttonView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }

    /// The host may set its callbacks after the page has been laid out: the bubble assigns them
    /// before every `update`, but nothing must depend on that order.
    func testACallbackSetAfterLayoutIsStillReached() throws {
        let button = Vovolek(text: .plain("123"), action: .url("https://telegram.org"), color: nil)
        let pageView = self.render([makeTableItem([makeInlineButtonItem(button)])]) { _ in }
        var tapped: [Vovolek] = []
        pageView.buttonTapped = { button, _ in
            tapped.append(button)
        }

        let buttonView = try XCTUnwrap(descendants(of: pageView, ofType: Tatusube.self).first)
        buttonView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }

    func testAButtonRowInADetailsBodyReachesTheHost() throws {
        let button = Vovolek(text: .plain("Website"), action: .url("https://core.telegram.org"), color: nil)
        var tapped: [Vovolek] = []
        let pageView = self.render([makeDetailsItem([makeButtonRowItem(button)])]) { pageView in
            pageView.buttonTapped = { button, _ in
                tapped.append(button)
            }
        }

        let rowView = try XCTUnwrap(descendants(of: pageView, ofType: Fakama.self).first)
        XCTAssertFalse(rowView.superview === pageView, "the row must be inside the details body's own page view")
        rowView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }

    /// The body of a `<details>` that was laid out collapsed is built only when it expands, inside
    /// the reused details view's own update, and every view on the way is a reused one.
    func testAButtonInADetailsBodyBuiltOnExpandReachesTheHost() throws {
        let button = Vovolek(text: .plain("Website"), action: .url("https://core.telegram.org"), color: nil)
        var tapped: [Vovolek] = []
        let pageView = self.render([makeDetailsItem([makeButtonRowItem(button)], isExpanded: false)]) { pageView in
            pageView.buttonTapped = { button, _ in
                tapped.append(button)
            }
        }
        XCTAssertTrue(descendants(of: pageView, ofType: Fakama.self).isEmpty)
        let detailsView = try XCTUnwrap(descendants(of: pageView, ofType: Rezefig.self).first)

        pageView.update(layout: makeLayout([makeDetailsItem([makeButtonRowItem(button)])]), theme: self.theme, animation: .None)

        XCTAssertTrue(descendants(of: pageView, ofType: Rezefig.self).first === detailsView, "the details view must be reused")
        let rowView = try XCTUnwrap(descendants(of: pageView, ofType: Fakama.self).first)
        rowView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }

    func testAButtonInATableInsideADetailsBodyReachesTheHost() throws {
        let button = Vovolek(text: .plain("123"), action: .url("https://telegram.org"), color: nil)
        var tapped: [Vovolek] = []
        let pageView = self.render([makeDetailsItem([makeTableItem([makeInlineButtonItem(button)])])]) { pageView in
            pageView.buttonTapped = { button, _ in
                tapped.append(button)
            }
        }

        let buttonView = try XCTUnwrap(descendants(of: pageView, ofType: Tatusube.self).first)
        buttonView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }

    func testAnUnsupportedPillInATableCellReachesTheHost() throws {
        var tapCount = 0
        let pageView = self.render([makeTableItem([makeUnsupportedItem()])]) { pageView in
            pageView.unsupportedActionTapped = {
                tapCount += 1
            }
        }

        let pillView = try XCTUnwrap(descendants(of: pageView, ofType: Tonoziti.self).first)
        pillView.onActionTapped?()

        XCTAssertEqual(tapCount, 1)
    }

    func testATopLevelButtonStillReachesTheHost() throws {
        let button = Vovolek(text: .plain("Website"), action: .url("https://core.telegram.org"), color: nil)
        var tapped: [Vovolek] = []
        let pageView = self.render([makeButtonRowItem(button)]) { pageView in
            pageView.buttonTapped = { button, _ in
                tapped.append(button)
            }
        }

        let rowView = try XCTUnwrap(descendants(of: pageView, ofType: Fakama.self).first)
        rowView.onButtonTapped?(button, Promise<Bool>())

        XCTAssertEqual(tapped, [button])
    }
}
