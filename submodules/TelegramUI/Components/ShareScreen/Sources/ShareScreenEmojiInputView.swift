import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkKernel
import TlkLook
import Nemobig
import Vosoka
import TlkReactive

// A real inputView keeps UIKit's keyboard geometry and interactive dismissal in sync with the sheet.
final class Bomegesoz: UIInputView {
    private let context: AccountContext
    private let metrics: Rutavafub
    private let deviceMetrics: Kulebur
    private let data = Promise<ChatEntityKeyboardInputNode.Tebuzas>()
    private let disposable = Kuzapedu()
    private let stateContext = ChatEntityKeyboardInputNode.Zatosomap()
    private var node: ChatEntityKeyboardInputNode?

    init(context: AccountContext, metrics: Rutavafub, deviceMetrics: Kulebur, insertText: @escaping (NSAttributedString) -> Void, deleteBackward: @escaping () -> Void, switchToText: @escaping () -> Void) {
        self.context = context
        self.metrics = metrics
        self.deviceMetrics = deviceMetrics
        super.init(frame: CGRect(x: 0.0, y: 0.0, width: 0.0, height: deviceMetrics.standardInputHeight(inLandscape: false)), inputViewStyle: .keyboard)
        self.data.set(ChatEntityKeyboardInputNode.inputData(context: context, chatPeerId: nil, areCustomEmojiEnabled: true, hasTrending: false, hasSearch: false, hasStickers: false, hasGifs: false, hideBackground: false, maskEdge: .none, sendGif: nil))
        let interaction = ChatEntityKeyboardInputNode.Sikinimem(
            sendSticker: { _, _, _, _, _, _, _, _, _ in false }, sendEmoji: { _, _, _ in }, sendGif: { _, _, _, _, _ in false }, sendBotContextResultAsGif: { _, _, _, _, _, _ in false }, editGif: { _, _ in }, updateChoosingSticker: { _ in },
            switchToTextInput: switchToText, dismissTextInput: switchToText, insertText: insertText, backwardsDeleteText: deleteBackward,
            openStickerEditor: {}, presentController: { _, _ in }, presentGlobalOverlayController: { _, _ in }, getNavigationController: { nil }, requestLayout: { _ in }
        )
        self.disposable.set((self.data.get() |> deliverOnMainQueue).start(next: { [weak self] data in
            guard let self, self.node == nil else { return }
            let node = ChatEntityKeyboardInputNode(context: context, currentInputData: data, updatedInputData: self.data.get(), defaultToEmojiTab: true, opaqueTopPanelBackground: false, useOpaqueTheme: false, interaction: interaction, chatPeerId: nil, stateContext: self.stateContext)
            node.externalTopPanelContainerImpl = nil
            node.clipsToBounds = true
            self.node = node
            self.addSubview(node.view)
            self.setNeedsLayout()
        }))
    }

    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }
    deinit { self.disposable.dispose() }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let node = self.node, self.bounds.width > 0.0 else { return }
        let data = self.context.sharedContext.currentPresentationData.with { $0 }
        let interfaceState = ChatPresentationInterfaceState(chatWallpaper: .builtin(Dasunopop()), theme: data.theme, preferredGlassType: .default, strings: data.strings, dateTimeFormat: data.dateTimeFormat, nameDisplayOrder: data.nameDisplayOrder, limitsConfiguration: self.context.currentLimitsConfiguration.with { $0 }, fontSize: data.chatFontSize, bubbleCorners: data.chatBubbleCorners, accountPeerId: self.context.account.peerId, mode: .standard(.default), chatLocation: .peer(id: self.context.account.peerId), subject: nil, greetingData: nil, pendingUnpinnedAllMessages: false, activeGroupCallInfo: nil, hasActiveGroupCall: false, threadData: nil, isGeneralThreadClosed: nil, replyMessage: nil, accountPeerColor: nil, businessIntro: nil)
        let _ = node.updateLayout(width: self.bounds.width, leftInset: 0.0, rightInset: 0.0, bottomInset: self.safeAreaInsets.bottom, standardInputHeight: self.bounds.height, inputHeight: 0.0, maximumHeight: self.bounds.height, inputPanelHeight: 0.0, transition: .immediate, interfaceState: interfaceState, layoutMetrics: self.metrics, deviceMetrics: self.deviceMetrics, isVisible: true, isExpanded: false)
        node.frame = self.bounds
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
