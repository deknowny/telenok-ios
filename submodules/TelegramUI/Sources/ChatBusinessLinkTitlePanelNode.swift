import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Nemobig
import Gitatodin
import Dedopageb
import Derukup
import Forubifet
import ComponentDisplayAdapters
import TlkAccountHub
import TlkKernel
import TlkReactive
import Vakozipi
import Luribot

private final class Logifani: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let insets: UIEdgeInsets
    let copyAction: () -> Void
    let shareAction: () -> Void

    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        insets: UIEdgeInsets,
        copyAction: @escaping () -> Void,
        shareAction: @escaping () -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.insets = insets
        self.copyAction = copyAction
        self.shareAction = shareAction
    }

    static func ==(lhs: Logifani, rhs: Logifani) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings != rhs.strings {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let copyButton = Giludokuf<Empty>()
        private let shareButton = Giludokuf<Empty>()
        
        private var component: Logifani?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Logifani, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let size = CGSize(width: availableSize.width, height: 40.0)
            
            let copyButtonSize = self.copyButton.update(
                transition: transition,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.strings.GroupInfo_InviteLink_CopyLink, font: Font.regular(17.0), textColor: component.theme.rootController.navigationBar.accentTextColor))
                    )),
                    effectAlignment: .center,
                    minSize: CGSize(width: floor(availableSize.width * 0.5), height: size.height),
                    contentInsets: UIEdgeInsets(),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.copyAction()
                    },
                    animateAlpha: true,
                    animateScale: false,
                    animateContents: false
                )),
                environment: {},
                containerSize: availableSize
            )
            if let copyButtonView = self.copyButton.view {
                if copyButtonView.superview == nil {
                    self.addSubview(copyButtonView)
                }
                transition.setFrame(view: copyButtonView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: copyButtonSize))
            }
            
            let shareButtonSize = self.shareButton.update(
                transition: transition,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.strings.GroupInfo_InviteLink_ShareLink, font: Font.regular(17.0), textColor: component.theme.rootController.navigationBar.accentTextColor))
                    )),
                    effectAlignment: .center,
                    minSize: CGSize(width: floor(availableSize.width * 0.5), height: size.height),
                    contentInsets: UIEdgeInsets(),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.shareAction()
                    },
                    animateAlpha: true,
                    animateScale: false,
                    animateContents: false
                )),
                environment: {},
                containerSize: availableSize
            )
            if let shareButtonView = self.shareButton.view {
                if shareButtonView.superview == nil {
                    self.addSubview(shareButtonView)
                }
                transition.setFrame(view: shareButtonView, frame: CGRect(origin: CGPoint(x: floor(availableSize.width * 0.5), y: 0.0), size: shareButtonSize))
            }
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Minuboriv: Letasafa {
    private let context: AccountContext
    private let separatorNode: TKDisplayNode
    private let content = Giludokuf<Empty>()
    
    private var theme: Totetudes?
    private var link: Zubekino.Link?
    
    init(context: AccountContext) {
        self.context = context
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        super.init()

        self.addSubnode(self.separatorNode)
    }

    private func copyAction() {
        guard let link = self.link, let interfaceInteraction = self.interfaceInteraction else {
            return
        }
        
        UIPasteboard.general.string = link.url
        
        let presentationData = self.context.sharedContext.currentPresentationData.with({ $0 })
        
        let controller = Rutaba(presentationData: presentationData, content: .copy(text: presentationData.strings.GroupInfo_InviteLink_CopyAlert_Success), elevatedLayout: false, position: .top, animateInAsReplacement: false, action: { _ in
            return false
        })
        interfaceInteraction.presentControllerInCurrent(controller, nil)
    }
    
    private func shareAction() {
        guard let link = self.link, let interfaceInteraction = self.interfaceInteraction else {
            return
        }
        
        interfaceInteraction.presentController(self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .url(link.url), showInChat: nil, externalShare: false, immediateExternalShare: false)), nil)
    }
    
    override func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven, interfaceState: ChatPresentationInterfaceState) -> LayoutResult {
        switch interfaceState.subject {
        case let .customChatContents(customChatContents):
            switch customChatContents.kind {
            case .quickReplyMessageInput:
                break
            case let .businessLinkSetup(link):
                self.link = link
            case .hashTagSearch:
                break
            case .welcomeMessages:
                break
            }
        default:
            break
        }
        
        if interfaceState.theme !== self.theme {
            self.theme = interfaceState.theme
            
            self.separatorNode.backgroundColor = interfaceState.theme.rootController.navigationBar.separatorColor
        }

        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: width, height: UIScreenPixel)))

        let contentSize = self.content.update(
            transition: Pefopo(transition),
            component: Komitema(Logifani(
                context: self.context,
                theme: interfaceState.theme,
                strings: interfaceState.strings,
                insets: UIEdgeInsets(top: 0.0, left: leftInset, bottom: 0.0, right: rightInset),
                copyAction: { [weak self] in
                    self?.copyAction()
                },
                shareAction: { [weak self] in
                    self?.shareAction()
                }
            )),
            environment: {},
            containerSize: CGSize(width: width, height: 1000.0)
        )
        if let contentView = self.content.view {
            if contentView.superview == nil {
                self.view.addSubview(contentView)
            }
            transition.updateFrame(view: contentView, frame: CGRect(origin: CGPoint(), size: contentSize))
        }

        return LayoutResult(backgroundHeight: contentSize.height, insetHeight: contentSize.height, hitTestSlop: 0.0)
        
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
