import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkAccountHub
import TlkLook
import TlkKernel
import Repeliv
import Vavutale
import TlkReactive
import Fegimopov
import AppBundle
import Povamupap
import TlkModel
import TlkLegacyBridge
import TlkProfile
import TlkProfileUI

// S3 step 1 (the UI plan's variant B): the profile's information rows — phone, username, a channel's link, the bio
// or description and the fake/scam warnings — drawn by Telenok's own code (TlkProfile, Swift 6) behind
// TlkProfileSwitch (off by default). The rows' data comes from the core's contract (K1 `TlkPeerProfile`, through
// TlkLegacyBridge); the screen keeps what happens on a tap, a long press and in the menus (the old item's closures),
// the section's background, the press highlight, the separators and the rounded corners. A row the old screen
// builds differently from the plan (another text, a button, a birthday, notes, spoilers, custom emoji) keeps its old
// node, so nothing the old screen shows can go missing.

private let tlkProfileTypeset = TlkProfileTypeset(scale: UIScreenScale)

/// The information rows with the ones our code draws swapped in; the input as is while the switch is off.
func tlkProfileFields(_ sections: [(AnyHashable, [Tamesig])], data: Zakezus?, context: AccountContext, presentationData: Gasutu) -> [(AnyHashable, [Tamesig])] {
    guard TlkProfileSwitch.fields, let data, let peer = data.peer else {
        return sections
    }
    var about: String?
    if let cachedData = data.cachedData as? Mavozo {
        about = cachedData.about
    } else if let cachedData = data.cachedData as? Veripog {
        about = cachedData.about
    } else if let cachedData = data.cachedData as? Fugoro {
        about = cachedData.about
    }
    let profile = TlkLegacyBridge.profile(peer: peer, about: about)
    let fields = TlkProfilePlan.fields(profile: profile, texts: tlkProfileTexts(presentationData.strings), formatPhone: { number in
        return formatPhoneNumber(context: context, number: number)
    }, detect: tlkProfileLinks)
    if fields.isEmpty {
        return sections
    }
    return sections.map { section in
        let items = section.1.map { item -> Tamesig in
            guard let old = item as? Vodakifip, let field = fields.first(where: { tlkProfileMatches($0, old) }) else {
                return item
            }
            return TlkProfileFieldItem(field: field, old: old)
        }
        return (section.0, items)
    }
}

/// The old item shows exactly what the field shows, and nothing our row does not draw yet.
private func tlkProfileMatches(_ field: TlkProfileField, _ old: Vodakifip) -> Bool {
    if old.leftIcon != nil || old.button != nil || old.handleSpoilers || !old.entities.isEmpty || old.rightLabel != nil {
        return false
    }
    switch old.icon {
    case .none:
        if field.hasQrButton {
            return false
        }
    case .qrCode:
        if !field.hasQrButton {
            return false
        }
    case .premiumGift:
        return false
    }
    if old.label != field.label || old.text != field.text.string || old.additionalText != field.additional?.string {
        return false
    }
    switch (old.textColor, field.tone) {
    case (.primary, .primary), (.accent, .accent):
        break
    default:
        return false
    }
    switch (old.textBehavior, field.mode) {
    case (.singleLine, .singleLine):
        if !field.text.links.isEmpty {
            return false
        }
    case let (.multiLine(oldMaxLines, enabledEntities), .multiLine(maxLines)):
        if oldMaxLines != maxLines {
            return false
        }
        // The same links the old row found (the plan picks the link set the way the old screen did).
        if tlkProfileLinks(old.text, tlkProfileLinkSet(enabledEntities)) != field.text.links {
            return false
        }
    default:
        return false
    }
    if let additional = old.additionalText, tlkProfileLinks(additional, .mentions) != field.additional?.links ?? [] {
        return false
    }
    return true
}

private func tlkProfileLinkSet(_ types: Zekebuv) -> TlkProfileLinkSet {
    if types.isEmpty {
        return .plain
    }
    if types == [.mention] {
        return .mentions
    }
    if types.contains(.allUrl) {
        return .publicBio
    }
    return .privateBio
}

/// The links the old rows found in a text: the app's entity detection, then the attributes the old text got.
private func tlkProfileLinks(_ text: String, _ set: TlkProfileLinkSet) -> [TlkProfileLink] {
    let types: Zekebuv
    switch set {
    case .plain:
        return []
    case .mentions:
        types = [.mention]
    case .publicBio:
        types = [.allUrl, .mention, .hashtag]
    case .privateBio:
        types = [.internalUrl, .mention, .hashtag]
    }
    let entities = generateTextEntities(text, enabledTypes: types)
    if entities.isEmpty {
        return []
    }
    let font = Font.regular(17.0)
    // The main text underlines web links; the "also @a" line does not (as the old rows built them).
    let attributed = stringWithAppliedEntities(text, entities: entities, baseColor: .black, linkColor: .blue, baseFont: font, linkFont: font, boldFont: font, italicFont: font, boldItalicFont: font, fixedFont: font, blockQuoteFont: font, underlineLinks: set != .mentions, message: nil)
    let whole = NSRange(location: 0, length: attributed.length)
    var links: [TlkProfileLink] = []
    func underlined(_ range: NSRange) -> Bool {
        return attributed.attribute(.underlineStyle, at: range.location, effectiveRange: nil) != nil
    }
    attributed.enumerateAttribute(NSAttributedString.Key(rawValue: Vupepe.URL), in: whole, options: []) { value, range, _ in
        if let url = value as? String, range.length > 0 {
            links.append(TlkProfileLink(kind: .url, location: range.location, length: range.length, value: url, underlined: underlined(range)))
        }
    }
    attributed.enumerateAttribute(NSAttributedString.Key(rawValue: Vupepe.PeerTextMention), in: whole, options: []) { value, range, _ in
        if let name = value as? String, range.length > 0 {
            links.append(TlkProfileLink(kind: .mention, location: range.location, length: range.length, value: name, underlined: underlined(range)))
        }
    }
    attributed.enumerateAttribute(NSAttributedString.Key(rawValue: Vupepe.Hashtag), in: whole, options: []) { value, range, _ in
        if let hashtag = value as? Munimun, range.length > 0 {
            links.append(TlkProfileLink(kind: .hashtag, location: range.location, length: range.length, value: hashtag.hashtag, peerName: hashtag.peerName, underlined: underlined(range)))
        }
    }
    links.sort(by: { $0.location < $1.location })
    return links
}

private func tlkProfileTexts(_ strings: PresentationStrings) -> TlkProfileTexts {
    var texts = TlkProfileTexts()
    texts.phoneMobile = strings.ContactInfo_PhoneLabelMobile
    texts.phoneAnonymous = strings.UserInfo_AnonymousNumberLabel
    texts.username = strings.Profile_Username
    texts.link = strings.Channel_LinkItem
    texts.about = strings.Profile_About
    texts.botInfo = strings.Profile_BotInfo
    texts.description = strings.Channel_Info_Description
    texts.fakeUser = strings.UserInfo_FakeUserWarning
    texts.fakeBot = strings.UserInfo_FakeBotWarning
    texts.scamUser = strings.UserInfo_ScamUserWarning
    texts.scamBot = strings.UserInfo_ScamBotWarning
    texts.fakeChannel = strings.ChannelInfo_FakeChannelWarning
    texts.fakeGroup = strings.GroupInfo_FakeGroupWarning
    texts.scamChannel = strings.ChannelInfo_ScamChannelWarning
    texts.scamGroup = strings.GroupInfo_ScamGroupWarning
    let format = strings.Profile_AdditionalUsernames("%@").string
    texts.additionalUsernames = { names in
        return format.replacingOccurrences(of: "%@", with: names)
    }
    return texts
}

private extension TlkProfileLink {
    var textLinkItem: Povotu {
        switch self.kind {
        case .url:
            return .url(url: self.value, concealed: false)
        case .mention:
            return .mention(self.value)
        case .hashtag:
            return .hashtag(self.peerName, self.value)
        }
    }
}

/// A row drawn by `TlkProfileFieldView`, with the old item's actions.
final class TlkProfileFieldItem: Tamesig {
    let field: TlkProfileField
    let old: Vodakifip

    var id: AnyHashable {
        return self.old.id
    }

    init(field: TlkProfileField, old: Vodakifip) {
        self.field = field
        self.old = old
    }

    func node() -> Supolo {
        return TlkProfileFieldItemNode()
    }
}

private final class TlkProfileFieldItemNode: Supolo {
    private let containerNode: Gitature
    private let contextSourceNode: Rupadil
    private let extractedBackgroundImageNode: TKImageNode
    private let selectionNode: Kuduzudef
    private let maskNode: TKImageNode
    private let bottomSeparatorNode: TKDisplayNode
    private let fieldView: TlkProfileFieldView
    private let moreButtonNode: Zesobaz
    private let iconButtonNode: Zesobaz
    private let activateArea: Likifa

    private var linkHighlightingNode: Misovitap?
    private var linkProgressView: Kugigi?
    private var progressRects: (() -> [CGRect])?
    private var progressDisposable: Zinetu?

    private var item: TlkProfileFieldItem?
    private var theme: Totetudes?
    private var strings: PresentationStrings?
    private var isExpanded = false
    private var extractedRect: CGRect?

    override init() {
        var bringToFrontForHighlightImpl: (() -> Void)?

        self.contextSourceNode = Rupadil()
        self.containerNode = Gitature()

        self.extractedBackgroundImageNode = TKImageNode()
        self.extractedBackgroundImageNode.displaysAsynchronously = false
        self.extractedBackgroundImageNode.alpha = 0.0

        self.selectionNode = Kuduzudef(bringToFrontForHighlight: { bringToFrontForHighlightImpl?() })
        self.selectionNode.isUserInteractionEnabled = false

        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false

        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.isLayerBacked = true

        self.fieldView = TlkProfileFieldView(frame: CGRect())
        self.moreButtonNode = Zesobaz()
        self.iconButtonNode = Zesobaz()
        self.activateArea = Likifa()

        super.init()

        bringToFrontForHighlightImpl = { [weak self] in
            self?.bringToFrontForHighlight?()
        }

        self.addSubnode(self.bottomSeparatorNode)
        self.addSubnode(self.selectionNode)

        self.containerNode.addSubnode(self.contextSourceNode)
        self.containerNode.targetNodeForActivationProgress = self.contextSourceNode.contentNode
        self.addSubnode(self.containerNode)

        self.addSubnode(self.maskNode)

        self.contextSourceNode.contentNode.addSubnode(self.extractedBackgroundImageNode)
        self.contextSourceNode.contentNode.view.addSubview(self.fieldView)
        self.contextSourceNode.contentNode.addSubnode(self.moreButtonNode)
        self.contextSourceNode.contentNode.addSubnode(self.iconButtonNode)

        self.addSubnode(self.activateArea)

        self.moreButtonNode.addTarget(self, action: #selector(self.morePressed), forControlEvents: .touchUpInside)
        self.moreButtonNode.highligthedChanged = { [weak self] highlighted in
            self?.fieldView.setMorePressed(highlighted)
        }
        self.iconButtonNode.addTarget(self, action: #selector(self.iconPressed), forControlEvents: .touchUpInside)
        self.iconButtonNode.highligthedChanged = { [weak self] highlighted in
            self?.fieldView.setIconPressed(highlighted)
        }

        self.containerNode.shouldBegin = { [weak self] point in
            guard let self else {
                return false
            }
            return self.fieldView.link(at: point) == nil
        }
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let self, let contextAction = self.item?.old.contextAction else {
                gesture.cancel()
                return
            }
            contextAction(self.contextSourceNode, gesture, nil)
        }
        self.contextSourceNode.willUpdateIsExtractedToContextPreview = { [weak self] isExtracted, transition in
            guard let self, let theme = self.theme else {
                return
            }
            if isExtracted {
                self.extractedBackgroundImageNode.image = generateStretchableFilledCircleImage(diameter: 52.0, color: theme.list.plainBackgroundColor)
            }
            if let extractedRect = self.extractedRect {
                transition.updateFrame(node: self.extractedBackgroundImageNode, frame: extractedRect)
            }
            transition.updateAlpha(node: self.extractedBackgroundImageNode, alpha: isExtracted ? 1.0 : 0.0, completion: { [weak self] _ in
                if !isExtracted {
                    self?.extractedBackgroundImageNode.image = nil
                }
            })
        }
    }

    deinit {
        self.progressDisposable?.dispose()
    }

    @objc private func morePressed() {
        self.isExpanded = true
        self.item?.old.requestLayout(true)
    }

    @objc(k29d8e464) private func iconPressed() {
        self.item?.old.iconAction?()
    }

    override func didLoad() {
        super.didLoad()

        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { [weak self] point in
            guard let self, let old = self.item?.old else {
                return .keepWithSingleTap
            }
            if self.fieldView.isOnIcon(point) || self.fieldView.isOnMore(point) {
                return .fail
            }
            if self.fieldView.link(at: point) != nil {
                return .waitForSingleTap
            }
            if old.longTapAction != nil {
                return .waitForSingleTap
            }
            if old.action != nil {
                return .keepWithSingleTap
            }
            return .fail
        }
        recognizer.highlight = { [weak self] point in
            guard let self else {
                return
            }
            if let point, self.fieldView.isOnIcon(point) {
            } else {
                self.updateTouches(at: point)
            }
        }
        self.view.addGestureRecognizer(recognizer)
    }

    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        guard case .ended = recognizer.state, let (gesture, location) = recognizer.lastRecognizedGestureAndLocation, let old = self.item?.old else {
            return
        }
        switch gesture {
        case .tap, .longTap:
            if let hit = self.fieldView.link(at: location) {
                let link = hit.link
                let target = hit.target
                let progress = self.trackProgress({ [weak self] in
                    return self?.fieldView.rects(of: link, target: target) ?? []
                })
                old.linkItemAction?(gesture == .tap ? .tap : .longTap, link.textLinkItem, self.linkHighlightingNode ?? self, self.linkHighlightingNode?.rects.first, progress)
            } else if case .longTap = gesture {
                old.longTapAction?(self)
            } else if case .tap = gesture {
                let progress = self.trackProgress({ [weak self] in
                    return self?.fieldView.mainTextRects() ?? []
                })
                old.action?(self.contextSourceNode, progress)
            }
        default:
            break
        }
    }

    /// A promise the action sets while it loads; the text under it shimmers meanwhile, as before.
    private func trackProgress(_ rects: @escaping () -> [CGRect]) -> Promise<Bool> {
        self.progressDisposable?.dispose()
        let progress = Promise<Bool>(false)
        self.progressDisposable = (progress.get()
        |> distinctUntilChanged
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let self else {
                return
            }
            self.progressRects = value ? rects : nil
            self.updateProgress()
        })
        return progress
    }

    private func updateProgress() {
        if let progressRects = self.progressRects, let theme = self.theme {
            let view: Kugigi
            if let current = self.linkProgressView {
                view = current
            } else {
                view = Kugigi(frame: CGRect())
                self.linkProgressView = view
                self.contextSourceNode.contentNode.view.addSubview(view)
            }
            view.frame = self.fieldView.frame
            view.update(color: theme.list.itemAccentColor.withMultipliedAlpha(0.1), size: self.fieldView.bounds.size, rects: progressRects())
        } else if let view = self.linkProgressView {
            self.linkProgressView = nil
            view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak view] _ in
                view?.removeFromSuperview()
            })
        }
    }

    private func updateTouches(at point: CGPoint?) {
        guard let item = self.item, let theme = self.theme else {
            return
        }
        var rects: [CGRect]?
        if let point, let hit = self.fieldView.link(at: point) {
            rects = hit.rects
        }
        if let rects {
            let node: Misovitap
            if let current = self.linkHighlightingNode {
                node = current
            } else {
                node = Misovitap(color: theme.list.itemAccentColor.withAlphaComponent(0.2))
                self.linkHighlightingNode = node
                self.contextSourceNode.contentNode.view.insertSubview(node.view, belowSubview: self.fieldView)
            }
            node.frame = self.fieldView.frame
            node.updateRects(rects)
        } else if let node = self.linkHighlightingNode {
            self.linkHighlightingNode = nil
            node.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.18, removeOnCompletion: false, completion: { [weak node] _ in
                node?.view.removeFromSuperview()
            })
        }
        self.selectionNode.updateIsHighlighted(point != nil && rects == nil && item.old.action != nil)
    }

    override var accessibilityElements: [Any]? {
        get {
            guard let item = self.item, let strings = self.strings else {
                return []
            }
            var actions: [UIAccessibilityCustomAction] = []
            if item.old.linkItemAction != nil {
                for link in item.field.text.links {
                    let name = (item.field.text.string as NSString).substring(with: NSRange(location: link.location, length: link.length))
                    let linkItem = link.textLinkItem
                    actions.append(UIAccessibilityCustomAction(name: name, actionHandler: { [weak self] _ in
                        guard let self, let linkItemAction = self.item?.old.linkItemAction else {
                            return false
                        }
                        linkItemAction(.tap, linkItem, self, nil, nil)
                        return true
                    }))
                }
            }
            if item.old.contextAction != nil || item.old.longTapAction != nil {
                actions.append(UIAccessibilityCustomAction(name: strings.Common_More, actionHandler: { [weak self] _ in
                    guard let self, let old = self.item?.old else {
                        return false
                    }
                    if let contextAction = old.contextAction {
                        contextAction(self.contextSourceNode, nil, nil)
                        return true
                    } else if let longTapAction = old.longTapAction {
                        longTapAction(self)
                        return true
                    }
                    return false
                }))
            }
            self.activateArea.view.accessibilityCustomActions = actions.isEmpty ? nil : actions

            var elements: [Any] = [self.activateArea.view]
            if !self.iconButtonNode.isHidden {
                elements.append(self.iconButtonNode.view)
            }
            if !self.moreButtonNode.isHidden {
                self.moreButtonNode.accessibilityLabel = strings.PeerInfo_BioExpand
                self.moreButtonNode.accessibilityTraits = .button
                elements.append(self.moreButtonNode.view)
            }
            return elements
        } set(value) {
        }
    }

    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? TlkProfileFieldItem else {
            return 10.0
        }
        self.item = item
        self.theme = presentationData.theme
        self.strings = presentationData.strings
        let theme = presentationData.theme

        if let action = item.old.action {
            self.selectionNode.pressed = { [weak self] in
                guard let self else {
                    return
                }
                action(self.contextSourceNode, nil)
            }
        } else {
            self.selectionNode.pressed = nil
        }

        self.bottomSeparatorNode.backgroundColor = theme.list.itemBlocksSeparatorColor

        var icon: UIImage?
        if item.field.hasQrButton {
            icon = tlkProfileQrIconCache.image(theme: theme)
        }
        let palette = TlkProfilePalette(background: theme.list.itemBlocksBackgroundColor, primary: theme.list.itemPrimaryTextColor, accent: theme.list.itemAccentColor, separator: theme.list.itemBlocksSeparatorColor)
        let layout = self.fieldView.update(field: item.field, width: width, safeLeft: safeInsets.left, safeRight: safeInsets.right, expanded: self.isExpanded, hasTopItem: topItem != nil, moreTitle: presentationData.strings.PeerInfo_BioExpand, icon: icon, palette: palette, typeset: tlkProfileTypeset)
        let height = layout.height
        self.fieldView.frame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: height))

        if let moreButton = layout.moreButton {
            self.moreButtonNode.isHidden = false
            self.moreButtonNode.frame = moreButton
        } else {
            self.moreButtonNode.isHidden = true
        }
        if let iconButton = layout.iconButton {
            self.iconButtonNode.isHidden = false
            self.iconButtonNode.frame = iconButton
            self.iconButtonNode.accessibilityLabel = presentationData.strings.InviteLink_QRCode_Share
            self.iconButtonNode.accessibilityTraits = .button
        } else {
            self.iconButtonNode.isHidden = true
            self.iconButtonNode.accessibilityLabel = nil
        }

        self.selectionNode.update(size: layout.highlight.size, theme: theme, transition: transition)
        transition.updateFrame(node: self.selectionNode, frame: layout.highlight)

        transition.updateFrame(node: self.bottomSeparatorNode, frame: layout.separator)
        transition.updateAlpha(node: self.bottomSeparatorNode, alpha: bottomItem == nil ? 0.0 : 1.0)

        let hasCorners = hasCorners && (topItem == nil || bottomItem == nil)
        let hasTopCorners = hasCorners && topItem == nil
        let hasBottomCorners = hasCorners && bottomItem == nil
        self.maskNode.image = hasCorners ? Siruvuzek.cornersImage(theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
        self.maskNode.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        self.bottomSeparatorNode.isHidden = hasBottomCorners

        self.activateArea.frame = CGRect(origin: CGPoint(), size: CGSize(width: width, height: height))
        self.activateArea.accessibilityLabel = item.field.label
        self.activateArea.accessibilityValue = item.field.text.string
        if let action = item.old.action {
            self.activateArea.accessibilityTraits = .button
            self.activateArea.activate = { [weak self] in
                guard let self else {
                    return false
                }
                action(self.contextSourceNode, nil)
                return true
            }
        } else {
            self.activateArea.accessibilityTraits = .staticText
            self.activateArea.activate = nil
        }

        let contentSize = CGSize(width: width, height: height)
        self.containerNode.frame = CGRect(origin: CGPoint(), size: contentSize)
        self.contextSourceNode.frame = CGRect(origin: CGPoint(), size: contentSize)
        self.contextSourceNode.contentNode.frame = CGRect(origin: CGPoint(), size: contentSize)
        self.containerNode.isGestureEnabled = item.old.contextAction != nil

        let rect = CGRect(origin: CGPoint(), size: contentSize)
        self.extractedRect = rect
        self.extractedBackgroundImageNode.frame = rect
        self.contextSourceNode.contentRect = rect

        if self.progressRects != nil {
            self.updateProgress()
        }
        return height
    }
}

private let tlkProfileQrIconCache = TlkProfileQrIconCache()

/// The QR icon of the username and link rows in the accent colour (the old rows' picture), made once per theme.
private final class TlkProfileQrIconCache {
    private weak var theme: Totetudes?
    private var image: UIImage?

    func image(theme: Totetudes) -> UIImage? {
        if let image = self.image, self.theme === theme {
            return image
        }
        let image = generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.list.itemAccentColor)
        self.theme = theme
        self.image = image
        return image
    }
}
