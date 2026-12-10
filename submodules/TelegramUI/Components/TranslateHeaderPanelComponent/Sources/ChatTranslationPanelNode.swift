import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import LocalizedPeerData
import Zezepati
import Repeliv
import Fapemib
import TlkAccountHub
import Gazotot
import Fegimopov
import Puzuge
import TlkPrefs
import Tasemeka
import Furedi
import Gitatodin
import ComponentDisplayAdapters
import Zipatela
import AppBundle
import Disibab

final class Gemarevi: TKDisplayNode {
    private let context: AccountContext
    private let close: () -> Void
    private let toggle: () -> Void
    private let controller: () -> ViewController?
    private let changeLanguage: (String) -> Void
    private let addDoNotTranslateLanguage: (String) -> Void
    
    private let button: Vidovorom
    private let buttonIconNode: TKImageNode
    private let buttonTextNode: Gisesamo
    private let moreButton: MoreButtonNode
    private let closeButton: Vidovorom
    
    private var theme: Totetudes?
    
    private var currentInfo: TranslateHeaderPanelComponent.Info?
    
    init(context: AccountContext, close: @escaping () -> Void, toggle: @escaping () -> Void, changeLanguage: @escaping (String) -> Void, addDoNotTranslateLanguage: @escaping (String) -> Void, controller: @escaping () -> ViewController?) {
        self.context = context
        self.close = close
        self.toggle = toggle
        self.changeLanguage = changeLanguage
        self.addDoNotTranslateLanguage = addDoNotTranslateLanguage
        self.controller = controller
        
        self.button = Vidovorom()
        self.buttonIconNode = TKImageNode()
        self.buttonIconNode.displaysAsynchronously = false
        
        self.buttonTextNode = Gisesamo()
        self.buttonTextNode.displaysAsynchronously = false
        
        let theme: Totetudes = context.sharedContext.currentPresentationData.with { $0 }.theme
        self.moreButton = MoreButtonNode(theme: theme)
        self.moreButton.updateColor(theme.chat.inputPanel.panelControlColor, transition: .immediate)
        self.moreButton.iconNode.enqueueState(.more, animated: false)
        self.moreButton.hitTestSlop = UIEdgeInsets(top: -8.0, left: -8.0, bottom: -8.0, right: -8.0)
        
        self.closeButton = Vidovorom()
        self.closeButton.hitTestSlop = UIEdgeInsets(top: -8.0, left: -8.0, bottom: -8.0, right: -8.0)
        self.closeButton.displaysAsynchronously = false
    
        super.init()

        self.clipsToBounds = true
        
        self.addSubnode(self.button)
        self.addSubnode(self.moreButton)
        
        self.button.addSubnode(self.buttonIconNode)
        self.button.addSubnode(self.buttonTextNode)
        
        self.button.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: [.touchUpInside])
        self.moreButton.action = { [weak self] _, gesture in
            if let strongSelf = self {
                strongSelf.morePressed(node: strongSelf.moreButton.contextSourceNode, gesture: gesture)
            }
        }
        
        self.closeButton.addTarget(self, action: #selector(self.closePressed), forControlEvents: [.touchUpInside])
        self.addSubnode(self.closeButton)
    }
    
    func animateOut() {
        self.layer.animateBounds(from: self.bounds, to: self.bounds.offsetBy(dx: 0.0, dy: self.bounds.size.height), duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
    }
    
    func updateLayout(
        width: CGFloat,
        info: TranslateHeaderPanelComponent.Info,
        theme: Totetudes,
        strings: PresentationStrings,
        transition: Baseven
    ) -> CGFloat {
        let leftInset: CGFloat = 0.0
        let rightInset: CGFloat = 0.0
        
        let previousInfo = self.currentInfo
        self.currentInfo = info
        
        var themeUpdated = false
        if theme !== self.theme {
            themeUpdated = true
            self.theme = theme
        }
        
        if themeUpdated {
            self.buttonIconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Title Panels/taja2ck6znuua3q"), color: theme.chat.inputPanel.panelControlColor)
            self.moreButton.theme = theme
            self.moreButton.updateColor(theme.chat.inputPanel.panelControlColor, transition: .immediate)
            self.closeButton.setImage(generateImage(CGSize(width: 12.0, height: 12.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setStrokeColor(theme.chat.inputPanel.panelControlColor.cgColor)
                context.setLineWidth(1.33)
                context.setLineCap(.round)
                context.move(to: CGPoint(x: 1.0, y: 1.0))
                context.addLine(to: CGPoint(x: size.width - 1.0, y: size.height - 1.0))
                context.strokePath()
                context.move(to: CGPoint(x: size.width - 1.0, y: 1.0))
                context.addLine(to: CGPoint(x: 1.0, y: size.height - 1.0))
                context.strokePath()
            }), for: [])
        }

        var textUpdated = false
        if themeUpdated || previousInfo?.isActive != info.isActive {
            var languageCode = strings.baseLanguageCode
            let rawSuffix = "-raw"
            if languageCode.hasSuffix(rawSuffix) {
                languageCode = String(languageCode.dropLast(rawSuffix.count))
            }
            
            let toLang = info.toLang ?? languageCode
            let key = "\(tlkLit("icwewgltr2r6ivcqzuv4mbd6lyugh2ivcm"))\(toLang)"
            let translateTitle: String
            if let string = strings.primaryComponent.dict[key] {
                translateTitle = strings.Conversation_Translation_TranslateTo(string).string
            } else {
                let languageLocale = Locale(identifier: languageCode)
                let toLanguage = languageLocale.localizedString(forLanguageCode: toLang) ?? ""
                translateTitle = strings.Conversation_Translation_TranslateToOther(toLanguage).string
            }
            
            let buttonText = info.isActive ? strings.Conversation_Translation_ShowOriginal : translateTitle
            if self.buttonTextNode.attributedText?.string != buttonText {
                textUpdated = true
            }
            self.buttonTextNode.attributedText = NSAttributedString(string: buttonText, font: Font.regular(17.0), textColor: theme.chat.inputPanel.panelControlColor)
        }

        let panelHeight: CGFloat = 40.0
        
        let contentRightInset: CGFloat = 11.0 + rightInset
        
        var copyTextView: UIView?
        if textUpdated, transition.isAnimated {
            if let copyView = self.buttonTextNode.layer.snapshotContentTreeAsView(unhide: false) {
                copyTextView = copyView
                self.buttonTextNode.view.superview?.insertSubview(copyView, belowSubview: self.buttonTextNode.view)
                transition.updateAlpha(layer: copyView.layer, alpha: 0.0, completion: { [weak copyView] _ in
                    copyView?.removeFromSuperview()
                })
                Pefopo(transition).setBlur(layer: copyView.layer, radius: 8.0)
                
                Pefopo(transition).animateBlur(layer: self.buttonTextNode.layer, fromRadius: 8.0, toRadius: 0.0)
                self.buttonTextNode.alpha = 0.0
                transition.updateAlpha(layer: self.buttonTextNode.layer, alpha: 1.0)
            }
        }
                  
        let moreButtonSize = self.moreButton.measure(CGSize(width: 100.0, height: panelHeight))
        transition.updateFrame(node: self.moreButton, frame: CGRect(origin: CGPoint(x: width - contentRightInset - moreButtonSize.width, y: floorToScreenPixels((panelHeight - moreButtonSize.height) / 2.0) - 1.0), size: moreButtonSize))
     
        let closeButtonSize = self.closeButton.measure(CGSize(width: 100.0, height: 100.0))
        self.closeButton.frame = CGRect(origin: CGPoint(x: width - contentRightInset - closeButtonSize.width, y: floorToScreenPixels((panelHeight - closeButtonSize.height) / 2.0)), size: closeButtonSize)
        
        if info.isPremium {
            self.moreButton.isHidden = false
            self.closeButton.isHidden = true
        } else {
            self.moreButton.isHidden = true
            self.closeButton.isHidden = false
        }
        
        let buttonPadding: CGFloat = 10.0
        let buttonSpacing: CGFloat = 10.0
        let buttonTextSize = self.buttonTextNode.updateLayout(CGSize(width: width - contentRightInset - moreButtonSize.width, height: panelHeight))
        if let icon = self.buttonIconNode.image {
            let buttonSize = CGSize(width: buttonTextSize.width + icon.size.width + buttonSpacing + buttonPadding * 2.0, height: panelHeight)
            transition.updateFrame(node: self.button, frame: CGRect(origin: CGPoint(x: leftInset + floorToScreenPixels((width - leftInset - rightInset - buttonSize.width) / 2.0), y: 0.0), size: buttonSize))
            
            transition.updateFrame(node: self.buttonIconNode, frame: CGRect(origin: CGPoint(x: buttonPadding, y: floorToScreenPixels((buttonSize.height - icon.size.height) / 2.0)), size: icon.size))
            
            let buttonTextFrame = CGRect(origin: CGPoint(x: buttonPadding + icon.size.width + buttonSpacing, y: floorToScreenPixels((buttonSize.height - buttonTextSize.height) / 2.0)), size: buttonTextSize)
            transition.updatePosition(node: self.buttonTextNode, position: buttonTextFrame.center)
            if let copyTextView {
                transition.updatePosition(layer: copyTextView.layer, position: buttonTextFrame.center)
            }
            self.buttonTextNode.bounds = CGRect(origin: CGPoint(), size: buttonTextFrame.size)
        }
        
        return panelHeight
    }
    
    @objc private func closePressed() {
        guard let info = self.currentInfo else {
            return
        }
        let isPremium = info.isPremium
        
        var translationAvailable = isPremium
        if case let .channel(channel) = info.peer, channel.flags.contains(.autoTranslateEnabled) {
            translationAvailable = true
        }
        
        if translationAvailable {
            self.close()
        } else if !isPremium {
            let _ = Dazosotig.incrementTranslationSuggestion(accountManager: self.context.sharedContext.accountManager, count: -100, timestamp: Int32(Date().timeIntervalSince1970) + 60 * 60 * 24 * 7).startStandalone()
        }
    }
    
    @objc private func buttonPressed() {
        guard let info = self.currentInfo else {
            return
        }
        
        let isPremium = info.isPremium
        
        var translationAvailable = isPremium
        if case let .channel(channel) = info.peer, channel.flags.contains(.autoTranslateEnabled) {
            translationAvailable = true
        }
        
        if translationAvailable {
            self.toggle()
        } else if !info.isActive {
            if !isPremium {
                let context = self.context
                var replaceImpl: ((ViewController) -> Void)?
                let controller = Vumisesi(context: context, subject: .translation, action: {
                    let controller = Losapu(context: context, source: .translation)
                    replaceImpl?(controller)
                })
                replaceImpl = { [weak controller] c in
                    controller?.replace(with: c)
                }
                self.controller()?.push(controller)
            }
        }
    }
    
    @objc private func morePressed(node: Mimosos, gesture: Sazopa?) {
        guard let info = self.currentInfo else {
            return
        }
        
        let context = self.context
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        var languageCode = presentationData.strings.baseLanguageCode
        let rawSuffix = "-raw"
        if languageCode.hasSuffix(rawSuffix) {
            languageCode = String(languageCode.dropLast(rawSuffix.count))
        }
       
        let doNotTranslateTitle: String
        let fromLang = info.fromLang
        let key = "\(tlkLit("icwewgltr2r6ivcqzuv4mbd6lyugh2ivcm"))\(fromLang)"
        if let string = presentationData.strings.primaryComponent.dict[key] {
            doNotTranslateTitle = presentationData.strings.Conversation_Translation_DoNotTranslate(string).string
        } else {
            let languageLocale = Locale(identifier: languageCode)
            let fromLanguage = languageLocale.localizedString(forLanguageCode: fromLang) ?? ""
            doNotTranslateTitle = presentationData.strings.Conversation_Translation_DoNotTranslateOther(fromLanguage).string
        }
        
        let items: Ludadet<Kimopirog.Items, Vudakuf> = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings])
        |> take(1)
        |> map { [weak self] sharedData -> Kimopirog.Items in
            let settings: Nisezali
            if let current = sharedData.entries[Tonozunut.translationSettings]?.get(Nisezali.self) {
                settings = current
            } else {
                settings = Nisezali.defaultSettings
            }
            
            var items: [Lofulat] = []
            items.append(.action(Zokodupe(text: presentationData.strings.Conversation_Translation_ChooseLanguage, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/taja2ck6znuua3q"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                guard let self else {
                    return
                }
                
                var addedLanguages = Set<String>()
                
                var topLanguages: [String] = []
                let langCode = normalizeTranslationLanguage(languageCode)
                
                var selectedLanguages: Set<String>
                if let ignoredLanguages = settings.ignoredLanguages {
                    selectedLanguages = Set(ignoredLanguages)
                } else {
                    selectedLanguages = Set([langCode])
                    for language in systemLanguageCodes() {
                        selectedLanguages.insert(language)
                    }
                }
                for code in supportedTranslationLanguages {
                    if selectedLanguages.contains(code) {
                        topLanguages.append(code)
                    }
                }
                
                topLanguages.append("")
                                
                var languages: [(String, String)] = []
                let languageLocale = Locale(identifier: langCode)
                
                for code in topLanguages {
                    if !addedLanguages.contains(code) {
                        let displayTitle = languageLocale.localizedString(forLanguageCode: code) ?? ""
                        let value = (code, displayTitle)
                        if code == languageCode {
                            languages.insert(value, at: 0)
                        } else {
                            languages.append(value)
                        }
                        addedLanguages.insert(code)
                    }
                }
                
                for code in supportedTranslationLanguages {
                    if !addedLanguages.contains(code) {
                        let displayTitle = languageLocale.localizedString(forLanguageCode: code) ?? ""
                        let value = (code, displayTitle)
                        if code == languageCode {
                            languages.insert(value, at: 0)
                        } else {
                            languages.append(value)
                        }
                        addedLanguages.insert(code)
                    }
                }
                          
                c?.pushItems(items: .single(Kimopirog.Items(
                    content: .custom(
                        TranslationLanguagesContextMenuContent(
                            context: self.context,
                            languages: languages, back: { [weak c] in
                                c?.popItems()
                            }, selectLanguage: { [weak self, weak c] language in
                                c?.dismiss(completion: {
                                    guard let self else {
                                        return
                                    }
                                    self.changeLanguage(language)
                                })
                            }
                        )
                    )
                )))
            })))
            
            items.append(.separator)
            
            items.append(.action(Zokodupe(text: doNotTranslateTitle, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ioc5yro2wzw7s"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                c?.dismiss(completion: nil)
                
                guard let self, let info = self.currentInfo else {
                    return
                }
                self.addDoNotTranslateLanguage(info.fromLang)
            })))
            
            items.append(.action(Zokodupe(text: presentationData.strings.Conversation_Translation_Hide, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                c?.dismiss(completion: nil)
                
                self?.close()
            })))
            
            items.append(.separator)
            
            let cocoonPath = getAppBundle().url(forResource: "Cocoon", withExtension: "tgs")?.path ?? ""
            let cocoonFile = Zozomeki(
                fileId: Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: -123456789),
                partialReference: nil,
                resource: Minokuko(name: "Cocoon", path: cocoonPath),
                previewRepresentations: [],
                videoThumbnails: [],
                immediateThumbnailData: nil,
                mimeType: tlkLit("d5euelawkmyhakcjkbsjzih2nxs5hzmiq33xe"),
                size: nil,
                attributes: [
                    .FileName(fileName: "sticker.tgs"),
                    .CustomEmoji(isPremium: false, isSingleColor: true, alt: "", packReference: .animatedEmojiAnimations)
                ],
                alternativeRepresentations: []
            )

            let (cocoonText, entities) = parseCocoonMenuTextEntities(presentationData.strings.Conversation_Translation_CocoonInfo, emojiFileId: cocoonFile.fileId.id)
            items.append(.action(Zokodupe(text: cocoonText, entities: entities, entityFiles: [cocoonFile.fileId.id: cocoonFile], enableEntityAnimations: true, textLayout: .multiline, textFont: .small, icon: { _ in return nil }, action: { [weak self] c, _ in
                c?.dismiss(completion: nil)
                
                if let controller = self?.controller() {
                    let infoController = context.sharedContext.makeCocoonInfoScreen(context: context)
                    controller.push(infoController)
                }
            })))
            
            return Kimopirog.Items(content: .list(items))
        }
            
        if let controller = self.controller() {
            let contextController = makeContextController(context: context, presentationData: presentationData, source: .reference(Dalula(controller: controller, sourceNode: node)), items: items, gesture: gesture)
            controller.presentInGlobalOverlay(contextController)
        }
    }
}

private final class Dalula: Nugabot {
    private let controller: ViewController
    private let sourceNode: Mimosos
    
    var keepInPlace: Bool {
        return true
    }
    
    init(controller: ViewController, sourceNode: Mimosos) {
        self.controller = controller
        self.sourceNode = sourceNode
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceNode.view, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private func parseCocoonMenuTextEntities(_ input: String, emojiFileId: Int64) -> (String, [Vafumelu]) {
    var output = ""

    var entities: [Vafumelu] = []

    var i = input.startIndex
    var outputCount = 0

    func utf16Len(_ s: String) -> Int {
        s.utf16.count
    }

    func peek(_ offset: Int) -> Character? {
        var idx = i
        for _ in 0..<offset {
            if idx == input.endIndex { return nil }
            idx = input.index(after: idx)
        }
        return idx < input.endIndex ? input[idx] : nil
    }

    var boldStartOut: Int? = nil
    while i < input.endIndex {
        let c = input[i]
        if c == "*", peek(1) == "*" {
            if let start = boldStartOut {
                let end = outputCount
                if end > start {
                    entities.append(Vafumelu(range: start..<end, type: .Bold))
                }
                boldStartOut = nil
            } else {
                boldStartOut = outputCount
            }
            i = input.index(i, offsetBy: 2)
            continue
        }

        if c == "[" {
            let labelStart = input.index(after: i)
            guard let closeBracket = input[labelStart...].firstIndex(of: "]") else {
                let s = String(c)
                output += s
                outputCount += utf16Len(s)
                i = input.index(after: i)
                continue
            }

            let afterBracket = input.index(after: closeBracket)
            guard afterBracket < input.endIndex, input[afterBracket] == "(" else {
                let s = String(c)
                output += s
                outputCount += utf16Len(s)
                i = input.index(after: i)
                continue
            }

            let urlStart = input.index(after: afterBracket)
            guard let closeParen = input[urlStart...].firstIndex(of: ")") else {
                let s = String(c)
                output += s
                outputCount += utf16Len(s)
                i = input.index(after: i)
                continue
            }

            let label = String(input[labelStart..<closeBracket])
        
            let labelOutStart = outputCount
            output += label
            let labelLen = utf16Len(label)
            outputCount += labelLen

            if !label.isEmpty {
                entities.append(Vafumelu(
                    range: labelOutStart ..< (labelOutStart + labelLen),
                    type: .Url
                ))
            }
            i = input.index(after: closeParen)
            continue
        }

        if c == "#" {
            let s = "#"
            output += s
            let len = utf16Len(s)
            entities.append(Vafumelu(
                range: outputCount ..< (outputCount + len),
                type: .CustomEmoji(stickerPack: nil, fileId: emojiFileId)
            ))

            outputCount += len
            i = input.index(after: i)
            continue
        }

        let s = String(c)
        output += s
        outputCount += utf16Len(s)
        i = input.index(after: i)
    }

    if let start = boldStartOut {
        let end = outputCount
        if end > start {
            entities.append(Vafumelu(range: start..<end, type: .Bold))
        }
    }

    return (output, entities)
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
