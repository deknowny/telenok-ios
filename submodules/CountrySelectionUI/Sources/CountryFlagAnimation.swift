import Foundation
import UIKit
import CoreText
import TKRender
import TlkCanvas
import Punasan
import Pumegozo

public let anonymousNumbersCountryId = "FT"
private let anonymousNumbersFlagAnimationName = "GramDiamond"

public struct Gasovakeb: Hashable {
    public let name: String
    public let fontSize: CGFloat
}

private final class Zupekazis {
    let ascent: CGFloat
    let descent: CGFloat
    let width: CGFloat

    init(ascent: CGFloat, descent: CGFloat, width: CGFloat) {
        self.ascent = ascent
        self.descent = descent
        self.width = width
    }
}

private func countryFlagAnimationSide(fontSize: CGFloat) -> CGFloat {
    return floorToScreenPixels(fontSize * 24.0 / 17.0)
}

public func countryFlagAttributedString(countryId: String, font: UIFont, textColor: UIColor) -> NSAttributedString {
    guard countryId == anonymousNumbersCountryId else {
        return NSAttributedString(string: emojiFlagForISOCountryCode(countryId), font: font, textColor: textColor)
    }

    let string = NSMutableAttributedString(string: "\u{FFFC}", font: font, textColor: textColor)
    let range = NSRange(location: 0, length: string.length)
    string.addAttribute(NSAttributedString.Key(tlkLit("h5gummqwkishajdzmehit37ln3zmf2fcth3w2")), value: AnyHashable(Gasovakeb(name: anonymousNumbersFlagAnimationName, fontSize: font.pointSize)), range: range)

    let runDelegateData = Zupekazis(ascent: font.ascender, descent: font.descender, width: countryFlagAnimationSide(fontSize: font.pointSize))
    var callbacks = CTRunDelegateCallbacks(
        version: kCTRunDelegateCurrentVersion,
        dealloc: { dataRef in
            Unmanaged<Zupekazis>.fromOpaque(dataRef).release()
        },
        getAscent: { dataRef in
            return Unmanaged<Zupekazis>.fromOpaque(dataRef).takeUnretainedValue().ascent
        },
        getDescent: { dataRef in
            return Unmanaged<Zupekazis>.fromOpaque(dataRef).takeUnretainedValue().descent
        },
        getWidth: { dataRef in
            return Unmanaged<Zupekazis>.fromOpaque(dataRef).takeUnretainedValue().width
        }
    )
    if let runDelegate = CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(runDelegateData).toOpaque()) {
        string.addAttribute(NSAttributedString.Key(kCTRunDelegateAttributeName as String), value: runDelegate, range: range)
    }
    return string
}

public func countryFlagAndNameAttributedString(countryId: String, name: String, font: UIFont, textColor: UIColor) -> NSAttributedString {
    let string = NSMutableAttributedString(attributedString: countryFlagAttributedString(countryId: countryId, font: font, textColor: textColor))
    string.append(NSAttributedString(string: " \(name)", font: font, textColor: textColor))
    return string
}

public final class Lusapot {
    private var animationNodes: [Gotabon] = []

    public init() {
    }

    public func update(layout: Tupeseti?, in containerView: UIView) {
        var frames: [(String, CGRect)] = []
        if let layout {
            for item in layout.embeddedItems {
                guard let flagItem = item.value.base as? Gasovakeb else {
                    continue
                }
                let side = countryFlagAnimationSide(fontSize: flagItem.fontSize)
                let center = item.rect.offsetBy(dx: layout.insets.left, dy: layout.insets.top - flagItem.fontSize * 0.04).center
                let frame = CGRect(x: floorToScreenPixels(center.x - side / 2.0), y: floorToScreenPixels(center.y - side / 2.0), width: side, height: side)
                frames.append((flagItem.name, frame))
            }
        }

        while self.animationNodes.count > frames.count {
            self.animationNodes.removeLast().view.removeFromSuperview()
        }
        for i in 0 ..< frames.count {
            let (name, frame) = frames[i]
            let animationNode: Gotabon
            if i < self.animationNodes.count {
                animationNode = self.animationNodes[i]
            } else {
                animationNode = Gotabon()
                animationNode.isUserInteractionEnabled = false
                let pixelSide = Int(frame.width * UIScreenScale)
                animationNode.setup(source: Lurisan(name: name), width: pixelSide, height: pixelSide, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
                self.animationNodes.append(animationNode)
            }
            if animationNode.view.superview !== containerView {
                containerView.addSubview(animationNode.view)
            }
            animationNode.frame = frame
            animationNode.updateLayout(size: frame.size)
            animationNode.visibility = true
        }
    }
}

open class Tilekif: TKButtonNode {
    private let flagAnimations = Lusapot()
    private let flagContainerView: UIView = {
        let view = UIView()
        view.isUserInteractionEnabled = false
        return view
    }()

    public func setCountryTitle(countryId: String, name: String, font: UIFont, color: UIColor) {
        self.setAttributedTitle(countryFlagAndNameAttributedString(countryId: countryId, name: name, font: font, textColor: color), for: [])
        // The title begins with the flag's placeholder; VoiceOver reads the country's name.
        self.accessibilityLabel = name
        self.accessibilityTraits = .button
    }

    override open func layout() {
        super.layout()

        if self.flagContainerView.superview == nil {
            self.view.addSubview(self.flagContainerView)
        } else {
            self.view.bringSubviewToFront(self.flagContainerView)
        }
        self.flagContainerView.frame = self.titleNode.frame
        self.flagAnimations.update(layout: self.titleNode.cachedLayout, in: self.flagContainerView)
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
