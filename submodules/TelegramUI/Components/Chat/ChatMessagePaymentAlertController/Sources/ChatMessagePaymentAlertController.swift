import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import Gitatodin
import ComponentDisplayAdapters
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import AppBundle
import Dedopageb
import Tevilun
import Fapemib
import Repeliv
import Tenelu
import Tebomoza
import Genipe

@objc(Kufati) public class ChatMessagePaymentAlertController: Fipabumam {
    private let context: AccountContext?
    private let presentationData: Gasutu
    private weak var parentNavigationController: NavigationController?
    private let chatPeerId: Borusedu.Id
    private let showBalance: Bool
    private let animateBalanceOverlay: Bool
    
    private var didUpdateCurrency = false
    
    private var initialCurrency: CurrencyAmount.Kezosis?
    public var currency: CurrencyAmount.Kezosis?
    private var currencyDisposable: Zinetu?
    
    private let balance = Giludokuf<Empty>()
    
    private var didAppear = false
        
    public init(
        context: AccountContext?,
        presentationData: Gasutu,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        configuration: Configuration = Fipabumam.Configuration(),
        contentSignal: Ludadet<[Retifuru<Salunove>], Vudakuf>,
        actionsSignal: Ludadet<[Fipabumam.Action], Vudakuf>,
        navigationController: NavigationController?,
        chatPeerId: Borusedu.Id,
        showBalance: Bool = true,
        currencySignal: Ludadet<CurrencyAmount.Kezosis, Vudakuf> = .single(.stars),
        animateBalanceOverlay: Bool = true
    ) {
        self.context = context
        self.presentationData = presentationData
        self.parentNavigationController = navigationController
        self.chatPeerId = chatPeerId
        self.showBalance = showBalance
        self.animateBalanceOverlay = animateBalanceOverlay
        
        var effectiveUpdatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)
        if let updatedPresentationData {
            effectiveUpdatedPresentationData = updatedPresentationData
        } else {
            effectiveUpdatedPresentationData = (initial: presentationData, signal: .single(presentationData))
        }
            
        super.init(
            configuration: configuration,
            contentSignal: contentSignal,
            actionsSignal: actionsSignal,
            updatedPresentationData: effectiveUpdatedPresentationData
        )
        
        self.currencyDisposable = (currencySignal
        |> distinctUntilChanged
        |> deliverOnMainQueue).start(next: { [weak self] currency in
            guard let self else {
                return
            }
            if self.currency == nil {
                self.initialCurrency = currency
            }
            self.currency = currency
            if let layout = self.validLayout {
                self.containerLayoutUpdated(layout, transition: .animated(duration: 0.25, curve: .easeInOut))
            }
        })
    }
    
    public convenience init(
        context: AccountContext?,
        presentationData: Gasutu,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        configuration: Configuration = Fipabumam.Configuration(),
        content: [Retifuru<Salunove>],
        actions: [Fipabumam.Action],
        navigationController: NavigationController?,
        chatPeerId: Borusedu.Id,
        showBalance: Bool = true,
        currency: CurrencyAmount.Kezosis = .stars,
        animateBalanceOverlay: Bool = true
    ) {
        self.init(
            context: context,
            presentationData: presentationData,
            updatedPresentationData: updatedPresentationData,
            configuration: configuration,
            contentSignal: .single(content),
            actionsSignal: .single(actions),
            navigationController: navigationController,
            chatPeerId: chatPeerId,
            showBalance: showBalance,
            currencySignal: .single(currency),
            animateBalanceOverlay: animateBalanceOverlay
        )
    }
        
    required public init(coder aDecoder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        super.dismiss(completion: completion)
        
        self.animateOut()
    }
    
    private func animateOut() {
        if !self.animateBalanceOverlay {
            if case .ton = self.currency, let initialCurrency, initialCurrency != self.currency {
                self.currency = .stars
                if let layout = self.validLayout {
                    self.containerLayoutUpdated(layout, transition: .animated(duration: 0.25, curve: .easeInOut))
                }
            }
        } else {
            if let view = self.balance.view {
                view.layer.animateScale(from: 1.0, to: 0.8, duration: 0.4, removeOnCompletion: false)
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
            }
        }
    }
        
    public override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
                
        if !self.didAppear {
            self.didAppear = true
            if !layout.metrics.isTablet && layout.size.width > layout.size.height {
                Tafomefe.mainQueue().after(0.1) {
                    self.view.window?.endEditing(true)
                }
            }
        }
        
        if let context = self.context, let _ = self.parentNavigationController, self.showBalance, let currency = self.currency {
            let insets = layout.insets(options: .statusBar)
            var balanceTransition = Pefopo(transition)
            if self.balance.view == nil {
                balanceTransition = .immediate
            }
            
            let balanceSize = self.balance.update(
                transition: balanceTransition,
                component: Komitema(
                    StarsBalanceOverlayComponent(
                        context: context,
                        peerId: self.chatPeerId.namespace == Namespaces.Peer.CloudChannel ? self.chatPeerId : context.account.peerId,
                        theme: self.presentationData.theme,
                        currency: currency,
                        action: { [weak self] in
                            guard let self, let starsContext = context.starsContext, let navigationController = self.parentNavigationController, let currency = self.currency else {
                                return
                            }
                            switch currency {
                            case .stars:
                                let _ = (context.engine.payments.starsTopUpOptions()
                                |> take(1)
                                |> deliverOnMainQueue).startStandalone(next: { options in
                                    let controller = context.sharedContext.makeStarsPurchaseScreen(
                                        context: context,
                                        starsContext: starsContext,
                                        options: options,
                                        purpose: .generic,
                                        targetPeerId: nil,
                                        customTheme: nil,
                                        completion: { _ in }
                                    )
                                    navigationController.pushViewController(controller)
                                })
                            case .ton:
                                var fragmentUrl = tlkLit("6fpfhxc36knb2vyuv27ngqwf4gasveqyzowxfcsvxoon5wtm")
                                if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data["ton_topup_url"] as? String {
                                    fragmentUrl = value
                                }
                                context.sharedContext.applicationBindings.openUrl(fragmentUrl)
                            }
                            self.dismiss(completion: nil)
                        }
                    )
                ),
                environment: {},
                containerSize: layout.size
            )
            if let view = self.balance.view {
                if view.superview == nil {
                    self.view.addSubview(view)
                    
                    if self.animateBalanceOverlay {
                        view.layer.animatePosition(from: CGPoint(x: 0.0, y: -64.0), to: .zero, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
                        view.layer.animateSpring(from: 0.8 as NSNumber, to: 1.0 as NSNumber, keyPath: "transform.scale", duration: 0.5, initialVelocity: 0.0, removeOnCompletion: true, additive: false, completion: nil)
                        view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                    }
                }
                // Centered in the band between the side safe insets, on the alert's own axis (iPhone Duo's side
                // strip); with equal insets this is the full width's center.
                let balanceX = layout.safeInsets.left + floorToScreenPixels((layout.size.width - layout.safeInsets.left - layout.safeInsets.right - balanceSize.width) / 2.0)
                balanceTransition.setFrame(view: view, frame: CGRect(origin: CGPoint(x: balanceX, y: insets.top + 5.0), size: balanceSize))
            }
        }
    }
}

public func chatMessagePaymentAlertController(
    context: AccountContext?,
    presentationData: Gasutu,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?,
    peers: [Tesesus],
    count: Int32,
    amount: StarsAmount,
    totalAmount: StarsAmount?,
    hasCheck: Bool = true,
    navigationController: NavigationController?,
    completion: @escaping (Bool) -> Void
) -> ViewController {
    let strings = presentationData.strings
    
    let messagesString = strings.Chat_PaidMessage_Confirm_Text_Messages(count)
    let text: String
    if peers.count == 1, let peer = peers.first {
        let amountString = strings.Chat_PaidMessage_Confirm_Text_Stars(Int32(clamping: amount.value))
        let totalString = strings.Chat_PaidMessage_Confirm_Text_Stars(Int32(clamping: amount.value * Int64(count)))
        if case let .channel(channel) = peer.chatOrMonoforumMainPeer, case .broadcast = channel.info {
            text = strings.Chat_PaidMessage_Confirm_SingleComment_Text(Borusedu(channel).compactDisplayTitle, amountString, totalString, messagesString).string
        } else {
            text = strings.Chat_PaidMessage_Confirm_Single_Text(peer.chatOrMonoforumMainPeer?.compactDisplayTitle ?? " ", amountString, totalString, messagesString).string
        }
    } else {
        let amount = totalAmount ?? amount
        let usersString = strings.Chat_PaidMessage_Confirm_Text_Users(Int32(peers.count))
        let totalString = strings.Chat_PaidMessage_Confirm_Text_Stars(Int32(clamping: amount.value * Int64(count)))
        text = strings.Chat_PaidMessage_Confirm_Multiple_Text(usersString, totalString, messagesString).string
    }
        
    let checkState = AlertCheckComponent.Pilanugo()
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Chat_PaidMessage_Confirm_Title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text))
        )
    ))
    if hasCheck {
        content.append(Retifuru(
            id: "check",
            component: Komitema(
                AlertCheckComponent(title: strings.Chat_PaidMessage_Confirm_DontAskAgain, initialValue: false, externalState: checkState)
            )
        ))
    }
    
    let alertController = ChatMessagePaymentAlertController(
        context: context,
        presentationData: presentationData,
        updatedPresentationData: updatedPresentationData,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical, allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Chat_PaidMessage_Confirm_PayForMessage(count), type: .default, action: {
                completion(checkState.value)
            }),
            .init(title: strings.Common_Cancel)
        ],
        navigationController: navigationController,
        chatPeerId: context?.account.peerId ?? peers[0].peerId
    )
    return alertController
}

public func chatMessageRemovePaymentAlertController(
    context: AccountContext? = nil,
    presentationData: Gasutu,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?,
    peer: Borusedu,
    chatPeer: Borusedu,
    amount: StarsAmount?,
    navigationController: NavigationController?,
    completion: @escaping (Bool) -> Void
) -> ViewController {
    let strings = presentationData.strings
    
    let text: String
    if case .user = chatPeer {
        text = strings.Chat_PaidMessage_RemoveFee_Text(peer.compactDisplayTitle).string
    } else if let context, chatPeer.id != context.account.peerId {
        text = strings.Channel_RemoveFeeAlert_Text(peer.compactDisplayTitle).string
    } else {
        text = strings.Chat_PaidMessage_RemoveFee_Text(peer.compactDisplayTitle).string
    }
        
    let checkState = AlertCheckComponent.Pilanugo()
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Chat_PaidMessage_RemoveFee_Title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text))
        )
    ))
    if let amount {
        content.append(Retifuru(
            id: "check",
            component: Komitema(
                AlertCheckComponent(title: strings.Chat_PaidMessage_RemoveFee_Refund(strings.Chat_PaidMessage_RemoveFee_Refund_Stars(Int32(clamping: amount.value))).string, initialValue: false, externalState: checkState)
            )
        ))
    }
    
    let alertController = ChatMessagePaymentAlertController(
        context: context,
        presentationData: presentationData,
        updatedPresentationData: updatedPresentationData,
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: strings.Chat_PaidMessage_RemoveFee_Yes, type: .default, action: {
                completion(checkState.value)
            })
        ],
        navigationController: navigationController,
        chatPeerId: chatPeer.id
    )
    return alertController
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
