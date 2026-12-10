import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Refazatos
import TlkLook
import AppBundle
import TlkAccountHub
import Fuporezor
import TKRender
import Vivuzo
import ComponentDisplayAdapters
import TlkKernel
import Nemobig

final class Nukonog: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let stickerFile: Zozomeki?
    let title: String
    let text: String
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        stickerFile: Zozomeki?,
        title: String,
        text: String
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.stickerFile = stickerFile
        self.title = title
        self.text = text
    }

    static func ==(lhs: Nukonog, rhs: Nukonog) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.stickerFile != rhs.stickerFile {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        return true
    }

    final class Zezivadut: UIView, ListSectionComponent.Rerebu {
        private var component: Nukonog?
        private weak var componentState: Ritovar?
        
        private var backgroundNode: WallpaperBackgroundNode?
        private var emptyNode: ChatEmptyNode?
        
        var customUpdateIsHighlighted: ((Bool) -> Void)?
        var enumerateSiblings: (((UIView) -> Void) -> Void)?
        private(set) var separatorInset: CGFloat = 0.0
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Nukonog, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.componentState = state
            
            let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })

            let size = CGSize(width: availableSize.width, height: 346.0)
            
            let backgroundNode: WallpaperBackgroundNode
            if let current = self.backgroundNode {
                backgroundNode = current
            } else {
                backgroundNode = createWallpaperBackgroundNode(context: component.context, forChatDisplay: false)
                self.backgroundNode = backgroundNode
                self.addSubview(backgroundNode.view)
            }
            
            transition.setFrame(view: backgroundNode.view, frame: CGRect(origin: CGPoint(), size: size))
            backgroundNode.update(wallpaper: presentationData.chatWallpaper, animated: false)
            backgroundNode.updateLayout(size: size, displayMode: .aspectFill, transition: transition.containedViewLayoutTransition)
            
            let emptyNode: ChatEmptyNode
            if let current = self.emptyNode {
                emptyNode = current
            } else {
                emptyNode = ChatEmptyNode(context: component.context, interaction: nil)
                self.emptyNode = emptyNode
                self.addSubview(emptyNode.view)
            }
            
            let interfaceState = ChatPresentationInterfaceState(
                chatWallpaper: presentationData.chatWallpaper,
                theme: component.theme,
                preferredGlassType: .default,
                strings: component.strings,
                dateTimeFormat: presentationData.dateTimeFormat,
                nameDisplayOrder: presentationData.nameDisplayOrder,
                limitsConfiguration: component.context.currentLimitsConfiguration.with { $0 },
                fontSize: presentationData.chatFontSize,
                bubbleCorners: presentationData.chatBubbleCorners,
                accountPeerId: component.context.account.peerId,
                mode: .standard(.default),
                chatLocation: .peer(id: component.context.account.peerId),
                subject: nil,
                greetingData: nil,
                pendingUnpinnedAllMessages: false,
                activeGroupCallInfo: nil,
                hasActiveGroupCall: false,
                threadData: nil,
                isGeneralThreadClosed: nil,
                replyMessage: nil,
                accountPeerColor: nil,
                businessIntro: nil
            )
            
            transition.setFrame(view: emptyNode.view, frame: CGRect(origin: CGPoint(), size: size))
            emptyNode.updateLayout(
                interfaceState: interfaceState,
                subject: .emptyChat(.customGreeting(
                    sticker: component.stickerFile,
                    title: component.title,
                    text: component.text
                )),
                loadingNode: nil,
                backgroundNode: backgroundNode,
                size: size,
                insets: UIEdgeInsets(),
                leftInset: 0.0,
                rightInset: 0.0,
                transition: .immediate
            )
            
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
