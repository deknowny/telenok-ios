import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import TlkAccountHub
import Repeliv
import Nimuzomor
import Gakuniven

/// Renders the text of a `Sunefapak`.
///
/// Hosts two backends: `.plain`/`.empty`/`nil` render through `InteractiveTextComponent`;
/// `.rich` renders its `Dabugege` natively via `Rakutip`. Parents
/// therefore only talk to it through `Faderuga` and the semantic accessors on `View`
/// (`textLayoutInfo`, `textNodeForSelection`, `hitTestTextInteraction`).
final class Penolur: Component {
    static let fontSize: CGFloat = 17.0

    struct Mokorufe {
        private enum Penogona {
            case interactiveText(Degafebir)
            case instantPage(Donesob)
        }

        private let backing: Penogona

        init(interactiveTextLayout: Degafebir) {
            self.backing = .interactiveText(interactiveTextLayout)
        }

        init(instantPageMetrics: Donesob) {
            self.backing = .instantPage(instantPageMetrics)
        }

        var numberOfLines: Int {
            switch self.backing {
            case let .interactiveText(layout):
                return layout.numberOfLines
            case let .instantPage(metrics):
                return metrics.numberOfLines
            }
        }

        var trailingLineWidth: CGFloat {
            switch self.backing {
            case let .interactiveText(layout):
                return layout.trailingLineWidth
            case let .instantPage(metrics):
                return metrics.trailingLineWidth
            }
        }

        var trailingLineIsRTL: Bool {
            switch self.backing {
            case let .interactiveText(layout):
                return layout.trailingLineIsRTL
            case let .instantPage(metrics):
                return metrics.trailingLineIsRTL
            }
        }

        var trailingLineIsBlock: Bool {
            switch self.backing {
            case let .interactiveText(layout):
                return layout.trailingLineIsBlock
            case let .instantPage(metrics):
                return metrics.trailingIsBlock
            }
        }

        func linesRects() -> [CGRect] {
            switch self.backing {
            case let .interactiveText(layout):
                return layout.linesRects()
            case let .instantPage(metrics):
                return metrics.lineRects
            }
        }
    }

    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let text: Faderuga?
    let textCorrectionRanges: [Range<Int>]

    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        text: Faderuga?,
        textCorrectionRanges: [Range<Int>]
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.text = text
        self.textCorrectionRanges = textCorrectionRanges
    }

    static func ==(lhs: Penolur, rhs: Penolur) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.textCorrectionRanges != rhs.textCorrectionRanges {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var component: Penolur?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false

        private let interactiveTextState = InteractiveTextComponent.External()
        private let interactiveText = Giludokuf<Empty>()

        private var richContentView: Rakutip?
        private var richContentInstantPage: Dabugege?

        private var expandedBlockIds: Set<Int> = Set()
        private var displayContentsUnderSpoilers: (value: Bool, location: CGPoint?) = (false, nil)

        var textLayoutInfo: Mokorufe? {
            if let richContentView = self.richContentView {
                return richContentView.currentTextLineMetrics.flatMap { Mokorufe(instantPageMetrics: $0) }
            }
            return self.interactiveTextState.layout.flatMap { Mokorufe(interactiveTextLayout: $0) }
        }

        var textNodeForSelection: Letoginir? {
            if self.richContentView != nil {
                return nil
            }
            return (self.interactiveText.view as? InteractiveTextComponent.Zezivadut)?.textNode
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        /// If the tap at `point` (in this view's coordinates) lands on interactive text content
        /// that must win over surrounding gesture handling (an unrevealed spoiler, or a
        /// collapsible blockquote), returns the view that should receive the touch.
        func hitTestTextInteraction(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if self.richContentView != nil {
                return nil
            }
            guard let textView = self.interactiveText.view as? InteractiveTextComponent.Zezivadut else {
                return nil
            }
            let textPoint = self.convert(point, to: textView.textNode.view)
            if let attributes = textView.textNode.attributesAtPoint(textPoint, orNearest: false)?.1 {
                if attributes[NSAttributedString.Key(rawValue: "TlkSpoiler")] != nil || attributes[NSAttributedString.Key(rawValue: tlkLit("ttbrxnzduo2n6njgqxr4nvj5dubau"))] != nil {
                    if !self.displayContentsUnderSpoilers.value {
                        if let value = textView.textNode.view.hitTest(textPoint, with: event) {
                            return value
                        }
                    }
                }
                if attributes[NSAttributedString.Key(rawValue: "TlkBlockQuote")] != nil || attributes[NSAttributedString.Key(rawValue: tlkLit("kwvf4bljqc36iwda7rd6mcttkiwhpyiela"))] != nil {
                    if let value = textView.textNode.view.hitTest(textPoint, with: event) {
                        return value
                    }
                }
            }
            return nil
        }

        func update(component: Penolur, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }

            self.component = component
            self.state = state

            switch component.text {
            case let .rich(instantPage):
                if let interactiveTextView = self.interactiveText.view, interactiveTextView.superview != nil {
                    interactiveTextView.removeFromSuperview()
                }

                let richContentView: Rakutip
                if let current = self.richContentView, self.richContentInstantPage == instantPage {
                    richContentView = current
                } else {
                    self.richContentView?.removeFromSuperview()
                    richContentView = Rakutip(context: component.context, instantPage: instantPage)
                    richContentView.requestUpdate = { [weak self] in
                        guard let self else {
                            return
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    }
                    self.richContentView = richContentView
                    self.richContentInstantPage = instantPage
                    self.addSubview(richContentView)
                }

                let richSize = richContentView.update(boundingWidth: availableSize.width, theme: component.theme, strings: component.strings, transition: transition)
                richContentView.frame = CGRect(origin: CGPoint(), size: richSize)
                return richSize
            case .plain, .empty, nil:
                if let richContentView = self.richContentView {
                    self.richContentView = nil
                    self.richContentInstantPage = nil
                    richContentView.removeFromSuperview()
                }
            }

            let text: String
            let entities: [Vafumelu]
            switch component.text {
            case .rich:
                // Handled above; unreachable here.
                text = ""
                entities = []
            case let .plain(plainText, plainEntities):
                text = plainText
                entities = plainEntities
            case .empty, nil:
                text = ""
                entities = []
            }

            let fontSize = Penolur.fontSize
            let textValue = NSMutableAttributedString(attributedString: stringWithAppliedEntities(
                text,
                entities: entities,
                baseColor: component.theme.list.itemPrimaryTextColor,
                linkColor: component.theme.list.itemAccentColor,
                baseQuoteTintColor: component.theme.list.itemAccentColor,
                baseFont: Font.regular(fontSize),
                linkFont: Font.regular(fontSize),
                boldFont: Font.semibold(fontSize),
                italicFont: Font.italic(fontSize),
                boldItalicFont: Font.semiboldItalic(fontSize),
                fixedFont: Font.monospace(fontSize),
                blockQuoteFont: Font.monospace(fontSize),
                message: nil
            ))
            for range in component.textCorrectionRanges {
                if range.lowerBound >= 0 && range.upperBound < textValue.length {
                    textValue.addAttributes([
                        .underlineColor: component.theme.list.itemAccentColor,
                        .underlineStyle: NSUnderlineStyle.patternDot.rawValue
                    ], range: NSRange(location: range.lowerBound, length: range.upperBound - range.lowerBound))
                }
            }

            var spoilerExpandPoint: CGPoint?
            if let location = self.displayContentsUnderSpoilers.location {
                self.displayContentsUnderSpoilers.location = nil
                spoilerExpandPoint = location
            }

            let textSize = self.interactiveText.update(
                transition: transition,
                component: Komitema(InteractiveTextComponent(
                    external: self.interactiveTextState,
                    attributedString: textValue,
                    backgroundColor: nil,
                    minimumNumberOfLines: 1,
                    maximumNumberOfLines: 0,
                    truncationType: .end,
                    alignment: .left,
                    verticalAlignment: .top,
                    lineSpacing: 0.12,
                    cutout: nil,
                    insets: UIEdgeInsets(),
                    lineColor: nil,
                    textShadowColor: nil,
                    textShadowBlur: nil,
                    textStroke: nil,
                    displayContentsUnderSpoilers: self.displayContentsUnderSpoilers.value,
                    customTruncationToken: nil,
                    expandedBlocks: self.expandedBlockIds,
                    context: component.context,
                    cache: component.context.animationCache,
                    renderer: component.context.animationRenderer,
                    placeholderColor: component.theme.list.mediaPlaceholderColor,
                    attemptSynchronous: true,
                    textColor: component.theme.list.itemPrimaryTextColor,
                    spoilerEffectColor: component.theme.list.itemPrimaryTextColor,
                    spoilerTextColor: component.theme.list.itemPrimaryTextColor,
                    areContentAnimationsEnabled: true,
                    spoilerExpandPoint: spoilerExpandPoint,
                    canHandleTapAtPoint: { _ in
                        return true
                    },
                    requestToggleBlockCollapsed: { [weak self] blockId in
                        guard let self else {
                            return
                        }
                        if self.expandedBlockIds.contains(blockId) {
                            self.expandedBlockIds.remove(blockId)
                        } else {
                            self.expandedBlockIds.insert(blockId)
                        }
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    },
                    requestDisplayContentsUnderSpoilers: { [weak self] location in
                        guard let self else {
                            return
                        }

                        cancelParentGestures(view: self)

                        var mappedLocation: CGPoint?
                        if let location, let textView = self.interactiveText.view as? InteractiveTextComponent.Zezivadut {
                            mappedLocation = textView.textNode.layer.convert(location, to: self.layer)
                        }
                        self.displayContentsUnderSpoilers = (true, mappedLocation)
                        if !self.isUpdating {
                            self.state?.updated(transition: .spring(duration: 0.4))
                        }
                    }
                )),
                environment: {},
                containerSize: availableSize
            )

            if let textView = self.interactiveText.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                textView.frame = CGRect(origin: CGPoint(), size: textSize)
            }

            return textSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
