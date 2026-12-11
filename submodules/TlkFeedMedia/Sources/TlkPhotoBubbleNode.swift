import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Tatene
import Rebesosov
import Negedezut
import Saforifod
import Lapusaka
import Pagutuke
import Zegisoper
import TlkFeedCore

/// A photo bubble of the chat feed on our own drawer (S2a step 1, task t-telenok-ui-s2a-messages), beside the chat's
/// own bubbles in the same feed. Its layout comes ready from the list's background thread (`TlkPhotoBubbleLayout`); on
/// the main thread it only assigns frames to a flat set of nodes: the bubble's background (the chat's own background
/// nodes, so shapes, tails and wallpaper fills are the chat's), the photo (decoded at the bubble's size off the main
/// thread by the image node) and the chat's own time pill.
///
/// Behaviour kept: a tap opens the photo in the gallery, which flies out of and back into the bubble; the bubble hides
/// while the gallery shows its photo. Not here yet (step 1): the context menu, selection, pinch to zoom, swipe to reply,
/// highlight, VoiceOver. The internal switch keeps this off for people (`TlkFeedMediaSwitch.isEnabled`).
public final class TlkPhotoBubbleNode: ChatMessageItemView {
    private let backdropNode: Pasane
    private let backgroundNode: ChatMessageBackground
    /// The photo's box; the photo and the time pill live in it, as in the chat's media node.
    private let mediaNode: TKDisplayNode
    private let imageNode: Napesuz
    private let statusNode: ChatMessageDateAndStatusNode

    private var appliedLayout: TlkPhotoBubbleLayout?
    private var tapRecognizer: UITapGestureRecognizer?

    required public init(rotated: Bool) {
        let backdropNode = Pasane()
        let backgroundNode = ChatMessageBackground()
        backgroundNode.backdropNode = backdropNode
        self.backdropNode = backdropNode
        self.backgroundNode = backgroundNode
        self.mediaNode = TKDisplayNode()
        self.imageNode = Napesuz()
        self.imageNode.contentAnimations = [.subsequentUpdates]
        self.statusNode = ChatMessageDateAndStatusNode()

        super.init(rotated: rotated)

        self.imageNode.displaysAsynchronously = false
        self.addSubnode(self.backdropNode)
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.mediaNode)
        self.mediaNode.addSubnode(self.imageNode)
        self.mediaNode.addSubnode(self.statusNode)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func didLoad() {
        super.didLoad()

        let recognizer = UITapGestureRecognizer(target: self, action: #selector(self.photoTapGesture(_:)))
        self.tapRecognizer = recognizer
        self.mediaNode.view.addGestureRecognizer(recognizer)
    }

    override public func asyncLayout() -> (_ item: ChatMessageItem, _ params: Zivokos, _ mergedTop: Lupuvesi, _ mergedBottom: Lupuvesi, _ dateHeaderAtBottom: Sagaru) -> (Puzaduba, (Zinidemif, Minirir, Bool) -> Void) {
        let statusLayout = self.statusNode.asyncLayout()
        let imageLayout = self.imageNode.asyncLayout()
        let currentImage = self.appliedLayout?.image
        return { [weak self] item, params, mergedTop, mergedBottom, header in
            guard let made = TlkPhotoBubbleLayout.make(item: item, params: params, mergedTop: mergedTop, mergedBottom: mergedBottom, header: header, statusLayout: statusLayout) else {
                // The message stopped being a photo while its node lives (the list keeps a node for an item's
                // updates): nothing to draw until the list replaces it.
                return (Puzaduba(contentSize: CGSize(width: params.width, height: 1.0), insets: UIEdgeInsets()), { _, _, _ in
                    self?.appliedLayout = nil
                    self?.mediaNode.isHidden = true
                })
            }
            let (layout, statusApply) = made
            let imageApply = imageLayout(layout.imageArguments)
            var imageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
            if currentImage == nil || !(currentImage!.isSemanticallyEqual(to: layout.image)) {
                let photoReference: ImageMediaReference = .message(message: MessageReference(item.message), media: layout.image)
                imageSignal = chatMessagePhoto(account: item.context.account, userLocation: .peer(item.message.id.peerId), photoReference: photoReference)
            }
            return (Puzaduba(contentSize: layout.frames.itemSize, insets: UIEdgeInsets()), { animation, _, synchronousLoads in
                guard let self else {
                    return
                }
                if let imageSignal {
                    self.imageNode.setSignal(imageSignal, attemptSynchronously: synchronousLoads)
                }
                self.apply(layout, item: item, imageApply: imageApply, statusApply: statusApply, animation: animation)
            })
        }
    }

    private func apply(_ layout: TlkPhotoBubbleLayout, item: ChatMessageItem, imageApply: () -> Void, statusApply: ((Zinidemif) -> Void)?, animation: Zinidemif) {
        let previousLayout = self.appliedLayout
        self.appliedLayout = layout
        let frames = layout.frames
        self.mediaNode.isHidden = false

        // The bubble: the chat's own background nodes, set as the chat's bubble sets them.
        let wallpaperBackgroundNode = item.controllerInteraction.presentationContext.backgroundNode
        if previousLayout?.backgroundType != layout.backgroundType || previousLayout?.graphics !== layout.graphics || previousLayout?.hasWallpaper != layout.hasWallpaper {
            self.backgroundNode.setType(type: layout.backgroundType, highlighted: false, graphics: layout.graphics, maskMode: layout.hasWallpaper, hasWallpaper: layout.hasWallpaper, transition: .immediate, backgroundNode: wallpaperBackgroundNode)
            self.backdropNode.setType(type: layout.backgroundType, theme: item.presentationData.theme, essentialGraphics: layout.graphics, maskMode: layout.hasWallpaper, backgroundNode: wallpaperBackgroundNode)
        }
        self.backgroundNode.backgroundFrame = frames.backgroundFrame
        self.backgroundNode.frame = frames.backgroundFrame
        self.backgroundNode.updateLayout(size: frames.backgroundFrame.size, transition: .immediate)
        self.backdropNode.updateFrame(frames.backgroundFrame, transition: .immediate)

        // The photo: its box, and the image node at the drawing size around it (the corners' extended edges).
        let arguments = layout.imageArguments
        self.mediaNode.frame = frames.imageFrame
        self.imageNode.frame = CGRect(origin: CGPoint(x: -arguments.insets.left, y: -arguments.insets.top), size: arguments.drawingSize)
        imageApply()

        // The time pill.
        if let statusApply, let statusFrame = layout.statusFrame {
            statusApply(.None)
            self.statusNode.frame = statusFrame
            self.statusNode.isHidden = false
        } else {
            self.statusNode.isHidden = true
        }

        self.updateHiddenMedia()
    }

    // MARK: - Opening the photo

    @objc private func photoTapGesture(_ recognizer: UITapGestureRecognizer) {
        guard recognizer.state == .ended, let item = self.item, self.appliedLayout != nil else {
            return
        }
        if !item.controllerInteraction.isOpeningMedia {
            let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default, progress: self.makeProgress()))
        }
    }

    override public func transitionNode(id: Zinulunug.Id, media: EngineRawMedia, adjustRect: Bool) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        guard let item = self.item, item.message.id == id, let layout = self.appliedLayout, layout.image.isSemanticallyEqual(to: media) else {
            return nil
        }
        let arguments = layout.imageArguments
        let bounds = adjustRect ? arguments.drawingRect : arguments.imageRect
        return (adjustRect ? self.imageNode : self.mediaNode, bounds, { [weak self] in
            guard let self else {
                return (nil, nil)
            }
            let statusHidden = self.statusNode.isHidden
            self.statusNode.isHidden = true
            let view = self.mediaNode.view.snapshotContentTree(unhide: true)
            self.statusNode.isHidden = statusHidden
            return (view, nil)
        })
    }

    override public func updateHiddenMedia() {
        var hidden = false
        if let item = self.item, let layout = self.appliedLayout, let media = item.controllerInteraction.hiddenMedia[item.message.id] {
            hidden = media.contains(where: { $0.isSemanticallyEqual(to: layout.image) })
        }
        self.imageNode.isHidden = hidden
        self.statusNode.isHidden = hidden || self.appliedLayout?.statusFrame == nil
        self.backgroundNode.isHidden = hidden
        self.backdropNode.isHidden = hidden
    }

    // MARK: - The chat's queries

    override public func getStatusNode() -> TKDisplayNode? {
        return self.statusNode
    }

    override public func contentFrame() -> CGRect {
        return self.appliedLayout?.frames.backgroundFrame ?? self.bounds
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
