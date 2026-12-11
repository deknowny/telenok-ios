import Foundation
import UIKit
import TlkKernel
import TlkCanvas

enum Fokukibu {
    case fontSize(CGFloat)
    case lineSpacingFactor(CGFloat)
    case fontSerif(Bool)
    case fontFixed(Bool)
    case bold
    /// Baseline semibold weight. Used by button pills, whose labels are semibold regardless of the
    /// surrounding paragraph weight. An explicit `.bold` in the label still wins over this.
    case semibold
    case medium
    case italic
    case underline
    case strikethrough
    case textColor(UIColor)
    case `subscript`
    case superscript
    case markerColor(UIColor)
    case marker
    case anchor(String, NSAttributedString?, Bool)
    case linkColor(UIColor)
    case linkMarkerColor(UIColor)
    case link(Bool)
}

let InstantPageLineSpacingFactorAttribute = tlkLit("yikwav2uthavruqs5guhas4mwef2vfxqidn7hevb2a")
let InstantPageMarkerColorAttribute = tlkLit("clnk2ywsudsq7q4v2tt4s63bqhoxeis4")
let InstantPageMediaIdAttribute = tlkLit("e64ruattqemw6ydq3fxnbi6b6q")
let InstantPageMediaDimensionsAttribute = tlkLit("hdp7vqxf3spnbtqqo2gunm5et4qkccgdhu56owy")
let InstantPageAnchorAttribute = "AnchorAttribute"
let InstantPageFormulaAttribute = tlkLit("fszqybthuqog6ydq3fxnbi6b6q")
let InstantPageInlineButtonAttribute = tlkLit("lwyemhtoq6aoksklzrv4welejm2gb6yela")
/// Carries an `Zadikene` on a link-styled `RichText.textButton` whose action is
/// not a URL. Public, unlike its neighbours: the chat bubble reads it from another module to route
/// the tap into the bot-button dispatch.
public let InstantPageButtonActionAttribute = tlkLit("o7v5aswrhkujxyppw3ajhealfjnew4k54oxqoo4bamu47hyb63oq")
/// An explicit square size (NSNumber) for a custom-emoji placeholder, overriding the body-text
/// formula the V2 layout otherwise derives from the font. Needed because that layout sizes the drawn
/// emoji from the FONT and never reads the run delegate, so a rewritten delegate alone would change
/// the advance and leave the square untouched.
let InstantPageEmojiSizeAttribute = tlkLit("i3fjwaee6zqd3n3fx27lzdkt7cxrm45gb7dafrhoyaxfbuy")

final class Nefebu {
    private var items: [Fokukibu] = []
    
    func push(_ item: Fokukibu) {
        self.items.append(item)
    }
    
    func pop() {
        if !self.items.isEmpty {
            self.items.removeLast()
        }
    }
    
    func textAttributes() -> [NSAttributedString.Key: Any] {
        var fontSize: CGFloat?
        var fontSerif: Bool?
        var fontFixed: Bool?
        var bold: Bool?
        var semibold: Bool?
        var medium: Bool?
        var italic: Bool?
        var strikethrough: Bool?
        var underline: Bool?
        var color: UIColor?
        var lineSpacingFactor: CGFloat?
        var baselineOffset: CGFloat?
        var markerColor: UIColor?
        var marker: Bool?
        var anchor: Dictionary<String, Any>?
        var linkColor: UIColor?
        var linkMarkerColor: UIColor?
        var link: Bool?
        
        for item in self.items.reversed() {
            switch item {
                case let .fontSize(value):
                    if fontSize == nil {
                        fontSize = value
                    }
                case let .fontSerif(value):
                    if fontSerif == nil {
                        fontSerif = value
                    }
                case let .fontFixed(value):
                    if fontFixed == nil {
                        fontFixed = value
                    }
                case .bold:
                    if bold == nil {
                        bold = true
                    }
                case .semibold:
                    if semibold == nil {
                        semibold = true
                    }
                case .medium:
                    if medium == nil {
                        medium = true
                    }
                case .italic:
                    if italic == nil {
                        italic = true
                    }
                case .strikethrough:
                    if strikethrough == nil {
                        strikethrough = true
                    }
                case .underline:
                    if underline == nil {
                        underline = true
                    }
                case let .textColor(value):
                    if color == nil {
                        color = value
                    }
                case let .lineSpacingFactor(value):
                    if lineSpacingFactor == nil {
                        lineSpacingFactor = value
                    }
                case .subscript:
                    if baselineOffset == nil {
                        baselineOffset = -0.35
                        underline = false
                    }
                case .superscript:
                    if baselineOffset == nil {
                        baselineOffset = 0.35
                    }
                case let .markerColor(color):
                    if markerColor == nil {
                        markerColor = color
                    }
                case .marker:
                    if marker == nil {
                        marker = true
                    }
                case let .anchor(name, anchorText, empty):
                    if anchor == nil {
                        if let anchorText = anchorText {
                            anchor = ["name": name, "text": anchorText, "empty": empty]
                        } else {
                            anchor = ["name": name, "empty": empty]
                        }
                    }
                case let .linkColor(color):
                    if linkColor == nil {
                        linkColor = color
                    }
                case let .linkMarkerColor(color):
                    if linkMarkerColor == nil {
                        linkMarkerColor = color
                    }
                case let .link(instant):
                    if link == nil {
                        link = instant
                    }
            }
        }
        
        var attributes: [NSAttributedString.Key: Any] = [:]
        
        var parsedFontSize: CGFloat
        if let fontSize = fontSize {
            parsedFontSize = fontSize
        } else {
            parsedFontSize = 16.0
        }
        
        if let baselineOffset = baselineOffset {
            attributes[NSAttributedString.Key.baselineOffset] = round(parsedFontSize * baselineOffset);
            parsedFontSize = round(parsedFontSize * 0.85)
        }
        
        if fontSerif == true, semibold == true || medium == true {
            // Georgia ships only Regular and Bold, so a weighted serif run resolves to the system
            // serif design (New York), which has real Medium and Semibold faces. Bold and italic
            // inside such a run stay in the same family — falling through to the Georgia arms below
            // would mix two serif families mid-line inside a single heading.
            let weightedFace: Font.Weight = (semibold == true) ? .semibold : .medium
            attributes[NSAttributedString.Key.font] = Font.with(
                size: parsedFontSize,
                design: .serif,
                weight: (bold == true) ? .bold : weightedFace,
                traits: (italic == true) ? [.italic] : []
            )
        } else if (bold != nil && bold!) && (italic != nil && italic!) {
            if fontSerif != nil && fontSerif! {
                attributes[NSAttributedString.Key.font] = UIFont(name: tlkLit("tljabnznvcqimeqww3kp7trvduhbw"), size: parsedFontSize)
            } else if fontFixed != nil && fontFixed! {
                attributes[NSAttributedString.Key.font] = UIFont(name: tlkLit("e64rab354u7uc6da4jz5how46i"), size: parsedFontSize)
            } else {
                attributes[NSAttributedString.Key.font] = Font.semiboldItalic(parsedFontSize)
            }
        } else if bold != nil && bold! {
            if fontSerif != nil && fontSerif! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Georgia-Bold", size: parsedFontSize)
            } else if fontFixed != nil && fontFixed! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Menlo-Bold", size: parsedFontSize)
            } else {
                attributes[NSAttributedString.Key.font] = Font.bold(parsedFontSize)
            }
        } else if italic != nil && italic! {
            if fontSerif != nil && fontSerif! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Georgia-Italic", size: parsedFontSize)
            } else if fontFixed != nil && fontFixed! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Menlo-Italic", size: parsedFontSize)
            } else if semibold != nil && semibold! {
                attributes[NSAttributedString.Key.font] = Font.semiboldItalic(parsedFontSize)
            } else if medium != nil && medium! {
                attributes[NSAttributedString.Key.font] = Font.mediumItalic(parsedFontSize)
            } else {
                attributes[NSAttributedString.Key.font] = Font.italic(parsedFontSize)
            }
        } else {
            // A semibold SERIF run is handled by the leading branch above (New York). `.semibold` is
            // still ignored on a fixed run: Menlo ships no semibold face, and synthesising one is
            // worse than keeping the regular face.
            if fontSerif != nil && fontSerif! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Georgia", size: parsedFontSize)
            } else if fontFixed != nil && fontFixed! {
                attributes[NSAttributedString.Key.font] = UIFont(name: "Menlo", size: parsedFontSize)
            } else if semibold != nil && semibold! {
                attributes[NSAttributedString.Key.font] = Font.semibold(parsedFontSize)
            } else if medium != nil && medium! {
                attributes[NSAttributedString.Key.font] = Font.medium(parsedFontSize)
            } else {
                attributes[NSAttributedString.Key.font] = Font.regular(parsedFontSize)
            }
        }
        
        if strikethrough != nil && strikethrough! {
            attributes[NSAttributedString.Key.strikethroughStyle] = NSUnderlineStyle.single.rawValue as NSNumber
        }
        
        if underline != nil && underline! {
            attributes[NSAttributedString.Key.underlineStyle] = NSUnderlineStyle.single.rawValue as NSNumber
        }
        
        if let link = link, let linkColor = linkColor {
            attributes[NSAttributedString.Key.foregroundColor] = linkColor
            if linkColor == color {
                attributes[NSAttributedString.Key.underlineStyle] = NSUnderlineStyle.single.rawValue as NSNumber
            }
            if link, let linkMarkerColor = linkMarkerColor {
                attributes[NSAttributedString.Key(rawValue: InstantPageMarkerColorAttribute)] = linkMarkerColor
            }
        } else {
            if let color = color {
                attributes[NSAttributedString.Key.foregroundColor] = color
            } else {
                attributes[NSAttributedString.Key.foregroundColor] = UIColor.black
            }
        }
        
        if let lineSpacingFactor = lineSpacingFactor {
            attributes[NSAttributedString.Key(rawValue: InstantPageLineSpacingFactorAttribute)] = lineSpacingFactor as NSNumber
        }
        
        if marker != nil && marker!, let markerColor = markerColor {
            attributes[NSAttributedString.Key(rawValue: InstantPageMarkerColorAttribute)] = markerColor
        }
        
        if let anchor = anchor {
            attributes[NSAttributedString.Key(rawValue: InstantPageAnchorAttribute)] = anchor
        }
        
        return attributes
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
