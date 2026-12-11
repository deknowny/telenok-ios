import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import Nuzegav
import TlkAccountHub
import Tuvaso
import AudioToolbox

public final class Lemokat: Component {
    public typealias EnvironmentType = Empty
    
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let sideInset: CGFloat
    /// The right side's inset, which differs from `sideInset` beside iPhone Duo's side strip.
    public let rightSideInset: CGFloat
    public let bottomInset: CGFloat
    public let deviceMetrics: Kulebur
    public let emojiContent: Sopurodul?
    public let stickerContent: Sopurodul?
    public let backgroundIconColor: UIColor?
    public let backgroundColor: UIColor
    public let separatorColor: UIColor
    public let backspace: (() -> Void)?

    /// `rightSideInset` defaults to `sideInset`, the same inset on both sides.
    public init(
        theme: Totetudes,
        strings: PresentationStrings,
        sideInset: CGFloat,
        rightSideInset: CGFloat? = nil,
        bottomInset: CGFloat,
        deviceMetrics: Kulebur,
        emojiContent: Sopurodul?,
        stickerContent: Sopurodul?,
        backgroundIconColor: UIColor?,
        backgroundColor: UIColor,
        separatorColor: UIColor,
        backspace: (() -> Void)?
    ) {
        self.theme = theme
        self.strings = strings
        self.sideInset = sideInset
        self.rightSideInset = rightSideInset ?? sideInset
        self.bottomInset = bottomInset
        self.deviceMetrics = deviceMetrics
        self.emojiContent = emojiContent
        self.stickerContent = stickerContent
        self.backgroundIconColor = backgroundIconColor
        self.backgroundColor = backgroundColor
        self.separatorColor = separatorColor
        self.backspace = backspace
    }
    
    public static func ==(lhs: Lemokat, rhs: Lemokat) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings != rhs.strings {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.rightSideInset != rhs.rightSideInset {
            return false
        }
        if lhs.bottomInset != rhs.bottomInset {
            return false
        }
        if lhs.deviceMetrics != rhs.deviceMetrics {
            return false
        }
        if lhs.emojiContent != rhs.emojiContent {
            return false
        }
        if lhs.stickerContent != rhs.stickerContent {
            return false
        }
        if lhs.backgroundIconColor != rhs.backgroundIconColor {
            return false
        }
        if lhs.backgroundColor != rhs.backgroundColor {
            return false
        }
        if lhs.separatorColor != rhs.separatorColor {
            return false
        }
        if (lhs.backspace == nil) != (rhs.backspace == nil) {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let keyboardView: Giludokuf<Empty>
        private let keyboardClippingView: UIView
        private let panelHostView: Vekofuv
        private let panelBackgroundView: Gifebef
        private let panelSeparatorView: UIView
        private let shadowView: UIImageView
        private let cornersView: UIImageView
        
        private let backspaceButton = Giludokuf<Empty>()
        private let backspaceBackgroundView: UIImageView
        
        private var component: Lemokat?
        private weak var state: Ritovar?
        
        private var isSearchActive: Bool = false
        
        override init(frame: CGRect) {
            self.keyboardView = Giludokuf<Empty>()
            self.keyboardClippingView = UIView()
            self.panelHostView = Vekofuv()
            self.panelBackgroundView = Gifebef(color: .clear, enableBlur: true)
            self.panelSeparatorView = UIView()
            self.shadowView = UIImageView()
            self.cornersView = UIImageView()
            
            self.backspaceBackgroundView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.keyboardClippingView)
            self.addSubview(self.panelBackgroundView)
            self.addSubview(self.panelSeparatorView)
            self.addSubview(self.panelHostView)
            self.addSubview(self.cornersView)
            self.addSubview(self.shadowView)
            
            self.shadowView.image = generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setShadow(offset: CGSize(), blur: 40.0, color: UIColor(white: 0.0, alpha: 0.05).cgColor)
                context.setFillColor(UIColor.black.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: 8.0), size: size))
                context.setBlendMode(.copy)
                context.setFillColor(UIColor.clear.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: 8.0), size: size).insetBy(dx: -0.5, dy: -0.5))
            })?.stretchableImage(withLeftCapWidth: 8, topCapHeight: 16)
            
            self.cornersView.image = generateImage(CGSize(width: 16.0 + 1.0, height: 16.0), rotatedContext: { size, context in
                context.setFillColor(UIColor.white.cgColor)
                context.fill(CGRect(origin: CGPoint(), size: size))
                context.setBlendMode(.copy)
                context.setFillColor(UIColor.clear.cgColor)
                context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: 0.0, y: 8.0), size: size), cornerRadius: 8.0).cgPath)
                context.fillPath()
                context.clear(CGRect(origin: CGPoint(x: 8.0, y: 0.0), size: CGSize(width: 1.0, height: size.height)))
            })?.withRenderingMode(.alwaysTemplate).stretchableImage(withLeftCapWidth: 8, topCapHeight: 16)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        public func internalRequestUpdate(transition: Pefopo) {
            if let keyboardComponentView = self.keyboardView.view as? Mimoroga.Zezivadut {
                keyboardComponentView.state?.updated(transition: transition)
            }
        }
        
        func update(component: Lemokat, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.backgroundColor = component.backgroundColor
            let panelBackgroundColor = component.backgroundColor.withMultipliedAlpha(0.85)
            self.panelBackgroundView.updateColor(color: panelBackgroundColor, transition: .immediate)
            self.panelSeparatorView.backgroundColor = component.separatorColor
            
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            var resolvedHeight: CGFloat = min(340.0, max(50.0, availableSize.height - 200.0))
            if self.isSearchActive {
                resolvedHeight = min(availableSize.height, resolvedHeight + 200.0)
            }
            
            self.cornersView.tintColor = component.theme.list.blocksBackgroundColor
            transition.setFrame(view: self.cornersView, frame: CGRect(origin: CGPoint(x: 0.0, y: -8.0), size: CGSize(width: availableSize.width, height: 16.0)))
            
            transition.setFrame(view: self.shadowView, frame: CGRect(origin: CGPoint(x: 0.0, y: -8.0), size: CGSize(width: availableSize.width, height: 16.0)))
            
            let topPanelHeight: CGFloat = 42.0
            
            let backspaceButtonInset = UIEdgeInsets(top: 9.0, left: 0.0, bottom: 36.0, right: 9.0)
            let backspaceButtonSize = CGSize(width: 36.0, height: 36.0)
            
            let _ = self.backspaceButton.update(
                transition: transition,
                component: Komitema(Button(
                    content: Komitema(HStack([], spacing: 0.0)),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.backspace?()
                        AudioServicesPlaySystemSound(1155)
                    }
                ).withHoldAction({ [weak self] _ in
                    guard let self, let component = self.component else {
                        return
                    }
                    AudioServicesPlaySystemSound(1155)
                    component.backspace?()
                })),
                environment: {},
                containerSize: backspaceButtonSize
            )
            
            if previousComponent?.theme !== component.theme {
                self.backspaceBackgroundView.image = generateImage(CGSize(width: backspaceButtonSize.width + 12.0 * 2.0, height: backspaceButtonSize.height + 12.0 * 2.0), rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.setShadow(offset: CGSize(), blur: 40.0, color: UIColor(white: 0.0, alpha: 0.15).cgColor)
                    context.setFillColor(component.theme.list.plainBackgroundColor.cgColor)
                    context.fillEllipse(in: CGRect(origin: CGPoint(x: 12.0, y: 12.0), size: backspaceButtonSize))
                    
                    context.setShadow(offset: CGSize(), blur: 0.0, color: nil)
                    if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/dlk2wygdvpxq5x4p2ls5c2tstl3giokx"), color: component.theme.chat.inputMediaPanel.panelIconColor) {
                        let imageSize = image.size
                        context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: 12.0 + floor((backspaceButtonSize.width - imageSize.width) * 0.5) - 1.0, y: 12.0 + floor((backspaceButtonSize.height - imageSize.height) * 0.5)), size: imageSize))
                    }
                })
            }
            self.backspaceBackgroundView.frame = CGRect(origin: CGPoint(), size: backspaceButtonSize).insetBy(dx: -12.0, dy: -12.0)
            // The right inset is its own (iPhone Duo: the side strip, with a corner block at its end, may be on the right).
            let backspaceButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - component.rightSideInset - backspaceButtonInset.right - backspaceButtonSize.width, y: resolvedHeight - component.bottomInset - backspaceButtonInset.bottom), size: backspaceButtonSize)
            
            if let backspaceButtonView = self.backspaceButton.view {
                if backspaceButtonView.superview == nil {
                    backspaceButtonView.addSubview(self.backspaceBackgroundView)
                    self.addSubview(backspaceButtonView)
                }
                transition.setPosition(view: backspaceButtonView, position: backspaceButtonFrame.center)
                transition.setBounds(view: backspaceButtonView, bounds: CGRect(origin: CGPoint(), size: backspaceButtonFrame.size))
                
                if component.backspace != nil {
                    transition.setAlpha(view: backspaceButtonView, alpha: 1.0)
                    transition.setScale(view: backspaceButtonView, scale: 1.0)
                } else {
                    transition.setAlpha(view: backspaceButtonView, alpha: 0.0)
                    transition.setScale(view: backspaceButtonView, scale: 0.001)
                }
            }
            
            self.keyboardView.parentState = state
            let keyboardSize = self.keyboardView.update(
                transition: transition.withUserData(Sopurodul.Benofi(isDisabled: true)),
                component: Komitema(Mimoroga(
                    theme: component.theme,
                    strings: component.strings,
                    isContentInFocus: true,
                    containerInsets: UIEdgeInsets(top: topPanelHeight - 34.0, left: component.sideInset, bottom: component.bottomInset + 16.0, right: component.rightSideInset),
                    topPanelInsets: UIEdgeInsets(top: 0.0, left: 4.0, bottom: 0.0, right: 4.0),
                    emojiContent: component.emojiContent?.withCustomTintColor(component.theme.list.itemPrimaryTextColor),
                    stickerContent: component.stickerContent?.withCustomTintColor(component.theme.list.itemPrimaryTextColor),
                    maskContent: nil,
                    gifContent: nil,
                    hasRecentGifs: false,
                    availableGifSearchEmojies: [],
                    defaultToEmojiTab: true,
                    externalTopPanelContainer: self.panelHostView,
                    externalBottomPanelContainer: nil,
                    externalTintMaskContainer: nil,
                    displayTopPanelBackground: .blur,
                    topPanelExtensionUpdated: { _, _ in },
                    topPanelScrollingOffset: { _, _ in },
                    hideInputUpdated: { _, _, _ in },
                    hideTopPanelUpdated: { [weak self] hideTopPanel, transition in
                        guard let self else {
                            return
                        }
                        if self.isSearchActive != hideTopPanel {
                            self.isSearchActive = hideTopPanel
                            self.state?.updated(transition: transition)
                        }
                    },
                    switchToTextInput: {},
                    switchToGifSubject: { _ in },
                    reorderItems: { _, _ in },
                    makeSearchContainerNode: { _ in return nil },
                    contentIdUpdated: { _ in },
                    deviceMetrics: component.deviceMetrics,
                    hiddenInputHeight: 0.0,
                    inputHeight: 0.0,
                    displayBottomPanel: false,
                    isExpanded: true,
                    clipContentToTopPanel: false,
                    useExternalSearchContainer: false,
                    customTintColor: component.backgroundIconColor
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: resolvedHeight)
            )
            if let keyboardComponentView = self.keyboardView.view {
                if keyboardComponentView.superview == nil {
                    self.keyboardClippingView.addSubview(keyboardComponentView)
                }
                
                if panelBackgroundColor.alpha < 0.01 {
                    self.keyboardClippingView.clipsToBounds = true
                } else {
                    self.keyboardClippingView.clipsToBounds = false
                }
                
                transition.setFrame(view: self.keyboardClippingView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight), size: CGSize(width: availableSize.width, height: resolvedHeight - topPanelHeight)))
                
                transition.setFrame(view: keyboardComponentView, frame: CGRect(origin: CGPoint(x: 0.0, y: -topPanelHeight), size: keyboardSize))
                transition.setFrame(view: self.panelHostView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight - 34.0), size: CGSize(width: keyboardSize.width, height: 0.0)))
                
                transition.setFrame(view: self.panelBackgroundView, frame: CGRect(origin: CGPoint(), size: CGSize(width: keyboardSize.width, height: topPanelHeight)))
                self.panelBackgroundView.update(size: self.panelBackgroundView.bounds.size, transition: transition.containedViewLayoutTransition)
                
                transition.setFrame(view: self.panelSeparatorView, frame: CGRect(origin: CGPoint(x: 0.0, y: topPanelHeight), size: CGSize(width: keyboardSize.width, height: UIScreenPixel)))
                transition.setAlpha(view: self.panelSeparatorView, alpha: 1.0)
            }
            
            return CGSize(width: availableSize.width, height: resolvedHeight)
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
