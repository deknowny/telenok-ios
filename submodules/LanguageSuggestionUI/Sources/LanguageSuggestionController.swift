import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import Zasoran
import TlkAccountHub
import AppBundle

public struct Manukiseb {
    let ChooseLanguage: String
    let Other: String
    let English: String
    
    public init(localization: Babizafa) {
        var chooseLanguage = tlkLit("dtj3azwew6ddtqep2sdpc3t5r7fgmmk4")
        var other = "Other"
        var english = "English"
        
        for entry in localization.extractedEntries {
            switch entry {
                case let .string(key, value):
                    switch key {
                        case "Localization.ChooseLanguage":
                            chooseLanguage = value
                        case "Localization.LanguageOther":
                            other = value
                        case "Localization.EnglishLanguageName":
                            english = value
                        default:
                            break
                    }
                default:
                    break
            }
        }
        
        self.ChooseLanguage = chooseLanguage
        self.Other = other
        self.English = english
    }

    public init(bundle: Bundle?) {
        var chooseLanguage = tlkLit("dtj3azwew6ddtqep2sdpc3t5r7fgmmk4")
        var other = "Other"
        var english = "English"
        
        if let bundle = bundle {
            for key in Manukiseb.keys {
                // The bundled English has its dotted keys ciphered: "~" + cipher of the key (build-system/GenerateStrings/EncodeBundledKeys.py).
                let bundledKey = "~" + tlkEncodeName(key)
                var value = bundle.localizedString(forKey: bundledKey, value: nil, table: nil)
                if value == bundledKey {
                    value = bundle.localizedString(forKey: key, value: nil, table: nil)
                }
                if value != key && value != bundledKey {
                    switch key {
                        case "Localization.ChooseLanguage":
                            chooseLanguage = value
                        case "Localization.LanguageOther":
                            other = value
                        case "Localization.EnglishLanguageName":
                            english = value
                        default:
                            break
                    }
                }
            }
        }
        
        self.ChooseLanguage = chooseLanguage
        self.Other = other
        self.English = english
    }
    
    public static let keys: [String] = [
        tlkLit("2g3ynezzvwjftmabkaugdevru6ty3jtv5oltc37fxg4q"),
        tlkLit("yijw2u3lqdnfvtyv4gad6zezwapj5a7dk766ld5qy4"),
        tlkLit("olvmax64hwtkv5hbxtwmriirejmggykby2qqohmacy6mhmyv57oq")
    ]
}

private enum Dosuse {
    case localization(String)
    case disclosure
    case action
}

private struct Buzabomi {
    public let type: Dosuse
    public let title: String
    public let subtitle: String?
    public let action: () -> Void
    
    public init(type: Dosuse, title: String, subtitle: String?, action: @escaping () -> Void) {
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }
}

private final class Reluza: Vidovorom {
    private let backgroundNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let subtitleNode: TKTextNode
    private let iconNode: TKImageNode
    
    let item: Buzabomi
    
    override var isSelected: Bool {
        didSet {
            if case .localization = self.item.type {
                self.iconNode.isHidden = !self.isSelected
            }
        }
    }
    
    init(theme: Totetudes, item: Buzabomi) {
        self.item = item
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = theme.actionSheet.opaqueItemHighlightedBackgroundColor
        self.backgroundNode.alpha = 0.0
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.backgroundColor = theme.actionSheet.opaqueItemSeparatorColor
        
        self.subtitleNode = TKTextNode()
        
        self.iconNode = TKImageNode()
    
        super.init()
        
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.separatorNode)
        self.addSubnode(self.iconNode)
        
        var color: UIColor = theme.actionSheet.primaryTextColor
        var alignment: TKHorizontalAlignment = .left
        var inset: CGFloat = 19.0
        var icon: UIImage?
        switch item.type {
            case .action:
                alignment = .middle
                color = theme.actionSheet.controlAccentColor
                inset = 0.0
            case .disclosure:
                icon = Siruvuzek.disclosureArrowImage(theme)
            case .localization:
                icon = Siruvuzek.checkIconImage(theme)
        }
        
        self.iconNode.image = icon
        self.contentHorizontalAlignment = alignment
        self.setTitle(item.title, with: Font.regular(17.0), with: color, for: [])
        
        var titleVerticalOffset: CGFloat = 0.0
        if let subtitle = item.subtitle {
            self.subtitleNode.attributedText = NSAttributedString(string: subtitle, font: Font.regular(14.0), textColor: theme.actionSheet.secondaryTextColor)
            titleVerticalOffset = 20.0
        }
        self.contentEdgeInsets = UIEdgeInsets(top: 0.0, left: inset, bottom: titleVerticalOffset, right: 0.0)
        
        self.highligthedChanged = { [weak self] value in
            if let strongSelf = self {
                if value {
                    if strongSelf.backgroundNode.supernode == nil {
                        strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                    }
                    strongSelf.backgroundNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.backgroundNode.alpha = 1.0
                } else if !strongSelf.backgroundNode.alpha.isZero {
                    strongSelf.backgroundNode.alpha = 0.0
                    strongSelf.backgroundNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25)
                }
            }
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
    }
    
    @objc func pressed() {
        self.item.action()
    }
    
    public func updateLayout(_ constrainedSize: CGSize) -> CGSize {
        let bounds = CGRect(origin: CGPoint(), size: CGSize(width: constrainedSize.width, height: self.item.subtitle != nil ? 58.0 : 44.0))
        self.backgroundNode.frame = bounds
        
        let subtitleSize = self.subtitleNode.measure(bounds.size)
        self.subtitleNode.frame = CGRect(origin: CGPoint(x: 19.0, y: 31.0), size: subtitleSize)
        self.separatorNode.frame = CGRect(x: 0.0, y: bounds.height - UIScreenPixel, width: bounds.width, height: UIScreenPixel)
        if let icon = self.iconNode.image {
            self.iconNode.frame = CGRect(origin: CGPoint(x: bounds.width - icon.size.width - 19.0, y: floorToScreenPixels((bounds.height - icon.size.height) / 2.0)), size: icon.size)
        }
        return bounds.size
    }
}

private final class Gerufafe: Suveta {
    private var validLayout: CGSize?
    
    private let titleNode: TKTextNode
    private let subtitleNode: TKTextNode
    private let titleSeparatorNode: TKDisplayNode
    private let activityIndicator: ActivityIndicator
    
    private var nodes: [Reluza]
    
    private let disposable = Kuzapedu()
    
    override var dismissOnOutsideTap: Bool {
        return self.isUserInteractionEnabled
    }
    
    init(presentationData: Gasutu, strings: Manukiseb, englishStrings: Manukiseb, suggestedLocalization: Sozevi, openSelection: @escaping () -> Void, applyLocalization: @escaping (String, () -> Void) -> Void, dismiss: @escaping () -> Void) {
        let selectedLocalization = Ketoni(suggestedLocalization.languageCode, ignoreRepeated: true)
        
        self.titleNode = TKTextNode()
        self.titleNode.attributedText = NSAttributedString(string: strings.ChooseLanguage, font: Font.bold(presentationData.listsFontSize.baseDisplaySize), textColor: presentationData.theme.actionSheet.primaryTextColor, paragraphAlignment: .center)
        self.titleNode.maximumNumberOfLines = 2
        
        self.subtitleNode = TKTextNode()
        self.subtitleNode.attributedText = NSAttributedString(string: englishStrings.ChooseLanguage, font: Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0)), textColor: presentationData.theme.actionSheet.secondaryTextColor, paragraphAlignment: .center)
        self.subtitleNode.maximumNumberOfLines = 2
        
        self.titleSeparatorNode = TKDisplayNode()
        self.titleSeparatorNode.backgroundColor = presentationData.theme.actionSheet.opaqueItemSeparatorColor
        
        self.activityIndicator = ActivityIndicator(type: .custom(presentationData.theme.actionSheet.controlAccentColor, 22.0, 1.0, false))
        self.activityIndicator.isHidden = true
        
        var items: [Buzabomi] = []
        items.append(Buzabomi(type: .localization(suggestedLocalization.languageCode), title: suggestedLocalization.localizedTitle, subtitle: suggestedLocalization.title, action: {
                selectedLocalization.set(suggestedLocalization.languageCode)
        }))
        items.append(Buzabomi(type: .localization("en"), title: strings.English, subtitle: englishStrings.English, action: {
            selectedLocalization.set("en")
        }))
        items.append(Buzabomi(type: .disclosure, title: strings.Other, subtitle: englishStrings.Other != strings.Other ? englishStrings.Other : nil, action: {
            openSelection()
        }))
        
        var applyImpl: (() -> Void)?
        items.append(Buzabomi(type: .action, title: "OK", subtitle: nil, action: {
            applyImpl?()
        }))
        
        self.nodes = items.map { Reluza(theme: presentationData.theme, item: $0) }
        
        super.init()
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.titleSeparatorNode)
        self.addSubnode(self.activityIndicator)
        for node in self.nodes {
            self.addSubnode(node)
        }
        
        self.disposable.set(selectedLocalization.get().start(next: { [weak self] selectedCode in
            if let strongSelf = self {
                for node in strongSelf.nodes {
                    if case let .localization(code) = node.item.type {
                        node.isSelected = code == selectedCode
                    }
                }
            }
        }))
        
        applyImpl = { [weak self] in
            if let strongSelf = self {
                strongSelf.isUserInteractionEnabled = false
                
                _ = (selectedLocalization.get()
                |> take(1)).start(next: { selectedCode in
                    applyLocalization(selectedCode, { [weak self] in
                        if let strongSelf = self {
                            strongSelf.activityIndicator.isHidden = false
                            if let lastNode = strongSelf.nodes.last {
                                lastNode.isHidden = true
                            }
                        }
                    })
                })
            }
        }
    }
    
    deinit {
        self.disposable.dispose()
    }
 
    override func updateLayout(size: CGSize, transition: Baseven) -> CGSize {
        var size = size
        size.width = min(size.width, 270.0)
        
        self.validLayout = size
        
        var origin: CGPoint = CGPoint(x: 0.0, y: 17.0)
        
        let titleSize = self.titleNode.measure(size)
        transition.updateFrame(node: self.titleNode, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - titleSize.width) / 2.0), y: origin.y), size: titleSize))
        origin.y += titleSize.height + 3.0
        
        let subtitleSize = self.subtitleNode.measure(size)
        transition.updateFrame(node: self.subtitleNode, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - subtitleSize.width) / 2.0), y: origin.y), size: subtitleSize))
        origin.y += subtitleSize.height + 17.0
        transition.updateFrame(node: self.titleSeparatorNode, frame: CGRect(x: 0.0, y: origin.y - UIScreenPixel, width: size.width, height: UIScreenPixel))
        
        var lastNodeSize: CGSize?
        for node in self.nodes {
            let size = node.updateLayout(size)
            transition.updateFrame(node: node, frame: CGRect(origin: origin, size: size))
            origin.y += size.height
            lastNodeSize = size
        }
        
        if let lastSize = lastNodeSize {
            let indicatorSize = self.activityIndicator.measure(CGSize(width: 100.0, height: 100.0))
            transition.updateFrame(node: self.activityIndicator, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - indicatorSize.width) / 2.0), y: origin.y - lastSize.height + floorToScreenPixels((lastSize.height - indicatorSize.height) / 2.0)), size: indicatorSize))
        }
        
        return CGSize(width: size.width, height: origin.y - UIScreenPixel)
    }
}

public func languageSuggestionController(context: AccountContext, suggestedLocalization: Babizafa, currentLanguageCode: String, openSelection: @escaping () -> Void) -> Lagofig? {
    guard let localization = suggestedLocalization.availableLocalizations.filter({ $0.languageCode == suggestedLocalization.languageCode }).first else {
        return nil
    }
    
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = Manukiseb(localization: suggestedLocalization)
    guard let mainPath = getAppBundle().path(forResource: "en", ofType: "lproj") else {
        return nil
    }
    let englishStrings = Manukiseb(bundle: Bundle(path: mainPath))
    
    let disposable = Kuzapedu()
    
    var dismissImpl: ((Bool) -> Void)?
    let contentNode = Gerufafe(presentationData: presentationData, strings: strings, englishStrings: englishStrings, suggestedLocalization: localization, openSelection: {
        dismissImpl?(true)
        openSelection()
    }, applyLocalization: { languageCode, startActivity in
        if languageCode == currentLanguageCode {
            dismissImpl?(true)
        } else {
            startActivity()
            disposable.set((context.engine.localization.downloadAndApplyLocalization(accountManager: context.sharedContext.accountManager, languageCode: languageCode)
            |> deliverOnMainQueue).start(completed: {
                dismissImpl?(true)
            }))
        }
    }, dismiss: {
        dismissImpl?(true)
    })
    let controller = Lagofig(theme: Gefivapif(presentationData: presentationData), contentNode: contentNode)
    dismissImpl = { [weak controller] animated in
        if animated {
            controller?.dismissAnimated()
        } else {
            controller?.dismiss()
        }
    }
    return controller
}

// Telenok: bundled names (Localizable keys, image sets) are ciphered with the seed of telenok-scripts/uniq/salt.txt:
// UTF-8 XOR a SplitMix64 keystream, base32 lowercase (telenok-scripts/uniq/uniq_names.py, written by uniq_assets.py).
private let tlkNameSeed: UInt64 = 0xBB6C85CC807B9B16

private func tlkNameKeystream(_ count: Int) -> [UInt8] {
    var state = tlkNameSeed ^ (UInt64(count) &* 0x9E3779B97F4A7C15)
    var out: [UInt8] = []
    out.reserveCapacity(count + 8)
    while out.count < count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        for i in 0 ..< 8 {
            out.append(UInt8(truncatingIfNeeded: z >> UInt64(8 * i)))
        }
    }
    return Array(out.prefix(count))
}

private func tlkEncodeName(_ text: String) -> String {
    let alphabet = Array("abcdefghijklmnopqrstuvwxyz234567".utf8)
    let data = Array(text.utf8)
    let keystream = tlkNameKeystream(data.count)
    var out: [UInt8] = []
    out.reserveCapacity(data.count * 8 / 5 + 1)
    var acc: UInt32 = 0
    var bits = 0
    for i in 0 ..< data.count {
        acc = (acc << 8) | UInt32(data[i] ^ keystream[i])
        bits += 8
        while bits >= 5 {
            bits -= 5
            out.append(alphabet[Int((acc >> UInt32(bits)) & 31)])
        }
    }
    if bits > 0 {
        out.append(alphabet[Int((acc << UInt32(5 - bits)) & 31)])
    }
    return String(decoding: out, as: UTF8.self)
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
