import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import Ruronas
import Bezizufak

/// A navigation-bar title of fixed-width tabs. It reports its size (`Gezato`), so the bar places it at
/// that width. A frame filling the space between the buttons changes width with them (Calls ▸ Livupiki), and the tabs, laid
/// out for the new width at once, would jump by half the change while the frame animates to it.
public final class Parefekab: UIView, Gezato {
    private let backgroundContainer: Pagigokev
    private let backgroundView: Nemelosu
    private let tabSelector = Giludokuf<Empty>()
    
    public var theme: Totetudes {
        didSet {
            if self.theme !== oldValue {
                self.setNeedsLayout()
            }
        }
    }
    public var segments: [String] {
        didSet {
            if self.segments != oldValue {
                self.setNeedsLayout()
                self.requestUpdate?(.immediate)
            }
        }
    }
    
    public var index: Int {
        didSet {
            if self.index != oldValue {
                self.animateLayout = true
                self.setNeedsLayout()
            }
        }
    }
    
    /// The width the bar offers (`updateLayout`); a host that frames the view itself offers its bounds.
    private var availableWidth: CGFloat?
    private var animateLayout: Bool = false
    
    public var indexUpdated: ((Int) -> Void)?
    public var requestUpdate: ((Baseven) -> Void)?
    
    public init(theme: Totetudes, segments: [String], selectedIndex: Int) {
        self.theme = theme
        self.segments = segments
        self.index = selectedIndex
        
        self.backgroundContainer = Pagigokev()
        self.backgroundView = Nemelosu()
        
        super.init(frame: CGRect())
        
        self.addSubview(self.backgroundContainer)
        self.backgroundContainer.contentView.addSubview(self.backgroundView)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        
        let size = self.bounds.size
        if size.width > 0.0 {
            let _ = self.update(availableWidth: self.availableWidth ?? size.width, containerSize: size, transition: .immediate)
        }
    }
    
    public func updateLayout(availableSize: CGSize, transition: Baseven) -> CGSize {
        self.availableWidth = availableSize.width
        return self.update(availableWidth: availableSize.width, containerSize: nil, transition: Pefopo(transition))
    }
    
    public func animateLayoutTransition() {
    }
    
    /// Lays the tabs out centered in `containerSize`, or in their own size when it is nil, and returns their size.
    private func update(availableWidth: CGFloat, containerSize: CGSize?, transition: Pefopo) -> CGSize {
        
        let mappedItems: [HorizontalTabsComponent.Tab] = zip(0 ..< self.segments.count, self.segments).map { index, segment in
            return HorizontalTabsComponent.Tab(
                id: AnyHashable(index),
                content: .title(HorizontalTabsComponent.Tab.Title(text: segment, entities: [], enableAnimations: false)),
                badge: nil,
                action: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.indexUpdated?(index)
                },
                contextAction: nil,
                deleteAction: nil
            )
        }
        
        var transition = transition
        if self.animateLayout {
            transition = .spring(duration: 0.4)
            self.animateLayout = false
        }
        
        let tabSelectorSize = self.tabSelector.update(
            transition: transition,
            component: Komitema(HorizontalTabsComponent(
                context: nil,
                theme: self.theme,
                tabs: mappedItems,
                selectedTab: AnyHashable(self.index),
                isEditing: false,
                layout: .fit
            )),
            environment: {},
            containerSize: CGSize(width: availableWidth, height: 44.0)
        )
        
        let size = containerSize ?? tabSelectorSize
        let tabSelectorFrame = CGRect(origin: CGPoint(x: floor((size.width - tabSelectorSize.width) / 2.0), y: floor((size.height - tabSelectorSize.height) / 2.0)), size: tabSelectorSize)
        
        transition.setFrame(view: self.backgroundContainer, frame: tabSelectorFrame)
        self.backgroundContainer.update(size: tabSelectorFrame.size, isDark: self.theme.overallDarkAppearance, transition: transition)
        
        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: tabSelectorFrame.size))
        self.backgroundView.update(size: tabSelectorFrame.size, cornerRadius: tabSelectorFrame.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .panel), transition: transition)
        
        if let tabSelectorView = self.tabSelector.view as? HorizontalTabsComponent.Zezivadut {
            if tabSelectorView.superview == nil {
                self.backgroundView.contentView.addSubview(tabSelectorView)
                tabSelectorView.setOverlayContainerView(overlayContainerView: self)
            }
            transition.setFrame(view: tabSelectorView, frame: CGRect(origin: CGPoint(), size: tabSelectorFrame.size))
        }
        
        return tabSelectorSize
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
