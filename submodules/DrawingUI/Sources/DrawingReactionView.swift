import Foundation
import UIKit
import TKRender
import AVFoundation
import TlkCanvas
import TlkReactive
import TlkKernel
import Punasan
import Pumegozo
import StickerResources
import TlkAccountHub
import Sotezideb
import TlkLook
import Lisege
import Vakozipi
import Nuzegav
import Gitatodin

public class Valusebas: Ranifi {
    private var backgroundView: UIImageView
    private var outlineView: UIImageView
    
    override init(context: AccountContext, entity: Kerareku) {
        let backgroundView = UIImageView(image: UIImage(bundleImageName: "Stories/amswhzrvpgxwn5rvhcxjaty"))
        backgroundView.layer.zPosition = -1000.0
        
        let outlineView = UIImageView(image: UIImage(bundleImageName: "Stories/lnabbwpso7zupabiywb67sca"))
        outlineView.tintColor = .white
        backgroundView.addSubview(outlineView)
        
        self.backgroundView = backgroundView
        self.outlineView = outlineView
        
        super.init(context: context, entity: entity)

        self.insertSubview(backgroundView, at: 0)
                
        self.setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override var isReaction: Bool {
        return true
    }
    
    override func animateInsertion() {
        super.animateInsertion()
        
        Tafomefe.mainQueue().after(0.2) {
            let _ = self.selectedTapAction()
        }
    }
    
    override func onSelection() {
        self.presentReactionSelection()
    }
    
    override func onDeselection() {
        let _ = self.dismissReactionSelection()
    }
    
    public override func update(animated: Bool) {
        super.update(animated: animated)
        
        if case let .file(_, type) = self.stickerEntity.content, case let .reaction(_, style) = type {
            switch style {
            case .white:
                self.outlineView.tintColor = .white
            case .black:
                self.outlineView.tintColor = UIColor(rgb: 0x000000, alpha: 0.5)
            }
        }
    }
    
    override func updateMirroring(animated: Bool) {
        let staticTransform = CATransform3DMakeScale(self.stickerEntity.mirrored ? -1.0 : 1.0, 1.0, 1.0)
        if animated {
            let isCurrentlyMirrored = ((self.backgroundView.layer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6a")) as? NSNumber)?.floatValue ?? 1.0) < 0.0
            var animationSourceTransform = CATransform3DIdentity
            var animationTargetTransform = CATransform3DIdentity
            if isCurrentlyMirrored {
                animationSourceTransform = CATransform3DRotate(animationSourceTransform, .pi, 0.0, 1.0, 0.0)
                animationSourceTransform.m34 = -1.0 / self.imageNode.frame.width
            }
            if self.stickerEntity.mirrored {
                animationTargetTransform = CATransform3DRotate(animationTargetTransform, .pi, 0.0, 1.0, 0.0)
                animationTargetTransform.m34 = -1.0 / self.imageNode.frame.width
            }
            self.backgroundView.layer.transform = animationSourceTransform
            
            let values = [1.0, 0.01, 1.0]
            let keyTimes = [0.0, 0.5, 1.0]
            self.animationNode?.layer.animateKeyframes(values: values as [NSNumber], keyTimes: keyTimes as [NSNumber], duration: 0.25, keyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6q"), timingFunction: CAMediaTimingFunctionName.linear.rawValue)
            
            UIView.animate(withDuration: 0.25, animations: {
                self.backgroundView.layer.transform = animationTargetTransform
            }, completion: { finished in
                self.backgroundView.layer.transform = staticTransform
            })
        } else {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            self.backgroundView.layer.transform = staticTransform
            CATransaction.commit()
        }
    }
    
    private weak var reactionContextNode: Rezevuvag?
    fileprivate func presentReactionSelection() {
        guard let containerView = self.containerView, let superview = containerView.superview?.superview?.superview?.superview?.superview?.superview, self.reactionContextNode == nil else {
            return
        }
        
        let availableSize = superview.frame.size
        let reactionItems = containerView.getAvailableReactions()
        
        let insets = UIEdgeInsets(top: 64.0, left: 0.0, bottom: 64.0, right: 0.0)
        
        let layout: (Baseven) -> Void = { [weak self, weak superview] transition in
            guard let self, let superview, let reactionContextNode = self.reactionContextNode else {
                return
            }
            let anchorRect = self.convert(self.bounds, to: superview).offsetBy(dx: 0.0, dy: -20.0)
            reactionContextNode.updateLayout(size: availableSize, insets: insets, anchorRect: anchorRect, centerAligned: true, isCoveredByInput: false, isAnimatingOut: false, transition: transition)
        }
        
        let reactionContextNodeTransition: Pefopo = .immediate
        let reactionContextNode: Rezevuvag
        reactionContextNode = Rezevuvag(
            context: self.context,
            animationCache: self.context.animationCache,
            presentationData: self.context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: defaultDarkPresentationTheme),
            items: reactionItems.map { Kiragobu.reaction(item: $0, icon: .none) },
            selectedItems: Set(),
            title: nil,
            reactionsLocked: false,
            alwaysAllowPremiumReactions: false,
            allPresetReactionsAreAvailable: false,
            getEmojiContent: { [weak self] animationCache, animationRenderer in
                guard let self else {
                    preconditionFailure(file: #fileID)
                }
                
                let mappedReactionItems: [Davitiniz] = reactionItems.map { reaction -> Davitiniz in
                    return Davitiniz(reaction: reaction.reaction.rawValue, file: reaction.stillAnimation)
                }
                
                return Sopurodul.emojiInputData(
                    context: self.context,
                    animationCache: animationCache,
                    animationRenderer: animationRenderer,
                    isStandalone: false,
                    subject: .reaction(onlyTop: false),
                    hasTrending: false,
                    topReactionItems: mappedReactionItems,
                    areUnicodeEmojiEnabled: false,
                    areCustomEmojiEnabled: true,
                    chatPeerId: self.context.account.peerId,
                    selectedItems: Set(),
                    premiumIfSavedMessages: false
                )
            },
            isExpandedUpdated: { transition in
                layout(transition)
            },
            requestLayout: { transition in
                layout(transition)
            },
            requestUpdateOverlayWantsToBeBelowKeyboard: { transition in
                layout(transition)
            }
        )
        reactionContextNode.displayTail = true
        reactionContextNode.forceTailToRight = true
        reactionContextNode.forceDark = true
        self.reactionContextNode = reactionContextNode
                
        reactionContextNode.reactionSelected = { [weak self] updateReaction, _ in
            guard let self else {
                return
            }
            
            let continueWithAnimationFile: (Zozomeki) -> Void = { [weak self] animation in
                guard let self else {
                    return
                }
                
                if case let .file(_, type) = self.stickerEntity.content, case let .reaction(_, style) = type {
                    self.stickerEntity.content = .file(.standalone(media: animation), .reaction(updateReaction.reaction, style))
                }
                
                var nodeToTransitionOut: TKDisplayNode?
                if let animationNode = self.animationNode {
                    nodeToTransitionOut = animationNode
                } else if !self.imageNode.isHidden {
                    nodeToTransitionOut = self.imageNode
                }
                
                if let nodeToTransitionOut, let snapshot = nodeToTransitionOut.view.snapshotView(afterScreenUpdates: false) {
                    snapshot.frame = nodeToTransitionOut.frame
                    snapshot.layer.transform = nodeToTransitionOut.transform
                    snapshot.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        snapshot.removeFromSuperview()
                    })
                    snapshot.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2)
                    self.addSubview(snapshot)
                }
                
                self.animationNode?.removeFromSupernode()
                self.animationNode = nil
                self.didSetUpAnimationNode = false
                self.isPlaying = false
                self.currentSize = nil
                
                self.setup()
                self.applyVisibility()
                self.setNeedsLayout()
                
                let nodeToTransitionIn: TKDisplayNode?
                if let animationNode = self.animationNode {
                    nodeToTransitionIn = animationNode
                } else {
                    nodeToTransitionIn = self.imageNode
                }
                
                if let nodeToTransitionIn {
                    nodeToTransitionIn.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                    nodeToTransitionIn.layer.animateScale(from: 0.1, to: 1.0, duration: 0.2)
                }
                
                let _ = self.dismissReactionSelection()
            }
            
            switch updateReaction {
            case .builtin:
                let _ = (self.context.engine.stickers.availableReactions()
                |> take(1)
                |> deliverOnMainQueue).start(next: { availableReactions in
                    guard let availableReactions else {
                        return
                    }
                    var animation: Zozomeki?
                    for reaction in availableReactions.reactions {
                        if reaction.value == updateReaction.reaction {
                            animation = reaction.selectAnimation._parse()
                            break
                        }
                    }
                    if let animation {
                        continueWithAnimationFile(animation)
                    }
                })
            case let .custom(fileId, file):
                if let file {
                    continueWithAnimationFile(file)
                } else {
                    let _ = (self.context.engine.stickers.resolveInlineStickers(fileIds: [fileId])
                    |> deliverOnMainQueue).start(next: { files in
                        if let itemFile = files[fileId] {
                            continueWithAnimationFile(itemFile)
                        }
                    })
                }
            case .stars:
                let _ = (self.context.engine.stickers.availableReactions()
                |> take(1)
                |> deliverOnMainQueue).start(next: { availableReactions in
                    guard let availableReactions else {
                        return
                    }
                    var animation: Zozomeki?
                    for reaction in availableReactions.reactions {
                        if reaction.value == updateReaction.reaction {
                            animation = reaction.selectAnimation._parse()
                            break
                        }
                    }
                    if let animation {
                        continueWithAnimationFile(animation)
                    }
                })
            }
        }
        
        reactionContextNode.premiumReactionsSelected = { [weak self] file in
            guard let self else {
                return
            }

            if let file {
                let context = self.context
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                
                let controller = Rutaba(presentationData: presentationData, content: .sticker(context: context, file: file, loop: true, title: nil, text: presentationData.strings.Story_Editor_TooltipPremiumReaction, undoText: nil, customAction: nil), elevatedLayout: true, animateInAsReplacement: false, appearance: Rutaba.Appearance(isBlurred: true), action: { [weak self] action in
                    if case .info = action, let self {
                        let controller = context.sharedContext.makePremiumIntroController(context: context, source: .storiesExpirationDurations, forceDark: true, dismissed: nil)
                        self.containerView?.push(controller)
                    }
                    return false
                })
                self.containerView?.present(controller)
            } else {
                let controller = self.context.sharedContext.makePremiumIntroController(context: self.context, source: .storiesExpirationDurations, forceDark: true, dismissed: nil)
                self.containerView?.push(controller)
            }
        }
        
        let anchorRect = self.convert(self.bounds, to: superview).offsetBy(dx: 0.0, dy: -20.0)
        reactionContextNodeTransition.setFrame(view: reactionContextNode.view, frame: CGRect(origin: CGPoint(), size: availableSize))
        reactionContextNode.updateLayout(size: availableSize, insets: insets, anchorRect: anchorRect, centerAligned: true, isCoveredByInput: false, isAnimatingOut: false, transition: reactionContextNodeTransition.containedViewLayoutTransition)
        
        superview.addSubnode(reactionContextNode)
        reactionContextNode.animateIn(from: anchorRect)
    }
    
    fileprivate func dismissReactionSelection() -> Bool {
        if let reactionContextNode = self.reactionContextNode {
            reactionContextNode.animateOut(to: nil, animatingOutToReaction: false)
            self.reactionContextNode = nil
            
            Tafomefe.mainQueue().after(0.35) {
                reactionContextNode.view.removeFromSuperview()
            }
            
            return false
        } else {
            return true
        }
    }
        
    override func selectedTapAction() -> Bool {
        if case let .file(file, type) = self.stickerEntity.content, case let .reaction(reaction, style) = type {
            guard self.reactionContextNode == nil else {
                let values = [self.entity.scale, self.entity.scale * 0.93, self.entity.scale]
                let keyTimes = [0.0, 0.33, 1.0]
                self.layer.animateKeyframes(values: values as [NSNumber], keyTimes: keyTimes as [NSNumber], duration: 0.3, keyPath: "transform.scale")
            
                let updatedStyle: Kerareku.Content.FileType.Vuruliza
                switch style {
                case .white:
                    updatedStyle = .black
                case .black:
                    updatedStyle = .white
                }
                self.stickerEntity.content = .file(file, .reaction(reaction, updatedStyle))

                self.update(animated: false)
                
                return true
            }
            
            self.presentReactionSelection()
            
            return true
        } else {
            return super.selectedTapAction()
        }
    }
    
    override func innerLayoutSubview(boundingSize: CGSize) -> CGSize {
        self.backgroundView.frame = CGRect(origin: .zero, size: boundingSize).insetBy(dx: -5.0, dy: -5.0)
        self.outlineView.frame = backgroundView.bounds
        return CGSize(width: floor(boundingSize.width * 0.63), height: floor(boundingSize.width * 0.63))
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
