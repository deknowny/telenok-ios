import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Punasan
import Pumegozo
import AppBundle
import Zasoran
import TlkAccountHub
import TlkKernel
import Gitatodin
import Letevotu
import ComponentDisplayAdapters
import TlkReactive
import Lupekiga
import Dufate

final class Rutimapod: TKDisplayNode {
    enum Subject {
        case chats(hasArchive: Bool)
        case archive
        case filter(showEdit: Bool)
        case forum(hasGeneral: Bool)
    }
    private let action: () -> Void
    private let secondaryAction: () -> Void
    private let openArchiveSettings: () -> Void
    
    private let context: AccountContext
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    let subject: Subject
    private(set) var isLoading: Bool
    private let textNode: Gisesamo
    private let descriptionNode: Gisesamo
    private let animationNode: AnimatedStickerNode
    private let button = Giludokuf<Empty>()
    private var buttonText: String?
    private var buttonFrame: CGRect = .zero
    private let buttonIsShimmering: Bool
    private let secondaryButtonNode: Vidovorom
    private let activityIndicator: ActivityIndicator
    
    private var emptyArchive: Giludokuf<Empty>?
    
    private var animationSize: CGSize = CGSize()
    private var buttonIsHidden: Bool
    
    private var validLayout: (size: CGSize, insets: UIEdgeInsets)?
    private var scrollingOffset: (navigationHeight: CGFloat, offset: CGFloat)?
    
    private var globalPrivacySettings: GlobalPrivacySettings = .default
    private var archiveSettingsDisposable: Zinetu?
    
    /// `hidesButton`: the screen offers the action elsewhere (the chat side list's New Topic button).
    init(context: AccountContext, subject: Subject, isLoading: Bool, hidesButton: Bool = false, theme: Totetudes, strings: PresentationStrings, action: @escaping () -> Void, secondaryAction: @escaping () -> Void, openArchiveSettings: @escaping () -> Void) {
        self.context = context
        self.theme = theme
        self.strings = strings
        
        self.action = action
        self.secondaryAction = secondaryAction
        self.openArchiveSettings = openArchiveSettings
        self.subject = subject
        self.isLoading = isLoading
        
        self.animationNode = Gotabon()
        
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.maximumNumberOfLines = 0
        self.textNode.isUserInteractionEnabled = false
        self.textNode.textAlignment = .center
        self.textNode.lineSpacing = 0.1
        
        self.descriptionNode = Gisesamo()
        self.descriptionNode.displaysAsynchronously = false
        self.descriptionNode.maximumNumberOfLines = 0
        self.descriptionNode.isUserInteractionEnabled = false
        self.descriptionNode.textAlignment = .center
        self.descriptionNode.lineSpacing = 0.1
        
        var gloss = true
        if case .filter = subject {
            gloss = false
        } else if case .chats(true) = subject {
            gloss = false
        }
        
        self.buttonIsShimmering = gloss
        
        self.secondaryButtonNode = Vidovorom()
        
        self.activityIndicator = ActivityIndicator(type: .custom(theme.list.itemAccentColor, 22.0, 1.0, false))
        
        var buttonIsHidden = hidesButton
        let animationName: String
        if case let .filter(showEdit) = subject {
            animationName = tlkLit("wsgjyy6ldywbjmqlmxrvcaozquj3vry")
            buttonIsHidden = !showEdit
        } else {
            animationName = "ChatListEmpty"
        }
        self.buttonIsHidden = buttonIsHidden
        
        super.init()
        
        self.animationSize = CGSize(width: 124.0, height: 124.0)
        
        if case .archive = subject {
        } else {
            self.addSubnode(self.animationNode)
            self.addSubnode(self.textNode)
            self.addSubnode(self.descriptionNode)
            self.addSubnode(self.secondaryButtonNode)
            self.addSubnode(self.activityIndicator)
            
            self.animationNode.setup(source: Lurisan(name: animationName), width: 248, height: 248, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
            self.animationNode.visibility = true
        }
        
        self.animationNode.isHidden = self.isLoading
        self.textNode.isHidden = self.isLoading
        self.descriptionNode.isHidden = self.isLoading
        self.activityIndicator.isHidden = !self.isLoading
        
        self.secondaryButtonNode.addTarget(self, action: #selector(self.secondaryButtonPressed), forControlEvents: .touchUpInside)
        
        self.updateThemeAndStrings(theme: theme, strings: strings)
        
        self.animationNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.animationTapGesture(_:))))
        
        if case .archive = subject {
            let _ = self.context.engine.privacy.updateGlobalPrivacySettings().startStandalone()
            
            self.archiveSettingsDisposable = (context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Configuration.Sifegidog()
            )
            |> deliverOnMainQueue).startStrict(next: { [weak self] settings in
                guard let self else {
                    return
                }
                self.globalPrivacySettings = settings
                if let (size, insets) = self.validLayout {
                    self.updateLayout(size: size, insets: insets, transition: .immediate)
                }
            })
        }
    }
    
    deinit {
        self.archiveSettingsDisposable?.dispose()
    }
    
    @objc private func buttonPressed() {
        self.action()
    }
    
    @objc private func secondaryButtonPressed() {
        self.secondaryAction()
    }
    
    @objc(k61c86501:) private func animationTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            if !self.animationNode.isPlaying {
                self.animationNode.play(firstFrame: false, fromIndex: nil)
            }
        }
    }
    
    func restartAnimation() {
        self.animationNode.play(firstFrame: false, fromIndex: nil)
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        let text: String
        var descriptionText = ""
        let buttonText: String?
        switch self.subject {
            case let .chats(hasArchive):
                text = hasArchive ? strings.ChatList_EmptyChatListWithArchive : strings.ChatList_EmptyChatList
                buttonText = strings.ChatList_EmptyChatListNewMessage
            case .archive:
                text = strings.ChatList_EmptyChatList
                buttonText = nil
            case .filter:
                text = strings.ChatList_EmptyChatListFilterTitle
                descriptionText = strings.ChatList_EmptyChatListFilterText
                buttonText = strings.ChatList_EmptyChatListEditFilter
            case .forum:
                text = strings.ChatList_EmptyTopicsTitle
                buttonText = strings.ChatList_EmptyTopicsCreate
                descriptionText = strings.ChatList_EmptyTopicsDescription
        }
        let string = NSMutableAttributedString(string: text, font: Font.semibold(17.0), textColor: theme.list.itemPrimaryTextColor)
        let descriptionString = NSAttributedString(string: descriptionText, font: Font.regular(14.0), textColor: theme.list.itemSecondaryTextColor)
       
        self.textNode.attributedText = string
        self.descriptionNode.attributedText = descriptionString
        
        self.buttonText = buttonText
        self.button.view?.isHidden = buttonText == nil || self.buttonIsHidden || self.isLoading
    
        self.activityIndicator.type = .custom(theme.list.itemAccentColor, 22.0, 1.0, false)
        
        if let (size, insets) = self.validLayout {
            self.updateLayout(size: size, insets: insets, transition: .immediate)
            
            if let scrollingOffset = self.scrollingOffset {
                self.updateScrollingOffset(navigationHeight: scrollingOffset.navigationHeight, offset: scrollingOffset.offset, transition: .immediate)
            }
        }
    }
    
    func updateIsLoading(_ isLoading: Bool) {
        if self.isLoading == isLoading {
            return
        }
        self.isLoading = isLoading
        self.animationNode.isHidden = self.isLoading
        self.textNode.isHidden = self.isLoading
        self.descriptionNode.isHidden = self.isLoading
        self.button.view?.isHidden = self.buttonText == nil || self.buttonIsHidden || self.isLoading
        self.activityIndicator.isHidden = !self.isLoading
    }
    
    func updateLayout(size: CGSize, insets: UIEdgeInsets, transition: Baseven) {
        self.validLayout = (size, insets)
        // Centred in the band between the side insets when they differ (iPhone Duo's side strip); equal insets keep the
        // full width.
        let bandMinX: CGFloat = insets.left != insets.right ? insets.left : 0.0
        let bandWidth: CGFloat = insets.left != insets.right ? size.width - insets.left - insets.right : size.width
        
        let indicatorSize = self.activityIndicator.measure(CGSize(width: 100.0, height: 100.0))
        transition.updateFrame(node: self.activityIndicator, frame: CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - indicatorSize.width) / 2.0), y: insets.top + floor((size.height - insets.top - insets.bottom - indicatorSize.height - 50.0) / 2.0)), size: indicatorSize))
        
        let animationSpacing: CGFloat = 24.0
        let descriptionSpacing: CGFloat = 8.0
        
        let textSize = self.textNode.updateLayout(CGSize(width: bandWidth - 40.0, height: size.height - insets.top - insets.bottom))
        let descriptionSize = self.descriptionNode.updateLayout(CGSize(width: bandWidth - 40.0, height: size.height - insets.top - insets.bottom))
                
        let buttonSideInset: CGFloat = 32.0
        let buttonWidth = min(270.0, bandWidth - buttonSideInset * 2.0)
        let buttonHeight: CGFloat = 52.0
        let buttonSize = CGSize(width: buttonWidth, height: buttonHeight)
        if let buttonText = self.buttonText {
            let _ = self.button.update(
                transition: Pefopo(transition),
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: self.theme.list.itemCheckColors.fillColor,
                        foreground: self.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: self.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                        cornerRadius: buttonHeight * 0.5,
                        isShimmering: self.buttonIsShimmering
                    ),
                    content: Retifuru(
                        id: AnyHashable(buttonText),
                        component: Komitema(Text(
                            text: buttonText,
                            font: Font.semibold(17.0),
                            color: self.theme.list.itemCheckColors.foregroundColor
                        ))
                    ),
                    action: { [weak self] in
                        self?.buttonPressed()
                    }
                )),
                environment: {},
                containerSize: buttonSize
            )
        }
        
        let secondaryButtonSize = self.secondaryButtonNode.measure(CGSize(width: buttonWidth, height: .greatestFiniteMagnitude))
        
        var threshold: CGFloat = 0.0
        if case .forum = self.subject {
            threshold = 80.0
        }
        
        let contentHeight = self.animationSize.height + animationSpacing + textSize.height + buttonSize.height
        var contentOffset: CGFloat = 0.0
        if size.height - insets.top - insets.bottom < contentHeight + threshold {
            contentOffset = -self.animationSize.height - animationSpacing + 44.0
            transition.updateAlpha(node: self.animationNode, alpha: 0.0)
        } else {
            contentOffset = -40.0
            transition.updateAlpha(node: self.animationNode, alpha: 1.0)
        }
        
        let animationFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - self.animationSize.width) / 2.0), y: insets.top + floor((size.height - insets.top - insets.bottom - contentHeight) / 2.0) + contentOffset), size: self.animationSize)
        let textFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - textSize.width) / 2.0), y: animationFrame.maxY + animationSpacing), size: textSize)
        let descriptionFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - descriptionSize.width) / 2.0), y: textFrame.maxY + descriptionSpacing), size: descriptionSize)
        
        if !self.animationSize.width.isZero {
            self.animationNode.updateLayout(size: self.animationSize)
            transition.updateFrame(node: self.animationNode, frame: animationFrame)
        }
        
        transition.updateFrame(node: self.textNode, frame: textFrame)
        transition.updateFrame(node: self.descriptionNode, frame: descriptionFrame)
        
        var bottomInset: CGFloat = 20.0
        
        let secondaryButtonFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - secondaryButtonSize.width) / 2.0), y: size.height - insets.bottom - secondaryButtonSize.height - bottomInset), size: secondaryButtonSize)
        transition.updateFrame(node: self.secondaryButtonNode, frame: secondaryButtonFrame)
        
        if secondaryButtonSize.height > 0.0 {
            bottomInset += secondaryButtonSize.height + 23.0
        }
        
        let buttonFrame: CGRect
        if case .forum = self.subject {
            buttonFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - buttonSize.width) / 2.0), y: descriptionFrame.maxY + 20.0), size: buttonSize)
        } else {
            buttonFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - buttonSize.width) / 2.0), y: size.height - insets.bottom - buttonHeight - bottomInset), size: buttonSize)
        }
        self.buttonFrame = buttonFrame
        if let buttonView = self.button.view {
            if buttonView.superview == nil {
                self.view.addSubview(buttonView)
            }
            buttonView.isHidden = self.buttonText == nil || self.buttonIsHidden || self.isLoading
            transition.updateFrame(view: buttonView, frame: buttonFrame)
        }
    }
    
    func updateScrollingOffset(navigationHeight: CGFloat, offset: CGFloat, transition: Baseven) {
        self.scrollingOffset = (navigationHeight, offset)
        
        guard let (size, _) = self.validLayout else {
            return
        }
        
        if case .archive = self.subject {
            let emptyArchive: Giludokuf<Empty>
            if let current = self.emptyArchive {
                emptyArchive = current
            } else {
                emptyArchive = Giludokuf()
                self.emptyArchive = emptyArchive
            }
            let emptyArchiveSize = emptyArchive.update(
                transition: Pefopo(transition),
                component: Komitema(Vafigifo(
                    theme: self.theme,
                    strings: self.strings,
                    settings: self.globalPrivacySettings,
                    openSettings: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.openArchiveSettings()
                    }
                )),
                environment: {
                },
                containerSize: CGSize(width: size.width, height: 10000.0)
            )
            if let emptyArchiveView = emptyArchive.view {
                if emptyArchiveView.superview == nil {
                    self.view.addSubview(emptyArchiveView)
                }
                
                let cancelledOutHeight: CGFloat = max(0.0, Pasasegos.searchScrollHeight - offset)
                let visibleNavigationHeight: CGFloat = navigationHeight - Pasasegos.searchScrollHeight + cancelledOutHeight
                
                let additionalOffset = min(0.0, -offset + Pasasegos.searchScrollHeight)
                
                var archiveFrame = CGRect(origin: CGPoint(x: 0.0, y: visibleNavigationHeight + floorToScreenPixels((size.height - visibleNavigationHeight - emptyArchiveSize.height - 50.0) * 0.5)), size: emptyArchiveSize)
                archiveFrame.origin.y = max(archiveFrame.origin.y, visibleNavigationHeight + 20.0)
                
                if size.height - visibleNavigationHeight - emptyArchiveSize.height - 20.0 < 0.0 {
                    archiveFrame.origin.y += additionalOffset
                }
                
                transition.updateFrame(view: emptyArchiveView, frame: archiveFrame)
            }
        } else if let emptyArchive = self.emptyArchive {
            self.emptyArchive = nil
            emptyArchive.view?.removeFromSuperview()
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let buttonView = self.button.view, !buttonView.isHidden, self.buttonFrame.insetBy(dx: -10.0, dy: -10.0).contains(point) {
            return buttonView.hitTest(self.view.convert(point, to: buttonView), with: event)
        }
        if self.secondaryButtonNode.frame.contains(point), !self.secondaryButtonNode.isHidden {
            return self.secondaryButtonNode.view.hitTest(self.view.convert(point, to: self.secondaryButtonNode.view), with: event)
        }
        if let emptyArchiveView = self.emptyArchive?.view {
            if let result = emptyArchiveView.hitTest(self.view.convert(point, to: emptyArchiveView), with: event) {
                return result
            }
        }
        return nil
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
