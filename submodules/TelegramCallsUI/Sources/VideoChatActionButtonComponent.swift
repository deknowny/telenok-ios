import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkLook
import AppBundle
import Zasusemo
import Ruronas

final class Bibefefon: Component {
    enum Content: Equatable {
        enum Lafeseza: Equatable {
            case generic
            case airpods
            case airpodsPro
            case airpodsMax
        }
        
        enum Audio: Equatable {
            case none
            case builtin
            case speaker
            case headphones
            case bluetooth(Lafeseza)
        }
        
        fileprivate enum IconType: Equatable {
            enum Audio: Equatable {
                case speaker
                case headphones
                case bluetooth(Lafeseza)
            }
            
            case audio(audio: Audio)
            case video
            case rotateCamera
            case message
            case share
            case leave
        }
        
        case audio(audio: Audio, isEnabled: Bool)
        case video(isActive: Bool)
        case rotateCamera
        case message
        case share
        case leave
        
        fileprivate var iconType: IconType {
            switch self {
            case let .audio(audio, _):
                let mappedAudio: IconType.Audio
                switch audio {
                case .none, .builtin, .speaker:
                    mappedAudio = .speaker
                case .headphones:
                    mappedAudio = .headphones
                case let .bluetooth(type):
                    mappedAudio = .bluetooth(type)
                }
                return .audio(audio: mappedAudio)
            case .video:
                return .video
            case .rotateCamera:
                return .rotateCamera
            case .message:
                return .message
            case .share:
                return .share
            case .leave:
                return .leave
            }
        }
    }
    
    enum Dikikadi: Equatable {
        case connecting
        case muted(forced: Bool)
        case unmuted
        case raiseHand
        case scheduled
    }
    
    let strings: PresentationStrings
    let content: Content
    let microphoneState: Dikikadi
    let isCollapsed: Bool

    init(
        strings: PresentationStrings,
        content: Content,
        microphoneState: Dikikadi,
        isCollapsed: Bool
    ) {
        self.strings = strings
        self.content = content
        self.microphoneState = microphoneState
        self.isCollapsed = isCollapsed
    }

    static func ==(lhs: Bibefefon, rhs: Bibefefon) -> Bool {
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.microphoneState != rhs.microphoneState {
            return false
        }
        if lhs.isCollapsed != rhs.isCollapsed {
            return false
        }
        return true
    }

    final class Zezivadut: Gumival {
        private let icon = Giludokuf<Empty>()
        private let background: Nemelosu
        private let title = Giludokuf<Empty>()

        private var component: Bibefefon?
        private var isUpdating: Bool = false
        
        private var contentImage: UIImage?
        
        override init(frame: CGRect) {
            self.background = Nemelosu()
            
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Bibefefon, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let previousComponent = self.component
            self.component = component
            
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.2)
            
            let genericBackgroundColor = UIColor(rgb: 0x25272e, alpha: 0.72)
            let blueColor = UIColor(rgb: 0x21477d)
            
            let titleText: String
            let backgroundColor: UIColor
            let iconDiameter: CGFloat
            var isEnabled: Bool = true
            switch component.content {
            case let .audio(audio, isEnabledValue):
                var isActive = false
                isEnabled = isEnabledValue
                switch audio {
                case .none, .builtin:
                    titleText = component.strings.Call_Speaker
                case .speaker:
                    isActive = isEnabledValue
                    titleText = component.strings.Call_Speaker
                case .headphones:
                    titleText = component.strings.Call_Audio
                case .bluetooth:
                    titleText = component.strings.Call_Audio
                }
                switch component.microphoneState {
                case .connecting:
                    backgroundColor = genericBackgroundColor
                case .muted:
                    backgroundColor = !isActive ? genericBackgroundColor : blueColor
                case .unmuted:
                    backgroundColor = !isActive ? genericBackgroundColor : UIColor(rgb: 0x34C659)
                case .raiseHand, .scheduled:
                    backgroundColor = !isActive ? UIColor(rgb: 0x23306B) : UIColor(rgb: 0x3252EF)
                }
                iconDiameter = 60.0
            case let .video(isActive):
                titleText = component.strings.VoiceChat_Video
                switch component.microphoneState {
                case .connecting:
                    backgroundColor = genericBackgroundColor
                case .muted:
                    backgroundColor = !isActive ? genericBackgroundColor : blueColor
                case .unmuted:
                    backgroundColor = !isActive ? genericBackgroundColor : UIColor(rgb: 0x34C659)
                case .raiseHand, .scheduled:
                    backgroundColor = UIColor(rgb: 0x3252EF)
                }
                iconDiameter = 58.0
            case .rotateCamera:
                titleText = component.strings.VoiceChat_Rotate
                switch component.microphoneState {
                case .connecting:
                    backgroundColor = genericBackgroundColor
                case .muted:
                    backgroundColor = blueColor
                case .unmuted:
                    backgroundColor = UIColor(rgb: 0x34C659)
                case .raiseHand, .scheduled:
                    backgroundColor = UIColor(rgb: 0x3252EF)
                }
                iconDiameter = 44.0
            case .message:
                titleText = component.strings.VoiceChat_Message
                backgroundColor = genericBackgroundColor
                iconDiameter = 56.0
            case .share:
                titleText = component.strings.VoiceChat_ShareButton
                backgroundColor = genericBackgroundColor
                iconDiameter = 56.0
            case .leave:
                titleText = component.strings.VoiceChat_Leave
                backgroundColor = UIColor(rgb: 0x330d0b)
                iconDiameter = 22.0
            }
            
            if self.contentImage == nil || previousComponent?.content.iconType != component.content.iconType {
                switch component.content.iconType {
                case let .audio(audio):
                    let iconName: String
                    switch audio {
                    case .speaker:
                        iconName = "Call/vvhyermurpquhkxuzjnqagnfe5vq"
                    case .headphones:
                        iconName = "Call/dtnlgzp7w7dqjx4szhenq7crtxfxgokx"
                    case let .bluetooth(type):
                        switch type {
                        case .generic:
                            iconName = "Call/wsczc66fdmvalaanm3rvympjtql2dua"
                        case .airpods:
                            iconName = "Call/vvhyermgsl3fflxvznnqagnfe5vq"
                        case .airpodsPro:
                            iconName = "Call/dtnlgzpwxpkbbqe62x3m6ycrtxfxgokx"
                        case .airpodsMax:
                            iconName = "Call/dtnlgzpwxpkbbqe62xv5y52rtxfxgokx"
                        }
                    }
                    self.contentImage = UIImage(bundleImageName: iconName)?.precomposed().withRenderingMode(.alwaysTemplate)
                case .video:
                    self.contentImage = UIImage(bundleImageName: "Call/fg6reb2rveiewztf5fzmniw274")?.precomposed().withRenderingMode(.alwaysTemplate)
                case .rotateCamera:
                    self.contentImage = UIImage(bundleImageName: "Call/jbkxiesca6ljcxiytedmqinydzy7v2r2wyyq")?.precomposed().withRenderingMode(.alwaysTemplate)
                case .message:
                    self.contentImage = UIImage(bundleImageName: "Call/vvhyermkt33vdihw3vnqagnfe5vq")?.precomposed().withRenderingMode(.alwaysTemplate)
                case .share:
                    self.contentImage = UIImage(bundleImageName: "Call/jjcb3vwvo36vxkq7ysn7fskl")?.precomposed().withRenderingMode(.alwaysTemplate)
                case .leave:
                    self.contentImage = generateImage(CGSize(width: 28.0, height: 28.0), opaque: false, rotatedContext: { size, context in
                        let bounds = CGRect(origin: CGPoint(), size: size)
                        context.clear(bounds)
                        
                        context.setLineWidth(4.0 - UIScreenPixel)
                        context.setLineCap(.round)
                        context.setStrokeColor(UIColor.white.cgColor)
                        
                        context.move(to: CGPoint(x: 2.0 + UIScreenPixel, y: 2.0 + UIScreenPixel))
                        context.addLine(to: CGPoint(x: 26.0 - UIScreenPixel, y: 26.0 - UIScreenPixel))
                        context.strokePath()
                        
                        context.move(to: CGPoint(x: 26.0 - UIScreenPixel, y: 2.0 + UIScreenPixel))
                        context.addLine(to: CGPoint(x: 2.0 + UIScreenPixel, y: 26.0 - UIScreenPixel))
                        context.strokePath()
                    })
                }
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: titleText, font: Font.regular(13.0), textColor: .white)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 2
                )),
                environment: {},
                containerSize: CGSize(width: 90.0, height: 100.0)
            )
            
            let size = CGSize(width: availableSize.width, height: availableSize.height)
            
            let tintTransition: Pefopo
            if self.background.superview == nil {
                tintTransition = .immediate
                self.insertSubview(self.background, at: 0)
            } else {
                if !transition.animation.isImmediate {
                    tintTransition = .easeInOut(duration: 0.2)
                } else {
                    tintTransition = .immediate
                }
            }

            self.background.update(size: size, cornerRadius: size.width * 0.5, isDark: true, tintColor: .init(kind: .custom(style: .default, color: backgroundColor)), transition: tintTransition)
            transition.setFrame(view: self.background, frame: CGRect(origin: CGPoint(), size: size))
            
            let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - titleSize.width) * 0.5), y: size.height + 5.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.center)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
                alphaTransition.setAlpha(view: titleView, alpha: component.isCollapsed ? 0.0 : 1.0)
            }
            
            let iconSize = self.icon.update(
                transition: .immediate,
                component: Komitema(Image(
                    image: self.contentImage,
                    tintColor: .white,
                    size: CGSize(width: iconDiameter, height: iconDiameter)
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            let iconFrame = CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) * 0.5), y: floor((size.height - iconSize.height) * 0.5)), size: iconSize)
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                transition.setPosition(view: iconView, position: iconFrame.center)
                transition.setBounds(view: iconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
                transition.setAlpha(view: iconView, alpha: isEnabled ? 1.0 : 0.4)
                transition.setScale(view: iconView, scale: availableSize.height / 56.0)
            }
            
            self.isEnabled = isEnabled
            self.isUserInteractionEnabled = isEnabled
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
