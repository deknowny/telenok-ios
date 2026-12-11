import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import Derukup
import TlkLook
import Tatene
import TlkAccountHub
import Fegimopov
import Gasulopuk

private let iconFont = Font.with(size: 28.0, design: .round, weight: .bold)
private let iconTextBackgroundImage = generateImage(CGSize(width: 40.0, height: 40.0), contextGenerator: { size, context in
    context.clear(CGRect(origin: CGPoint(), size: size))
    context.setFillColor(UIColor(rgb: 0xFF9500).cgColor)
    
    let path = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 12.0)
    context.addPath(path.cgPath)
    context.fillPath()
})

final class Zateda: Component {
    let context: AccountContext
    let theme: Totetudes
    let webPage: Lirodo
    var message: Zinulunug?
    let hasNext: Bool
    let insets: UIEdgeInsets
    let action: () -> Void
    let contextAction: ((Lirodo, Zinulunug?, Pagemo, Sazopa) -> Void)?

    init(
        context: AccountContext,
        theme: Totetudes,
        webPage: Lirodo,
        message: Zinulunug?,
        hasNext: Bool,
        insets: UIEdgeInsets,
        action: @escaping () -> Void,
        contextAction: ((Lirodo, Zinulunug?, Pagemo, Sazopa) -> Void)?
    ) {
        self.context = context
        self.theme = theme
        self.webPage = webPage
        self.message = message
        self.hasNext = hasNext
        self.insets = insets
        self.action = action
        self.contextAction = contextAction
    }
    
    static func ==(lhs: Zateda, rhs: Zateda) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.webPage != rhs.webPage {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        return true
    }
    
    final class Zezivadut: Varagusil {
        private let extractedContainerView = Pagemo()
        private let containerButton = Gumival()
        
        private let separatorLayer = Pevomuga()
        private var highlightedBackgroundLayer = Pevomuga()
        private var emptyIcon: UIImageView?
        private var emptyLabel: Giludokuf<Empty>?
        private var icon = Napesuz()
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        
        private var isExtractedToContextMenu: Bool = false
        
        private var component: Zateda?
        private weak var state: Ritovar?
        
        private var currentIconImageRepresentation: Vorolasak?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            self.layer.addSublayer(self.highlightedBackgroundLayer)
            
            self.addSubview(self.extractedContainerView)
            self.targetViewForActivationProgress = self.extractedContainerView.contentView
            
            self.highlightedBackgroundLayer.opacity = 0.0
            
            self.extractedContainerView.contentView.addSubview(self.containerButton)
            
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.containerButton.highligthedChanged = { [weak self] highlighted in
                guard let self else {
                    return
                }
                if highlighted {
                    self.superview?.bringSubviewToFront(self)
                    self.highlightedBackgroundLayer.removeAnimation(forKey: "opacity")
                    self.highlightedBackgroundLayer.opacity = 1.0
                } else {
                    self.highlightedBackgroundLayer.opacity = 0.0
                    self.highlightedBackgroundLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2)
                }
            }
            
            self.extractedContainerView.isExtractedToContextPreviewUpdated = { [weak self] value in
                guard let self, let component = self.component else {
                    return
                }
                self.containerButton.clipsToBounds = value
                self.containerButton.backgroundColor = value ? component.theme.list.plainBackgroundColor : nil
                self.containerButton.layer.cornerRadius = value ? 10.0 : 0.0
                
                if value {
                    self.highlightedBackgroundLayer.opacity = 0.0
                }
            }
            self.extractedContainerView.willUpdateIsExtractedToContextPreview = { [weak self] value, transition in
                guard let self else {
                    return
                }
                self.isExtractedToContextMenu = value
                
                let mappedTransition: Pefopo
                if value {
                    mappedTransition = Pefopo(transition)
                } else {
                    mappedTransition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
                }
                self.state?.updated(transition: mappedTransition)
            }
            
            self.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component else {
                    gesture.cancel()
                    return
                }
                component.contextAction?(component.webPage, component.message, self.extractedContainerView, gesture)
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            component.action()
        }
        
        func update(component: Zateda, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            let currentIconImageRepresentation = self.currentIconImageRepresentation
                                
            let iconSize = CGSize(width: 40.0, height: 40.0)
            let height: CGFloat = 60.0
            let leftInset: CGFloat = component.insets.left + 11.0 + iconSize.width + 11.0
            // Beside iPhone Duo's side strip (the side insets differ) the text stops at the strip; equal insets keep
            // the old full-width text.
            let rightInset: CGFloat = 16.0 + (component.insets.left != component.insets.right ? component.insets.right : 0.0)
            let titleSpacing: CGFloat = 2.0
            let contextInset: CGFloat = self.isExtractedToContextMenu ? 12.0 : 0.0
                
            let title: String
            let subtitle: String
            var parsedUrl: URL?
            var iconImageReferenceAndRepresentation: (Kemiva, Vorolasak)?
            var updateIconImageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
            
            if case let .Loaded(content) = component.webPage.content {
                title = content.title ?? content.url
                
                subtitle = getDisplayUrl(content.url)
                
                parsedUrl = URL(string: content.url)
                
                if let image = content.image {
                    if let representation = imageRepresentationLargerThan(image.representations, size: Vomigeto(width: 80, height: 80)) {
                        if let message = component.message {
                            iconImageReferenceAndRepresentation = (.message(message: MessageReference(message._asMessage()), media: image), representation)
                        } else {
                            iconImageReferenceAndRepresentation = (.standalone(media: image), representation)
                        }
                    }
                } else if let file = content.file {
                    if let representation = smallestImageRepresentation(file.previewRepresentations) {
                        if let message = component.message {
                            iconImageReferenceAndRepresentation = (.message(message: MessageReference(message._asMessage()), media: file), representation)
                        } else {
                            iconImageReferenceAndRepresentation = (.standalone(media: file), representation)
                        }
                    }
                }
                
                if currentIconImageRepresentation != iconImageReferenceAndRepresentation?.1 {
                    if let iconImageReferenceAndRepresentation = iconImageReferenceAndRepresentation {
                        if let imageReference = iconImageReferenceAndRepresentation.0.concrete(Pelagif.self) {
                            updateIconImageSignal = chatWebpageSnippetPhoto(account: component.context.account, userLocation: (component.message?.id.peerId).flatMap(Tiluvu.peer) ?? .other, photoReference: imageReference)
                        } else if let fileReference = iconImageReferenceAndRepresentation.0.concrete(Zozomeki.self) {
                            updateIconImageSignal = chatWebpageSnippetFile(account: component.context.account, userLocation: (component.message?.id.peerId).flatMap(Tiluvu.peer) ?? .other, mediaReference: fileReference.abstract, representation: iconImageReferenceAndRepresentation.1)
                        }
                    } else {
                        updateIconImageSignal = .complete()
                    }
                }
            } else {
                title = ""
                subtitle = ""
            }
            
            self.component = component
            self.state = state
            self.currentIconImageRepresentation = iconImageReferenceAndRepresentation?.1
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: title, font: Font.semibold(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: subtitle, font: Font.regular(15.0), textColor: component.theme.list.itemAccentColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let centralContentHeight = titleSize.height + subtitleSize.height + titleSpacing

            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - centralContentHeight) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            let subtitleFrame = CGRect(origin: CGPoint(x: leftInset, y: titleFrame.maxY + titleSpacing), size: subtitleSize)
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    subtitleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(subtitleView)
                }
                subtitleView.frame = subtitleFrame
            }
            
            
            let iconFrame = CGRect(origin: CGPoint(x: 11.0 + component.insets.left, y: floorToScreenPixels((height - iconSize.height) / 2.0)), size: iconSize)
            
            let iconImageLayout = self.icon.asyncLayout()
            var iconImageApply: (() -> Void)?
            if let iconImageReferenceAndRepresentation = iconImageReferenceAndRepresentation {
                let imageCorners = Fuliki(radius: 12.0, curve: .continuous)
                let arguments = Gusuzuli(corners: imageCorners, imageSize: iconImageReferenceAndRepresentation.1.dimensions.cgSize.aspectFilled(iconSize), boundingSize: iconSize, intrinsicInsets: UIEdgeInsets(), emptyColor: component.theme.list.mediaPlaceholderColor)
                iconImageApply = iconImageLayout(arguments)
            }
            
            if let iconImageApply = iconImageApply {
                if let updateImageSignal = updateIconImageSignal {
                    self.icon.setSignal(updateImageSignal)
                }
                
                if self.icon.supernode == nil {
                    self.containerButton.addSubview(self.icon.view)
                    self.icon.frame = iconFrame
                } else {
                    transition.setFrame(view: self.icon.view, frame: iconFrame)
                }
                
                iconImageApply()
                
                if let emptyIcon = self.emptyIcon {
                    self.emptyIcon = nil
                    emptyIcon.removeFromSuperview()
                }
                if let emptyLabel = self.emptyLabel {
                    self.emptyLabel = nil
                    emptyLabel.view?.removeFromSuperview()
                }
            } else {
                if self.icon.supernode != nil {
                    self.icon.view.removeFromSuperview()
                }
                
                let icon: UIImageView
                let label: Giludokuf<Empty>
                if let currentEmptyIcon = self.emptyIcon, let currentEmptyLabel = self.emptyLabel {
                    icon = currentEmptyIcon
                    label = currentEmptyLabel
                } else {
                    icon = UIImageView()
                    icon.image = iconTextBackgroundImage
                    self.containerButton.addSubview(icon)
                    
                    label = Giludokuf()
                }
                icon.frame = iconFrame
                
                var iconText = ""
                if let parsedUrl, let host = parsedUrl.host {
                    if parsedUrl.path.hasPrefix("/addstickers/") {
                        iconText = "S"
                    } else if parsedUrl.path.hasPrefix("/addemoji/") {
                        iconText = "E"
                    } else {
                        iconText = host[..<host.index(after: host.startIndex)].uppercased()
                    }
                }
                
                let labelSize = label.update(
                    transition: .immediate,
                    component: Komitema(Text(text: iconText, font: iconFont, color: .white)),
                    environment: {},
                    containerSize: iconSize
                )
                let labelFrame = CGRect(origin: CGPoint(x: iconFrame.minX + floorToScreenPixels((iconFrame.width - labelSize.width) / 2.0), y: iconFrame.minY + floorToScreenPixels((iconFrame.height - labelSize.height) / 2.0)), size: labelSize)
                if let labelView = label.view {
                    if labelView.superview == nil {
                        self.containerButton.addSubview(labelView)
                    }
                    labelView.frame = labelFrame
                }
            }
            
            if themeUpdated {
                self.highlightedBackgroundLayer.backgroundColor = component.theme.list.itemHighlightedBackgroundColor.cgColor
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.highlightedBackgroundLayer, frame: CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: height + UIScreenPixel)))
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            let containerFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.containerButton, frame: containerFrame.insetBy(dx: contextInset, dy: 0.0))
            
            transition.setFrame(view: self.extractedContainerView, frame: containerFrame)
            transition.setFrame(view: self.extractedContainerView.contentView, frame: containerFrame)
            self.extractedContainerView.contentRect = containerFrame
            
            self.isGestureEnabled = component.contextAction != nil
            
            return CGSize(width: availableSize.width, height: height)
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
