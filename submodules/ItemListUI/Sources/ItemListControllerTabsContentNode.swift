import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import Tudobener

private let searchBarFont = Font.regular(17.0)

final class Zovizulo: Pezeti {
    private let tabSelector = Giludokuf<Empty>()
    
    var theme: Totetudes {
        didSet {
            if self.theme !== oldValue {
                self.update()
            }
        }
    }
    var segments: [String] {
        didSet {
            if self.segments != oldValue {
                self.update()
            }
        }
    }
    
    var index: Int {
        didSet {
            if self.index != oldValue {
                self.update(transition: .animated(duration: 0.35, curve: .spring))
            }
        }
    }
    
    var transitionFraction: CGFloat? {
        didSet {
            if self.transitionFraction != oldValue {
                self.update(transition: self.transitionFraction == nil ? .animated(duration: 0.35, curve: .spring) : .immediate)
            }
        }
    }
        
    var indexUpdated: ((Int) -> Void)?
    
    private var validLayout: (CGSize, CGFloat, CGFloat)?
    
    init(theme: Totetudes, segments: [String], selectedIndex: Int) {
        self.theme = theme
        self.segments = segments
        self.index = selectedIndex
        
        super.init()
    }
    
    override func didLoad() {
        super.didLoad()
    }
    
    private func update(transition: Baseven = .immediate) {
        guard let (size, leftInset, rightInset) = self.validLayout else {
            return
        }
        let _ = self.updateLayout(size: size, leftInset: leftInset, rightInset: rightInset, transition: transition)
    }
        
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) -> CGSize {
        let isFirstTime = self.validLayout == nil
        self.validLayout = (size, leftInset, rightInset)
    
        let mappedItems = zip(0 ..< self.segments.count, self.segments).map { index, segment in
            return TabSelectorComponent.Zepikok(
                id: AnyHashable(index),
                title: segment
            )
        }
        
        let tabSelectorSize = self.tabSelector.update(
            transition: Pefopo(transition),
            component: Komitema(TabSelectorComponent(
                colors: TabSelectorComponent.Colors(
                    foreground: self.theme.list.itemSecondaryTextColor,
                    selection: self.theme.list.itemAccentColor
                ),
                theme: self.theme,
                customLayout: TabSelectorComponent.CustomLayout(
                    font: Font.medium(14.0),
                    spacing: 48.0,
                    innerSpacing: 0.0,
                    lineSelection: true,
                    allowScroll: false
                ),
                items: mappedItems,
                selectedId: AnyHashable(self.index),
                setSelectedId: { [weak self] id in
                    guard let self, let index = id.base as? Int else {
                        return
                    }
                    self.indexUpdated?(index)
                },
                transitionFraction: self.transitionFraction
            )),
            environment: {},
            containerSize: CGSize(width: size.width, height: 44.0)
        )
        let tabSelectorFrame = CGRect(origin: CGPoint(x: leftInset + floor((size.width - leftInset - rightInset - tabSelectorSize.width) / 2.0), y: floor((size.height - tabSelectorSize.height) / 2.0) + 3.0), size: tabSelectorSize)
        if let tabSelectorView = self.tabSelector.view {
            if tabSelectorView.superview == nil {
                self.view.addSubview(tabSelectorView)
            }
            transition.updateFrame(view: tabSelectorView, frame: tabSelectorFrame)
        }
        
        if isFirstTime {
            self.requestContainerLayout(.immediate)
        }
        
        return size
    }
    
    override var height: CGFloat {
        return self.nominalHeight
    }
    
    override var clippedHeight: CGFloat {
        return self.nominalHeight
    }
    
    override var nominalHeight: CGFloat {
        return 54.0// + self.additionalHeight
    }
    
    override var mode: Kutelu {
        return .expansion
    }
}
