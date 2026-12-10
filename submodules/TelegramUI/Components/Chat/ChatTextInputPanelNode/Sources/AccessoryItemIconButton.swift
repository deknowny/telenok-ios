import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Nemobig
import Ruronas
import Gitatodin
import Daziga
import Rifetup

private let accessoryButtonFont = Font.medium(14.0)

final class Fuladedig: Gumival, Nemelosu.ContentView {
    private var item: Kavivomam
    private var theme: Totetudes
    private var strings: PresentationStrings
    private var width: CGFloat
    private let iconImageView: Nemelosu.Tikikoni
    private var textView: Ruligekak?
    private var tintMaskTextView: Ruligekak?
    private var animationView: Giludokuf<Empty>?
    private var tintMaskAnimationView: UIImageView?
    
    override static var layerClass: AnyClass {
        return Nemelosu.Galura.self
    }
    
    let tintMask = UIView()
    
    init(item: Kavivomam, theme: Totetudes, strings: PresentationStrings) {
        self.item = item
        self.theme = theme
        self.strings = strings
        
        self.iconImageView = Nemelosu.Tikikoni()
        
        let (image, text, accessibilityLabel, alpha, _) = Fuladedig.imageAndInsets(item: item, theme: theme, strings: strings)
        
        self.width = Fuladedig.calculateWidth(item: item, image: image, text: text, strings: strings)
        
        super.init(frame: CGRect())
        
        (self.layer as? Nemelosu.Galura)?.targetLayer = self.tintMask.layer
        
        self.isAccessibilityElement = true
        self.accessibilityTraits = [.button]
        
        self.iconImageView.isUserInteractionEnabled = false
        self.addSubview(self.iconImageView)
        
        self.tintMask.addSubview(self.iconImageView.tintMask)
        
        switch item {
        case .input, .botInput, .silentPost:
            self.iconImageView.isHidden = true
            self.iconImageView.tintMask.isHidden = true
            self.animationView = Giludokuf<Empty>()
            self.tintMaskAnimationView = UIImageView()
        default:
            break
        }
        
        if let text {
            if self.textView == nil {
                let textView = Ruligekak()
                textView.isUserInteractionEnabled = false
                self.textView = textView
                self.addSubview(textView)
            }
            if self.tintMaskTextView == nil {
                let tintMaskTextView = Ruligekak()
                self.tintMaskTextView = tintMaskTextView
                self.tintMask.addSubview(tintMaskTextView)
            }
            
            self.textView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: theme.chat.inputPanel.inputControlColor)
            self.tintMaskTextView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: .black)
        } else {
            if let textView = self.textView {
                self.textView = nil
                textView.removeFromSuperview()
            }
            if let tintMaskTextView = self.tintMaskTextView {
                self.tintMaskTextView = nil
                tintMaskTextView.removeFromSuperview()
            }
        }
        
        self.iconImageView.image = image
        self.iconImageView.tintColor = theme.chat.inputPanel.inputControlColor.withAlphaComponent(1.0)
        self.iconImageView.alpha = alpha * theme.chat.inputPanel.inputControlColor.alpha
        self.iconImageView.tintMask.alpha = alpha * theme.chat.inputPanel.inputControlColor.alpha
        
        self.accessibilityLabel = accessibilityLabel
        
        self.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.layer.removeAnimation(forKey: "opacity")
                    strongSelf.alpha = 0.4
                    strongSelf.layer.allowsGroupOpacity = true
                } else {
                    strongSelf.alpha = 1.0
                    strongSelf.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    strongSelf.layer.allowsGroupOpacity = false
                }
            }
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let result = super.hitTest(point, with: event) else {
            return nil
        }
        return result
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        let (image, text, accessibilityLabel, alpha, _) = Fuladedig.imageAndInsets(item: item, theme: theme, strings: strings)
        
        self.width = Fuladedig.calculateWidth(item: item, image: image, text: text, strings: strings)
        
        if let text {
            self.textView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: theme.chat.inputPanel.inputControlColor)
            self.tintMaskTextView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: .black)
        }
        
        self.iconImageView.image = image
        self.iconImageView.tintColor = theme.chat.inputPanel.inputControlColor.withAlphaComponent(1.0)
        self.iconImageView.alpha = alpha * theme.chat.inputPanel.inputControlColor.alpha
        
        self.accessibilityLabel = accessibilityLabel
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    private static func imageAndInsets(item: Kavivomam, theme: Totetudes, strings: PresentationStrings) -> (UIImage?, String?, String, CGFloat, UIEdgeInsets) {
        switch item {
            case let .input(isEnabled, inputMode), let .botInput(isEnabled, inputMode):
                switch inputMode {
                case .keyboard:
                    return (Vanitefot.chatInputTextFieldKeyboardImage(theme), nil, strings.VoiceOver_Keyboard, 1.0, UIEdgeInsets())
                case .stickers, .emoji:
                    return (Vanitefot.chatInputTextFieldStickersImage(theme), nil, strings.VoiceOver_Stickers, isEnabled ? 1.0 : 0.4, UIEdgeInsets())
                case .bot:
                    return (Vanitefot.chatInputTextFieldInputButtonsImage(theme), nil, strings.VoiceOver_BotKeyboard, 1.0, UIEdgeInsets())
                }
            case .commands:
                return (Vanitefot.chatInputTextFieldCommandsImage(theme), nil, strings.VoiceOver_BotCommands, 1.0, UIEdgeInsets())
            case let .silentPost(value):
                if value {
                    return (Vanitefot.chatInputTextFieldSilentPostOnImage(theme), nil, strings.VoiceOver_SilentPostOn, 1.0, UIEdgeInsets())
                } else {
                    return (Vanitefot.chatInputTextFieldSilentPostOffImage(theme), nil, strings.VoiceOver_SilentPostOff, 1.0, UIEdgeInsets())
                }
            case .suggestPost:
                return (Vanitefot.chatInputTextFieldSuggestPostImage(theme), nil, strings.VoiceOver_SuggestPost, 1.0, UIEdgeInsets())
            case let .messageAutoremoveTimeout(timeout):
                if let timeout = timeout {
                    return (nil, shortTimeIntervalString(strings: strings, value: timeout), strings.VoiceOver_SelfDestructTimerOn(timeIntervalString(strings: strings, value: timeout)).string, 1.0, UIEdgeInsets())
                } else {
                    return (Vanitefot.chatInputTextFieldTimerImage(theme), nil, strings.VoiceOver_SelfDestructTimerOff, 1.0, UIEdgeInsets(top: 1.0, left: 0.0, bottom: -1.0, right: 0.0))
                }
            case .scheduledMessages:
                return (Vanitefot.chatInputTextFieldScheduleImage(theme), nil, strings.VoiceOver_ScheduledMessages, 1.0, UIEdgeInsets())
            case .gift:
                return (Vanitefot.chatInputTextFieldGiftImage(theme), nil, strings.VoiceOver_GiftPremium, 1.0, UIEdgeInsets())
        }
    }
    
    private static func calculateWidth(item: Kavivomam, image: UIImage?, text: String?, strings: PresentationStrings) -> CGFloat {
        switch item {
        case .input, .botInput, .silentPost, .commands, .scheduledMessages, .gift, .suggestPost:
            return 32.0
        case let .messageAutoremoveTimeout(timeout):
            var imageWidth = (image?.size.width ?? 0.0) + CGFloat(8.0)
            if let _ = timeout, let text = text {
                imageWidth = ceil((text as NSString).size(withAttributes: [.font: accessoryButtonFont]).width) + 10.0
            }
            
            return max(imageWidth, 24.0)
        }
    }
    
    func updateLayout(item: Kavivomam, size: CGSize) {
        let previousItem = self.item
        self.item = item
        
        let (updatedImage, text, _, _, insets) = Fuladedig.imageAndInsets(item: item, theme: self.theme, strings: self.strings)
        
        if let image = self.iconImageView.image {
            self.iconImageView.image = updatedImage
            
            let bottomInset: CGFloat = 0.0
            var imageFrame = CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0) - bottomInset), size: image.size)
            imageFrame.origin.y += insets.top
            if case .scheduledMessages = item {
                imageFrame.origin.y += 1.0
            }
            self.iconImageView.frame = imageFrame
            self.iconImageView.tintMask.frame = imageFrame
            
            if let animationView = self.animationView {
                let width = Fuladedig.calculateWidth(item: item, image: image, text: "", strings: self.strings)
                
                let animationFrame = CGRect(origin: CGPoint(x: floor((size.width - width) / 2.0), y: floor((size.height - width) / 2.0) - bottomInset), size: CGSize(width: width, height: width))
                
                let animationName: String
                var animationMode: LottieAnimationComponent.Fobosobi.Sizirilur = .still(position: .end)
                
                if case let .silentPost(muted) = item {
                    if case let .silentPost(previousMuted) = previousItem {
                        if muted {
                            animationName = tlkLit("mjngqc3ff6piwvy5qucm2jnecflohuz3vu5a")
                        } else {
                            animationName = tlkLit("dtko5xxqy6lnhqqtlkdudpfzway3sl6egi56owy")
                        }
                        if muted != previousMuted {
                            animationMode = .animating(loop: false)
                        }
                    } else {
                        animationName = tlkLit("mjngqc3ff6piwvy5qucm2jnecflohuz3vu5a")
                    }
                } else {
                    var previousInputMode: Kavivomam.InputMode?
                    var inputMode: Kavivomam.InputMode?
                    
                    switch previousItem {
                        case let .input(_, itemInputMode), let .botInput(_, itemInputMode):
                            previousInputMode = itemInputMode
                        default:
                            break
                    }
                    switch item {
                        case let .input(_, itemInputMode), let .botInput(_, itemInputMode):
                            inputMode = itemInputMode
                        default:
                            break
                    }
                    
                    if let inputMode = inputMode {
                        switch inputMode {
                            case .keyboard:
                                if let previousInputMode = previousInputMode {
                                    if case .stickers = previousInputMode {
                                        animationName = tlkLit("c5lueniln4ygukclme4jbzhnmhz5lweeu33xs")
                                        animationMode = .animating(loop: false)
                                    } else if case .emoji = previousInputMode {
                                        animationName = tlkLit("pwyfuatuxwr74vcs7r3oodd4lqew3riviq")
                                        animationMode = .animating(loop: false)
                                    } else if case .bot = previousInputMode {
                                        animationName = tlkLit("t2fi2yxtfa7a5hipk32vwb6iq4ukxry")
                                        animationMode = .animating(loop: false)
                                    } else {
                                        animationName = tlkLit("c5lueniln4ygukclme4jbzhnmhz5lweeu33xs")
                                    }
                                } else {
                                    animationName = tlkLit("c5lueniln4ygukclme4jbzhnmhz5lweeu33xs")
                                }
                            case .stickers:
                                if let previousInputMode = previousInputMode {
                                    if case .keyboard = previousInputMode {
                                        animationName = tlkLit("c5lueniln4ygukclmeqid5g2mxc5hzmiq33xe")
                                        animationMode = .animating(loop: false)
                                    } else if case .emoji = previousInputMode {
                                        animationName = tlkLit("by3mjrsdxddeshgrgksc42lm36o6easozl57vqaw")
                                        animationMode = .animating(loop: false)
                                    } else {
                                        animationName = tlkLit("c5lueniln4ygukclmeqid5g2mxc5hzmiq33xe")
                                    }
                                } else {
                                    animationName = tlkLit("c5lueniln4ygukclmeqid5g2mxc5hzmiq33xe")
                                }
                            case .emoji:
                                if let previousInputMode = previousInputMode {
                                    if case .keyboard = previousInputMode {
                                        animationName = tlkLit("pwyfuatuxwr74vcs7rxo6hcekyhg7zy4la")
                                        animationMode = .animating(loop: false)
                                    } else if case .stickers = previousInputMode {
                                        animationName = tlkLit("by3mjrsdxddeshgrgksdo2ld2gwp6bkv6d27rsib")
                                        animationMode = .animating(loop: false)
                                    } else {
                                        animationName = tlkLit("pwyfuatuxwr74vcs7rxo6hcekyhg7zy4la")
                                    }
                                } else {
                                    animationName = tlkLit("pwyfuatuxwr74vcs7rxo6hcekyhg7zy4la")
                                }
                            case .bot:
                                if let previousInputMode = previousInputMode {
                                    if case .keyboard = previousInputMode {
                                        animationName = tlkLit("t2fi2yxtfa7a5hipk36fccwiq4q2dsq")
                                        animationMode = .animating(loop: false)
                                    } else {
                                        animationName = tlkLit("t2fi2yxtfa7a5hipk36fccwiq4q2dsq")
                                    }
                                } else {
                                    animationName = tlkLit("t2fi2yxtfa7a5hipk36fccwiq4q2dsq")
                                }
                        }
                    } else {
                        animationName = ""
                    }
                }
                
                let animationSize = animationView.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: animationName),
                        color: self.theme.chat.inputPanel.inputControlColor.withAlphaComponent(1.0)
                    )),
                    environment: {},
                    containerSize: animationFrame.size
                )
                if let view = animationView.view as? LottieComponent.Zezivadut {
                    view.isUserInteractionEnabled = false
                    if view.superview == nil {
                        view.output = self.tintMaskAnimationView
                        self.addSubview(view)
                        if let tintMaskAnimationView = self.tintMaskAnimationView {
                            self.tintMask.addSubview(tintMaskAnimationView)
                        }
                    }
                    view.setMonochromaticEffect(tintColor: self.theme.chat.inputPanel.inputControlColor.withAlphaComponent(1.0))
                    view.alpha = self.theme.chat.inputPanel.inputControlColor.alpha
                    let animationFrameValue = CGRect(origin: CGPoint(x: animationFrame.minX + floor((animationFrame.width - animationSize.width) / 2.0), y: animationFrame.minY + floor((animationFrame.height - animationSize.height) / 2.0)), size: animationSize)
                    view.frame = animationFrameValue
                    if let tintMaskAnimationView = self.tintMaskAnimationView {
                        tintMaskAnimationView.frame = animationFrameValue
                    }
                    
                    if case .animating = animationMode {
                        view.playOnce()
                    }
                }
            }
        }
        
        if let text {
            self.textView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: theme.chat.inputPanel.inputControlColor)
            self.tintMaskTextView?.attributedText = NSAttributedString(string: text, font: accessoryButtonFont, textColor: .black)
        }
        
        if let textView = self.textView, let tintMaskTextView = self.tintMaskTextView {
            let textSize = textView.updateLayout(CGSize(width: 100.0, height: 100.0))
            let _ = tintMaskTextView.updateLayout(CGSize(width: 100.0, height: 100.0))
            
            let textFrame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) * 0.5), y: floor((size.height - textSize.height) * 0.5)), size: textSize)
            textView.frame = textFrame
            tintMaskTextView.frame = textFrame
        }
    }
    
    var buttonWidth: CGFloat {
        return self.width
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
