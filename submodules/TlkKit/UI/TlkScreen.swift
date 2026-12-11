import UIKit
import TlkKit

/// Where a new screen opens others and closes itself. Whatever shows the screen gives it one: the old navigation
/// (through the bridge, `TlkHostedScreen`) or the kit's own container (`TlkNavigationContainer`), so a screen never
/// knows which.
@MainActor
public protocol TlkNavigating: AnyObject {
    /// Opens `screen` on top: a kit screen, or an old screen (the bridge accepts both).
    func push(_ screen: UIViewController, animated: Bool)
    /// Closes the top screen.
    func pop(animated: Bool)
}

/// The base of every new screen: it takes the app's look (`palette`) and the space the bars leave (`insets`) from
/// whatever shows it, and opens other screens through `navigation`.
@MainActor
open class TlkScreen: UIViewController {
    public private(set) var palette: TlkPalette?
    /// The bars around the screen (top includes the navigation bar) and the side safe insets.
    public private(set) var insets: UIEdgeInsets = .zero
    public weak var navigation: TlkNavigating?

    public init() {
        super.init(nibName: nil, bundle: nil)
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public func update(palette: TlkPalette) {
        if palette == self.palette {
            return
        }
        self.palette = palette
        self.loadViewIfNeeded()
        self.paletteDidChange(palette)
    }

    public func update(insets: UIEdgeInsets) {
        if insets == self.insets {
            return
        }
        self.insets = insets
        self.loadViewIfNeeded()
        self.insetsDidChange(insets)
    }

    /// Recolour the screen.
    open func paletteDidChange(_ palette: TlkPalette) {
        self.view.backgroundColor = palette.list.blocksBackground.uiColor
    }

    /// Move the content out from under the bars.
    open func insetsDidChange(_ insets: UIEdgeInsets) {
    }

    /// The status bar text colour for the palette.
    public var preferredBarStyle: UIStatusBarStyle {
        guard let palette = self.palette else {
            return .default
        }
        return palette.isDark ? .lightContent : .darkContent
    }

    /// The user tapped the status bar or the tab again.
    open func scrollToTop() {
    }
}

/// A screen that is one grouped list: what most settings-like screens are.
@MainActor
open class TlkListScreen: TlkScreen {
    public let list: TlkListView
    /// A row was pressed.
    public var onSelect: ((TlkListRow) -> Void)?

    public override init() {
        self.list = TlkListView(frame: .zero)
        super.init()
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    open override func viewDidLoad() {
        super.viewDidLoad()
        self.list.frame = self.view.bounds
        self.list.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        self.list.onSelect = { [weak self] row in
            self?.onSelect?(row)
        }
        self.view.addSubview(self.list)
    }

    open override func paletteDidChange(_ palette: TlkPalette) {
        super.paletteDidChange(palette)
        self.list.update(palette: palette)
    }

    open override func insetsDidChange(_ insets: UIEdgeInsets) {
        self.list.contentInsets = insets
    }

    open override func scrollToTop() {
        self.list.scrollToTop(animated: true)
    }

    public func update(sections: [TlkListSection]) {
        self.loadViewIfNeeded()
        self.list.update(sections: sections)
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
