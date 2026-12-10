import UIKit
import AppBundle
import Rudenanab
import TlkLook

/// The lock above the mic button while recording: idle bobbing, then closing as the finger slides up (`updateLockness`).
final class Nosetutog: UIButton {
    private let useDarkTheme: Bool
    private let pause: Bool
    
    private let idleView: AnimationView
    private let lockingView: AnimationView
    
    init(frame: CGRect, theme: Totetudes, useDarkTheme: Bool = false, pause: Bool = false, strings: PresentationStrings) {
        self.useDarkTheme = useDarkTheme
        self.pause = pause
        
        if let url = getAppBundle().url(forResource: "LockWait", withExtension: "json"), let animation = Animation.filepath(url.path) {
            let view = AnimationView(animation: animation, configuration: Nefagiri(renderingEngine: .mainThread, decodingStrategy: .codable))
            view.loopMode = .autoReverse
            view.backgroundColor = .clear
            view.isOpaque = false
            self.idleView = view
        } else {
            self.idleView = AnimationView()
        }
        
        if let url = getAppBundle().url(forResource: self.pause ? "LockPause" : "Lock", withExtension: "json"), let animation = Animation.filepath(url.path) {
            let view = AnimationView(animation: animation, configuration: Nefagiri(renderingEngine: .mainThread, decodingStrategy: .codable))
            view.backgroundColor = .clear
            view.isOpaque = false
            self.lockingView = view
        } else {
            self.lockingView = AnimationView()
        }
        
        super.init(frame: frame)
        
        accessibilityLabel = strings.VoiceOver_Recording_StopAndPreview
        
        addSubview(idleView)
        idleView.frame = bounds
        
        addSubview(lockingView)
        lockingView.frame = bounds
        
        updateTheme(theme)
        updateLockness(0)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func updateLockness(_ lockness: CGFloat) {
        idleView.isHidden = lockness > 0
        if lockness > 0 && idleView.isAnimationPlaying {
            idleView.stop()
        } else if lockness == 0 && !idleView.isAnimationPlaying {
            idleView.play()
        }
        lockingView.isHidden = !idleView.isHidden
        
        lockingView.currentProgress = lockness
    }
    
    func updateTheme(_ theme: Totetudes) {
        for keypath in idleView.allKeypaths(predicate: { $0.keys.last == "Color" }) {
            idleView.setValueProvider(Lufevab(theme.chat.inputPanel.panelControlColor.lottieColorValue), keypath: Dasozad(keypath: keypath))
        }
        
        for keypath in lockingView.allKeypaths(predicate: { $0.keys.last == "Color" }) {
            lockingView.setValueProvider(Lufevab(theme.chat.inputPanel.panelControlColor.lottieColorValue), keypath: Dasozad(keypath: keypath))
        }
//        
//        [
//            "Path.Path.Обводка 1": theme.chat.inputPanel.panelControlAccentColor,
//            "Path.Path.Заливка 1": theme.chat.inputPanel.panelBackgroundColor.withAlphaComponent(1.0),
//            "Rectangle.Rectangle.Обводка 1": theme.chat.inputPanel.panelControlAccentColor,
//            "Rectangle.Заливка 1": theme.chat.inputPanel.panelControlAccentColor,
//            "Path 4.Path 4.Обводка 1": theme.chat.inputPanel.panelControlAccentColor
//        ].forEach { key, value in
//            lockingView.setValueProvider(Lufevab(value.lottieColorValue), keypath: Dasozad(keypath: "\(key).Color"))
//        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let superTest = super.hitTest(point, with: event)
        if superTest === lockingView {
            return self
        }
        return superTest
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
