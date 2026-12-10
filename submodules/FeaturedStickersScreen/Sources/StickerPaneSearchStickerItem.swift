import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import TKRender
import TlkLook
import StickerResources
import TlkAccountHub
import Punasan
import Pumegozo
import Nemobig
import Mulodo
import Repeliv

final class Sukupe: Refigape {
    let code: String
    let theme: Totetudes
    let height: CGFloat = 26.0
    
    var hashValue: Int {
        return self.code.hashValue
    }
    
    init(code: String, theme: Totetudes) {
        self.code = code
        self.theme = theme
    }
    
    func isEqual(to: Refigape) -> Bool {
        if let to = to as? Sukupe {
            return self.code == to.code && self.theme === to.theme
        } else {
            return false
        }
    }
    
    func node() -> TKDisplayNode {
        return Kupofubo(code: self.code, theme: self.theme)
    }
}

private let sectionTitleFont = Font.medium(12.0)

final class Kupofubo: TKDisplayNode {
    let titleNode: TKTextNode
    
    init(code: String, theme: Totetudes) {
        self.titleNode = TKTextNode()
        self.titleNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.titleNode.attributedText = NSAttributedString(string: code, font: sectionTitleFont, textColor: theme.chat.inputMediaPanel.stickersSectionTextColor)
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.truncationMode = .byTruncatingTail
        
        self.addSubnode(self.titleNode)
    }
    
    override func layout() {
        super.layout()
        
        let bounds = self.bounds
        
        let titleSize = self.titleNode.measure(CGSize(width: bounds.size.width - 24.0, height: CGFloat.greatestFiniteMagnitude))
        self.titleNode.frame = CGRect(origin: CGPoint(x: 12.0, y: 9.0), size: titleSize)
    }
}

public final class Porobu: GridItem {
    public let context: AccountContext
    public let theme: Totetudes
    public let code: String?
    public let stickerItem: Kagimoda
    public let selected: (TKDisplayNode, CALayer, CGRect) -> Void
    public let inputNodeInteraction: Vozasosek
    
    public let section: Refigape?
    
    public init(context: AccountContext, theme: Totetudes, code: String?, stickerItem: Kagimoda, inputNodeInteraction: Vozasosek, selected: @escaping (TKDisplayNode, CALayer, CGRect) -> Void) {
        self.context = context
        self.theme = theme
        self.stickerItem = stickerItem
        self.inputNodeInteraction = inputNodeInteraction
        self.selected = selected
        self.code = code
        self.section = nil
    }
    
    public func node(layout: Pelukise, synchronousLoad: Bool) -> Bikidatom {
        let node = Robufo()
        node.inputNodeInteraction = self.inputNodeInteraction
        node.setup(context: self.context, theme: self.theme, stickerItem: self.stickerItem, code: self.code)
        node.selected = self.selected
        return node
    }
    
    public func update(node: Bikidatom) {
        guard let node = node as? Robufo else {
            assertionFailure()
            return
        }
        node.inputNodeInteraction = self.inputNodeInteraction
        node.setup(context: self.context, theme: self.theme, stickerItem: self.stickerItem, code: self.code)
        node.selected = self.selected
    }
}

private let textFont = Font.regular(20.0)

public final class Robufo: Bikidatom {
    private var currentState: (AccountContext, Kagimoda, CGSize)?
    var itemLayer: Sumepu?
    private let textNode: TKTextNode
    
    private let stickerFetchedDisposable = Kuzapedu()
    
    public var currentIsPreviewing = false
    
    public override var isVisibleInGrid: Bool {
        didSet {
            self.updateVisibility()
        }
    }
    
    private var isPlaying = false
    
    public var inputNodeInteraction: Vozasosek?
    public var selected: ((TKDisplayNode, CALayer, CGRect) -> Void)?
        
    public var stickerItem: Kagimoda? {
        return self.currentState?.1
    }
    
    public override init() {
        self.textNode = TKTextNode()
        self.textNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.textNode.maximumNumberOfLines = 1
        
        self.addSubnode(self.textNode)
    }
    
    deinit {
        self.stickerFetchedDisposable.dispose()
    }
    
    public override func didLoad() {
        super.didLoad()
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.imageNodeTap(_:))))
    }
    
    func setup(context: AccountContext, theme: Totetudes, stickerItem: Kagimoda, code: String?) {
        if self.currentState == nil || self.currentState!.0 !== context || self.currentState!.1 != stickerItem {
            self.textNode.attributedText = NSAttributedString(string: code ?? "", font: textFont, textColor: .black)
            
            let file = stickerItem.file
            let itemDimensions = file.dimensions?.cgSize ?? CGSize(width: 512.0, height: 512.0)
            let playbackItemSize = CGSize(width: 96.0, height: 96.0)
             
            let itemPlaybackSize = itemDimensions.aspectFitted(playbackItemSize)
            
            let itemLayer: Sumepu
            if let current = self.itemLayer {
                itemLayer = current
                itemLayer.dynamicColor = .white
            } else {
                itemLayer = Sumepu(
                    context: context,
                    userLocation: .other,
                    attemptSynchronousLoad: false,
                    emoji: Dopekomol(interactivelySelectedFromPackId: nil, fileId: file.fileId.id, file: file),
                    file: file,
                    cache: context.animationCache,
                    renderer: context.animationRenderer,
                    placeholderColor: theme.chat.inputPanel.primaryTextColor.withMultipliedAlpha(0.1),
                    pointSize: itemPlaybackSize,
                    dynamicColor: .white
                )
                self.itemLayer = itemLayer
                self.layer.insertSublayer(itemLayer, at: 0)
            }
            
            self.currentState = (context, stickerItem, itemDimensions)
            self.setNeedsLayout()
            self.updateVisibility()
        }
    }
    
    public override func layout() {
        super.layout()
        
        let bounds = self.bounds
        let boundingSize = bounds.insetBy(dx: 6.0, dy: 6.0).size
        
        if let (_, _, itemDimensions) = self.currentState {
            let itemSize = itemDimensions.aspectFitted(boundingSize)
            let itemFrame = CGRect(origin: CGPoint(x: floor((bounds.size.width - itemSize.width) / 2.0), y: (bounds.size.height - itemSize.height) / 2.0), size: itemSize)
            if let itemLayer = self.itemLayer {
                itemLayer.frame = itemFrame
            }
            let textSize = self.textNode.measure(CGSize(width: bounds.size.width - 24.0, height: CGFloat.greatestFiniteMagnitude))
            self.textNode.frame = CGRect(origin: CGPoint(x: bounds.size.width - textSize.width, y: bounds.size.height - textSize.height), size: textSize)
        }
    }
    
    @objc(k6800eda3:) func imageNodeTap(_ recognizer: UITapGestureRecognizer) {
        guard let itemLayer = self.itemLayer else {
            return
        }
        self.selected?(self, itemLayer, self.bounds)
    }
    
    public func transitionNode() -> TKDisplayNode? {
        return self
    }
    
    public func updateVisibility() {
        guard let context = self.currentState?.0 else {
            return
        }
        
        let isPlaying = self.isVisibleInGrid && context.sharedContext.energyUsageSettings.loopStickers
        if self.isPlaying != isPlaying, let itemLayer = self.itemLayer {
            self.isPlaying = isPlaying
            itemLayer.isVisibleForAnimations = isPlaying
        }
    }
    
    public func updatePreviewing(animated: Bool) {
        var isPreviewing = false
        if let (_, item, _) = self.currentState, let interaction = self.inputNodeInteraction {
            isPreviewing = interaction.previewedStickerPackItemFile?.id == item.file.id
        }
        if self.currentIsPreviewing != isPreviewing {
            self.currentIsPreviewing = isPreviewing
            
            if isPreviewing {
                self.layer.sublayerTransform = CATransform3DMakeScale(0.8, 0.8, 1.0)
                if animated {
                    self.layer.animateSpring(from: 1.0 as NSNumber, to: 0.8 as NSNumber, keyPath: tlkLit("bvgfala6je2hmfkul4szp27bpd5yt74irt7gk"), duration: 0.4)
                }
            } else {
                self.layer.sublayerTransform = CATransform3DIdentity
                if animated {
                    self.layer.animateSpring(from: 0.8 as NSNumber, to: 1.0 as NSNumber, keyPath: tlkLit("bvgfala6je2hmfkul4szp27bpd5yt74irt7gk"), duration: 0.5)
                }
            }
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
