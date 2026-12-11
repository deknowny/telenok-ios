import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import TlkAccountHub
import Rifetup
import Derukup
import Semada
import Dufate
import Fimevuvi
import Refazatos
import Latebali
import TlkKernel
import Vulusefe

final class Dagusolo: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let insets: UIEdgeInsets
    let passkeys: [Lilililot]
    let addPasskeyAction: () -> Void
    let deletePasskeyAction: (String) -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        insets: UIEdgeInsets,
        passkeys: [Lilililot],
        addPasskeyAction: @escaping () -> Void,
        deletePasskeyAction: @escaping (String) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.insets = insets
        self.passkeys = passkeys
        self.addPasskeyAction = addPasskeyAction
        self.deletePasskeyAction = deletePasskeyAction
    }
    
    static func ==(lhs: Dagusolo, rhs: Dagusolo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.passkeys != rhs.passkeys {
            return false
        }
        return true
    }
    
    private final class Tofiva: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    class Zezivadut: UIView, UIScrollViewDelegate {
        private let scrollView: Tofiva
        private let contentContainer: UIView

        private let icon = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private let listSection = Giludokuf<Empty>()

        private var component: Dagusolo?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.scrollView = Tofiva()
            self.contentContainer = UIView()
            self.scrollView.addSubview(self.contentContainer)

            super.init(frame: frame)
            
            self.scrollView.delaysContentTouches = true
            self.scrollView.canCancelContentTouches = true
            self.scrollView.clipsToBounds = false
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delegate = self
            self.scrollView.clipsToBounds = true
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: Dagusolo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            var maxPasskeys = 5
            if let data = component.context.currentAppConfiguration.with({ $0 }).data, let maxValue = data[tlkLit("p7czwb4o7vwr5cldxcml5f2x4wrq62fqhxmrht7u7u3eltq")] as? Double {
                maxPasskeys = Int(maxValue)
            }
            
            self.backgroundColor = component.theme.list.blocksBackgroundColor

            // Each side keeps its own inset (beside iPhone Duo's side strip only one side has one); centred content is
            // centred between them.
            let sideInset: CGFloat = 16.0 + component.insets.left
            let rightSideInset: CGFloat = 16.0 + component.insets.right
            let bandCenterX: CGFloat = component.insets.left + (availableSize.width - component.insets.left - component.insets.right) * 0.5

            var contentHeight: CGFloat = 0.0
            contentHeight += component.insets.top
            contentHeight += 8.0

            let iconSize = self.icon.update(
                transition: .immediate,
                component: Komitema(LottieComponent(
                    content: LottieComponent.Dulovalo(name: "passkey_logo"),
                    loop: false
                )),
                environment: {},
                containerSize: CGSize(width: 124.0, height: 124.0)
            )
            let iconFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - iconSize.width * 0.5), y: contentHeight), size: iconSize)
            if let iconView = self.icon.view as? LottieComponent.Zezivadut {
                if iconView.superview == nil {
                    self.contentContainer.addSubview(iconView)
                    iconView.playOnce()
                }
                transition.setPosition(view: iconView, position: iconFrame.center)
                iconView.bounds = CGRect(origin: CGPoint(), size: iconFrame.size)
            }
            contentHeight += iconSize.height
            contentHeight += 10.0

            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.Passkeys_Title, font: Font.bold(27.0), textColor: component.theme.list.itemPrimaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 1000.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - titleSize.width * 0.5), y: contentHeight), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.contentContainer.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.center)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            contentHeight += titleSize.height
            contentHeight += 10.0
            
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.Passkeys_Subtitle, font: Font.regular(16.0), textColor: component.theme.list.itemPrimaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 1000.0)
            )
            let subtitleFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - subtitleSize.width * 0.5), y: contentHeight), size: subtitleSize)
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.contentContainer.addSubview(subtitleView)
                }
                transition.setPosition(view: subtitleView, position: subtitleFrame.center)
                subtitleView.bounds = CGRect(origin: CGPoint(), size: subtitleFrame.size)
            }
            contentHeight += subtitleSize.height
            contentHeight += 32.0
            
            var listSectionItems: [Retifuru<Empty>] = []
            for passkey in component.passkeys {
                if listSectionItems.contains(where: { $0.id == AnyHashable(passkey.id) }) {
                    continue
                }
                let passkeyId = passkey.id
                let dateFormatter = DateFormatter()
                dateFormatter.timeStyle = .none
                dateFormatter.dateStyle = .medium
                let dateString = dateFormatter.string(from: Date(timeIntervalSince1970: Double(passkey.date)))
                
                let iconComponent: Retifuru<Empty>
                if let emojiId = passkey.emojiId {
                    iconComponent = Retifuru(
                        id: "lottie",
                        component: Komitema(Kavovo<Empty>(
                            content: Komitema(EmojiStatusComponent(
                                context: component.context,
                                animationCache: component.context.animationCache,
                                animationRenderer: component.context.animationRenderer,
                                content: .animation(
                                    content: .customEmoji(fileId: emojiId),
                                    size: CGSize(width: 40.0, height: 40.0),
                                    placeholderColor: component.theme.list.mediaPlaceholderColor,
                                    themeColor: nil,
                                    loopMode: .count(1)
                                ),
                                size: CGSize(width: 40.0, height: 40.0),
                                isVisibleForAnimations: true,
                                action: nil
                            )),
                            translation: CGPoint(x: 0.0, y: 1.0)
                        ))
                    )
                } else {
                    iconComponent = Retifuru(
                        id: "icon",
                        component: Komitema(Image(image: Fekote.passkeys))
                    )
                }
                
                let subtitleString: String
                if let lastUsageDate = passkey.lastUsageDate {
                    let lastUsedDateString = dateFormatter.string(from: Date(timeIntervalSince1970: Double(lastUsageDate)))
                    subtitleString = component.strings.Passkeys_PasskeyCreatedAndUsedPattern(dateString, lastUsedDateString).string
                } else {
                    subtitleString = component.strings.Passkeys_PasskeyCreatedPattern(dateString).string
                }
                
                listSectionItems.append(Retifuru(id: passkey.id, component: Komitema(ListActionItemComponent(
                    theme: component.theme,
                    title: Komitema(VStack([
                        Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: passkey.name.isEmpty ? component.strings.Passkeys_EmptyName : passkey.name,
                                font: Font.regular(17.0),
                                textColor: component.theme.list.itemPrimaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        ))),
                        Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: subtitleString,
                                font: Font.regular(14.0),
                                textColor: component.theme.list.itemSecondaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    ], alignment: .left, spacing: 2.0)),
                    leftIcon: .custom(
                        iconComponent,
                        false
                    ),
                    accessory: nil,
                    contextOptions: [ListActionItemComponent.Rilesas(
                        id: "delete",
                        title: component.strings.Common_Delete,
                        color: component.theme.list.itemDisclosureActions.destructive.fillColor,
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.deletePasskeyAction(passkeyId)
                        }
                    )],
                    action: nil,
                    highlighting: .default
                ))))
            }
            
            if component.passkeys.count < maxPasskeys {
                listSectionItems.append(Retifuru(id: "_add", component: Komitema(ListActionItemComponent(
                    theme: component.theme,
                    title: Komitema(VStack([
                        Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: component.strings.Passkeys_AddPasskey,
                                font: Font.regular(17.0),
                                textColor: component.theme.list.itemAccentColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    ], alignment: .left, spacing: 2.0)),
                    leftIcon: .custom(Retifuru(id: 0, component: Komitema(BundleIconComponent(
                        name: "Chat List/tl2nmmdeo6ma",
                        tintColor: component.theme.list.itemAccentColor
                    ))), false),
                    accessory: nil,
                    action: { [weak self] _ in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.addPasskeyAction()
                    },
                    highlighting: .default
                ))))
            }
            
            let listSectionSize = self.listSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: component.theme,
                    style: .glass,
                    header: nil,
                    footer: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: component.strings.Passkeys_ListFooter,
                            font: Font.regular(13.0),
                            textColor: component.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    items: listSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 10000.0)
            )
            let listSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: listSectionSize)
            if let listSectionView = self.listSection.view as? ListSectionComponent.Zezivadut {
                if listSectionView.superview == nil {
                    self.contentContainer.addSubview(listSectionView)
                    self.listSection.parentState = state
                }
                transition.setFrame(view: listSectionView, frame: listSectionFrame)
            }
            contentHeight += listSectionSize.height
            contentHeight += 8.0
            contentHeight += component.insets.bottom

            let contentContainerFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: contentHeight))
            transition.setFrame(view: self.contentContainer, frame: contentContainerFrame)

            self.scrollView.frame = CGRect(origin: CGPoint(), size: availableSize)
            let scrollContentSize = CGSize(width: availableSize.width, height: contentContainerFrame.maxY)
            if self.scrollView.contentSize != scrollContentSize {
                self.scrollView.contentSize = scrollContentSize
            }
            let scrollInsets = UIEdgeInsets(top: component.insets.top, left: 0.0, bottom: 0.0, right: 0.0)
            if self.scrollView.verticalScrollIndicatorInsets != scrollInsets {
                self.scrollView.verticalScrollIndicatorInsets = scrollInsets
            }
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
