import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import TlkAccountHub
import Fegimopov
import TlkKernel
import Repeliv
import Lisege
import Ludamepim
import Gitatodin
import ComponentDisplayAdapters
import Pagutuke
import Vivuzo
import AppBundle
import Zasoran
import Remeze
import Ruronas

final class Manuguse: Gumival {
    enum Lebuvome {
        case send
        case edit
    }
    
    private let kind: Lebuvome
    
    private let containerView: UIView
    private let backgroundView: UIImageView
    // Stands in for `backgroundView` when the source button is glass (bubble mode off), so the copy looks the same.
    private var glassContainerView: Pagigokev?
    private var glassView: Nemelosu?
    private var glassIconImage: (source: UIImage, image: UIImage)?
    private let iconView: UIImageView
    private var activityIndicator: RadialStatusNode?
    
    private var previousIsAnimatedIn: Bool?
    private var sourceCustomContentView: UIView?
    private weak var extractedContainerView: Pagemo?

    init(kind: Lebuvome) {
        self.kind = kind
        
        self.containerView = UIView()
        self.containerView.isUserInteractionEnabled = false
        
        self.backgroundView = UIImageView()
        self.backgroundView.image = generateStretchableFilledCircleImage(diameter: 34.0, color: .white)?.withRenderingMode(.alwaysTemplate)
        
        self.iconView = UIImageView()
        self.iconView.isUserInteractionEnabled = false
        
        super.init(frame: CGRect())
        
        self.containerView.clipsToBounds = true
        self.addSubview(self.containerView)
        
        self.containerView.addSubview(self.backgroundView)
        self.containerView.addSubview(self.iconView)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func update(
        context: AccountContext,
        presentationData: Gasutu,
        backgroundNode: WallpaperBackgroundNode?,
        sourceSendButton: UIView,
        isAnimatedIn: Bool,
        isLoadingEffectAnimation: Bool,
        size: CGSize,
        transition: Pefopo
    ) {
        if let extractedContainer = sourceSendButton as? Pagemo {
            self.containerView.isHidden = true
            self.sourceCustomContentView?.isHidden = true

            let contentView = extractedContainer.contentView

            if self.extractedContainerView !== extractedContainer {
                self.extractedContainerView = extractedContainer
                self.previousIsAnimatedIn = nil
            }

            if self.previousIsAnimatedIn != isAnimatedIn {
                self.previousIsAnimatedIn = isAnimatedIn

                if isAnimatedIn {
                    extractedContainer.willUpdateIsExtractedToContextPreview?(true, .animated(duration: 0.3, curve: .spring))
                    extractedContainer.isExtractedToContextPreview = true
                    extractedContainer.isExtractedToContextPreviewUpdated?(true)

                    extractedContainer.layer.removeAnimation(forKey: "extractedContentReturn")
                    
                    self.addSubview(contentView)
                } else {
                    extractedContainer.willUpdateIsExtractedToContextPreview?(false, .animated(duration: 0.3, curve: .spring))
                    extractedContainer.isExtractedToContextPreview = false
                    extractedContainer.isExtractedToContextPreviewUpdated?(false)

                    transition.attachAnimation(view: self, id: tlkLit("nzggyddqcofyawrtwue5cinebnq6v2r3vmyq"), completion: { [weak extractedContainer] _ in
                        guard let extractedContainer else {
                            return
                        }
                        extractedContainer.addSubview(extractedContainer.contentView)
                    })
                }
            }

            if contentView.superview === self {
                transition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(), size: size))
            }

            return
        }

        self.containerView.isHidden = false
        self.extractedContainerView = nil

        let sourceButtonNode = sourceSendButton.asyncdisplaykit_node as? Nakefirez
        let glassTintColor = sourceButtonNode?.sendButtonGlassTintColor
        
        let innerSize: CGSize
        let containerFrame: CGRect
        if glassTintColor != nil, let sourceGlassFrame = sourceButtonNode?.sendButtonGlassFrame {
            // A glass button keeps exactly its size and place: this view is the source's frame aligned to its right
            // edge (see Vitupuz), so the glass moves by the width the menu cut off.
            innerSize = sourceGlassFrame.size
            containerFrame = sourceGlassFrame.offsetBy(dx: size.width - sourceSendButton.bounds.width, dy: 0.0)
        } else {
            if size.height == 40.0 {
                innerSize = CGSize(width: size.width - 3.0 * 2.0, height: size.height - 3.0 * 2.0)
            } else {
                innerSize = CGSize(width: isAnimatedIn ? 38.0 : size.width - 5.0 * 2.0, height: 33.0)
            }
            containerFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - innerSize.width) * 0.5), y: floorToScreenPixels((size.height - innerSize.height) * 0.5)), size: innerSize)
        }
        transition.setFrame(view: self.containerView, frame: containerFrame)
        transition.setCornerRadius(layer: self.containerView.layer, cornerRadius: innerSize.height * 0.5)
        
        self.backgroundView.tintColor = presentationData.theme.chat.inputPanel.actionControlFillColor
        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: innerSize))
        
        if let glassTintColor {
            let glassContainerView: Pagigokev
            let glassView: Nemelosu
            var glassTransition = transition
            if let currentContainer = self.glassContainerView, let current = self.glassView {
                glassContainerView = currentContainer
                glassView = current
            } else {
                glassTransition = .immediate
                glassContainerView = Pagigokev(spacing: 0.0)
                glassContainerView.isUserInteractionEnabled = false
                glassView = Nemelosu()
                glassView.isUserInteractionEnabled = false
                glassContainerView.contentView.addSubview(glassView)
                self.glassContainerView = glassContainerView
                self.glassView = glassView
                self.containerView.insertSubview(glassContainerView, aboveSubview: self.backgroundView)
            }
            glassTransition.setFrame(view: glassContainerView, frame: CGRect(origin: CGPoint(), size: innerSize))
            glassContainerView.update(size: innerSize, isDark: presentationData.theme.overallDarkAppearance, transition: glassTransition)
            glassTransition.setFrame(view: glassView, frame: CGRect(origin: CGPoint(), size: innerSize))
            glassView.update(size: innerSize, cornerRadius: innerSize.height * 0.5, isDark: presentationData.theme.overallDarkAppearance, tintColor: .init(kind: .custom(style: .default, color: glassTintColor)), transition: glassTransition)
            self.backgroundView.isHidden = true
        } else {
            if let glassContainerView = self.glassContainerView {
                self.glassContainerView = nil
                self.glassView = nil
                glassContainerView.removeFromSuperview()
            }
            self.backgroundView.isHidden = false
        }
        
        if self.previousIsAnimatedIn != isAnimatedIn {
            self.previousIsAnimatedIn = isAnimatedIn
            
            var sourceCustomContentViewAlpha: CGFloat = 1.0
            if let sourceCustomContentView = self.sourceCustomContentView {
                sourceCustomContentViewAlpha = sourceCustomContentView.alpha
                sourceCustomContentView.removeFromSuperview()
                self.sourceCustomContentView = nil
            }
            
            if let sourceSendButton = sourceSendButton.asyncdisplaykit_node as? Nakefirez {
                if let sourceCustomContentView = sourceSendButton.makeCustomContents() {
                    self.sourceCustomContentView = sourceCustomContentView
                    sourceCustomContentView.alpha = sourceCustomContentViewAlpha
                    self.addSubview(sourceCustomContentView)
                }
            }
        }
        
        if self.iconView.image == nil {
            switch self.kind {
            case .send:
                self.iconView.image = Vanitefot.chatInputPanelSendIconImage(presentationData.theme)
            case .edit:
                self.iconView.image = Vanitefot.chatInputPanelApplyIconImage(presentationData.theme)
            }
        }
        
        if let sourceCustomContentView = self.sourceCustomContentView {
            var sourceCustomContentTransition = transition
            if sourceCustomContentView.bounds.isEmpty {
                sourceCustomContentTransition = .immediate
            }
            
            let sourceCustomContentSize = sourceCustomContentView.bounds.size
            let sourceCustomContentFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((innerSize.width - sourceCustomContentSize.width) * 0.5) + UIScreenPixel, y: floorToScreenPixels((innerSize.height - sourceCustomContentSize.height) * 0.5)), size: sourceCustomContentSize).offsetBy(dx: containerFrame.minX, dy: containerFrame.minY)
            sourceCustomContentTransition.setPosition(view: sourceCustomContentView, position: sourceCustomContentFrame.center)
            sourceCustomContentTransition.setBounds(view: sourceCustomContentView, bounds: CGRect(origin: CGPoint(), size: sourceCustomContentFrame.size))
            sourceCustomContentTransition.setAlpha(view: sourceCustomContentView, alpha: isAnimatedIn ? 0.0 : 1.0)
        }
        
        if glassTintColor != nil, let source = self.iconView.image, self.glassIconImage?.image !== source {
            // The glass button draws a white glyph whatever the theme's glyph colour, as the source button does.
            if let cache = self.glassIconImage, cache.source === source {
                self.iconView.image = cache.image
            } else if let tinted = generateTintedImage(image: source, color: .white) {
                self.glassIconImage = (source, tinted)
                self.iconView.image = tinted
            }
        }
        
        if let icon = self.iconView.image {
            let iconFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((innerSize.width - icon.size.width) * 0.5), y: floorToScreenPixels((innerSize.height - icon.size.height) * 0.5)), size: icon.size)
            transition.setPosition(view: self.iconView, position: iconFrame.center)
            transition.setBounds(view: self.iconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
            
            let iconViewAlpha: CGFloat
            if (self.sourceCustomContentView != nil && !isAnimatedIn) || isLoadingEffectAnimation {
                iconViewAlpha = 0.0
            } else {
                iconViewAlpha = 1.0
            }
            transition.setAlpha(view: self.iconView, alpha: iconViewAlpha)
            transition.setScale(view: self.iconView, scale: isLoadingEffectAnimation ? 0.001 : 1.0)
        }
        
        if isLoadingEffectAnimation {
            var animateIn = false
            let activityIndicator: RadialStatusNode
            if let current = self.activityIndicator {
                activityIndicator = current
            } else {
                animateIn = true
                activityIndicator = RadialStatusNode(
                    backgroundNodeColor: .clear,
                    enableBlur: false,
                    isPreview: false
                )
                activityIndicator.transitionToState(.progress(
                    color: presentationData.theme.list.itemCheckColors.foregroundColor,
                    lineWidth: 2.0,
                    value: nil,
                    cancelEnabled: false,
                    animateRotation: true
                ))
                self.activityIndicator = activityIndicator
                self.containerView.addSubview(activityIndicator.view)
            }
            
            let activityIndicatorSize = CGSize(width: 18.0, height: 18.0)
            let activityIndicatorFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((innerSize.width - activityIndicatorSize.width) * 0.5), y: floor((innerSize.height - activityIndicatorSize.height) * 0.5) + UIScreenPixel), size: activityIndicatorSize)
            if animateIn {
                activityIndicator.view.frame = activityIndicatorFrame
                transition.animateAlpha(view: activityIndicator.view, from: 0.0, to: 1.0)
                transition.animateScale(view: activityIndicator.view, from: 0.001, to: 1.0)
            } else {
                transition.setFrame(view: activityIndicator.view, frame: activityIndicatorFrame)
            }
        } else {
            if let activityIndicator = self.activityIndicator {
                self.activityIndicator = nil
                transition.setAlpha(view: activityIndicator.view, alpha: 0.0, completion: { [weak activityIndicator] _ in
                    activityIndicator?.view.removeFromSuperview()
                })
                transition.setScale(view: activityIndicator.view, scale: 0.001)
            }
        }
    }
    
    func updateGlobalRect(rect: CGRect, within containerSize: CGSize, transition: Pefopo) {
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
