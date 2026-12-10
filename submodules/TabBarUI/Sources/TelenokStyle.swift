import Foundation
import UIKit
import Gitatodin
import TlkCanvas
import Ruronas

/// Telenok style (owner 18.11, «адаптировать Telegram под наш стиль»): the floating capsule tab bar from the old
/// Telenok (TKKitTabBar); the fade under it is Telegram's own (owner 18.11: «тень таббара как у стекла»). On by default (owner 18.11: on the phone);
/// TELENOK_STYLE=0 at launch or UserDefaults `telenok.style` = false shows Telegram's own look for comparisons.
public enum TelenokStyle {
    /// The capsule replaces Telegram's glass tab bar only while the plates replace the glass (TelenokGlass): with
    /// «Стекло Telegram» on, Telegram's own Liquid Glass tab bar is back.
    public static let isOn: Bool = Nemelosu.telenokSolid
}

/// Telenok tab bar variants (owner 18.11: «5 совсем разных вариаций таббара ближе к стилю шапки»), picked with
/// UserDefaults `telenok.tabbar` (or TELENOK_TABBAR at launch): 0 the white pill, 1 folders-like, 2 header circles,
/// 3 full-width search-like plate, 4 accent pill, 5 plates with a dot. Default: 1 (owner's choice). The header's language: TKColor.sunken plates
/// (0x2C2C31), the folder chip one step lighter, the accent of «Написать».
enum TelenokTabBarVariant: Int {
    case pill = 0
    case folders = 1
    case circles = 2
    case wide = 3
    case accentPill = 4
    case dots = 5

    static var current: TelenokTabBarVariant {
        if let value = ProcessInfo.processInfo.environment["TELENOK_TABBAR"], let number = Int(value), let variant = TelenokTabBarVariant(rawValue: number) {
            return variant
        }
        // Owner 18.11 chose the folders-like bar: it is the default; telenok.tabbar picks another one.
        if let number = UserDefaults.standard.object(forKey: "telenok.tabbar") as? Int, let variant = TelenokTabBarVariant(rawValue: number) {
            return variant
        }
        return .folders
    }
}

/// The account picture in the last tab (owner 18.11: «вариации на тему обводки профиля»), picked with UserDefaults
/// `telenok.avatarRing` (TELENOK_AVATAR_RING at launch): 0 a 2 pt white ring with a gap when selected; 1 no ring, the
/// picture grows when selected; 2 a thin chip-coloured ring with a gap, white when selected; 3 Telegram's story rings:
/// grey (seen) when not selected, the unseen gradient when selected; 4 the picture in the lighter chip when selected;
/// 5 a soft glow instead of a ring.
enum TelenokAvatarRing: Int {
    case standard = 0
    case grow = 1
    case chipRing = 2
    case stories = 3
    case chip = 4
    case glow = 5

    static var current: TelenokAvatarRing {
        if let value = ProcessInfo.processInfo.environment["TELENOK_AVATAR_RING"], let number = Int(value), let ring = TelenokAvatarRing(rawValue: number) {
            return ring
        }
        if let number = UserDefaults.standard.object(forKey: "telenok.avatarRing") as? Int, let ring = TelenokAvatarRing(rawValue: number) {
            return ring
        }
        return .standard
    }
}

/// The capsule (or the plates) with one key per tab; the selected key widens to show its title where the variant does,
/// a pill slides under it, and the keys keep their places. Frames move with the transition the tab bar gets
/// (Telegram's spring, 0.4 s, on a tab switch); the title fades in after the pill starts and leaves at once.
final class TelenokTabBarView: UIView {
    struct Zepikok {
        let image: UIImage?
        let selectedImage: UIImage?
        let title: String
        let badge: String?
    }

    private struct Style {
        var capsule: Bool
        var fullWidth: Bool
        var key: CGFloat
        var gap: CGFloat
        var capsuleColor: UIColor
        var keyFill: UIColor
        var pillColor: UIColor?
        var selectedInk: UIColor
        var unselectedInk: UIColor
        var expand: Bool
        var dot: Bool
        var icon: CGFloat = 28.0
        var font: CGFloat = 16.0
    }

    @objc(Bazevi) private final class Key: UIControl {
        let imageView = UIImageView()
        let titleLabel = UILabel()
        let badgeLabel = UILabel()
        let cornerBadgeLabel = UILabel()
        let ring = UIView()
        let dot = UIView()
        let halo = UIView()
        let storyRing = CAGradientLayer()
        let storyMask = CAShapeLayer()
        /// The source a long press opens Telegram's menu from (the account switcher on the profile tab).
        let contextContainer = Pagemo()

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.clipsToBounds = false
            self.contextContainer.isUserInteractionEnabled = false
            self.addSubview(self.contextContainer)
            self.ring.isUserInteractionEnabled = false
            self.ring.layer.borderWidth = 2.0
            self.ring.alpha = 0.0
            self.addSubview(self.ring)
            self.storyRing.colors = [UIColor(red: 0x34 / 255.0, green: 0xC7 / 255.0, blue: 0x6F / 255.0, alpha: 1.0).cgColor, UIColor(red: 0x3D / 255.0, green: 0xA1 / 255.0, blue: 0xFD / 255.0, alpha: 1.0).cgColor]
            self.storyRing.startPoint = CGPoint(x: 0.0, y: 1.0)
            self.storyRing.endPoint = CGPoint(x: 1.0, y: 0.0)
            self.storyMask.fillColor = UIColor.clear.cgColor
            self.storyMask.strokeColor = UIColor.black.cgColor
            self.storyMask.lineWidth = 2.0
            self.storyRing.mask = self.storyMask
            self.storyRing.opacity = 0.0
            self.layer.addSublayer(self.storyRing)
            self.halo.isUserInteractionEnabled = false
            self.halo.backgroundColor = .black
            self.halo.layer.shadowColor = UIColor.white.cgColor
            self.halo.layer.shadowOpacity = 0.5
            self.halo.layer.shadowRadius = 9.0
            self.halo.layer.shadowOffset = CGSize()
            self.halo.alpha = 0.0
            self.addSubview(self.halo)
            self.imageView.contentMode = .scaleAspectFit
            self.imageView.clipsToBounds = true
            self.addSubview(self.imageView)
            self.titleLabel.font = UIFont.systemFont(ofSize: 16.0, weight: .semibold)
            self.addSubview(self.titleLabel)
            for label in [self.badgeLabel, self.cornerBadgeLabel] {
                label.font = UIFont.systemFont(ofSize: 13.0, weight: .bold)
                label.textAlignment = .center
                label.layer.cornerRadius = 11.0
                label.clipsToBounds = true
                self.addSubview(label)
            }
            self.cornerBadgeLabel.textColor = .white
            self.cornerBadgeLabel.backgroundColor = UIColor(red: 1.0, green: 0x3B / 255.0, blue: 0x30 / 255.0, alpha: 1.0)
            self.dot.isUserInteractionEnabled = false
            self.dot.layer.cornerRadius = 2.5
            self.dot.alpha = 0.0
            self.addSubview(self.dot)
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
    }

    private static let gap: CGFloat = 4.0

    private let capsule = UIView()
    private let pill = UIView()
    private var keys: [Key] = []
    var select: ((Int) -> Void)?
    /// Long press on a tab: Telegram's tab context menu (Nevuteko.contextAction), as on its own bar.
    var contextAction: ((Int, Pagemo, Sazopa) -> Void)?
    private var contextIndex: Int?
    /// UserDefaults `telenok.tabbarAccent` / env TELENOK_TABBAR_ACCENT: the selected tab in the accent, as on Telegram's
    /// own bar (owner 18.11: on by default; 0 / false gives the neutral chip).
    static let accentSelection: Bool = ProcessInfo.processInfo.environment["TELENOK_TABBAR_ACCENT"].flatMap { Int($0) }.map { $0 != 0 } ?? (UserDefaults.standard.object(forKey: "telenok.tabbarAccent") as? Bool ?? true)

    private static let raised = UIColor(red: 0x23 / 255.0, green: 0x23 / 255.0, blue: 0x27 / 255.0, alpha: 1.0)
    private static let sunken = UIColor(red: 0x2C / 255.0, green: 0x2C / 255.0, blue: 0x31 / 255.0, alpha: 1.0)
    private static let chip = UIColor(red: 0x48 / 255.0, green: 0x48 / 255.0, blue: 0x4E / 255.0, alpha: 1.0)
    private static let ink = UIColor(red: 0x12 / 255.0, green: 0x12 / 255.0, blue: 0x12 / 255.0, alpha: 1.0)

    override init(frame: CGRect) {
        super.init(frame: frame)
        // The header buttons' hairline rim (owner 01.12, hub 15165: no thicker, lighter outline of its own); its colour
        // follows the plate's lightness in update.
        self.capsule.layer.borderWidth = 1.0 / UIScreenScale
        // The shadow Telegram's glass bar casts (Nemelosu.generateLegacyShadowImage): black at 4 %, blur 40,
        // 1 pt down.
        self.capsule.layer.shadowColor = UIColor.black.cgColor
        self.capsule.layer.shadowOpacity = 0.04
        self.capsule.layer.shadowRadius = 20.0
        self.capsule.layer.shadowOffset = CGSize(width: 0.0, height: 1.0)
        let edges = (Int(ProcessInfo.processInfo.environment["TELENOK_EDGES"] ?? "") ?? UserDefaults.standard.integer(forKey: "telenok.edges"))
        if edges == 1 || edges == 4 {
            // No band under the bar (telenok.edges 1, 4): a short dense shadow of its own (the rim as the plates').
            self.capsule.layer.shadowOpacity = 0.45
            self.capsule.layer.shadowRadius = 4.0
            self.capsule.layer.shadowOffset = CGSize(width: 0.0, height: 2.0)
        }
        self.addSubview(self.capsule)
        self.pill.isUserInteractionEnabled = false
        self.addSubview(self.pill)

        let contextGesture = Sazopa(target: nil, action: nil)
        contextGesture.shouldBegin = { [weak self] point in
            guard let self, self.contextAction != nil else {
                return false
            }
            guard let index = self.keys.firstIndex(where: { $0.frame.contains(point) }) else {
                return false
            }
            self.contextIndex = index
            return true
        }
        contextGesture.activated = { [weak self] gesture, _ in
            guard let self, let index = self.contextIndex, index < self.keys.count else {
                return
            }
            self.keys[index].cancelTracking(with: nil)
            self.contextAction?(index, self.keys[index].contextContainer, gesture)
        }
        self.addGestureRecognizer(contextGesture)
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    private static func textWidth(_ text: String, font: UIFont) -> CGFloat {
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    private func badgeWidth(_ badge: String) -> CGFloat {
        return max(22.0, TelenokTabBarView.textWidth(badge, font: UIFont.systemFont(ofSize: 13.0, weight: .bold)) + 14.0)
    }

    private func expandedWidth(_ item: Zepikok, style: Style) -> CGFloat {
        let lead = (style.key - style.icon) / 2.0 + 4.0
        var width = lead + style.icon + 8.0 + TelenokTabBarView.textWidth(item.title, font: UIFont.systemFont(ofSize: style.font, weight: .semibold)) + lead
        if let badge = item.badge, !badge.isEmpty {
            width += 6.0 + self.badgeWidth(badge)
        }
        return width
    }

    private static func isLight(_ color: UIColor) -> Bool {
        var r: CGFloat = 0.0, g: CGFloat = 0.0, b: CGFloat = 0.0, a: CGFloat = 0.0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return 0.299 * r + 0.587 * g + 0.114 * b > 0.6
    }

    private static func style(_ variant: TelenokTabBarVariant, accent: UIColor) -> Style {
        let onAccent: UIColor = isLight(accent) ? ink : .white
        switch variant {
        case .pill:
            return Style(capsule: true, fullWidth: false, key: 56.0, gap: 4.0, capsuleColor: raised, keyFill: sunken, pillColor: .white, selectedInk: ink, unselectedInk: .white, expand: true, dot: false)
        case .folders:
            // Owner 18.11: «крупнее, как прошлый таббар» — the white-pill bar's measures exactly (key 56, gap 4, plate
            // 64 with a 4 pt inset, icon 28, title 16), only the look differs.
            return Style(capsule: true, fullWidth: false, key: 56.0, gap: 4.0, capsuleColor: sunken, keyFill: .clear, pillColor: chip, selectedInk: .white, unselectedInk: UIColor(white: 1.0, alpha: 0.85), expand: true, dot: false)
        case .circles:
            return Style(capsule: false, fullWidth: false, key: 52.0, gap: 14.0, capsuleColor: .clear, keyFill: sunken, pillColor: accent, selectedInk: onAccent, unselectedInk: .white, expand: false, dot: false)
        case .wide:
            return Style(capsule: true, fullWidth: true, key: 48.0, gap: 4.0, capsuleColor: sunken, keyFill: .clear, pillColor: nil, selectedInk: .white, unselectedInk: UIColor(white: 1.0, alpha: 0.45), expand: true, dot: false)
        case .accentPill:
            return Style(capsule: true, fullWidth: false, key: 48.0, gap: 4.0, capsuleColor: sunken, keyFill: .clear, pillColor: accent, selectedInk: onAccent, unselectedInk: .white, expand: true, dot: false)
        case .dots:
            return Style(capsule: false, fullWidth: false, key: 52.0, gap: 8.0, capsuleColor: .clear, keyFill: sunken, pillColor: sunken, selectedInk: .white, unselectedInk: UIColor(white: 1.0, alpha: 0.5), expand: true, dot: true)
        }
    }

    func update(items: [Zepikok], selectedIndex: Int, availableWidth: CGFloat, accent: UIColor, profileTitle: String, plateColor: UIColor? = nil, chipColor: UIColor? = nil, oldBars: OldBars? = nil, transition: Pefopo) -> CGSize {
        // Owner 18.11: the profile tab at rest is the picture in a chip-coloured ring; selected, the chip slides to it
        // as to any tab and holds a small picture and «Профиль» / «Profile» (the default ring style only).
        let pictureChipStyle = TelenokAvatarRing.current == .standard
        let items: [Zepikok] = items.enumerated().map { i, item in
            if i == items.count - 1 && item.image?.renderingMode == .alwaysOriginal && pictureChipStyle {
                return Zepikok(image: item.image, selectedImage: item.selectedImage, title: profileTitle, badge: item.badge)
            }
            return item
        }
        var style = TelenokTabBarView.style(TelenokTabBarVariant.current, accent: accent)
        if TelenokTabBarVariant.current == .folders, let plateColor, let chipColor {
            // Owner 18.11: the plate is the pinned chats' background, the selected chip the header buttons' colour
            // (both from the theme, so they follow any theme); the ink follows the plate's lightness.
            style.capsuleColor = plateColor
            style.pillColor = chipColor
            let light = TelenokTabBarView.isLight(plateColor)
            style.selectedInk = light ? .black : .white
            style.unselectedInk = light ? UIColor(white: 0.0, alpha: 0.85) : UIColor(white: 1.0, alpha: 0.85)
        }
        if let oldBars, style.capsule {
            // telenok.edges 5, the old Telenok tab capsule (TKKitTabBar, TKTabShade.blur): the bar background blurred,
            // no shadow or rim; the selected chip is a pill of the text colour.
            style.capsuleColor = .clear
            style.pillColor = oldBars.chip
            style.selectedInk = oldBars.chipInk
            style.unselectedInk = oldBars.ink
        }
        if TelenokTabBarView.accentSelection, style.capsule {
            // telenok.tabbarAccent: the selected tab as on Telegram's own bar — icon and title in the accent, the chip
            // a light wash of it over the plate.
            // Light or dark by the unselected ink (the plate is clear under the edges-5 blur).
            let light = !TelenokTabBarView.isLight(style.unselectedInk)
            style.pillColor = accent.withAlphaComponent(light ? 0.10 : 0.14)
            style.selectedInk = accent
        }
        self.updateOldBarsBackground(oldBars)
        var transition = transition
        if self.keys.count != items.count {
            for key in self.keys {
                key.removeFromSuperview()
            }
            self.keys = (0 ..< items.count).map { i in
                let key = Key(frame: CGRect())
                key.tag = i
                key.addTarget(self, action: #selector(self.keyPressed(_:)), for: .touchUpInside)
                self.addSubview(key)
                return key
            }
            transition = .immediate
        }

        let inset: CGFloat = style.capsule ? 4.0 : 0.0
        let n = CGFloat(items.count)
        func maxExpandedWidth(_ style: Style) -> CGFloat {
            var maxExpanded: CGFloat = style.key
            if style.expand {
                for i in 0 ..< items.count {
                    let isPictureItem = i == items.count - 1 && items[i].image?.renderingMode == .alwaysOriginal
                    if isPictureItem && pictureChipStyle && style.pillColor != nil {
                        // «Профиль» and the picture at nearly the chip's height (key − 8), 4 pt from the chip's right edge.
                        let lead = (style.key - style.icon) / 2.0 + 4.0
                        let titleWidth = TelenokTabBarView.textWidth(items[i].title, font: UIFont.systemFont(ofSize: style.font, weight: .semibold))
                        maxExpanded = max(maxExpanded, lead + titleWidth + 10.0 + (style.key - 8.0) + 4.0)
                    } else if !isPictureItem {
                        maxExpanded = max(maxExpanded, self.expandedWidth(items[i], style: style))
                    }
                }
            }
            return maxExpanded
        }
        var maxExpanded = maxExpandedWidth(style)
        var barWidth: CGFloat
        if style.fullWidth {
            barWidth = availableWidth - 32.0
        } else {
            barWidth = inset * 2.0 + maxExpanded + (n - 1.0) * (style.key + style.gap)
            // Owner 08.12 (п.21): on a narrow screen (Display Zoom, an SE, 320 pt) the bar ran past the right edge and
            // cut the last tab. It keeps 8 pt from each edge: the gaps close first, then the selected title gets a
            // smaller font (down to 12 pt), and only then the selected tab shows its icon alone.
            let maxBarWidth = availableWidth - 16.0
            if barWidth > maxBarWidth {
                style.gap = 0.0
                while true {
                    maxExpanded = maxExpandedWidth(style)
                    barWidth = inset * 2.0 + maxExpanded + (n - 1.0) * (style.key + style.gap)
                    if barWidth <= maxBarWidth || !style.expand {
                        break
                    }
                    if style.font > 12.0 {
                        style.font -= 1.0
                    } else {
                        style.expand = false
                    }
                }
            }
        }
        var anyExpanded = false
        for i in 0 ..< items.count {
            let image = i == selectedIndex ? (items[i].selectedImage ?? items[i].image) : items[i].image
            let isPictureItem = i == items.count - 1 && image?.renderingMode == .alwaysOriginal
            if i == selectedIndex && (!isPictureItem || (pictureChipStyle && style.pillColor != nil)) && style.expand {
                anyExpanded = true
            }
        }
        var widths: [CGFloat] = []
        for i in 0 ..< items.count {
            widths.append((anyExpanded && i == selectedIndex) ? maxExpanded : style.key)
        }
        let used = widths.reduce(0.0, +)
        let gap: CGFloat = n > 1.0 ? (barWidth - inset * 2.0 - used) / (n - 1.0) : 0.0

        var x: CGFloat = inset
        var pillFrame: CGRect?
        for i in 0 ..< items.count {
            let item = items[i]
            let key = self.keys[i]
            let isLast = i == items.count - 1
            let isSelected = i == selectedIndex
            let image = isSelected ? (item.selectedImage ?? item.image) : item.image
            let isPicture = isLast && image?.renderingMode == .alwaysOriginal
            let pictureChip = isPicture && pictureChipStyle && style.pillColor != nil && style.expand
            let expanded = isSelected && (!isPicture || pictureChip) && style.expand
            let width = widths[i]
            let keyFrame = CGRect(x: x, y: inset, width: width, height: style.key)
            transition.setFrame(view: key, frame: keyFrame)
            key.contextContainer.frame = CGRect(origin: CGPoint(), size: keyFrame.size)
            key.contextContainer.contentRect = CGRect(origin: CGPoint(), size: keyFrame.size)
            transition.setCornerRadius(layer: key.layer, cornerRadius: style.key / 2.0)
            key.accessibilityLabel = item.title
            key.isAccessibilityElement = true
            key.accessibilityTraits = isSelected ? [.button, .selected] : [.button]

            let pillHere = isSelected && (!isPicture || pictureChip) && style.pillColor != nil
            transition.setBackgroundColor(view: key, color: (pillHere || isPicture) ? style.keyFill.withAlphaComponent(0.0) : style.keyFill)
            if pillHere {
                pillFrame = keyFrame
            }
            let lead = (style.key - style.icon) / 2.0
            let contentInset = expanded ? floor((maxExpanded - self.expandedWidth(item, style: style)) / 2.0) + 4.0 : 0.0
            // The selected profile chip reads «Профиль» first and the picture to its right (owner 18.11), the badge on
            // the picture; its content is centred without the inline badge.
            let profileOrder = pictureChip && isSelected
            let profileTitleWidth = TelenokTabBarView.textWidth(item.title, font: UIFont.systemFont(ofSize: style.font, weight: .semibold))

            if isPicture {
                key.imageView.image = image
                key.imageView.contentMode = .scaleAspectFill
                let k = style.key
                var side: CGFloat = isSelected ? k - 8.0 : k
                var ringAlpha: CGFloat = isSelected ? 1.0 : 0.0
                // Owner 18.11: the ring takes the colour of the pill that slides along the bar (the folders chip by
                // default), so the selected picture and the selected tab read as one selection.
                var ringColor: UIColor = style.pillColor ?? .white
                var storyAlpha: Float = 0.0
                var chipBehind = false
                var glow = false
                switch TelenokAvatarRing.current {
                case .standard:
                    if pictureChip {
                        // Owner 18.11: at rest the picture fills the key (56, no ring); selected it shrinks to 48 and
                        // stands in the chip beside «Профиль».
                        side = isSelected ? k - 8.0 : k
                        ringAlpha = 0.0
                    }
                case .grow:
                    side = isSelected ? k : k - 8.0
                    ringAlpha = 0.0
                case .chipRing:
                    side = k - 8.0
                    ringAlpha = 1.0
                    ringColor = isSelected ? .white : TelenokTabBarView.chip
                case .stories:
                    side = k - 8.0
                    ringAlpha = isSelected ? 0.0 : 1.0
                    ringColor = TelenokTabBarView.chip
                    storyAlpha = isSelected ? 1.0 : 0.0
                case .chip:
                    side = isSelected ? k - 12.0 : k
                    ringAlpha = 0.0
                    chipBehind = isSelected
                case .glow:
                    side = isSelected ? k - 4.0 : k
                    ringAlpha = 0.0
                    glow = isSelected
                }
                let imageFrame = profileOrder ? CGRect(x: width - 4.0 - side, y: (k - side) / 2.0, width: side, height: side) : CGRect(x: (k - side) / 2.0, y: (k - side) / 2.0, width: side, height: side)
                transition.setFrame(view: key.imageView, frame: imageFrame)
                transition.setCornerRadius(layer: key.imageView.layer, cornerRadius: side / 2.0)
                key.ring.frame = CGRect(x: 0.0, y: 0.0, width: k, height: k)
                key.ring.layer.cornerRadius = k / 2.0
                key.ring.layer.borderColor = ringColor.cgColor
                transition.setAlpha(view: key.ring, alpha: ringAlpha)
                key.storyRing.frame = CGRect(x: 0.0, y: 0.0, width: k, height: k)
                key.storyMask.frame = key.storyRing.bounds
                key.storyMask.path = UIBezierPath(ovalIn: CGRect(x: 1.0, y: 1.0, width: k - 2.0, height: k - 2.0)).cgPath
                key.storyRing.opacity = storyAlpha
                if chipBehind {
                    transition.setBackgroundColor(view: key, color: TelenokTabBarView.chip)
                }
                transition.setFrame(view: key.halo, frame: imageFrame)
                key.halo.layer.cornerRadius = side / 2.0
                transition.setAlpha(view: key.halo, alpha: glow ? 1.0 : 0.0)
            } else {
                key.imageView.image = image?.withRenderingMode(.alwaysTemplate)
                key.imageView.contentMode = .scaleAspectFit
                key.imageView.layer.cornerRadius = 0.0
                key.imageView.tintColor = isSelected ? style.selectedInk : style.unselectedInk
                transition.setFrame(view: key.imageView, frame: CGRect(x: expanded ? lead + contentInset : lead, y: (style.key - style.icon) / 2.0, width: style.icon, height: style.icon))
                key.ring.alpha = 0.0
            }

            key.titleLabel.font = UIFont.systemFont(ofSize: style.font, weight: .semibold)
            key.titleLabel.text = item.title
            key.titleLabel.textColor = style.selectedInk
            key.titleLabel.sizeToFit()
            let titleFrame = CGRect(x: profileOrder ? floor((width - 4.0 - (style.key - 8.0) - profileTitleWidth) / 2.0) + 2.0 : lead + contentInset + style.icon + 8.0, y: floor((style.key - key.titleLabel.bounds.height) / 2.0), width: key.titleLabel.bounds.width, height: key.titleLabel.bounds.height)
            // Hub 13817 (owner: the text jumps on a switch): the title rides with the icon on the tab switch's spring.
            // Set at once, it stood at its new place while the key and the icon were still sliding there, and on the
            // key that lost the selection it leapt to the collapsed place while fading out.
            transition.setFrame(view: key.titleLabel, frame: titleFrame)
            if expanded {
                UIView.animate(withDuration: transition.animation.isImmediate ? 0.0 : 0.25, delay: transition.animation.isImmediate ? 0.0 : 0.08, options: [.beginFromCurrentState, .curveEaseInOut], animations: {
                    key.titleLabel.alpha = 1.0
                })
            } else {
                UIView.animate(withDuration: transition.animation.isImmediate ? 0.0 : 0.12, delay: 0.0, options: [.beginFromCurrentState, .curveEaseOut], animations: {
                    key.titleLabel.alpha = 0.0
                })
            }

            let badge = item.badge ?? ""
            if expanded && !badge.isEmpty {
                key.badgeLabel.text = badge
                key.badgeLabel.backgroundColor = style.selectedInk
                if TelenokTabBarView.accentSelection {
                    // The chip is a translucent wash there: the count reads on the accent by its lightness.
                    key.badgeLabel.textColor = TelenokTabBarView.isLight(style.selectedInk) ? .black : .white
                } else {
                    key.badgeLabel.textColor = style.pillColor ?? (style.capsule ? style.capsuleColor : TelenokTabBarView.sunken)
                }
                transition.setFrame(view: key.badgeLabel, frame: CGRect(x: titleFrame.maxX + 6.0, y: floor((style.key - 22.0) / 2.0), width: self.badgeWidth(badge), height: 22.0))
            }
            UIView.animate(withDuration: transition.animation.isImmediate ? 0.0 : (expanded ? 0.25 : 0.12), delay: (expanded && !transition.animation.isImmediate) ? 0.1 : 0.0, options: [.beginFromCurrentState], animations: {
                key.badgeLabel.alpha = (expanded && !profileOrder && !badge.isEmpty) ? 1.0 : 0.0
            })

            if (!expanded || profileOrder) && !badge.isEmpty {
                key.cornerBadgeLabel.text = badge
                let badgeWidth = max(22.0, TelenokTabBarView.textWidth(badge, font: UIFont.systemFont(ofSize: 13.0, weight: .bold)) + 12.0)
                if profileOrder {
                    transition.setFrame(view: key.cornerBadgeLabel, frame: CGRect(x: width - badgeWidth + 4.0, y: -2.0, width: badgeWidth, height: 22.0))
                } else if isPicture {
                    // The picture's badge rides with the picture on the same spring (owner 18.11: «прыгает»).
                    transition.setFrame(view: key.cornerBadgeLabel, frame: CGRect(x: style.key - badgeWidth + 4.0, y: -2.0, width: badgeWidth, height: 22.0))
                } else {
                    key.cornerBadgeLabel.frame = CGRect(x: style.key - badgeWidth + 4.0, y: -2.0, width: badgeWidth, height: 22.0)
                }
                key.cornerBadgeLabel.layer.borderColor = (profileOrder ? (style.pillColor ?? style.capsuleColor) : (style.capsule ? style.capsuleColor : UIColor.black)).cgColor
                key.cornerBadgeLabel.layer.borderWidth = 2.0
            }
            // The corner badge comes in after the inline one has gone (no two «7» at once on a switch).
            let cornerBadgeAlpha: CGFloat = ((!expanded || profileOrder) && !badge.isEmpty) ? 1.0 : 0.0
            if transition.animation.isImmediate || (isPicture && key.cornerBadgeLabel.alpha == cornerBadgeAlpha) {
                key.cornerBadgeLabel.alpha = cornerBadgeAlpha
            } else {
                UIView.animate(withDuration: cornerBadgeAlpha > 0.0 ? 0.2 : 0.1, delay: cornerBadgeAlpha > 0.0 ? 0.15 : 0.0, options: [.beginFromCurrentState], animations: {
                    key.cornerBadgeLabel.alpha = cornerBadgeAlpha
                })
            }

            key.dot.backgroundColor = accent
            transition.setFrame(view: key.dot, frame: CGRect(x: lead + contentInset + style.icon / 2.0 - 2.5, y: style.key - 8.0, width: 5.0, height: 5.0))
            transition.setAlpha(view: key.dot, alpha: (style.dot && isSelected && !isPicture) ? 1.0 : 0.0)

            x += width + gap
        }

        self.pill.backgroundColor = style.pillColor
        self.pill.layer.cornerRadius = style.key / 2.0
        if let pillFrame {
            transition.setFrame(view: self.pill, frame: pillFrame)
            transition.setAlpha(view: self.pill, alpha: 1.0)
        } else {
            transition.setAlpha(view: self.pill, alpha: 0.0)
        }
        let height = style.key + inset * 2.0
        let size = CGSize(width: barWidth, height: height)
        self.capsule.isHidden = !style.capsule
        self.capsule.backgroundColor = style.capsuleColor
        self.capsule.layer.cornerRadius = height / 2.0
        // The shadow from a path, not from the layer's shape: without one Core Animation renders the shadow offscreen on
        // every frame the content under the bar moves (owner 09.12: the lists lag under the bar).
        self.capsule.layer.shadowPath = UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: height / 2.0).cgPath
        if self.blurBackground == nil {
            self.capsule.layer.borderColor = Nemelosu.telenokPlateRimColor(isDark: !TelenokTabBarView.isLight(style.capsuleColor)).cgColor
        }
        transition.setFrame(view: self.capsule, frame: CGRect(origin: CGPoint(), size: size))
        if let blurBackground = self.blurBackground {
            transition.setFrame(view: blurBackground.view, frame: CGRect(origin: CGPoint(), size: size))
            blurBackground.update(size: size, cornerRadius: height / 2.0, transition: .immediate)
        }
        return size
    }

    struct OldBars {
        var background: UIColor
        var chip: UIColor
        var chipInk: UIColor
        var ink: UIColor
    }

    private var blurBackground: Gogalug?

    private func updateOldBarsBackground(_ oldBars: OldBars?) {
        guard let oldBars else {
            return
        }
        let blurBackground: Gogalug
        if let current = self.blurBackground {
            blurBackground = current
        } else {
            blurBackground = Gogalug(color: oldBars.background)
            blurBackground.view.isUserInteractionEnabled = false
            self.blurBackground = blurBackground
            self.capsule.addSubview(blurBackground.view)
            self.capsule.clipsToBounds = false
            self.capsule.layer.borderWidth = 0.0
            self.capsule.layer.shadowOpacity = 0.0
        }
        blurBackground.updateColor(color: oldBars.background, transition: .immediate)
    }

    @objc private func keyPressed(_ sender: UIControl) {
        self.select?(sender.tag)
    }
}
