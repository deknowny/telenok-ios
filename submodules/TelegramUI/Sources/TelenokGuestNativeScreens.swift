import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import TlkLook
import Ludamepim
import Pebivizot
import Dufate
import Nivudolus
import Fimevuvi
import Semada
import Derukup
import TelenokGuest

/// One of the four pre-login scenes (TelenokGuest's SwiftUI, OD-361) as a component, where Telegram puts its sticker or
/// Lottie picture. It rebuilds its host when the scene, the theme or the animated flag changes (a theme switch
/// recolours it). The theme (not a SwiftUI palette) crosses this boundary: the scenes' module is SwiftUI, this file is
/// ComponentFlow and cannot import SwiftUI, so the palette is built inside `makeTelenokGuestSceneHost`.
final class TelenokGuestSceneComponent: Component {
    let scene: TelenokGuestScene
    let theme: Totetudes
    let animated: Bool

    init(scene: TelenokGuestScene, theme: Totetudes, animated: Bool) {
        self.scene = scene
        self.theme = theme
        self.animated = animated
    }

    static func ==(lhs: TelenokGuestSceneComponent, rhs: TelenokGuestSceneComponent) -> Bool {
        return lhs.scene == rhs.scene && lhs.theme === rhs.theme && lhs.animated == rhs.animated
    }

    final class Zezivadut: UIView {
        private var hosting: UIViewController?
        private var currentScene: TelenokGuestScene?
        private var currentTheme: Totetudes?
        private var currentAnimated: Bool?

        func update(component: TelenokGuestSceneComponent, availableSize: CGSize) -> CGSize {
            if self.currentScene != component.scene || self.currentTheme !== component.theme || self.currentAnimated != component.animated {
                self.hosting?.view.removeFromSuperview()
                let hosting = makeTelenokGuestSceneHost(scene: component.scene, theme: component.theme, animated: component.animated)
                self.addSubview(hosting.view)
                self.hosting = hosting
                self.currentScene = component.scene
                self.currentTheme = component.theme
                self.currentAnimated = component.animated
            }
            self.hosting?.view.frame = CGRect(origin: CGPoint(), size: availableSize)
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize)
    }
}

/// A pre-login tab laid out as an empty state (п.8, owner 08.12): the icon tile, the headline, one support line and the
/// one glass button «Войти» right under them, centred between the navigation bar and the tab bar.
final class TelenokGuestEmptyNode: TKDisplayNode {
    private let scene: TelenokGuestScene
    private var theme: Totetudes
    private var strings: TelenokGuestStrings
    private let action: () -> Void

    private let sceneHost = Giludokuf<Empty>()
    private let titleNode: Gisesamo
    private let subtextNode: Gisesamo
    private let button = Giludokuf<Empty>()

    private var validLayout: (size: CGSize, insets: UIEdgeInsets)?

    init(scene: TelenokGuestScene, theme: Totetudes, strings: TelenokGuestStrings, action: @escaping () -> Void) {
        self.scene = scene
        self.theme = theme
        self.strings = strings
        self.action = action

        // No line cap and no height cap (owner 08.12, п.21: on a narrow screen — Display Zoom, an SE — and at large text
        // the headline and the line under it were cut with «…»). They were measured into a fixed two-line slot whose
        // height had no room for the line spacing, so even a two-line headline lost its second line. Now they wrap to
        // as many lines as they need, and `fittedFonts` shrinks the fonts when the block would not fit.
        self.titleNode = Gisesamo()
        self.titleNode.displaysAsynchronously = false
        self.titleNode.maximumNumberOfLines = 0
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.textAlignment = .center
        self.titleNode.lineSpacing = 0.1

        self.subtextNode = Gisesamo()
        self.subtextNode.displaysAsynchronously = false
        self.subtextNode.maximumNumberOfLines = 0
        self.subtextNode.isUserInteractionEnabled = false
        self.subtextNode.textAlignment = .center
        self.subtextNode.lineSpacing = 0.12

        super.init()

        self.titleNode.isAccessibilityElement = true
        self.titleNode.accessibilityTraits = .header
        self.subtextNode.isAccessibilityElement = true
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtextNode)

        self.update(theme: theme, strings: strings)
    }

    deinit {
        if let contentSizeObserver = self.contentSizeObserver {
            NotificationCenter.default.removeObserver(contentSizeObserver)
        }
    }

    private var contentSizeObserver: NSObjectProtocol?

    override func didLoad() {
        super.didLoad()
        // The texts follow the system text size (Dynamic Type), so a change in Settings relays them out at once.
        self.contentSizeObserver = NotificationCenter.default.addObserver(forName: UIContentSizeCategory.didChangeNotification, object: nil, queue: .main, using: { [weak self] _ in
            guard let self, let (size, insets) = self.validLayout else {
                return
            }
            self.updateLayout(size: size, insets: insets, transition: .immediate)
        })
    }

    func update(theme: Totetudes, strings: TelenokGuestStrings) {
        self.theme = theme
        self.strings = strings
        self.backgroundColor = theme.list.plainBackgroundColor
        if let (size, insets) = self.validLayout {
            self.updateLayout(size: size, insets: insets, transition: .immediate)
        }
    }

    /// The headline and subtext sizes at the person's text size (Dynamic Type, title2 / callout), capped so the largest
    /// accessibility sizes still leave room for the icon and the button. 22 and 16 pt at the default size: the title and
    /// body of Apple's empty states (ContentUnavailableView), which п.8 (owner 08.12) takes as the model.
    private static func baseFontSizes() -> (title: CGFloat, subtext: CGFloat) {
        let title = min(34.0, UIFontMetrics(forTextStyle: .title2).scaledValue(for: 22.0))
        let subtext = min(26.0, UIFontMetrics(forTextStyle: .callout).scaledValue(for: 16.0))
        return (title, subtext)
    }

    private let measureNode: Gisesamo = {
        let node = Gisesamo()
        node.maximumNumberOfLines = 0
        node.textAlignment = .center
        return node
    }()

    /// The tallest the headline (or subtext) is over all four tabs at this width and font: every tab reserves the same
    /// slot, so the icon and the button stay put when switching tabs (OD-361 tab-jerk fix), also when a text wraps.
    private func slotHeight(texts: [String], font: UIFont, lineSpacing: CGFloat, width: CGFloat) -> CGFloat {
        var height: CGFloat = 0.0
        self.measureNode.lineSpacing = lineSpacing
        for text in texts {
            self.measureNode.attributedText = NSAttributedString(string: text, font: font, textColor: .black)
            height = max(height, self.measureNode.updateLayout(CGSize(width: width, height: .greatestFiniteMagnitude)).height)
        }
        return ceil(height)
    }

    /// Lays a centred text out at the narrowest width that keeps its line count, so a wrapped line breaks evenly
    /// instead of leaving one word alone on the last line («…новое / сверху.»).
    private static func balancedLayout(_ node: Gisesamo, width: CGFloat) -> CGSize {
        let full = node.updateLayoutInfo(CGSize(width: width, height: .greatestFiniteMagnitude))
        if full.numberOfLines <= 1 {
            return full.size
        }
        // Never narrower than the longest word, or a long word («Постквантовые» at accessibility sizes) breaks apart.
        var longestWord: CGFloat = 0.0
        if let text = node.attributedText {
            let font = text.attribute(.font, at: 0, effectiveRange: nil) as? UIFont ?? Font.regular(17.0)
            for word in text.string.split(separator: " ") {
                longestWord = max(longestWord, ceil((String(word) as NSString).size(withAttributes: [.font: font]).width))
            }
        }
        var low: CGFloat = min(width, max(width * 0.5, longestWord + 2.0))
        var high: CGFloat = width
        while high - low > 2.0 {
            let mid = floor((low + high) / 2.0)
            let info = node.updateLayoutInfo(CGSize(width: mid, height: .greatestFiniteMagnitude))
            if info.numberOfLines > full.numberOfLines || info.truncated {
                low = mid
            } else {
                high = mid
            }
        }
        return node.updateLayout(CGSize(width: high, height: .greatestFiniteMagnitude))
    }

    private static func longestWordWidth(_ texts: [String], font: UIFont) -> CGFloat {
        var result: CGFloat = 0.0
        for text in texts {
            for word in text.split(separator: " ") {
                result = max(result, ceil((String(word) as NSString).size(withAttributes: [.font: font]).width))
            }
        }
        return result
    }

    func updateLayout(size: CGSize, insets: UIEdgeInsets, transition: Baseven) {
        self.validLayout = (size, insets)

        // п.8 (owner 08.12), after Apple's empty states: one block — the icon tile, the title, one line of text and the
        // button right under it — centred between the navigation bar and the tab bar. Every slot is shared by the four
        // tabs (the tallest text at this width), placed with `.immediate`, so switching or re-tapping a tab never moves
        // anything (OD-361). The texts wrap; when the block does not fit (п.21: Display Zoom, accessibility sizes) the
        // icon shrinks first, then the fonts.
        let bandMinX = insets.left
        let bandWidth = size.width - insets.left - insets.right
        let areaTop = insets.top
        let areaBottom = size.height - insets.bottom
        let areaHeight = areaBottom - areaTop

        let buttonHeight: CGFloat = 50.0
        let iconSpacing: CGFloat = 16.0
        let subtextSpacing: CGFloat = 8.0
        let buttonSpacing: CGFloat = 24.0
        let room = areaHeight - 32.0

        let titleWidth = min(bandWidth - 40.0, 360.0)
        let subtextWidth = min(bandWidth - 40.0, 360.0)
        let scenes = TelenokGuestScene.allCases
        let (baseTitle, baseSubtext) = TelenokGuestEmptyNode.baseFontSizes()
        // 56–80 pt is the icon of the reference empty states (CraftNote, Evernote, Zumba, HEY; placeholders-refs).
        let maxIcon: CGFloat = 80.0
        let minIcon: CGFloat = 56.0
        var iconSide = maxIcon
        var scale: CGFloat = 1.0
        var titleFont = Font.semibold(baseTitle)
        var subtextFont = Font.regular(baseSubtext)
        var headlineSlot: CGFloat = 0.0
        var subtextSlot: CGFloat = 0.0
        while true {
            titleFont = Font.semibold(floor(baseTitle * scale))
            subtextFont = Font.regular(floor(baseSubtext * scale))
            headlineSlot = self.slotHeight(texts: scenes.map { self.strings.headline($0) }, font: titleFont, lineSpacing: self.titleNode.lineSpacing, width: titleWidth)
            subtextSlot = self.slotHeight(texts: scenes.map { self.strings.subtext($0) }, font: subtextFont, lineSpacing: self.subtextNode.lineSpacing, width: subtextWidth)
            let fixedHeight = iconSpacing + headlineSlot + subtextSpacing + subtextSlot + buttonSpacing + buttonHeight
            let iconRoom = floor(room - fixedHeight)
            // A word wider than the line would be broken mid-word: the fonts shrink until the longest one fits.
            let longestWord = TelenokGuestEmptyNode.longestWordWidth(scenes.map { self.strings.headline($0) }, font: titleFont)
            let wordsFit = longestWord <= titleWidth
            if (iconRoom >= minIcon && wordsFit) || scale <= 0.7 {
                iconSide = max(minIcon, min(maxIcon, iconRoom))
                break
            }
            scale -= 0.05
        }

        self.titleNode.attributedText = NSAttributedString(string: self.strings.headline(self.scene), font: titleFont, textColor: self.theme.list.itemPrimaryTextColor)
        self.subtextNode.attributedText = NSAttributedString(string: self.strings.subtext(self.scene), font: subtextFont, textColor: self.theme.list.itemSecondaryTextColor)
        self.titleNode.accessibilityLabel = self.strings.headline(self.scene)
        self.subtextNode.accessibilityLabel = self.strings.subtext(self.scene)
        let titleSize = TelenokGuestEmptyNode.balancedLayout(self.titleNode, width: titleWidth)
        let subtextSize = TelenokGuestEmptyNode.balancedLayout(self.subtextNode, width: subtextWidth)

        // The button hugs its title (as a system prominent button does), never narrower than 220 or wider than the band.
        let buttonFont = Font.semibold(17.0)
        let buttonTitleWidth = ceil((self.strings.connectButton as NSString).size(withAttributes: [.font: buttonFont]).width)
        let buttonSize = CGSize(width: min(bandWidth - 64.0, max(220.0, buttonTitleWidth + 56.0)), height: buttonHeight)
        let _ = self.button.update(
            transition: .immediate,
            component: Komitema(ButtonComponent(
                background: ButtonComponent.Background(
                    style: .glass,
                    color: self.theme.list.itemCheckColors.fillColor,
                    foreground: self.theme.list.itemCheckColors.foregroundColor,
                    pressedColor: self.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                    cornerRadius: buttonHeight * 0.5
                ),
                content: Retifuru(id: AnyHashable(self.strings.connectButton), component: Komitema(Text(
                    text: self.strings.connectButton,
                    font: buttonFont,
                    color: self.theme.list.itemCheckColors.foregroundColor
                ))),
                action: { [weak self] in
                    self?.action()
                }
            )),
            environment: {},
            containerSize: buttonSize
        )

        let blockHeight = iconSide + iconSpacing + headlineSlot + subtextSpacing + subtextSlot + buttonSpacing + buttonHeight
        // Optically centred: a touch above the middle of the area, as the system's empty states sit.
        let blockTop = areaTop + max(16.0, floor((areaHeight - blockHeight) / 2.0 - areaHeight * 0.04))

        let iconFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - iconSide) / 2.0), y: blockTop), size: CGSize(width: iconSide, height: iconSide))
        // The subtext follows its own tab's headline (no gap under a one-line headline when another tab's wraps);
        // the button stands under the shared slots, so it stays in place on every tab.
        let headlineSlotTop = iconFrame.maxY + iconSpacing
        let titleFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - titleSize.width) / 2.0), y: headlineSlotTop), size: titleSize)
        let subtextFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - subtextSize.width) / 2.0), y: titleFrame.maxY + subtextSpacing), size: subtextSize)
        let buttonTop = headlineSlotTop + headlineSlot + subtextSpacing + subtextSlot + buttonSpacing

        let _ = self.sceneHost.update(
            transition: .immediate,
            component: Komitema(TelenokGuestSceneComponent(scene: self.scene, theme: self.theme, animated: false)),
            environment: {},
            containerSize: iconFrame.size
        )
        if let sceneView = self.sceneHost.view {
            if sceneView.superview == nil {
                self.view.insertSubview(sceneView, at: 0)
            }
            sceneView.frame = iconFrame
        }
        self.titleNode.frame = titleFrame
        self.subtextNode.frame = subtextFrame

        let buttonFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - buttonSize.width) / 2.0), y: buttonTop), size: buttonSize)
        if let buttonView = self.button.view {
            if buttonView.superview == nil {
                self.view.addSubview(buttonView)
            }
            buttonView.frame = buttonFrame
        }
    }
}

/// A pre-login tab for a guest: a Telegram screen (its navigation bar, its tab) over `TelenokGuestEmptyNode`. The one
/// button opens Telegram's own sign-in over this screen.
final class TelenokGuestPlaceholderScreen: ViewController {
    private let scene: TelenokGuestScene
    private var presentationData: Gasutu
    private let connect: () -> Void
    private var emptyNode: TelenokGuestEmptyNode?

    init(scene: TelenokGuestScene, presentationData: Gasutu, connect: @escaping () -> Void) {
        self.scene = scene
        self.presentationData = presentationData
        self.connect = connect

        super.init(navigationBarPresentationData: Zitaralav(presentationData: presentationData))

        // A re-tap on the current tab must not nudge the still artwork (OD-361): ignore tab-bar reselect entirely.
        self.disablesTabBarReselect = true
        self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
        let title = telenokGuestStrings(presentationData.strings).tabTitle(self.scene)
        self.title = title
        self.tabBarItem.title = title
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented", file: #fileID)
    }

    func update(presentationData: Gasutu) {
        self.presentationData = presentationData
        self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: presentationData), transition: .immediate)
        let strings = telenokGuestStrings(presentationData.strings)
        let title = strings.tabTitle(self.scene)
        self.title = title
        self.tabBarItem.title = title
        self.emptyNode?.update(theme: presentationData.theme, strings: strings)
    }

    override func displayNodeDidLoad() {
        super.displayNodeDidLoad()

        let emptyNode = TelenokGuestEmptyNode(scene: self.scene, theme: self.presentationData.theme, strings: telenokGuestStrings(self.presentationData.strings), action: { [weak self] in
            self?.connect()
        })
        self.displayNode.insertSubnode(emptyNode, at: 0)
        self.emptyNode = emptyNode
    }

    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        guard let emptyNode = self.emptyNode else {
            return
        }
        let top = self.navigationLayout(layout: layout).navigationFrame.maxY
        transition.updateFrame(node: emptyNode, frame: CGRect(origin: CGPoint(), size: layout.size))
        emptyNode.updateLayout(size: layout.size, insets: UIEdgeInsets(top: top, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.safeInsets.right), transition: transition)
    }
}
