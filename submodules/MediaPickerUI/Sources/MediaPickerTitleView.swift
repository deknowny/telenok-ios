import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Mumufoli
import Fegimopov

final class Dererum: UIView {
    let contextSourceNode: Mimosos
    private let buttonNode: Zesobaz
    private let titleNode: Gisesamo
    private let subtitleNode: Gisesamo
    private let arrowNode: TKImageNode
    private let segmentedControlNode: SegmentedControlNode
    
    private let glass: Bool
    
    public var theme: Totetudes {
        didSet {
            self.titleNode.attributedText = NSAttributedString(string: self.title, font: Font.with(size: 17.0, design: .regular, weight: .semibold, traits: [.monospacedNumbers]), textColor: self.isDark ? .white : self.theme.rootController.navigationBar.primaryTextColor)
            self.subtitleNode.attributedText = NSAttributedString(string: self.subtitle, font: Font.regular(12.0), textColor: self.isDark ? .white.withAlphaComponent(0.5) : self.theme.rootController.navigationBar.secondaryTextColor)
            self.segmentedControlNode.updateTheme(Gupigo(theme: self.theme))
            if self.glass {
                self.arrowNode.image = generateTintedImage(image: UIImage(bundleImageName: "Navigation/kduybdvrnguowlldwq"), color: self.isDark ? UIColor.white.withAlphaComponent(0.5) : self.theme.rootController.navigationBar.primaryTextColor.withAlphaComponent(0.4))
            }
            self.setNeedsLayout()
        }
    }
    
    public var isDark: Bool = false {
        didSet {
            if self.isDark != oldValue {
                self.titleNode.attributedText = NSAttributedString(string: self.title, font: Font.with(size: 17.0, design: .regular, weight: .semibold, traits: [.monospacedNumbers]), textColor: self.isDark ? .white : self.theme.rootController.navigationBar.primaryTextColor)
                self.subtitleNode.attributedText = NSAttributedString(string: self.subtitle, font: Font.regular(12.0), textColor: self.isDark ? .white.withAlphaComponent(0.5) : self.theme.rootController.navigationBar.secondaryTextColor)
                if self.glass {
                    self.arrowNode.image = generateTintedImage(image: UIImage(bundleImageName: "Navigation/kduybdvrnguowlldwq"), color: self.isDark ? UIColor.white.withAlphaComponent(0.5) : self.theme.rootController.navigationBar.primaryTextColor.withAlphaComponent(0.4))
                }
                self.setNeedsLayout()
            }
        }
    }
    
    public var title: String = "" {
        didSet {
            if self.title != oldValue {
                self.titleNode.attributedText = NSAttributedString(string: self.title, font: Font.with(size: 17.0, design: .regular, weight: .semibold, traits: [.monospacedNumbers]), textColor: self.isDark ? .white : self.theme.rootController.navigationBar.primaryTextColor)
                self.setNeedsLayout()
            }
        }
    }
    
    public var subtitle: String = "" {
        didSet {
            if self.subtitle != oldValue {
                self.subtitleNode.attributedText = NSAttributedString(string: self.subtitle, font: Font.regular(12.0), textColor: self.isDark ? .white.withAlphaComponent(0.5) : self.theme.rootController.navigationBar.secondaryTextColor)
                self.setNeedsLayout()
            }
        }
    }
    
    public var isEnabled: Bool = false {
        didSet {
            self.buttonNode.isUserInteractionEnabled = self.isEnabled
            self.arrowNode.isHidden = !self.isEnabled
            
            self.setNeedsLayout()
        }
    }
    
    public func updateIsDark(isDark: Bool, animated: Bool) {
        if animated {
            if self.isDark != isDark {
                if let snapshotView = self.titleNode.view.snapshotContentTree() {
                    snapshotView.frame = self.titleNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.5, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.titleNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.5)
                }
                if let snapshotView = self.subtitleNode.view.snapshotContentTree() {
                    snapshotView.frame = self.subtitleNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.5, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.subtitleNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.5)
                }
                if let snapshotView = self.arrowNode.view.snapshotContentTree() {
                    snapshotView.frame = self.arrowNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.5, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.arrowNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.5)
                }
            }
        }
        self.isDark = isDark
    }
    
    public func updateTitle(title: String, subtitle: String = "", isEnabled: Bool, animated: Bool) {
        if animated {
            if self.title != title {
                if let snapshotView = self.titleNode.view.snapshotContentTree() {
                    snapshotView.frame = self.titleNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.titleNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
            }
            if self.subtitle != subtitle {
                if let snapshotView = self.subtitleNode.view.snapshotContentTree() {
                    snapshotView.frame = self.subtitleNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.subtitleNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
            }
            if self.isEnabled != isEnabled {
                if let snapshotView = self.arrowNode.view.snapshotContentTree() {
                    snapshotView.frame = self.arrowNode.frame
                    self.addSubview(snapshotView)
                    
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.arrowNode.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
            }
        }
        self.title = title
        self.subtitle = subtitle
        self.isEnabled = isEnabled
    }
    
    public var isHighlighted: Bool = false {
        didSet {
            self.alpha = self.isHighlighted ? 0.5 : 1.0
        }
    }
    
    public var segmentsHidden = true {
        didSet {
            if self.segmentsHidden != oldValue {
                let transition = Baseven.animated(duration: 0.2, curve: .easeInOut)
                transition.updateAlpha(node: self.titleNode, alpha: self.segmentsHidden ? 1.0 : 0.0)
                transition.updateAlpha(node: self.subtitleNode, alpha: self.segmentsHidden ? 1.0 : 0.0)
                transition.updateAlpha(node: self.arrowNode, alpha: self.segmentsHidden ? 1.0 : 0.0)
                transition.updateAlpha(node: self.segmentedControlNode, alpha: self.segmentsHidden ? 0.0 : 1.0)
                self.segmentedControlNode.isUserInteractionEnabled = !self.segmentsHidden
                self.buttonNode.isUserInteractionEnabled = self.isEnabled && self.segmentsHidden
            }
        }
    }
    
    public var segments: [String] {
        didSet {
            if self.segments != oldValue {
                self.segmentedControlNode.items = self.segments.map { Panolobom(title: $0) }
                self.setNeedsLayout()
            }
        }
    }
    
    public var index: Int {
        get {
            return self.segmentedControlNode.selectedIndex
        }
        set {
            self.segmentedControlNode.selectedIndex = newValue
        }
    }
    
    public var indexUpdated: ((Int) -> Void)?
    public var action: () -> Void = {}
    
    public init(theme: Totetudes, glass: Bool, segments: [String], selectedIndex: Int) {
        self.theme = theme
        self.glass = glass
        self.segments = segments
        
        self.contextSourceNode = Mimosos()
        self.buttonNode = Zesobaz()
        
        self.titleNode = Gisesamo()
        self.titleNode.displaysAsynchronously = false
        
        self.subtitleNode = Gisesamo()
        self.subtitleNode.displaysAsynchronously = false
        
        self.arrowNode = TKImageNode()
        self.arrowNode.displaysAsynchronously = false
        if glass {
            self.arrowNode.image = generateTintedImage(image: UIImage(bundleImageName: "Navigation/kduybdvrnguowlldwq"), color: theme.rootController.navigationBar.primaryTextColor.withAlphaComponent(0.4))
        } else {
            self.arrowNode.image = generateTintedImage(image: UIImage(bundleImageName: "Media Editor/rahrwclm2v5fw7a"), color: theme.rootController.navigationBar.secondaryTextColor)
        }
        self.arrowNode.isHidden = true
        
        self.segmentedControlNode = SegmentedControlNode(theme: Gupigo(theme: theme), items: segments.map { Panolobom(title: $0) }, selectedIndex: selectedIndex)
        self.segmentedControlNode.alpha = 0.0
        self.segmentedControlNode.isUserInteractionEnabled = false
        
        super.init(frame: CGRect())
        
        self.segmentedControlNode.selectedIndexChanged = { [weak self] index in
            self?.indexUpdated?(index)
        }
        
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.arrowNode.alpha = 0.5
                self.titleNode.alpha = 0.5
            } else {
                self.arrowNode.alpha = 1.0
                self.titleNode.alpha = 1.0
            }
        }
        
        self.addSubnode(self.contextSourceNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.arrowNode)
        self.addSubnode(self.buttonNode)
        self.addSubnode(self.segmentedControlNode)
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        
        let size = self.bounds.size
        self.contextSourceNode.frame = self.bounds.insetBy(dx: 0.0, dy: 14.0)
        
        let controlSize = self.segmentedControlNode.updateLayout(.stretchToFill(width: min(300.0, size.width - 36.0)), transition: .immediate)
        self.segmentedControlNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - controlSize.width) / 2.0), y: floorToScreenPixels((size.height - controlSize.height) / 2.0)), size: controlSize)
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: 210.0, height: 44.0))
        let subtitleSize = self.subtitleNode.updateLayout(CGSize(width: 210.0, height: 44.0))
        
        var totalHeight: CGFloat = titleSize.height
        if subtitleSize.height > 0.0 {
            totalHeight += subtitleSize.height
        }
        
        let verticalOffset: CGFloat = self.glass ? -1.0 : 0.0
        let arrowOffset: CGFloat = self.glass ? 1.0 : 5.0
        
        var totalWidth = titleSize.width
        if let arrowSize = self.arrowNode.image?.size, !self.arrowNode.isHidden {
            totalWidth += arrowOffset + arrowSize.width
        }
        
        self.titleNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - totalWidth) / 2.0), y: floorToScreenPixels((size.height - totalHeight) / 2.0) + verticalOffset), size: titleSize)
        self.subtitleNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - subtitleSize.width) / 2.0), y: floorToScreenPixels((size.height - totalHeight) / 2.0) + subtitleSize.height + 7.0 + verticalOffset), size: subtitleSize)
        
        if let arrowSize = self.arrowNode.image?.size {
            self.arrowNode.frame = CGRect(origin: CGPoint(x: self.titleNode.frame.maxX + arrowOffset, y: floorToScreenPixels((size.height - totalHeight) / 2.0) + titleSize.height / 2.0 - arrowSize.height / 2.0 + 1.0 - UIScreenPixel + verticalOffset), size: arrowSize)
        }
        self.buttonNode.frame = CGRect(origin: .zero, size: size)
    }
    
    @objc private func buttonPressed() {
        self.action()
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
