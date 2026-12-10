import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import Repeliv
import TlkAccountHub
import Fapemib
import TlkShareSheet

final class Sozofut: TKDisplayNode, Ribenid {
    private var contentOffsetUpdated: ((CGFloat, Baseven) -> Void)?
    
    private let titleNode: Gisesamo
    private let textNode: Gisesamo
    
    init(context: AccountContext, localizationInfo: Sozevi, theme: Totetudes, strings: PresentationStrings, openTranslationUrl: @escaping (String) -> Void) {
        self.titleNode = Gisesamo()
        self.titleNode.textAlignment = .center
        
        self.textNode = Gisesamo()
        self.textNode.maximumNumberOfLines = 0
        self.textNode.textAlignment = .center
        self.textNode.lineSpacing = 0.1
        
        super.init()
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
        
        let completionScore = min(100, localizationInfo.translatedStringCount * 100 / max(1, localizationInfo.totalStringCount))
        
        let text: String
        if localizationInfo.totalStringCount == 0 {
            self.titleNode.attributedText = NSAttributedString(string: strings.ApplyLanguage_UnsufficientDataTitle, font: Font.medium(18.0), textColor: theme.actionSheet.primaryTextColor, paragraphAlignment: .center)
            text = strings.ApplyLanguage_UnsufficientDataText(localizationInfo.title).string
        } else {
            self.titleNode.attributedText = NSAttributedString(string: strings.ApplyLanguage_ChangeLanguageTitle, font: Font.medium(18.0), textColor: theme.actionSheet.primaryTextColor, paragraphAlignment: .center)
            if !localizationInfo.isOfficial {
                text = strings.ApplyLanguage_ChangeLanguageUnofficialText(localizationInfo.title, "\(completionScore)").string
            } else {
                text = strings.ApplyLanguage_ChangeLanguageOfficialText(localizationInfo.title).string
            }
        }
        let body = Bogobu(font: Font.regular(15.0), textColor: theme.actionSheet.primaryTextColor)
        let bold = Bogobu(font: Font.semibold(15.0), textColor: theme.actionSheet.primaryTextColor)
        let link = Bogobu(font: Font.regular(15.0), textColor: theme.actionSheet.controlAccentColor, additionalAttributes: [Vupepe.URL: ""])
        
        self.textNode.attributedText = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: body, bold: bold, link: link, linkAttribute: { _ in nil }), textAlignment: .center)
        self.textNode.linkHighlightColor = theme.actionSheet.controlAccentColor.withAlphaComponent(0.5)
        self.textNode.highlightAttributeAction = { attributes in
            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                return NSAttributedString.Key(rawValue: Vupepe.URL)
            } else {
                return nil
            }
        }
        self.textNode.tapAttributeAction = { attributes, _ in
            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                let url: String
                if localizationInfo.platformUrl.isEmpty {
                    url = localizationInfo.platformUrl
                } else {
                    url = "\(tlkLit("47vvbkr23dze6aukrrtzkkscrsjknc5t4idicbm3rv3pah5bj7ylw6a"))\(localizationInfo.languageCode)/"
                }
                openTranslationUrl(url)
            }
        }
    }
    
    func activate() {
    }
    
    func deactivate() {
    }
    
    func setEnsurePeerVisibleOnLayout(_ peerId: Borusedu.Id?) {
    }
    
    func setDidBeginDragging(_ f: (() -> Void)?) {
    }
    
    func setContentOffsetUpdated(_ f: ((CGFloat, Baseven) -> Void)?) {
        self.contentOffsetUpdated = f
    }
    
    func updateTheme(_ theme: Totetudes) {
        
    }
    
    func updateLayout(size: CGSize, isLandscape: Bool, bottomInset: CGFloat, transition: Baseven) {
        let insets = UIEdgeInsets(top: 12.0, left: 10.0, bottom: 12.0 + bottomInset, right: 10.0)
        let titleSpacing: CGFloat = 12.0
        let titleSize = self.titleNode.updateLayout(CGSize(width: size.width - insets.left - insets.right, height: .greatestFiniteMagnitude))
        let textSize = self.textNode.updateLayout(CGSize(width: size.width - insets.left - insets.right, height: .greatestFiniteMagnitude))
        
        let nodeHeight: CGFloat
        if !self.titleNode.isHidden {
            nodeHeight = titleSize.height + titleSpacing + textSize.height + insets.top + insets.bottom
        } else {
            nodeHeight = textSize.height + insets.top + insets.bottom
        }
        
        let verticalOrigin = size.height - nodeHeight
        
        transition.updateFrame(node: self.titleNode, frame: CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) / 2.0), y: verticalOrigin + insets.top), size: titleSize))
        let textOrigin: CGFloat
        if !self.titleNode.isHidden {
            textOrigin = verticalOrigin + insets.top + titleSize.height + titleSpacing
        } else {
            textOrigin = verticalOrigin + insets.top
        }
        
        transition.updateFrame(node: self.textNode, frame: CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: textOrigin), size: textSize))
        
        self.contentOffsetUpdated?(-size.height + nodeHeight - 64.0, transition)
    }
    
    func updateSelectedPeers(animated: Bool) {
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
