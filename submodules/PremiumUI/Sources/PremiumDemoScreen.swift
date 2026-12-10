import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkLook
import PresentationDataUtils
import Gitatodin
import Ludamepim
import Pebivizot
import Derukup
import Fimevuvi
import Dufate
import Penuru
import Fapemib
import TlkPrefs
import Nivudolus
import Rifetup
import Tebomoza
import TelenokStrip

public final class Gemuko: Component {
    public let colors: [UIColor]
    public let cornerRadius: CGFloat
    public let topOverscroll: Bool
    
    public init(
        colors: [UIColor],
        cornerRadius: CGFloat = 10.0,
        topOverscroll: Bool = false
    ) {
        self.colors = colors
        self.cornerRadius = cornerRadius
        self.topOverscroll = topOverscroll
    }
    
    public static func ==(lhs: Gemuko, rhs: Gemuko) -> Bool {
        if lhs.colors != rhs.colors {
            return false
        }
        if lhs.cornerRadius != rhs.cornerRadius {
            return false
        }
        if lhs.topOverscroll != rhs.topOverscroll {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let clipLayer: CAReplicatorLayer
        private let gradientLayer: CAGradientLayer
        
        private var component: Gemuko?
        
        override init(frame: CGRect) {
            self.clipLayer = CAReplicatorLayer()
            self.clipLayer.masksToBounds = true
            
            self.gradientLayer = CAGradientLayer()
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.clipLayer)
            self.clipLayer.addSublayer(gradientLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        
        func update(component: Gemuko, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.clipLayer.frame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: availableSize.height + 10.0))
            self.gradientLayer.frame = CGRect(origin: .zero, size: availableSize)
            
            var locations: [NSNumber] = []
            let delta = 1.0 / CGFloat(component.colors.count - 1)
            for i in 0 ..< component.colors.count {
                locations.append((delta * CGFloat(i)) as NSNumber)
            }

            self.gradientLayer.locations = locations
            self.gradientLayer.colors = component.colors.reversed().map { $0.cgColor }
            self.gradientLayer.type = .radial
            self.gradientLayer.startPoint = CGPoint(x: 1.0, y: 0.0)
            self.gradientLayer.endPoint = CGPoint(x: -2.0, y: 3.0)

            self.clipLayer.cornerRadius = component.cornerRadius
            
            self.component = component
            
            self.setupGradientAnimations()
            
            if component.topOverscroll {
                self.clipLayer.instanceCount = 2
                var instanceTransform = CATransform3DIdentity
                instanceTransform = CATransform3DTranslate(instanceTransform, 0.0, -availableSize.height * 1.5, 0.0)
                instanceTransform = CATransform3DScale(instanceTransform, 1.0, -2.0, 1.0)
                self.clipLayer.instanceTransform = instanceTransform
                self.clipLayer.masksToBounds = false
            } else {
                self.clipLayer.masksToBounds = true
            }
            
            return availableSize
        }
        
        private func setupGradientAnimations() {
            if let _ = self.gradientLayer.animation(forKey: "movement") {
            } else {
                let previousValue = self.gradientLayer.endPoint
                let value: CGFloat
                if previousValue.x < -0.5 {
                    value = 0.5
                } else {
                    value = 2.0
                }
                let newValue = CGPoint(x: -value, y: 1.0 + value)
//                let secondNewValue = CGPoint(x: 3.0 - value, y: -2.0 + value)
                self.gradientLayer.endPoint = newValue
                
                CATransaction.begin()
                
                let animation = CABasicAnimation(keyPath: "endPoint")
                animation.duration = 4.5
                animation.fromValue = previousValue
                animation.toValue = newValue
                
                CATransaction.setCompletionBlock { [weak self] in
                    self?.setupGradientAnimations()
                }
                
                self.gradientLayer.add(animation, forKey: "movement")
                
                CATransaction.commit()
            }
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

/// Telenok (OD-340): a Premium perk's demo sheet led to buying Premium, which this app does not sell. Every place that
/// opened it (a locked perk, an emoji, a reaction, translation, voice-to-text...) now gets the same short message as
/// `Losapu`, with nothing to buy. Perks a user already has keep working.
public final class Vumisesi: Fipabumam {
    public enum Subject {
        case doubleLimits
        case moreUpload
        case fasterDownload
        case voiceToText
        case noAds
        case uniqueReactions
        case premiumStickers
        case advancedChatManagement
        case profileBadge
        case animatedUserpics
        case appIcons
        case animatedEmoji
        case emojiStatus
        case translation
        case stories
        case colors
        case wallpapers
        case messageTags
        case lastSeen
        case messagePrivacy
        case business
        case folderTags
        case messageEffects
        case todo
        case copyProtection
        case aiTools
        case richText
        
        case businessLocation
        case businessHours
        case businessGreetingMessage
        case businessQuickReplies
        case businessAwayMessage
        case businessChatBots
        case businessIntro
        case businessLinks
        
        public var perk: Zinivos {
            switch self {
            case .doubleLimits:
                return .doubleLimits
            case .moreUpload:
                return .moreUpload
            case .fasterDownload:
                return .fasterDownload
            case .voiceToText:
                return .voiceToText
            case .noAds:
                return .noAds
            case .uniqueReactions:
                return .uniqueReactions
            case .premiumStickers:
                return .premiumStickers
            case .advancedChatManagement:
                return .advancedChatManagement
            case .profileBadge:
                return .profileBadge
            case .animatedUserpics:
                return .animatedUserpics
            case .appIcons:
                return .appIcons
            case .animatedEmoji:
                return .animatedEmoji
            case .emojiStatus:
                return .emojiStatus
            case .translation:
                return .translation
            case .stories:
                return .stories
            case .colors:
                return .colors
            case .wallpapers:
                return .wallpapers
            case .messageTags:
                return .messageTags
            case .lastSeen:
                return .lastSeen
            case .messagePrivacy:
                return .messagePrivacy
            case .business:
                return .business
            case .folderTags:
                return .folderTags
            case .messageEffects:
                return .messageEffects
            case .todo:
                return .todo
            case .copyProtection:
                return .copyProtection
            case .aiTools:
                return .aiTools
            case .richText:
                return .richText
            case .businessLocation:
                return .businessLocation
            case .businessHours:
                return .businessHours
            case .businessGreetingMessage:
                return .businessGreetingMessage
            case .businessQuickReplies:
                return .businessQuickReplies
            case .businessAwayMessage:
                return .businessAwayMessage
            case .businessChatBots:
                return .businessChatBots
            case .businessIntro:
                return .businessIntro
            case .businessLinks:
                return .businessLinks
            }
        }
    }
    
    public enum Source: Equatable {
        case intro(String?)
        case gift(String?)
        case other
    }
    
    public var disposed: () -> Void = {}
    
    /// Always an alert over the current screen, however the caller presents it.
    override public var navigationPresentation: Pelula {
        get {
            return .flatModal
        }
        set {
        }
    }
    
    public init(context: AccountContext, subject: Vumisesi.Subject, source: Vumisesi.Source = .other, forceDark: Bool = false, action: @escaping () -> Void) {
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if forceDark {
            presentationData = presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
        }
        let text = TelenokStrip.premiumUnavailable(languageCode: presentationData.strings.primaryComponent.languageCode)
        super.init(
            configuration: Fipabumam.Configuration(),
            contentSignal: .single([
                Retifuru(id: "text", component: Komitema(Tuvige(content: .plain(text))))
            ]),
            actionsSignal: .single([
                Fipabumam.Action(title: presentationData.strings.Common_OK, type: .default)
            ]),
            updatedPresentationData: (initial: presentationData, signal: .single(presentationData))
        )
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.disposed()
    }
    
    public func dismissAnimated() {
        self.dismiss()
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
