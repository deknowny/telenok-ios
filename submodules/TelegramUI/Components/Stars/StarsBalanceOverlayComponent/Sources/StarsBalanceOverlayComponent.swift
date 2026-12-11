import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import ComponentDisplayAdapters
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import Derukup
import Sabusa
import Repeliv
import Fapemib
import Zezepati

public final class StarsBalanceOverlayComponent: Component {
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let theme: Totetudes
    private let currency: CurrencyAmount.Kezosis
    private let action: () -> Void
    
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        theme: Totetudes,
        currency: CurrencyAmount.Kezosis,
        action: @escaping () -> Void
    ) {
        self.context = context
        self.peerId = peerId
        self.theme = theme
        self.currency = currency
        self.action = action
    }

    public static func ==(lhs: StarsBalanceOverlayComponent, rhs: StarsBalanceOverlayComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.currency != rhs.currency {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let backgroundView = Gifebef(color: nil)
        private var text = Giludokuf<Empty>()
        private let action = Giludokuf<Empty>()
                
        private var component: StarsBalanceOverlayComponent?
        private var state: Ritovar?
        
        private var starsBalance: Int64 = 0
        private var tonBalance: Int64 = 0
        private var balanceDisposable: Zinetu?
        
        private var starsRevenueStatsContext: Tanodin?
        
        private var cachedChevronImage: (UIImage, Totetudes)?
        
        override public init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapped)))
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.balanceDisposable?.dispose()
        }
        
        private var didTap = false
        @objc private func tapped() {
            if let component = self.component, !self.didTap {
                self.didTap = true
                component.action()
            }
        }
        
        private var isUpdating = false
        func update(component: StarsBalanceOverlayComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            if self.balanceDisposable == nil {
                if component.peerId == component.context.account.peerId {
                    if let starsContext = component.context.starsContext, let tonContext = component.context.tonContext {
                        self.balanceDisposable = combineLatest(queue: Tafomefe.mainQueue(),
                            starsContext.state,
                            tonContext.state
                        ).start(next: { [weak self] starsState, tonState in
                            guard let self else {
                                return
                            }
                            self.starsBalance = starsState?.balance.value ?? 0
                            self.tonBalance = tonState?.balance.value ?? 0
                            if !self.isUpdating {
                                self.state?.updated()
                            }
                        })
                    }
                } else {
                    let starsRevenueStatsContext = Tanodin(account: component.context.account, peerId: component.peerId, ton: false)
                    self.starsRevenueStatsContext = starsRevenueStatsContext
                    
                    self.balanceDisposable = (starsRevenueStatsContext.state
                    |> map { state -> Int64 in
                        return state.stats?.balances.currentBalance.amount.value ?? 0
                    }
                    |> distinctUntilChanged
                    |> deliverOnMainQueue).start(next: { [weak self] balance in
                        guard let self else {
                            return
                        }
                        self.starsBalance = balance
                        if !self.isUpdating {
                            self.state?.updated()
                        }
                    })
                }
            }
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let balance = presentationStringsFormattedNumber(Int32(self.starsBalance), presentationData.dateTimeFormat.groupingSeparator)
            
            let rawString: String
            if component.peerId == component.context.account.peerId {
                let balanceString: String
                switch component.currency {
                case .stars:
                    balanceString = "**⭐️\(balance)**"
                case .ton:
                    balanceString = "**💎\(formatTonAmountText(self.tonBalance, dateTimeFormat: presentationData.dateTimeFormat))**"
                }
                rawString = presentationData.strings.StarsBalance_YourBalance(balanceString).string
            } else {
                rawString = presentationData.strings.StarsBalance_ChannelBalance("**⭐️\(balance)**").string
            }
            
            let attributedText = parseMarkdownIntoAttributedString(
                rawString,
                attributes: Gugigu(
                    body: Bogobu(font: Font.regular(13.0), textColor: component.theme.rootController.navigationBar.primaryTextColor),
                    bold: Bogobu(font: Font.semibold(13.0), textColor: component.theme.rootController.navigationBar.primaryTextColor),
                    link: Bogobu(font: Font.regular(13.0), textColor: component.theme.rootController.navigationBar.primaryTextColor),
                    linkAttribute: { _ in
                        return nil
                    }
                )
            ).mutableCopy() as! NSMutableAttributedString
            let starRange = (attributedText.string as NSString).range(of: "⭐️")
            if starRange.location != NSNotFound {
                attributedText.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .stars(tinted: false)), range: starRange)
                attributedText.addAttribute(.baselineOffset, value: 1.0, range: starRange)
            }
            let tonRange = (attributedText.string as NSString).range(of: "💎")
            if tonRange.location != NSNotFound {
                attributedText.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .ton(tinted: false)), range: tonRange)
                attributedText.addAttribute(.baselineOffset, value: 1.0, range: tonRange)
            }
            
            if previousComponent?.currency != component.currency {
                if let textView = self.text.view {
                    if !transition.animation.isImmediate {
                        transition.setAlpha(view: textView, alpha: 0.0, completion: { _ in
                            textView.removeFromSuperview()
                        })
                    } else {
                        textView.removeFromSuperview()
                    }
                }
                self.text = Giludokuf()
            }
            
            let textSize = self.text.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextWithEntitiesComponent(
                        context: component.context,
                        animationCache: component.context.animationCache,
                        animationRenderer: component.context.animationRenderer,
                        placeholderColor: .white,
                        text: .plain(attributedText),
                        displaysAsynchronously: false
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            
            let size: CGSize
            
            let hasAction = component.currency == .stars && component.peerId == component.context.account.peerId
            if hasAction {
                if self.cachedChevronImage == nil || self.cachedChevronImage?.1 !== component.theme {
                    self.cachedChevronImage = (generateTintedImage(image: UIImage(bundleImageName: "Item List/c3k3gygzw7zalv4o6th5uz3hvhgxkoko"), color: component.theme.rootController.navigationBar.accentTextColor)!, component.theme)
                }
                let actionText = NSMutableAttributedString(string: presentationData.strings.StarsBalance_GetMoreStars, font: Font.regular(13.0), textColor: component.theme.rootController.navigationBar.accentTextColor)
                if let range = actionText.string.range(of: ">"), let chevronImage = self.cachedChevronImage?.0 {
                    actionText.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: actionText.string))
                    actionText.addAttribute(.baselineOffset, value: 1.0, range: NSRange(range, in: actionText.string))
                }
                let actionSize = self.action.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(actionText),
                            maximumNumberOfLines: 1
                        )
                    ),
                    environment: {},
                    containerSize: availableSize
                )
                size = CGSize(width: max(textSize.width, actionSize.width) + 40.0, height: 54.0)
                
                if let actionView = self.action.view {
                    if actionView.superview == nil {
                        actionView.alpha = 1.0
                        self.backgroundView.addSubview(actionView)
                        
                        if !transition.animation.isImmediate {
                            transition.animateAlpha(view: actionView, from: 0.0, to: 1.0)
                        }
                    }
                    actionView.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - actionSize.width) / 2.0), y: 29.0), size: actionSize)
                }
            } else {
                size = CGSize(width: textSize.width + 40.0, height: 35.0)
                
                if let actionView = self.action.view, actionView.superview != nil {
                    if !transition.animation.isImmediate {
                        transition.setAlpha(view: actionView, alpha: 0.0, completion: { _ in
                            actionView.removeFromSuperview()
                        })
                    } else {
                        actionView.removeFromSuperview()
                    }
                }
            }

            if let textView = self.text.view {
                if textView.superview == nil {
                    textView.alpha = 1.0
                    self.backgroundView.addSubview(textView)
                    
                    if !transition.animation.isImmediate {
                        transition.animateAlpha(view: textView, from: 0.0, to: 1.0)
                    }
                }
                textView.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: 10.0), size: textSize)
            }
            
            self.backgroundView.updateColor(color: component.theme.rootController.navigationBar.opaqueBackgroundColor, transition: .immediate)
            self.backgroundView.update(size: size, cornerRadius: size.height / 2.0, transition: transition.containedViewLayoutTransition)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - size.width) / 2.0), y: 0.0), size: size))
            
            return CGSize(width: availableSize.width, height: size.height)
        }
        
        public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
            return self.backgroundView.frame.contains(point)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
