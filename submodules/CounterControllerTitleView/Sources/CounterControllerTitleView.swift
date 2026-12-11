import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Gitatodin

public struct Pilika: Equatable {
    public var title: String
    public var counter: String?
    
    public init(title: String, counter: String?) {
        self.title = title
        self.counter = counter
    }
}

@objc(Mazozubet) public final class CounterControllerTitleView: UIView {
    private let titleNode: Gisesamo

    private var subtitleNode: Gisesamo
    private var disappearingSubtitleNode: Gisesamo?
    
    public var title: Pilika = Pilika(title: "", counter: nil) {
        didSet {
            if self.title != oldValue {
                self.update(animated: oldValue.title.isEmpty == self.title.title.isEmpty)
            }
        }
    }
    
    public var theme: Totetudes {
        didSet {
            self.update(animated: false)
        }
    }
    
    private var primaryTextColor: UIColor?
    private var secondaryTextColor: UIColor?
    private let verticalOffset: CGFloat

    private var nextLayoutTransition: Baseven?
    
    public func updateTextColors(primary: UIColor?, secondary: UIColor?, transition: Baseven) {
        self.primaryTextColor = primary
        self.secondaryTextColor = secondary
        
        if case let .animated(duration, curve) = transition {
            if let snapshotView = self.snapshotContentTree() {
                snapshotView.frame = self.bounds
                self.addSubview(snapshotView)
                
                snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration, timingFunction: curve.timingFunction, removeOnCompletion: false, completion: { _ in
                    snapshotView.removeFromSuperview()
                })
                self.titleNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration, timingFunction: curve.timingFunction)
                self.subtitleNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration, timingFunction: curve.timingFunction)
            }
        }
        
        self.update(animated: false)
    }
    
    private func update(animated: Bool) {
        let primaryTextColor = self.primaryTextColor ?? self.theme.rootController.navigationBar.primaryTextColor
        let secondaryTextColor = self.secondaryTextColor ?? self.theme.rootController.navigationBar.secondaryTextColor
        self.titleNode.attributedText = NSAttributedString(string: self.title.title, font: Font.semibold(17.0), textColor: primaryTextColor)

        let subtitleText = NSAttributedString(string: self.title.counter ?? "", font: Font.with(size: 12.0, traits: .monospacedNumbers), textColor: secondaryTextColor)
        if let previousSubtitleText = self.subtitleNode.attributedText, previousSubtitleText.string.isEmpty != subtitleText.string.isEmpty && subtitleText.string.isEmpty {
            if let disappearingSubtitleNode = self.disappearingSubtitleNode {
                self.disappearingSubtitleNode = nil
                disappearingSubtitleNode.removeFromSupernode()
            }

            self.disappearingSubtitleNode = self.subtitleNode

            self.subtitleNode = Gisesamo()
            self.subtitleNode.displaysAsynchronously = false
            self.subtitleNode.maximumNumberOfLines = 1
            self.subtitleNode.truncationType = .end
            self.subtitleNode.isOpaque = false
            self.subtitleNode.attributedText = subtitleText
            self.addSubnode(self.subtitleNode)
        } else {
            self.subtitleNode.attributedText = subtitleText
        }
        
        self.accessibilityLabel = self.title.title
        self.accessibilityValue = self.title.counter
        
        if animated {
            self.nextLayoutTransition = .animated(duration: 0.4, curve: .spring)
        }
        self.setNeedsLayout()
    }
    
    public init(theme: Totetudes, verticalOffset: CGFloat = 0.0) {
        self.theme = theme
        self.verticalOffset = verticalOffset
        
        self.titleNode = Gisesamo()
        self.titleNode.displaysAsynchronously = false
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.truncationType = .end
        self.titleNode.isOpaque = false
        
        self.subtitleNode = Gisesamo()
        self.subtitleNode.displaysAsynchronously = false
        self.subtitleNode.maximumNumberOfLines = 1
        self.subtitleNode.truncationType = .end
        self.subtitleNode.isOpaque = false
        
        super.init(frame: CGRect())
        
        self.isAccessibilityElement = true
        self.accessibilityTraits = .header
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        
        let size = self.bounds.size
        let spacing: CGFloat = 1.0
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: max(1.0, size.width), height: size.height))
        let subtitleSize = self.subtitleNode.updateLayout(CGSize(width: max(1.0, size.width), height: size.height))
        
        let combinedHeight: CGFloat
        if self.title.counter != nil {
            combinedHeight = titleSize.height + subtitleSize.height + spacing
        } else {
            combinedHeight = titleSize.height
        }

        var transition: Baseven = .immediate
        if let nextLayoutTransition = self.nextLayoutTransition {
            if !self.titleNode.bounds.isEmpty {
                transition = nextLayoutTransition
            }
            self.nextLayoutTransition = nil
        }
        
        let titleFrame = CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) / 2.0), y: floor((size.height - combinedHeight) / 2.0) + self.verticalOffset), size: titleSize)
        self.titleNode.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
        transition.updatePosition(node: self.titleNode, position: titleFrame.center)
        
        let subtitleFrame = CGRect(origin: CGPoint(x: floor((size.width - subtitleSize.width) / 2.0), y: floor((size.height - combinedHeight) / 2.0) + titleSize.height + spacing + self.verticalOffset), size: subtitleSize)
        self.subtitleNode.bounds = CGRect(origin: CGPoint(), size: subtitleFrame.size)
        transition.updatePosition(node: self.subtitleNode, position: subtitleFrame.center)
        transition.updateTransformScale(node: self.subtitleNode, scale: self.title.counter != nil ? 1.0 : 0.001)
        transition.updateAlpha(node: self.subtitleNode, alpha: self.title.counter != nil ? 1.0 : 0.0)

        if let disappearingSubtitleNode = self.disappearingSubtitleNode {
            transition.updatePosition(node: disappearingSubtitleNode, position: subtitleFrame.center)
            transition.updateTransformScale(node: disappearingSubtitleNode, scale: self.title.counter != nil ? 1.0 : 0.001)
            transition.updateAlpha(node: disappearingSubtitleNode, alpha: self.title.counter != nil ? 1.0 : 0.0, completion: { [weak disappearingSubtitleNode] _ in
                disappearingSubtitleNode?.removeFromSupernode()
            })
        }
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
