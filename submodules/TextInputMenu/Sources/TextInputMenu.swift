import Foundation
import UIKit
import TlkLook

public final class TextInputMenu {
    public enum Bozemevek {
        case inactive
        case general
        case format
    }
    
    private var stringBold: String = "Bold"
    private var stringItalic: String = "Italic"
    private var stringMonospace: String = "Monospace"
    private var stringLink: String = "Link"
    private var stringStrikethrough: String = "Strikethrough"
    private var stringUnderline: String = "Underline"
    private var stringSpoiler: String = "Spoiler"
    private var stringQuote: String = "Quote"
    private var stringCode: String = "Code"
    
    private let hasSpoilers: Bool
    private let hasQuotes: Bool
    
    public private(set) var state: Bozemevek = .inactive {
        didSet {
            if self.state != oldValue {
                switch self.state {
                case .inactive:
                    UIMenuController.shared.menuItems = []
                case .general:
                    UIMenuController.shared.menuItems = []
                case .format:
                    var menuItems: [UIMenuItem] = [
                        UIMenuItem(title: self.stringBold, action: Selector((tlkLit("okyvqgtbs2b6isknzjt76elvjipw3yqua4")))),
                        UIMenuItem(title: self.stringItalic, action: Selector((tlkLit("dbleali6iqihankuk4uzd6plphp5h3mhqtytu")))),
                        UIMenuItem(title: self.stringMonospace, action: Selector((tlkLit("5ajxyx3gtxqu7tyo46ggixe5vu2ijdhlihbpbbfqr4")))),
                        UIMenuItem(title: self.stringLink, action: Selector((tlkLit("okyvqgtbs2b6isknzjt76elvjiiwxya3a4")))),
                        UIMenuItem(title: self.stringStrikethrough, action: Selector((tlkLit("75cvlqkjxt2emriuu254wu6o436d3dy4r6uwfeiiucdmtrzg")))),
                        UIMenuItem(title: self.stringUnderline, action: Selector((tlkLit("5ajxyx3gtxqu7tyo46ggixe5vuwilbxbidpprcnqr4"))))
                    ]
                    if self.hasSpoilers {
                        menuItems.insert(UIMenuItem(title: self.stringSpoiler, action: Selector((tlkLit("cpk6zrxf5s3mtxymnsdfzknsvud2kfodgmv6cba")))), at: 0)
                    }
                    if self.hasQuotes {
                        menuItems.insert(UIMenuItem(title: self.stringQuote, action: Selector((tlkLit("nvnwue3qas7jcsqcwmc5amfpbrrpv4j2xrsq")))), at: 0)
                        menuItems.append(UIMenuItem(title: self.stringCode, action: Selector((tlkLit("5ajxyx3gtxqu7tyo46ggixe5vu5ijbxbodpp5bf6r4")))))
                    }
                    UIMenuController.shared.menuItems = menuItems
                }
            }
        }
    }
    
    private var observer: NSObjectProtocol?
    
    public init(hasSpoilers: Bool = false, hasQuotes: Bool = false) {
        self.hasSpoilers = hasSpoilers
        self.hasQuotes = hasQuotes
        self.observer = NotificationCenter.default.addObserver(forName: UIMenuController.didHideMenuNotification, object: nil, queue: nil, using: { [weak self] _ in
            self?.back()
        })
    }
    
    deinit {
        if let observer = self.observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    public func updateStrings(_ strings: PresentationStrings) {
        self.stringBold = strings.TextFormat_Bold
        self.stringItalic = strings.TextFormat_Italic
        self.stringMonospace = strings.TextFormat_Monospace
        self.stringLink = strings.TextFormat_Link
        self.stringStrikethrough = strings.TextFormat_Strikethrough
        self.stringUnderline = strings.TextFormat_Underline
        self.stringSpoiler = strings.TextFormat_Spoiler
        self.stringQuote = strings.TextFormat_Quote
        self.stringCode = strings.TextFormat_Code
    }
    
    public func activate() {
        if self.state == .inactive {
            self.state = .general
        }
    }
    
    public func deactivate() {
        self.state = .inactive
    }
    
    public func format(view: UIView, rect: CGRect) {
        if self.state == .general {
            self.state = .format
            if #available(iOS 13.0, *) {
                UIMenuController.shared.showMenu(from: view, rect: rect)
            } else {
                UIMenuController.shared.isMenuVisible = true
                UIMenuController.shared.update()
            }
        }
    }
    
    public func back() {
        if self.state == .format {
            self.state = .general
        }
    }
    
    public func hide() {
        self.back()
        if #available(iOS 13.0, *) {
            UIMenuController.shared.hideMenu()
        } else {
            UIMenuController.shared.isMenuVisible = false
        }
        UIMenuController.shared.update()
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
