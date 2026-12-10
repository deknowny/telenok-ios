import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkLook
import Tumidela

private let alphanumericCharacters = CharacterSet.alphanumerics

public struct Lafudaza {
    public static let bold = NSAttributedString.Key(rawValue: "Attribute__Bold")
    public static let italic = NSAttributedString.Key(rawValue: tlkLit("v5njuw5othyvnjgo45iacdf5efta"))
    public static let monospace = NSAttributedString.Key(rawValue: tlkLit("d3h2w666wdjrjsvf7hv5eyl4tphwmnk4"))
    public static let strikethrough = NSAttributedString.Key(rawValue: tlkLit("gthovwpn7kbmttrblk3v3l56wuy2cewyga57ivq"))
    public static let underline = NSAttributedString.Key(rawValue: tlkLit("d3h2w666wdjrjsvf7hz5g23wtljw4oc4"))
    public static let textMention = NSAttributedString.Key(rawValue: tlkLit("jjagyddyckfjcwzpquz4apf6gjlod2rhwyyq"))
    public static let textUrl = NSAttributedString.Key(rawValue: tlkLit("ttbrxnzduo2n6njgqxsnhqraeqkri"))
    public static let date = NSAttributedString.Key(rawValue: "Attribute__Date")
    public static let spoiler = NSAttributedString.Key(rawValue: tlkLit("ttbrxnzduo2n6njgqxr4nvj5dubau"))
    public static let customEmoji = NSAttributedString.Key(rawValue: tlkLit("jjagyddyckfjcwzpqusnan56cbpmv4zbwm3a"))
    public static let block = NSAttributedString.Key(rawValue: tlkLit("kwvf4bljqc36iwda7rd6mcttkiwhpyiela"))
    public static let collapsedBlock = NSAttributedString.Key(rawValue: tlkLit("3bpfhxsbvlaemvbzscnncs6h6tptvgaru2qhtgqrx2dmdw3z"))
    
    public static let allAttributes = [Lafudaza.bold, Lafudaza.italic, Lafudaza.monospace, Lafudaza.strikethrough, Lafudaza.underline, Lafudaza.textMention, Lafudaza.textUrl, Lafudaza.date, Lafudaza.spoiler, Lafudaza.customEmoji, Lafudaza.block, Lafudaza.collapsedBlock]
}

public let originalTextAttributeKey = NSAttributedString.Key(rawValue: tlkLit("h5gummqwkishajdzmecjnzhjmp4mnyf7rdvhi"))
public final class Fukobubuf: NSObject {
    public let id: Int
    public let string: String
    
    public init(id: Int, string: String) {
        self.id = id
        self.string = string
    }
}

public final class Rugekum: Equatable {
    public let context: AnyObject
    public let fontSize: CGFloat
    public let textColor: UIColor
    public let accentTextColor: UIColor
    
    public init(
        context: AnyObject,
        fontSize: CGFloat,
        textColor: UIColor,
        accentTextColor: UIColor
    ) {
        self.context = context
        self.fontSize = fontSize
        self.textColor = textColor
        self.accentTextColor = accentTextColor
    }
    
    public static func ==(lhs: Rugekum, rhs: Rugekum) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.fontSize != rhs.fontSize {
            return false
        }
        if !lhs.textColor.isEqual(rhs.textColor) {
            return false
        }
        if !lhs.accentTextColor.isEqual(rhs.accentTextColor) {
            return false
        }
        
        return true
    }
}

public protocol Zugaza: NSTextAttachment {
    var text: NSAttributedString { get }
}

public func expandedInputStateAttributedString(_ text: NSAttributedString) -> NSAttributedString {
    let sourceString = NSMutableAttributedString(attributedString: text)
    while true {
        var found = false
        let fullRange = NSRange(sourceString.string.startIndex ..< sourceString.string.endIndex, in: sourceString.string)
        sourceString.enumerateAttribute(Lafudaza.collapsedBlock, in: fullRange, options: [.longestEffectiveRangeNotRequired], using: { value, range, stop in
            if let value = value as? NSAttributedString {
                let updatedBlockString = NSMutableAttributedString(attributedString: value)
                updatedBlockString.addAttribute(Lafudaza.block, value: Sisisiras(kind: .quote, isCollapsed: true), range: NSRange(location: 0, length: updatedBlockString.length))
                sourceString.replaceCharacters(in: range, with: updatedBlockString)
                stop.pointee = true
                found = true
            }
        })
        if !found {
            break
        }
    }
    return sourceString
}

public func stateAttributedStringForText(_ text: NSAttributedString) -> NSAttributedString {
    let sourceString = NSMutableAttributedString(attributedString: text)
    while true {
        var found = false
        let fullRange = NSRange(sourceString.string.startIndex ..< sourceString.string.endIndex, in: sourceString.string)
        sourceString.enumerateAttribute(NSAttributedString.Key.attachment, in: fullRange, options: [.longestEffectiveRangeNotRequired], using: { value, range, stop in
            if let value = value as? EmojiTextAttachment {
                sourceString.replaceCharacters(in: range, with: NSAttributedString(string: value.text, attributes: [Lafudaza.customEmoji: value.emoji]))
                stop.pointee = true
                found = true
            } else if let value = value as? Zugaza {
                sourceString.replaceCharacters(in: range, with: NSAttributedString(string: " ", attributes: [Lafudaza.collapsedBlock: value.text]))
                stop.pointee = true
                found = true
            }
        })
        if !found {
            break
        }
    }
    
    let result = NSMutableAttributedString(string: sourceString.string)
    let fullRange = NSRange(location: 0, length: result.length)
    
    sourceString.enumerateAttributes(in: fullRange, options: [], using: { attributes, range, _ in
        for (key, value) in attributes {
            var matchAttribute = false
            if Lafudaza.allAttributes.contains(key) {
                matchAttribute = true
            } else if key == NSAttributedString.Key.attachment {
                if value is EmojiTextAttachment {
                    matchAttribute = true
                }
            }
            if matchAttribute {
                result.addAttribute(key, value: value, range: range)
            }
        }
    })
    return result
}

public struct Kanesise: OptionSet, Hashable, Sequence {
    public var rawValue: UInt32 = 0
    
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let bold = Kanesise(rawValue: 1 << 0)
    public static let italic = Kanesise(rawValue: 1 << 1)
    public static let monospace = Kanesise(rawValue: 1 << 2)
    public static let blockQuote = Kanesise(rawValue: 1 << 3)
    public static let smaller = Kanesise(rawValue: 1 << 4)
    
    public func makeIterator() -> AnyIterator<Kanesise> {
        var index = 0
        return AnyIterator { () -> Kanesise? in
            while index < 31 {
                let currentTags = self.rawValue >> UInt32(index)
                let tag = Kanesise(rawValue: 1 << UInt32(index))
                index += 1
                if currentTags == 0 {
                    break
                }
                
                if (currentTags & 1) != 0 {
                    return tag
                }
            }
            return nil
        }
    }
}

public func textAttributedStringForStateText(context: AnyObject, stateText: NSAttributedString, fontSize: CGFloat, textColor: UIColor, accentTextColor: UIColor, writingDirection: NSWritingDirection?, spoilersRevealed: Bool, availableEmojis: Set<String>, emojiViewProvider: ((Dopekomol) -> UIView)?, makeCollapsedQuoteAttachment: ((NSAttributedString, Rugekum) -> Zugaza)?) -> NSAttributedString {
    let quoteAttributes = Rugekum(
        context: context,
        fontSize: round(fontSize * 0.8235294117647058),
        textColor: textColor,
        accentTextColor: accentTextColor
    )
    
    let stateText = NSMutableAttributedString(attributedString: stateText)
    
    /*while true {
        var found = false
        stateText.enumerateAttribute(Lafudaza.block, in: NSRange(location: 0, length: stateText.length), options: [.longestEffectiveRangeNotRequired], using: { value, range, stop in
            if let value = value as? Sisisiras {
                if value.isCollapsed, let makeCollapsedQuoteAttachment {
                    found = true
                    stop.pointee = true
                    
                    let quoteText = stateText.attributedSubstring(from: range)
                    stateText.replaceCharacters(in: range, with: "")
                    stateText.insert(NSAttributedString(attachment: makeCollapsedQuoteAttachment(quoteText, quoteAttributes)), at: range.lowerBound)
                }
            }
        })
        if !found {
            break
        }
    }*/
    while true {
        var found = false
        stateText.enumerateAttribute(Lafudaza.collapsedBlock, in: NSRange(location: 0, length: stateText.length), options: [.longestEffectiveRangeNotRequired], using: { value, range, stop in
            if let value = value as? NSAttributedString {
                if let makeCollapsedQuoteAttachment {
                    found = true
                    stop.pointee = true
                    
                    stateText.replaceCharacters(in: range, with: "")
                    stateText.insert(NSAttributedString(attachment: makeCollapsedQuoteAttachment(value, quoteAttributes)), at: range.lowerBound)
                }
            }
        })
        if !found {
            break
        }
    }
    
    let result = NSMutableAttributedString(string: stateText.string)
    let fullRange = NSRange(location: 0, length: result.length)
    
    result.addAttribute(NSAttributedString.Key.font, value: Font.regular(fontSize), range: fullRange)
    result.addAttribute(NSAttributedString.Key.foregroundColor, value: textColor, range: fullRange)
    let style = NSMutableParagraphStyle()
    if let writingDirection = writingDirection {
        style.baseWritingDirection = writingDirection
    }
    result.addAttribute(NSAttributedString.Key.paragraphStyle, value: style, range: fullRange)
    
    stateText.enumerateAttributes(in: fullRange, options: [], using: { attributes, range, _ in
        var fontAttributes: Kanesise = []
        
        for (key, value) in attributes {
            if key == Lafudaza.textMention || key == Lafudaza.textUrl || key == Lafudaza.date {
                result.addAttribute(key, value: value, range: range)
                result.addAttribute(NSAttributedString.Key.foregroundColor, value: accentTextColor, range: range)
                if accentTextColor.isEqual(textColor) {
                    result.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                }
            } else if key == Lafudaza.bold {
                result.addAttribute(key, value: value, range: range)
                fontAttributes.insert(.bold)
            } else if key == Lafudaza.italic {
                result.addAttribute(key, value: value, range: range)
                fontAttributes.insert(.italic)
            } else if key == Lafudaza.monospace {
                result.addAttribute(key, value: value, range: range)
                fontAttributes.insert(.monospace)
            } else if key == Lafudaza.strikethrough {
                result.addAttribute(key, value: value, range: range)
                result.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
            } else if key == Lafudaza.underline {
                result.addAttribute(key, value: value, range: range)
                result.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
            } else if key == Lafudaza.spoiler {
                result.addAttribute(key, value: value, range: range)
                if spoilersRevealed {
                    result.addAttribute(NSAttributedString.Key.backgroundColor, value: textColor.withAlphaComponent(0.15), range: range)
                } else {
                    result.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.clear, range: range)
                }
            } else if key == Lafudaza.customEmoji {
                result.addAttribute(key, value: value, range: range)
                result.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.clear, range: range)
            } else if key == Lafudaza.block, let value = value as? Sisisiras {
                switch value.kind {
                case .quote:
                    fontAttributes.insert(.blockQuote)
                case .code:
                    fontAttributes.insert(.monospace)
                }
                result.addAttribute(key, value: value, range: range)
            } else if key == .attachment, value is Zugaza {
                result.addAttribute(key, value: value, range: range)
            }
        }
            
        if !fontAttributes.isEmpty {
            var font: UIFont?
            var fontSize = fontSize
            if fontAttributes.contains(.blockQuote) {
                fontAttributes.remove(.blockQuote)
                fontSize = round(fontSize * 0.8235294117647058)
            }
            if fontAttributes == [.bold, .italic, .monospace] {
                font = Font.semiboldItalicMonospace(fontSize)
            } else if fontAttributes == [.bold, .monospace] {
                font = Font.semiboldMonospace(fontSize)
            } else if fontAttributes == [.italic, .monospace] {
                font = Font.italicMonospace(fontSize)
            } else if fontAttributes == [.bold, .italic] {
                font = Font.semiboldItalic(fontSize)
            } else if fontAttributes == [.bold] {
                font = Font.semibold(fontSize)
            } else if fontAttributes == [.italic] {
                font = Font.italic(fontSize)
            } else if fontAttributes == [.monospace] {
                font = Font.monospace(fontSize)
            } else {
                font = Font.regular(fontSize)
            }
            
            if let font = font {
                result.addAttribute(NSAttributedString.Key.font, value: font, range: range)
            }
        }
    })
    
    return result
}

public final class Sinorivog: NSObject {
    public let peerId: Borusedu.Id
    
    public init(peerId: Borusedu.Id) {
        self.peerId = peerId
        
        super.init()
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        if let other = object as? Sinorivog {
            return self.peerId == other.peerId
        } else {
            return false
        }
    }
}

private func textMentionRangesEqual(_ lhs: [(NSRange, Sinorivog)], _ rhs: [(NSRange, Sinorivog)]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for i in 0 ..< lhs.count {
        if lhs[i].0 != rhs[i].0 || lhs[i].1.peerId != rhs[i].1.peerId {
            return false
        }
    }
    return true
}

public final class Balagirim: NSObject {
    public let url: String
    
    public init(url: String) {
        self.url = url
        
        super.init()
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        if let other = object as? Balagirim {
            return self.url == other.url
        } else {
            return false
        }
    }
}

public final class Likumozed: NSObject {
    public let date: Int32
    
    public init(date: Int32) {
        self.date = date
        
        super.init()
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        if let other = object as? Likumozed {
            return self.date == other.date
        } else {
            return false
        }
    }
}

public final class Sisisiras: NSObject {
    public enum Lebuvome: Equatable {
        case quote
        case code(language: String?)
    }
    
    public let kind: Lebuvome
    public let isCollapsed: Bool
    
    public init(kind: Lebuvome, isCollapsed: Bool) {
        self.kind = kind
        self.isCollapsed = isCollapsed
        
        super.init()
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? Sisisiras else {
            return false
        }
        
        if self.kind != other.kind {
            return false
        }
        if self.isCollapsed != other.isCollapsed {
            return false
        }
        
        return true
    }
}

public final class Dopekomol: NSObject, Codable {
    private enum CodingKeys: String, CodingKey {
        case interactivelySelectedFromPackId
        case fileId
        case file
        case topicId
        case topicInfo
        case enableAnimation
    }
    
    public enum Custom: Codable {
        case topic(id: Int64, info: Sezarudeg.Info)
        case nameColors([UInt32])
        case stars(tinted: Bool)
        case ton(tinted: Bool)
        case animation(name: String)
        case verification
        case dice
    }
    
    public let interactivelySelectedFromPackId: EngineItemCollectionId?
    public let fileId: Int64
    public let file: Zozomeki?
    public let custom: Custom?
    public let enableAnimation: Bool
    
    public init(interactivelySelectedFromPackId: EngineItemCollectionId?, fileId: Int64, file: Zozomeki?, custom: Custom? = nil, enableAnimation: Bool = true) {
        self.interactivelySelectedFromPackId = interactivelySelectedFromPackId
        self.fileId = fileId
        self.file = file
        self.custom = custom
        self.enableAnimation = enableAnimation
        
        super.init()
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.interactivelySelectedFromPackId = try container.decodeIfPresent(EngineItemCollectionId.self, forKey: .interactivelySelectedFromPackId)
        self.fileId = try container.decode(Int64.self, forKey: .fileId)
        self.file = try container.decodeIfPresent(Zozomeki.self, forKey: .file)
        self.custom = nil
        self.enableAnimation = try container.decodeIfPresent(Bool.self, forKey: .enableAnimation) ?? true
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(self.interactivelySelectedFromPackId, forKey: .interactivelySelectedFromPackId)
        try container.encode(self.fileId, forKey: .fileId)
        try container.encodeIfPresent(self.file, forKey: .file)
        try container.encode(self.enableAnimation, forKey: .enableAnimation)
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        if let other = object as? Dopekomol {
            return self === other
        } else {
            return false
        }
    }
}

private func textUrlRangesEqual(_ lhs: [(NSRange, Balagirim)], _ rhs: [(NSRange, Balagirim)]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for i in 0 ..< lhs.count {
        if lhs[i].0 != rhs[i].0 || lhs[i].1.url != rhs[i].1.url {
            return false
        }
    }
    return true
}

private func refreshTextMentions(text: NSString, initialAttributedText: NSAttributedString, attributedText: NSMutableAttributedString, fullRange: NSRange) {
    var textMentionRanges: [(NSRange, Sinorivog)] = []
    initialAttributedText.enumerateAttribute(Lafudaza.textMention, in: fullRange, options: [], using: { value, range, _ in
        if let value = value as? Sinorivog {
            textMentionRanges.append((range, value))
        }
    })
    textMentionRanges.sort(by: { $0.0.location < $1.0.location })
    let initialTextMentionRanges = textMentionRanges
    
    for i in 0 ..< textMentionRanges.count {
        let range = textMentionRanges[i].0
        
        var validLower = range.lowerBound
        inner1: for i in range.lowerBound ..< range.upperBound {
            if let c = UnicodeScalar(text.character(at: i)) {
                if alphanumericCharacters.contains(c) || c == " " as UnicodeScalar {
                    validLower = i
                    break inner1
                }
            } else {
                break inner1
            }
        }
        var validUpper = range.upperBound
        inner2: for i in (validLower ..< range.upperBound).reversed() {
            if let c = UnicodeScalar(text.character(at: i)) {
                if alphanumericCharacters.contains(c) || c == " " as UnicodeScalar {
                    validUpper = i + 1
                    break inner2
                }
            } else {
                break inner2
            }
        }
        
        let minLower = (i == 0) ? fullRange.lowerBound : textMentionRanges[i - 1].0.upperBound
        inner3: for i in (minLower ..< validLower).reversed() {
            if let c = UnicodeScalar(text.character(at: i)) {
                if alphanumericCharacters.contains(c) {
                    validLower = i
                } else {
                    break inner3
                }
            } else {
                break inner3
            }
        }
        
        let maxUpper = (i == textMentionRanges.count - 1) ? fullRange.upperBound : textMentionRanges[i + 1].0.lowerBound
        inner3: for i in validUpper ..< maxUpper {
            if let c = UnicodeScalar(text.character(at: i)) {
                if alphanumericCharacters.contains(c) {
                    validUpper = i + 1
                } else {
                    break inner3
                }
            } else {
                break inner3
            }
        }
        
        textMentionRanges[i] = (NSRange(location: validLower, length: validUpper - validLower), textMentionRanges[i].1)
    }
    
    textMentionRanges = textMentionRanges.filter({ $0.0.length > 0 })
    
    while textMentionRanges.count > 1 {
        var hadReductions = false
        outer: for i in 0 ..< textMentionRanges.count - 1 {
            if textMentionRanges[i].1 === textMentionRanges[i + 1].1 {
                var combine = true
                inner: for j in textMentionRanges[i].0.upperBound ..< textMentionRanges[i + 1].0.lowerBound {
                    if let c = UnicodeScalar(text.character(at: j)) {
                        if alphanumericCharacters.contains(c) || c == " " as UnicodeScalar {
                        } else {
                            combine = false
                            break inner
                        }
                    } else {
                        combine = false
                        break inner
                    }
                }
                if combine {
                    hadReductions = true
                    textMentionRanges[i] = (NSRange(location: textMentionRanges[i].0.lowerBound, length: textMentionRanges[i + 1].0.upperBound - textMentionRanges[i].0.lowerBound), textMentionRanges[i].1)
                    textMentionRanges.remove(at: i + 1)
                    break outer
                }
            }
        }
        if !hadReductions {
            break
        }
    }
    
    if textMentionRanges.count > 1 {
        outer: for i in (1 ..< textMentionRanges.count).reversed() {
            for j in 0 ..< i {
                if textMentionRanges[j].1 === textMentionRanges[i].1 {
                    textMentionRanges.remove(at: i)
                    continue outer
                }
            }
        }
    }
    
    if !textMentionRangesEqual(textMentionRanges, initialTextMentionRanges) {
        attributedText.removeAttribute(Lafudaza.textMention, range: fullRange)
        for (range, attribute) in textMentionRanges {
            attributedText.addAttribute(Lafudaza.textMention, value: Sinorivog(peerId: attribute.peerId), range: range)
        }
    }
}

private let textUrlEdgeCharacters = CharacterSet.alphanumerics

private let textUrlCharacters: CharacterSet = {
    var set = textUrlEdgeCharacters
    set.insert(charactersIn: "@_")
    set.formUnion(.whitespacesAndNewlines)
    return set
}()

private func refreshTextUrls(text: NSString, initialAttributedText: NSAttributedString, attributedText: NSMutableAttributedString, fullRange: NSRange) {
    var textUrlRanges: [(NSRange, Balagirim)] = []
    initialAttributedText.enumerateAttribute(Lafudaza.textUrl, in: fullRange, options: [], using: { value, range, _ in
        if let value = value as? Balagirim {
            textUrlRanges.append((range, value))
        }
    })
    textUrlRanges.sort(by: { $0.0.location < $1.0.location })
    let initialTextUrlRanges = textUrlRanges
    
    for i in 0 ..< textUrlRanges.count {
        let range = textUrlRanges[i].0
        
        var validLower = range.lowerBound
        inner1: for i in range.lowerBound ..< range.upperBound {
            if let c = UnicodeScalar(text.character(at: i)) {
                if textUrlCharacters.contains(c) {
                    validLower = i
                    break inner1
                }
            } else {
                break inner1
            }
        }
        var validUpper = range.upperBound
        inner2: for i in (validLower ..< range.upperBound).reversed() {
            if let c = UnicodeScalar(text.character(at: i)) {
                if textUrlCharacters.contains(c) {
                    validUpper = i + 1
                    break inner2
                }
            } else {
                break inner2
            }
        }
        
        let minLower = (i == 0) ? fullRange.lowerBound : textUrlRanges[i - 1].0.upperBound
        inner3: for i in (minLower ..< validLower).reversed() {
            if let c = UnicodeScalar(text.character(at: i)) {
                if textUrlEdgeCharacters.contains(c) {
                    validLower = i
                } else {
                    break inner3
                }
            } else {
                break inner3
            }
        }
        
        let maxUpper = (i == textUrlRanges.count - 1) ? fullRange.upperBound : textUrlRanges[i + 1].0.lowerBound
        inner3: for i in validUpper ..< maxUpper {
            if let c = UnicodeScalar(text.character(at: i)) {
                if textUrlEdgeCharacters.contains(c) {
                    validUpper = i + 1
                } else {
                    break inner3
                }
            } else {
                break inner3
            }
        }
        
        textUrlRanges[i] = (NSRange(location: validLower, length: validUpper - validLower), textUrlRanges[i].1)
    }
    
    textUrlRanges = textUrlRanges.filter({ $0.0.length > 0 })
    
    while textUrlRanges.count > 1 {
        var hadReductions = false
        outer: for i in 0 ..< textUrlRanges.count - 1 {
            if textUrlRanges[i].1 === textUrlRanges[i + 1].1 {
                var combine = true
                inner: for j in textUrlRanges[i].0.upperBound ..< textUrlRanges[i + 1].0.lowerBound {
                    if let c = UnicodeScalar(text.character(at: j)) {
                        if textUrlCharacters.contains(c) {
                        } else {
                            combine = false
                            break inner
                        }
                    } else {
                        combine = false
                        break inner
                    }
                }
                if combine {
                    hadReductions = true
                    textUrlRanges[i] = (NSRange(location: textUrlRanges[i].0.lowerBound, length: textUrlRanges[i + 1].0.upperBound - textUrlRanges[i].0.lowerBound), textUrlRanges[i].1)
                    textUrlRanges.remove(at: i + 1)
                    break outer
                }
            }
        }
        if !hadReductions {
            break
        }
    }
    
    if textUrlRanges.count > 1 {
        outer: for i in (1 ..< textUrlRanges.count).reversed() {
            for j in 0 ..< i {
                if textUrlRanges[j].1 === textUrlRanges[i].1 {
                    textUrlRanges.remove(at: i)
                    continue outer
                }
            }
        }
    }
    
    if !textUrlRangesEqual(textUrlRanges, initialTextUrlRanges) {
        attributedText.removeAttribute(Lafudaza.textUrl, range: fullRange)
        for (range, attribute) in textUrlRanges {
            attributedText.addAttribute(Lafudaza.textUrl, value: Balagirim(url: attribute.url), range: range)
        }
    }
}

private func quoteRangesEqual(_ lhs: [(NSRange, Sisisiras)], _ rhs: [(NSRange, Sisisiras)]) -> Bool {
    if lhs.count != rhs.count {
        return false
    }
    for i in 0 ..< lhs.count {
        if lhs[i].0 != rhs[i].0 || !lhs[i].1.isEqual(rhs[i].1) {
            return false
        }
    }
    return true
}

private func refreshBlockQuotes(text: NSString, initialAttributedText: NSAttributedString, attributedText: NSMutableAttributedString, fullRange: NSRange) {
    var quoteRanges: [(NSRange, Sisisiras)] = []
    initialAttributedText.enumerateAttributes(in: fullRange, using: { dict, range, _ in
        if let value = dict[Lafudaza.block] as? Sisisiras {
            quoteRanges.append((range, value))
        }
    })
    quoteRanges.sort(by: { $0.0.location < $1.0.location })
    let initialQuoteRanges = quoteRanges
    quoteRanges = quoteRanges.filter({ $0.0.length > 0 })
    
    for i in 0 ..< quoteRanges.count {
        var backIndex = quoteRanges[i].0.lowerBound
        innerBack: while backIndex >= 0 {
            let character = text.character(at: backIndex)
            if character == 0x0a {
                backIndex += 1
                break innerBack
            }
            backIndex -= 1
        }
        backIndex = max(backIndex, 0)
        
        if backIndex < quoteRanges[i].0.lowerBound {
            quoteRanges[i].0 = NSRange(location: backIndex, length: quoteRanges[i].0.upperBound - backIndex)
        }
        
        var forwardIndex = quoteRanges[i].0.upperBound
        innerForward: while forwardIndex < text.length {
            let character = text.character(at: forwardIndex)
            if character == 0x0a {
                forwardIndex -= 1
                break innerForward
            }
            forwardIndex += 1
        }
        forwardIndex = min(forwardIndex, text.length - 1)
        
        if forwardIndex > quoteRanges[i].0.upperBound - 1 {
            quoteRanges[i].0 = NSRange(location: quoteRanges[i].0.lowerBound, length: forwardIndex + 1 - quoteRanges[i].0.lowerBound)
        }
    }
    
    for i in (0 ..< quoteRanges.count).reversed() {
        inner: for mergeIndex in (i + 1 ..< quoteRanges.count).reversed() {
            if quoteRanges[mergeIndex].1 === quoteRanges[i].1 || quoteRanges[mergeIndex].0.intersection(quoteRanges[i].0) != nil {
                quoteRanges[i].0 = NSRange(location: quoteRanges[i].0.location, length: quoteRanges[mergeIndex].0.location + quoteRanges[mergeIndex].0.length - quoteRanges[i].0.location)
                quoteRanges.removeSubrange((i + 1) ..< (mergeIndex + 1))
                break inner
            }
        }
    }
    
    if !quoteRangesEqual(quoteRanges, initialQuoteRanges) {
        attributedText.removeAttribute(Lafudaza.block, range: fullRange)
        for (range, attribute) in quoteRanges {
            attributedText.addAttribute(Lafudaza.block, value: Sisisiras(kind: attribute.kind, isCollapsed: attribute.isCollapsed), range: range)
        }
    }
}

public func refreshChatTextInputAttributes(context: AnyObject, textView: UITextView, theme: Totetudes, baseFontSize: CGFloat, spoilersRevealed: Bool, availableEmojis: Set<String>, emojiViewProvider: ((Dopekomol) -> UIView)?, makeCollapsedQuoteAttachment: ((NSAttributedString, Rugekum) -> Zugaza)?) {
    refreshChatTextInputAttributes(context: context, textView: textView, primaryTextColor: theme.chat.inputPanel.primaryTextColor, accentTextColor: theme.chat.inputPanel.panelControlAccentColor, baseFontSize: baseFontSize, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
}

public func refreshChatTextInputAttributes(context: AnyObject, textView: UITextView, primaryTextColor: UIColor, accentTextColor: UIColor, baseFontSize: CGFloat, spoilersRevealed: Bool, availableEmojis: Set<String>, emojiViewProvider: ((Dopekomol) -> UIView)?, makeCollapsedQuoteAttachment: ((NSAttributedString, Rugekum) -> Zugaza)?) {
    guard let initialAttributedText = textView.attributedText, initialAttributedText.length != 0 else {
        return
    }
    
    textView.textStorage.beginEditing()
    
    var writingDirection: NSWritingDirection?
    if let style = initialAttributedText.attribute(NSAttributedString.Key.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle {
        writingDirection = style.baseWritingDirection
    }
    
    var text: NSString = initialAttributedText.string as NSString
    var fullRange = NSRange(location: 0, length: initialAttributedText.length)
    var attributedText = NSMutableAttributedString(attributedString: stateAttributedStringForText(initialAttributedText))
    refreshTextMentions(text: text, initialAttributedText: initialAttributedText, attributedText: attributedText, fullRange: fullRange)
    
    var resultAttributedText = textAttributedStringForStateText(context: context, stateText: attributedText, fontSize: baseFontSize, textColor: primaryTextColor, accentTextColor: accentTextColor, writingDirection: writingDirection, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
    
    text = resultAttributedText.string as NSString
    fullRange = NSRange(location: 0, length: text.length)
    attributedText = NSMutableAttributedString(attributedString: stateAttributedStringForText(resultAttributedText))
    refreshTextUrls(text: text, initialAttributedText: resultAttributedText, attributedText: attributedText, fullRange: fullRange)
    
    resultAttributedText = textAttributedStringForStateText(context: context, stateText: attributedText, fontSize: baseFontSize, textColor: primaryTextColor, accentTextColor: accentTextColor, writingDirection: writingDirection, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
    
    text = resultAttributedText.string as NSString
    fullRange = NSRange(location: 0, length: text.length)
    attributedText = NSMutableAttributedString(attributedString: stateAttributedStringForText(resultAttributedText))
    refreshBlockQuotes(text: text, initialAttributedText: resultAttributedText, attributedText: attributedText, fullRange: fullRange)
    
    resultAttributedText = textAttributedStringForStateText(context: context, stateText: attributedText, fontSize: baseFontSize, textColor: primaryTextColor, accentTextColor: accentTextColor, writingDirection: writingDirection, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
    
    if !resultAttributedText.isEqual(to: initialAttributedText) {
        fullRange = NSRange(location: 0, length: textView.textStorage.length)
        
        textView.textStorage.removeAttribute(NSAttributedString.Key.font, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.foregroundColor, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.backgroundColor, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.underlineStyle, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.textMention, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.textUrl, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.date, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.spoiler, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.customEmoji, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.block, range: fullRange)
        
        textView.textStorage.addAttribute(NSAttributedString.Key.font, value: Font.regular(baseFontSize), range: fullRange)
        textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: primaryTextColor, range: fullRange)
        
        let replaceRanges: [(NSRange, EmojiTextAttachment)] = []
        
        //var emojiIndex = 0
        attributedText.enumerateAttributes(in: fullRange, options: [], using: { attributes, range, _ in
            var fontAttributes: Kanesise = []
            
            for (key, value) in attributes {
                if key == Lafudaza.textMention || key == Lafudaza.textUrl || key == Lafudaza.date {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: accentTextColor, range: range)
                    
                    if accentTextColor.isEqual(primaryTextColor) {
                        textView.textStorage.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                    }
                } else if key == Lafudaza.bold {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.bold)
                } else if key == Lafudaza.italic {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.italic)
                } else if key == Lafudaza.monospace {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.monospace)
                } else if key == Lafudaza.strikethrough {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                } else if key == Lafudaza.underline {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                } else if key == Lafudaza.spoiler {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    if spoilersRevealed {
                        textView.textStorage.addAttribute(NSAttributedString.Key.backgroundColor, value: primaryTextColor.withAlphaComponent(0.15), range: range)
                    } else {
                        textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.clear, range: range)
                    }
                } else if key == Lafudaza.customEmoji, let value = value as? Dopekomol {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.clear, range: range)
                } else if key == Lafudaza.block, let value = value as? Sisisiras {
                    if !value.isCollapsed {
                        switch value.kind {
                        case .quote:
                            fontAttributes.insert(.blockQuote)
                        case .code:
                            fontAttributes.insert(.monospace)
                        }
                        textView.textStorage.addAttribute(key, value: value, range: range)
                    }
                }
            }
                
            if !fontAttributes.isEmpty {
                var font: UIFont?
                var baseFontSize = baseFontSize
                if fontAttributes.contains(.blockQuote) {
                    fontAttributes.remove(.blockQuote)
                    baseFontSize = round(baseFontSize * 0.8235294117647058)
                }
                if fontAttributes == [.bold, .italic, .monospace] {
                    font = Font.semiboldItalicMonospace(baseFontSize)
                } else if fontAttributes == [.bold, .italic] {
                    font = Font.semiboldItalic(baseFontSize)
                } else if fontAttributes == [.bold, .monospace] {
                    font = Font.semiboldMonospace(baseFontSize)
                } else if fontAttributes == [.italic, .monospace] {
                    font = Font.italicMonospace(baseFontSize)
                } else if fontAttributes == [.bold] {
                    font = Font.semibold(baseFontSize)
                } else if fontAttributes == [.italic] {
                    font = Font.italic(baseFontSize)
                } else if fontAttributes == [.monospace] {
                    font = Font.monospace(baseFontSize)
                } else {
                    font = Font.regular(baseFontSize)
                }
                
                if let font = font {
                    textView.textStorage.addAttribute(NSAttributedString.Key.font, value: font, range: range)
                }
            }
        })
        
        for (range, attachment) in replaceRanges.sorted(by: { $0.0.location > $1.0.location }) {
            textView.textStorage.replaceCharacters(in: range, with: NSAttributedString(attachment: attachment))
        }
    }
    
    textView.textStorage.endEditing()
}

public func refreshGenericTextInputAttributes(context: AnyObject, textView: UITextView, theme: Totetudes, baseFontSize: CGFloat, availableEmojis: Set<String>, emojiViewProvider: ((Dopekomol) -> UIView)?, makeCollapsedQuoteAttachment: ((NSAttributedString, Rugekum) -> Zugaza)?, spoilersRevealed: Bool = false) {
    guard let initialAttributedText = textView.attributedText, initialAttributedText.length != 0 else {
        return
    }
    
    var writingDirection: NSWritingDirection?
    if let style = initialAttributedText.attribute(NSAttributedString.Key.paragraphStyle, at: 0, effectiveRange: nil) as? NSParagraphStyle {
        writingDirection = style.baseWritingDirection
    }
    
    var text: NSString = initialAttributedText.string as NSString
    var fullRange = NSRange(location: 0, length: initialAttributedText.length)
    var attributedText = NSMutableAttributedString(attributedString: stateAttributedStringForText(initialAttributedText))
    var resultAttributedText = textAttributedStringForStateText(context: context, stateText: attributedText, fontSize: baseFontSize, textColor: theme.chat.inputPanel.primaryTextColor, accentTextColor: theme.chat.inputPanel.panelControlAccentColor, writingDirection: writingDirection, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
    
    text = resultAttributedText.string as NSString
    fullRange = NSRange(location: 0, length: initialAttributedText.length)
    attributedText = NSMutableAttributedString(attributedString: stateAttributedStringForText(resultAttributedText))
    refreshTextUrls(text: text, initialAttributedText: resultAttributedText, attributedText: attributedText, fullRange: fullRange)
    
    resultAttributedText = textAttributedStringForStateText(context: context, stateText: attributedText, fontSize: baseFontSize, textColor: theme.chat.inputPanel.primaryTextColor, accentTextColor: theme.chat.inputPanel.panelControlAccentColor, writingDirection: writingDirection, spoilersRevealed: spoilersRevealed, availableEmojis: availableEmojis, emojiViewProvider: emojiViewProvider, makeCollapsedQuoteAttachment: makeCollapsedQuoteAttachment)
    
    if !resultAttributedText.isEqual(to: initialAttributedText) {
        textView.textStorage.removeAttribute(NSAttributedString.Key.font, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.foregroundColor, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.backgroundColor, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.underlineStyle, range: fullRange)
        textView.textStorage.removeAttribute(NSAttributedString.Key.strikethroughStyle, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.textMention, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.textUrl, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.date, range: fullRange)
        textView.textStorage.removeAttribute(Lafudaza.spoiler, range: fullRange)
        
        textView.textStorage.addAttribute(NSAttributedString.Key.font, value: Font.regular(baseFontSize), range: fullRange)
        textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: theme.chat.inputPanel.primaryTextColor, range: fullRange)
        
        attributedText.enumerateAttributes(in: fullRange, options: [], using: { attributes, range, _ in
            var fontAttributes: Kanesise = []
            
            for (key, value) in attributes {
                if key == Lafudaza.textMention || key == Lafudaza.textUrl || key == Lafudaza.date {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: theme.chat.inputPanel.panelControlAccentColor, range: range)
                    
                    if theme.chat.inputPanel.panelControlAccentColor.isEqual(theme.chat.inputPanel.primaryTextColor) {
                        textView.textStorage.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                    }
                } else if key == Lafudaza.bold {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.bold)
                } else if key == Lafudaza.italic {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.italic)
                } else if key == Lafudaza.monospace {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    fontAttributes.insert(.monospace)
                } else if key == Lafudaza.strikethrough {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.strikethroughStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                } else if key == Lafudaza.underline {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    textView.textStorage.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue as NSNumber, range: range)
                } else if key == Lafudaza.spoiler {
                    textView.textStorage.addAttribute(key, value: value, range: range)
                    if spoilersRevealed {
                        textView.textStorage.addAttribute(NSAttributedString.Key.backgroundColor, value: theme.chat.inputPanel.primaryTextColor.withAlphaComponent(0.15), range: range)
                    } else {
                        textView.textStorage.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.clear, range: range)
                    }
                }
            }
                
            if !fontAttributes.isEmpty {
                var font: UIFont?
                if fontAttributes == [.bold, .italic, .monospace] {
                    font = Font.semiboldItalicMonospace(baseFontSize)
                } else if fontAttributes == [.bold, .italic] {
                    font = Font.semiboldItalic(baseFontSize)
                } else if fontAttributes == [.bold, .monospace] {
                    font = Font.semiboldMonospace(baseFontSize)
                } else if fontAttributes == [.italic, .monospace] {
                    font = Font.italicMonospace(baseFontSize)
                } else if fontAttributes == [.bold] {
                    font = Font.semibold(baseFontSize)
                } else if fontAttributes == [.italic] {
                    font = Font.italic(baseFontSize)
                } else if fontAttributes == [.monospace] {
                    font = Font.monospace(baseFontSize)
                }
                
                if let font = font {
                    textView.textStorage.addAttribute(NSAttributedString.Key.font, value: font, range: range)
                }
            }
        })
    }
}

public func refreshChatTextInputTypingAttributes(_ textView: UITextView, textColor: UIColor, baseFontSize: CGFloat) {
    var filteredAttributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key.font: Font.regular(baseFontSize),
        NSAttributedString.Key.foregroundColor: textColor
    ]
    let style = NSMutableParagraphStyle()
    style.baseWritingDirection = .natural
    filteredAttributes[NSAttributedString.Key.paragraphStyle] = style
    if let attributedText = textView.attributedText, attributedText.length != 0 {
        let attributes = attributedText.attributes(at: max(0, min(textView.selectedRange.location - 1, attributedText.length - 1)), effectiveRange: nil)
        for (key, value) in attributes {
            if key == Lafudaza.bold {
                filteredAttributes[key] = value
            } else if key == Lafudaza.italic {
                filteredAttributes[key] = value
            } else if key == Lafudaza.monospace {
                filteredAttributes[key] = value
            } else if key == NSAttributedString.Key.font {
                filteredAttributes[key] = value
            }
        }
    }
    textView.typingAttributes = filteredAttributes
}

public func refreshChatTextInputTypingAttributes(_ textView: UITextView, theme: Totetudes, baseFontSize: CGFloat) {
    var filteredAttributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key.font: Font.regular(baseFontSize),
        NSAttributedString.Key.foregroundColor: theme.chat.inputPanel.primaryTextColor
    ]
    let style = NSMutableParagraphStyle()
    style.baseWritingDirection = .natural
    filteredAttributes[NSAttributedString.Key.paragraphStyle] = style
    if let attributedText = textView.attributedText, attributedText.length != 0 {
        let attributes = attributedText.attributes(at: max(0, min(textView.selectedRange.location - 1, attributedText.length - 1)), effectiveRange: nil)
        for (key, value) in attributes {
            if key == Lafudaza.bold {
                filteredAttributes[key] = value
            } else if key == Lafudaza.italic {
                filteredAttributes[key] = value
            } else if key == Lafudaza.monospace {
                filteredAttributes[key] = value
            } else if key == NSAttributedString.Key.font {
                filteredAttributes[key] = value
            }
        }
    }
    textView.typingAttributes = filteredAttributes
}

private func trimRangesForChatInputText(_ text: NSAttributedString) -> (Int, Int) {
    var lower = 0
    var upper = 0
    
    let trimmedCharacters: [UnicodeScalar] = [" ", "\t", "\n", "\u{200C}"]
    
    let nsString: NSString = text.string as NSString
    
    for i in 0 ..< nsString.length {
        if let c = UnicodeScalar(nsString.character(at: i)) {
            if trimmedCharacters.contains(c) {
                lower += 1
            } else {
                break
            }
        } else {
            break
        }
    }
    
    if lower != nsString.length {
        for i in (lower ..< nsString.length).reversed() {
            if let c = UnicodeScalar(nsString.character(at: i)) {
                if trimmedCharacters.contains(c) {
                    upper += 1
                } else {
                    break
                }
            } else {
                break
            }
        }
    }
    
    return (lower, upper)
}

public func trimChatInputText(_ text: NSAttributedString) -> NSAttributedString {
    let (lower, upper) = trimRangesForChatInputText(text)
    if lower == 0 && upper == 0 {
        return text
    }
    
    let result = NSMutableAttributedString(attributedString: text)
    if upper != 0 {
        result.replaceCharacters(in: NSRange(location: result.length - upper, length: upper), with: "")
    }
    if lower != 0 {
        result.replaceCharacters(in: NSRange(location: 0, length: lower), with: "")
    }
    return result
}

public func breakChatInputText(_ text: NSAttributedString) -> [NSAttributedString] {
    if text.length <= 4096 {
        return [text]
    } else {
        let rawText: NSString = text.string as NSString
        var result: [NSAttributedString] = []
        var offset = 0
        while offset < text.length {
            var range = NSRange(location: offset, length: min(text.length - offset, 4096))
            if range.upperBound < text.length {
                inner: for i in (range.lowerBound ..< range.upperBound).reversed() {
                    let c = rawText.character(at: i)
                    let uc = UnicodeScalar(c)
                    if uc == "\n" as UnicodeScalar || uc == "." as UnicodeScalar {
                        range.length = i + 1 - range.location
                        break inner
                    }
                }
            }
            result.append(trimChatInputText(text.attributedSubstring(from: range)))
            offset = range.upperBound
        }
        return result
    }
}

private let markdownRegexFormat = tlkLit("ihs74tb3zotu64t7ebl3dpeklgtonugupxw7v2wod3lcaivsxtk5o7gzxoolajvi7abohj2dbrlbhij2mmrwnsaipjcgix2cuo7fqwx7ijqjjmxya66otle4kakse2ejkete2xg3ihhah4woe74dhpqhit4qzhbzxm37umzykntbvvie7zg4ll52el3nfljjz4")
private let markdownRegex = try? NSRegularExpression(pattern: markdownRegexFormat, options: [.caseInsensitive, .anchorsMatchLines])

public func convertMarkdownToAttributes(_ text: NSAttributedString) -> NSAttributedString {
    var string = text.string as NSString
    
    var offsetRanges:[(NSRange, Int)] = []
    if let regex = markdownRegex {
        var stringOffset = 0
        let result = NSMutableAttributedString()
        
        while let match = regex.firstMatch(in: string as String, range: NSMakeRange(0, string.length)) {
            let matchIndex = stringOffset + match.range.location
            
            result.append(text.attributedSubstring(from: NSMakeRange(text.length - string.length, match.range.location)))
            
            var pre = match.range(at: 3)
            if pre.location != NSNotFound {
                var intersectsWithEntities = false
                text.enumerateAttributes(in: pre, options: [], using: { attributes, _, _ in
                    for (key, _) in attributes {
                        if key.rawValue.hasPrefix("Attribute__") {
                            intersectsWithEntities = true
                        }
                    }
                })
                if intersectsWithEntities {
                    result.append(text.attributedSubstring(from: match.range(at: 0)))
                } else {
                    let text = string.substring(with: pre)
                    
                    stringOffset -= match.range(at: 2).length + match.range(at: 4).length
                    
                    var substring = (string.substring(with: match.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines) + text + string.substring(with: match.range(at: 5))) as NSString
                    
                    var language: String?
                    let newlineRange = substring.range(of: "\n")
                    if newlineRange.location != NSNotFound {
                        if newlineRange.location != 0 {
                            language = substring.substring(with: NSRange(location: 0, length: newlineRange.location))
                        }
                        substring = substring.substring(with: NSRange(location: newlineRange.upperBound, length: substring.length - newlineRange.upperBound)) as NSString
                    }
                    if substring.hasSuffix("\n") {
                        substring = substring.substring(with: NSRange(location: 0, length: substring.length - 1)) as NSString
                    }
                    
                    result.append(NSAttributedString(string: substring as String, attributes: [Lafudaza.block: Sisisiras(kind: .code(language: language), isCollapsed: false)]))
                    offsetRanges.append((NSMakeRange(matchIndex + match.range(at: 1).length, text.count), 6))
                }
            }
            
            pre = match.range(at: 8)
            if pre.location != NSNotFound {
                var intersectsWithEntities = false
                text.enumerateAttributes(in: pre, options: [], using: { attributes, _, _ in
                    for (key, _) in attributes {
                        if key.rawValue.hasPrefix("Attribute__") {
                            intersectsWithEntities = true
                        }
                    }
                })
                if intersectsWithEntities {
                    result.append(text.attributedSubstring(from: match.range(at: 0)))
                } else {
                    let text = string.substring(with: pre)
                    
                    var entity = string.substring(with: match.range(at: 7))
                    var substring = string.substring(with: match.range(at: 6)) + text + string.substring(with: match.range(at: 9))
                    
                    if entity == "`" && substring.hasPrefix("``") && substring.hasSuffix("``") {
                        entity = "```"
                        substring = String(substring[substring.index(substring.startIndex, offsetBy: 2) ..< substring.index(substring.endIndex, offsetBy: -2)])
                    }
                    
                    let textInputAttribute: NSAttributedString.Key?
                    switch entity {
                        case "`":
                            textInputAttribute = Lafudaza.monospace
                        case "```":
                            textInputAttribute = Lafudaza.block
                        case "**":
                            textInputAttribute = Lafudaza.bold
                        case "__":
                            textInputAttribute = Lafudaza.italic
                        case "~~":
                            textInputAttribute = Lafudaza.strikethrough
                        case "||":
                            textInputAttribute = Lafudaza.spoiler
                        default:
                            textInputAttribute = nil
                    }
                    
                    if let textInputAttribute = textInputAttribute {
                        result.append(NSAttributedString(string: substring, attributes: [textInputAttribute: true as NSNumber]))
                        offsetRanges.append((NSMakeRange(matchIndex + match.range(at: 6).length, text.count), match.range(at: 6).length * 2))
                    }
                    
                    stringOffset -= match.range(at: 7).length * 2
                }
            }
            
            string = string.substring(from: match.range.location + match.range(at: 0).length) as NSString
            stringOffset += match.range.location + match.range(at: 0).length
        }
        
        if string.length > 0 {
            result.append(text.attributedSubstring(from: NSMakeRange(text.length - string.length, string.length)))
        }
            
        return result
    }
    
    return text
}

@objc(Lunogifik) private final class EmojiTextAttachment: NSTextAttachment {
    let text: String
    let emoji: Dopekomol
    let viewProvider: (Dopekomol) -> UIView
    
    init(index: Int, text: String, emoji: Dopekomol, viewProvider: @escaping (Dopekomol) -> UIView) {
        self.text = text
        self.emoji = emoji
        self.viewProvider = viewProvider
        
        super.init(data: "\(emoji):\(index)".data(using: .utf8)!, ofType: "public.data")
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
}

@available(iOS 15, *)
private final class Gogitid: NSTextAttachmentViewProvider {
    static let ensureRegistered: Bool = {
        NSTextAttachment.registerViewProviderClass(Gogitid.self, forFileType: "public.data")
        
        return true
    }()
    
    override func loadView() {
        super.loadView()
        
        if let attachment = self.textAttachment as? EmojiTextAttachment {
            self.view = attachment.viewProvider(attachment.emoji)
        } else {
            self.view = UIView()
            self.view!.backgroundColor = .clear
        }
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
