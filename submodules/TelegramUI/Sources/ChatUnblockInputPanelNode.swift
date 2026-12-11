import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import Nemobig
import Pivakod
import Ruronas
import Gitatodin
import ComponentDisplayAdapters
import Derukup

final class Gorinoda: ChatInputPanelNode {
    private let backgroundView: Nemelosu
    private let title = Giludokuf<Empty>()
    private let button: Gumival
    
    private var statusDisposable: Zinetu?
    
    private var presentationInterfaceState: ChatPresentationInterfaceState?
    
    override var interfaceInteraction: Sagizenu? {
        didSet {
            if self.statusDisposable == nil {
                if let startingBot = self.interfaceInteraction?.statuses?.unblockingPeer {
                    self.statusDisposable = (startingBot |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                        if let strongSelf = self {
                            strongSelf.title.view?.alpha = value ? 0.7 : 1.0
                        }
                    })
                }
            }
        }
    }
    
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        self.backgroundView = Nemelosu()
        self.backgroundView.isUserInteractionEnabled = false
        
        self.button = Gumival()
        
        super.init()
        
        self.view.addSubview(self.button)
        self.view.addSubview(self.backgroundView)
        
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: [.touchUpInside])
        
        self.button.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.backgroundView.contentView.alpha = 0.6
            } else {
                self.backgroundView.contentView.alpha = 1.0
                self.backgroundView.contentView.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
            }
        }
    }
    
    deinit {
        self.statusDisposable?.dispose()
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        if self.theme !== theme || self.strings !== strings {
            self.theme = theme
            self.strings = strings
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.bounds.contains(point) {
            return self.button
        } else {
            return nil
        }
    }
    
    @objc func buttonPressed() {
        self.interfaceInteraction?.unblockPeer()
    }
    
    override func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, additionalSideInsets: UIEdgeInsets, maxHeight: CGFloat, maxOverlayHeight: CGFloat, isSecondary: Bool, transition: Baseven, interfaceState: ChatPresentationInterfaceState, metrics: Rutavafub, deviceMetrics: Kulebur, isMediaInputExpanded: Bool) -> CGFloat {
        if self.presentationInterfaceState != interfaceState {
            self.presentationInterfaceState = interfaceState
        }
        
        let string: String
        if let user = interfaceState.renderedPeer?.peer as? Veponis, user.botInfo != nil {
            string = strings.Bot_Unblock
        } else {
            string = strings.Conversation_Unblock
        }
        
        let titleSize = self.title.update(
            transition: .immediate,
            component: Komitema(MultilineTextComponent(
                text: .plain(NSAttributedString(string: string, font: Font.regular(17.0), textColor: theme.chat.inputPanel.panelControlColor))
            )),
            environment: {},
            containerSize: CGSize(width: width - leftInset - rightInset, height: 100.0)
        )
        
        let panelHeight = defaultHeight(metrics: metrics)
        
        let buttonSize = CGSize(width: titleSize.width + 16.0 * 2.0, height: 40.0)
        let buttonFrame = CGRect(origin: CGPoint(x: floor((width - buttonSize.width) / 2.0), y: floor((panelHeight - buttonSize.height) * 0.5)), size: buttonSize)
        transition.updateFrame(view: self.button, frame: buttonFrame)
        transition.updateFrame(view: self.backgroundView, frame: buttonFrame)
        self.backgroundView.update(size: buttonFrame.size, cornerRadius: buttonFrame.height * 0.5, isDark: interfaceState.theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: Pefopo(transition))
        
        let titleFrame = CGRect(origin: CGPoint(x: floor((buttonFrame.width - titleSize.width) * 0.5), y: floor((buttonFrame.height - titleSize.height) * 0.5)), size: titleSize)
        if let titleView = self.title.view {
            if titleView.superview == nil {
                self.backgroundView.contentView.addSubview(titleView)
            }
            titleView.frame = titleFrame
        }
        
        return panelHeight
    }
    
    override func minimalHeight(interfaceState: ChatPresentationInterfaceState, metrics: Rutavafub) -> CGFloat {
        return defaultHeight(metrics: metrics)
    }
}
