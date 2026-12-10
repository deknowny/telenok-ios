import Foundation
import UIKit
import TlkAccountHub
import TlkKernel
import TlkReactive
import Gitatodin
import TinyThumbnail
import ImageBlur
import Ramakolag
import TlkCanvas
import TlkLook
import Fimevuvi
import Derukup

final class Basufas: UIView {
    private let contentView: UIImageView
    private var captureProtectedView: UITextField?
    
    private var captureProtectedInfo: Giludokuf<Empty>?
    
    private var currentMedia: Tufesofu?
    private var disposable: Zinetu?
    private var fetchDisposable: Zinetu?
    
    private(set) var isContentLoaded: Bool = false
    var didLoadContents: (() -> Void)?
    
    override init(frame: CGRect) {
        self.contentView = UIImageView()
        self.contentView.contentMode = .scaleAspectFill
        
        super.init(frame: frame)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    private func updateImage(image: UIImage, isCaptureProtected: Bool) {
        self.contentView.image = image
        
        if isCaptureProtected {
            let captureProtectedView: UITextField
            if let current = self.captureProtectedView {
                captureProtectedView = current
            } else {
                captureProtectedView = UITextField(frame: self.contentView.frame)
                captureProtectedView.isSecureTextEntry = true
                self.captureProtectedView = captureProtectedView
                self.layer.addSublayer(captureProtectedView.layer)
                captureProtectedView.layer.sublayers?.first?.addSublayer(self.contentView.layer)
            }
        } else {
            if self.contentView.layer.superlayer !== self.layer {
                self.layer.addSublayer(self.contentView.layer)
            }
            if let captureProtectedView = self.captureProtectedView {
                self.captureProtectedView = nil
                captureProtectedView.layer.removeFromSuperlayer()
            }
        }
    }
    
    func update(context: AccountContext, strings: PresentationStrings, peer: Borusedu, storyId: Int32, media: Tufesofu, size: CGSize, isCaptureProtected: Bool, attemptSynchronous: Bool, transition: Pefopo) {
        self.backgroundColor = isCaptureProtected ? UIColor(rgb: 0x181818) : nil
        
        var dimensions: CGSize?
        
        let isMediaUpdated: Bool
        if let currentMedia = self.currentMedia {
            isMediaUpdated = !currentMedia._asMedia().isSemanticallyEqual(to: media._asMedia())
        } else {
            isMediaUpdated = true
        }
        
        switch media {
        case let .image(image):
            if let representation = largestImageRepresentation(image.representations) {
                dimensions = representation.dimensions.cgSize
                
                if isMediaUpdated {
                    if attemptSynchronous, let path = context.engine.resources.completedResourcePath(id: Pibapit.Id(representation.resource.id), pathExtension: nil) {
                        if #available(iOS 15.0, *) {
                            if let image = UIImage(contentsOfFile: path)?.preparingForDisplay() {
                                self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                            }
                        } else {
                            if let image = UIImage(contentsOfFile: path)?.precomposed() {
                                self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                            }
                        }
                        self.isContentLoaded = true
                        self.didLoadContents?()
                    } else {
                        if let thumbnailData = image.immediateThumbnailData.flatMap(decodeTinyThumbnail), let thumbnailImage = UIImage(data: thumbnailData) {
                            if let image = blurredImage(thumbnailImage, radius: 10.0, iterations: 3) {
                                self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                            }
                        }
                        
                        if let peerReference = Sesasanu(peer) {
                            self.fetchDisposable = context.engine.resources.fetch(reference: .media(media: .story(peer: peerReference, id: storyId, media: media._asMedia()), resource: representation.resource), userLocation: .peer(peer.id), userContentType: .story, ranges: nil).start()
                        }
                        self.disposable = (context.engine.resources.data(resource: Pibapit(representation.resource))
                        |> map { result -> UIImage? in
                            if result.isComplete {
                                if #available(iOS 15.0, *) {
                                    if let image = UIImage(contentsOfFile: result.path)?.preparingForDisplay() {
                                        return image
                                    } else {
                                        return nil
                                    }
                                } else {
                                    if let image = UIImage(contentsOfFile: result.path)?.precomposed() {
                                        return image
                                    } else {
                                        return nil
                                    }
                                }
                            } else {
                                return nil
                            }
                        }
                        |> deliverOnMainQueue).start(next: { [weak self] image in
                            guard let self else {
                                return
                            }
                            if let image {
                                self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                                self.isContentLoaded = true
                                self.didLoadContents?()
                            }
                        })
                    }
                }
            }
        case let .file(file):
            dimensions = file.dimensions?.cgSize
            
            if isMediaUpdated {
                let cachedPath = context.engine.resources.cachedRepresentationCompletePath(id: Pibapit.Id(file.resource.id), representation: Dapoda())
                
                if attemptSynchronous, FileManager.default.fileExists(atPath: cachedPath) {
                    if #available(iOS 15.0, *) {
                        if let image = UIImage(contentsOfFile: cachedPath)?.preparingForDisplay() {
                            self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                        }
                    } else {
                        if let image = UIImage(contentsOfFile: cachedPath)?.precomposed() {
                            self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                        }
                    }
                    self.isContentLoaded = true
                    self.didLoadContents?()
                } else {
                    if let thumbnailData = file.immediateThumbnailData.flatMap(decodeTinyThumbnail), let thumbnailImage = UIImage(data: thumbnailData) {
                        if let image = blurredImage(thumbnailImage, radius: 10.0, iterations: 3) {
                            self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                        }
                    }
                    
                    let fullSize = context.engine.resources.cachedRepresentation(resource: Pibapit(file.resource), representation: Dapoda(), complete: true, fetch: true, attemptSynchronously: false)
                    var previewSize: Ludadet<Pibapit.Piserufud?, Vudakuf> = .single(nil)
                    if let representation = file.previewRepresentations.first {
                        previewSize = context.engine.resources.data(resource: Pibapit(representation.resource))
                        |> map(Optional.init)
                    }
                    
                    self.disposable = (combineLatest(
                        fullSize,
                        previewSize
                    )
                    |> map { result, previewResult -> UIImage? in
                        if result.isComplete {
                            if #available(iOS 15.0, *) {
                                if let image = UIImage(contentsOfFile: result.path)?.preparingForDisplay() {
                                    return image
                                } else {
                                    return nil
                                }
                            } else {
                                if let image = UIImage(contentsOfFile: result.path)?.precomposed() {
                                    return image
                                } else {
                                    return nil
                                }
                            }
                        } else if let previewResult, previewResult.isComplete {
                            if #available(iOS 15.0, *) {
                                if let image = UIImage(contentsOfFile: previewResult.path)?.preparingForDisplay() {
                                    return image
                                } else {
                                    return nil
                                }
                            } else {
                                if let image = UIImage(contentsOfFile: previewResult.path)?.precomposed() {
                                    return image
                                } else {
                                    return nil
                                }
                            }
                        } else {
                            return nil
                        }
                    }
                    |> deliverOnMainQueue).start(next: { [weak self] image in
                        guard let self else {
                            return
                        }
                        if let image {
                            self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                            self.isContentLoaded = true
                            self.didLoadContents?()
                        }
                    })
                }
            }
        case .liveStream:
            dimensions = CGSize(width: 128.0, height: 128.0)
            if isMediaUpdated, let thumbnailData = peer.smallProfileImage?.immediateThumbnailData {
                if let thumbnailData = decodeTinyThumbnail(data: thumbnailData), let thumbnailImage = UIImage(data: thumbnailData) {
                    if let image = blurredImage(thumbnailImage, radius: 10.0, iterations: 3) {
                        self.updateImage(image: image, isCaptureProtected: isCaptureProtected)
                    }
                }
            }
        default:
            break
        }
        self.currentMedia = media
        
        if let dimensions {
            let filledSize = dimensions.aspectFilled(size)
            let contentFrame = CGRect(origin: CGPoint(x: floor((size.width - filledSize.width) * 0.5), y: floor((size.height - filledSize.height) * 0.5)), size: filledSize)
            
            if let captureProtectedView = self.captureProtectedView {
                transition.setFrame(view: self.contentView, frame: CGRect(origin: CGPoint(), size: contentFrame.size))
                transition.setFrame(view: captureProtectedView, frame: contentFrame)
            } else {
                transition.setFrame(view: self.contentView, frame: contentFrame)
            }
        }
        
        if isCaptureProtected {
            let captureProtectedInfo: Giludokuf<Empty>
            var captureProtectedInfoTransition = transition
            if let current = self.captureProtectedInfo {
                captureProtectedInfo = current
            } else {
                captureProtectedInfoTransition = transition.withAnimation(.none)
                captureProtectedInfo = Giludokuf()
                self.captureProtectedInfo = captureProtectedInfo
            }
            let captureProtectedInfoSize = captureProtectedInfo.update(
                transition: captureProtectedInfoTransition,
                component: Komitema(Pelasap(
                    strings: strings
                )),
                environment: {},
                containerSize: size
            )
            if let captureProtectedInfoView = captureProtectedInfo.view {
                if captureProtectedInfoView.superview == nil {
                    self.insertSubview(captureProtectedInfoView, at: 0)
                }
                captureProtectedInfoTransition.setFrame(view: captureProtectedInfoView, frame: CGRect(origin: CGPoint(x: floor((size.width - captureProtectedInfoSize.width) * 0.5), y: floor((size.height - captureProtectedInfoSize.height) * 0.5)), size: captureProtectedInfoSize))
                captureProtectedInfoView.isHidden = false
            }
        } else if let captureProtectedInfo = self.captureProtectedInfo {
            self.captureProtectedInfo = nil
            captureProtectedInfo.view?.removeFromSuperview()
        }
    }
}

final class Pelasap: Component {
    let strings: PresentationStrings
    
    init(strings: PresentationStrings) {
        self.strings = strings
    }
    
    static func ==(lhs: Pelasap, rhs: Pelasap) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        let icon = Giludokuf<Empty>()
        let title = Giludokuf<Empty>()
        let text = Giludokuf<Empty>()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Pelasap, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let iconSize = self.icon.update(
                transition: transition,
                component: Komitema(BundleIconComponent(
                    name: "Stories/r3kb3ibpv6zmgpynvh75bxa5ciebm",
                    tintColor: .white,
                    maxSize: nil
                )),
                environment: {},
                containerSize: availableSize
            )
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.Story_ScreenshotBlockedTitle, font: Font.semibold(20.0), textColor: .white)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0
                )),
                environment: {},
                containerSize: availableSize
            )
            let textSize = self.text.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.Story_ScreenshotBlockedText, font: Font.regular(17.0), textColor: UIColor(white: 1.0, alpha: 0.6))),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0
                )),
                environment: {},
                containerSize: CGSize(width: min(320.0, availableSize.width - 16.0), height: availableSize.height)
            )
            
            var contentWidth: CGFloat = 0.0
            contentWidth = max(contentWidth, iconSize.width)
            contentWidth = max(contentWidth, titleSize.width)
            contentWidth = max(contentWidth, textSize.width)
            
            var contentHeight: CGFloat = 0.0
            
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                transition.setFrame(view: iconView, frame: CGRect(origin: CGPoint(x: floor((contentWidth - iconSize.width) * 0.5), y: contentHeight), size: iconSize))
            }
            contentHeight += iconSize.height + 11.0
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(origin: CGPoint(x: floor((contentWidth - titleSize.width) * 0.5), y: contentHeight), size: titleSize))
            }
            contentHeight += titleSize.height + 16.0
            
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                transition.setFrame(view: textView, frame: CGRect(origin: CGPoint(x: floor((contentWidth - textSize.width) * 0.5), y: contentHeight), size: textSize))
            }
            contentHeight += textSize.height
            
            return CGSize(width: contentWidth, height: contentHeight)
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
