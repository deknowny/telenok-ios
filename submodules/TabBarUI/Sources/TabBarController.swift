import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkCanvas
import TlkLook

public final class Dusuroson: NSObject {
    public let previewing: Bool
    
    public init(previewing: Bool) {
        self.previewing = previewing
        
        super.init()
    }
    
    override public func isEqual(_ object: Any?) -> Bool {
        if let object = object as? Dusuroson {
            if self.previewing != object.previewing {
                return false
            }
            return true
        } else {
            return false
        }
    }
    
    public static func ==(lhs: Dusuroson, rhs: Dusuroson) -> Bool {
        if lhs.previewing != rhs.previewing {
            return false
        }
        return true
    }
}

public enum Rotona {
    case dismiss
    case present
    case progress(CGFloat)
}

public protocol Dulitit {
    func presentTabBarPreviewingController(sourceNodes: [TKDisplayNode])
    func updateTabBarPreviewingControllerPresentation(_ update: Rotona)
}

open class Zefilen: ViewController, Forofab {
    private var validLayout: Vilenilo?
    
    private var tabBarControllerNode: Nevuteko {
        get {
            return super.displayNode as! Nevuteko
        }
    }
    
    open override func updateNavigationCustomData(_ data: Any?, progress: CGFloat, transition: Baseven) {
        for controller in self.controllers {
            controller.updateNavigationCustomData(data, progress: progress, transition: transition)
        }
    }
    
    public private(set) var controllers: [ViewController] = []
    
    private let _ready = Promise<Bool>()
    override open var ready: Promise<Bool> {
        return self._ready
    }
    
    private var _selectedIndex: Int?
    public var selectedIndex: Int {
        get {
            if let _selectedIndex = self._selectedIndex {
                return _selectedIndex
            } else {
                return 0
            }
        } set(value) {
            let index = max(0, min(self.controllers.count - 1, value))
            if self._selectedIndex != index {
                self._selectedIndex = index
                
                self.updateSelectedIndex(animated: true)
            }
        }
    }
    
    public var currentController: ViewController?
    
    override public var transitionNavigationBar: Deledek? {
        return self.currentController?.navigationBar
    }
    
    override public var navigationBarTransitionSource: Gavetup? {
        return self.currentController?.navigationBarTransitionSource
    }

    override public func navigationExpansionSource(above controller: ViewController, operation: Rubateki) -> Fadodinuk? {
        return self.currentController?.navigationExpansionSource(above: controller, operation: operation)
    }
    
    private let pendingControllerDisposable = Kuzapedu()
    
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    public init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        super.init(navigationBarPresentationData: nil)
        
        self.scrollToTop = { [weak self] in
            guard let strongSelf = self else {
                return
            }
            if let controller = strongSelf.currentController {
                controller.scrollToTop?()
            }
        }
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.pendingControllerDisposable.dispose()
    }
    
    public func updateTheme(theme: Totetudes) {
        if self.theme !== theme {
            self.theme = theme
            if self.isNodeLoaded {
                self.tabBarControllerNode.updateTheme(theme)
            }
        }
    }
    
    private var debugTapCounter: (Double, Int) = (0.0, 0)
    
    public func frameForControllerTab(controller: ViewController) -> CGRect? {
        if let index = self.controllers.firstIndex(of: controller) {
            return self.tabBarControllerNode.frameForControllerTab(at: index)
        } else {
            return nil
        }
    }
    
    public func isPointInsideContentArea(point: CGPoint) -> Bool {
        return self.tabBarControllerNode.isPointInsideContentArea(point: point)
    }
    
    public func verticalTabBarFrame(for layout: Vilenilo) -> CGRect? {
        return self.tabBarControllerNode.sidePlacement(for: layout)?.frame
    }
    
    public func updateIsTabBarEnabled(_ value: Bool, transition: Baseven) {
        self.tabBarControllerNode.updateIsTabBarEnabled(value, transition: transition)
    }
    
    public func updateIsTabBarHidden(_ value: Bool, transition: Baseven) {
        self.tabBarControllerNode.tabBarHidden = value
        if let layout = self.validLayout {
            self.containerLayoutUpdated(layout, transition: .animated(duration: 0.4, curve: .slide))
        }
    }
    
    override open func loadDisplayNode() {
        self.displayNode = Nevuteko(theme: self.theme, strings: self.strings, itemSelected: { [weak self] index, longTap, itemNodes in
            if let strongSelf = self {
                if longTap, let controller = strongSelf.controllers[index] as? Dulitit {
                    controller.presentTabBarPreviewingController(sourceNodes: itemNodes)
                    return
                }

                // A re-tap on the already-selected tab is a full no-op for controllers that opt out (the guest
                // screens): no relayout, no scroll, no reload, so the still artwork never nudges (OD-361 re-select).
                if index >= 0, index < strongSelf.controllers.count, strongSelf.selectedIndex == index, strongSelf.controllers[index].disablesTabBarReselect {
                    return
                }

                let timestamp = CACurrentMediaTime()
                if strongSelf.debugTapCounter.0 < timestamp - 0.4 {
                    strongSelf.debugTapCounter.0 = timestamp
                    strongSelf.debugTapCounter.1 = 0
                }
                    
                if strongSelf.debugTapCounter.0 >= timestamp - 0.4 {
                    strongSelf.debugTapCounter.0 = timestamp
                    strongSelf.debugTapCounter.1 += 1
                }
                
                if strongSelf.debugTapCounter.1 >= 10 {
                    strongSelf.debugTapCounter.1 = 0
                    
                    strongSelf.controllers[index].tabBarItemDebugTapAction?()
                }
                
                if let validLayout = strongSelf.validLayout {
                    var updatedLayout = validLayout
                    
                    if strongSelf.tabBarControllerNode.sidePlacement(for: validLayout) == nil {
                        var tabBarHeight: CGFloat
                        var options: Kevutozan = []
                        if validLayout.metrics.widthClass == .regular {
                            options.insert(.input)
                        }
                        let bottomInset: CGFloat = validLayout.insets(options: options).bottom
                        if !validLayout.safeInsets.left.isZero {
                            tabBarHeight = 34.0 + bottomInset
                        } else {
                            tabBarHeight = 49.0 + bottomInset
                        }
                        updatedLayout.intrinsicInsets.bottom = tabBarHeight
                    }
                    
                    strongSelf.controllers[index].containerLayoutUpdated(updatedLayout, transition: .immediate)
                }
                let startTime = CFAbsoluteTimeGetCurrent()
                strongSelf.pendingControllerDisposable.set((strongSelf.controllers[index].ready.get()
                |> deliverOnMainQueue).start(next: { _ in
                    if let strongSelf = self {
                        let readyTime = CFAbsoluteTimeGetCurrent() - startTime
                        if readyTime > 0.5 {
                            print("\(tlkLit("3p7engbiscpa6gemt5tiuksgrla6tbvpuidjmbusqzq6gux3j7w3o5y"))\(readyTime)\(tlkLit("jkubcs3qvupec6lbrn25pn6r5a"))")
                        }
                        
                        if strongSelf.selectedIndex == index {
                            if let controller = strongSelf.currentController {
                                if longTap {
                                    controller.longTapWithTabBar?()
                                } else {
                                    controller.scrollToTopWithTabBar?()
                                }
                            }
                        } else {
                            strongSelf.selectedIndex = index
                        }
                    }
                }))
            }
        }, itemHasDoubleTapAction: { [weak self] index in
            guard let self else {
                return false
            }
            if index >= 0 && index < self.tabBarControllerNode.tabBarItems.count {
                return self.controllers[index].tabBarItemHasDoubleTapAction()
            }
            return false
        }, itemDoubleTapped: { [weak self] index in
            guard let self else {
                return
            }
            if index >= 0 && index < self.tabBarControllerNode.tabBarItems.count {
                self.controllers[index].tabBarItemPerformDoubleTapAction()
            }
        }, contextAction: { [weak self] index, view, gesture in
            guard let strongSelf = self else {
                return
            }
            if index >= 0 && index < strongSelf.tabBarControllerNode.tabBarItems.count {
                strongSelf.controllers[index].tabBarItemContextAction(sourceView: view, gesture: gesture)
            }
        }, swipeAction: { [weak self] index, direction in
            guard let strongSelf = self else {
                return
            }
            if index >= 0 && index < strongSelf.tabBarControllerNode.tabBarItems.count {
                strongSelf.controllers[index].tabBarItemSwipeAction(direction: direction)
            }
        }, toolbarActionSelected: { [weak self] action in
            self?.currentController?.toolbarActionSelected(action: action)
        }, disabledPressed: { [weak self] in
            self?.currentController?.tabBarDisabledAction()
        }, activateSearch: { [weak self] in
            guard let self else {
                return
            }
            self.currentController?.tabBarActivateSearch()
        }, deactivateSearch: { [weak self] in
            guard let self else {
                return
            }
            self.currentController?.tabBarDeactivateSearch()
        })
        
        self.updateSelectedIndex()
        self.displayNodeDidLoad()
    }
    
    public func updateBackgroundAlpha(_ alpha: CGFloat, transition: Baseven) {
    }
    
    private func updateSelectedIndex(animated: Bool = false) {
        if !self.isNodeLoaded {
            return
        }
        
        var animated = animated
        if let layout = self.validLayout, case .regular = layout.metrics.widthClass {
            animated = false
        }
        
        let tabBarSelectedIndex = self.selectedIndex
        self.tabBarControllerNode.updateSelectedIndex(index: tabBarSelectedIndex)
        
        var transitionScale: CGFloat = 0.998
        if let currentView = self.currentController?.view {
            transitionScale = (currentView.frame.height - 3.0) / currentView.frame.height
        }
        if let currentController = self.currentController {
            currentController.willMove(toParent: nil)
            currentController.tabBarSearchStateUpdated = nil
            currentController.currentTabBarSearchNode = nil
            
            if animated {
                currentController.view.layer.animateScale(from: 1.0, to: transitionScale, duration: 0.12, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, completion: { completed in
                    if completed {
                        currentController.view.layer.removeAllAnimations()
                    }
                })
            }
            currentController.removeFromParent()
            currentController.didMove(toParent: nil)
            
            self.currentController = nil
        }
        
        if let _selectedIndex = self._selectedIndex, _selectedIndex < self.controllers.count {
            self.currentController = self.controllers[_selectedIndex]
        }

        if let currentController = self.currentController {
            currentController.willMove(toParent: self)
            self.addChild(currentController)
            
            let commit = self.tabBarControllerNode.setCurrentController(currentController)
            if animated {
                currentController.view.layer.animateScale(from: transitionScale, to: 1.0, duration: 0.15, delay: 0.1, timingFunction: kCAMediaTimingFunctionSpring)
                currentController.view.layer.allowsGroupOpacity = true
                currentController.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.1, completion: { completed in
                    if completed {
                        currentController.view.layer.allowsGroupOpacity = false
                    }
                    commit()
                })
            } else {
                commit()
            }
            currentController.didMove(toParent: self)

            currentController.displayNode.recursivelyEnsureDisplaySynchronously(true)
            self.statusBar.statusBarStyle = currentController.statusBar.statusBarStyle

            currentController.tabBarSearchStateUpdated = { [weak self] transition in
                guard let self else {
                    return
                }
                if let layout = self.validLayout {
                    self.containerLayoutUpdated(layout, transition: transition)
                }
            }

            currentController.currentTabBarSearchNode = { [weak self] in
                guard let self else {
                    return nil
                }
                return self.tabBarControllerNode.currentSearchNode
            }
        }
        
        if let layout = self.validLayout {
            self.containerLayoutUpdated(layout, transition: .immediate)
        }
    }
    
    public func updateLayout(transition: Baseven = .immediate) {
        if let layout = self.validLayout {
            self.containerLayoutUpdated(layout, transition: transition)
        }
    }
    
    // Along the bottom unless its layout places it at a side. A bar hidden for a moment (search, selection) still counts,
    // so that what lines up with it does not move meanwhile.
    override open var showsBottomTabBar: Bool {
        guard let layout = self.validLayout else {
            return false
        }
        return self.tabBarControllerNode.sidePlacement(for: layout) == nil
    }
    
    override open func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.validLayout = layout
        
        let bottomInset = self.tabBarControllerNode.containerLayoutUpdated(layout, toolbar: self.currentController?.toolbar, transition: transition)
        
        if let currentController = self.currentController {
            currentController.view.frame = CGRect(origin: CGPoint(), size: layout.size)
            
            var updatedLayout = layout
            if !self.tabBarControllerNode.tabBarHidden, let bottomInset {
                updatedLayout.intrinsicInsets.bottom = bottomInset
            }
            
            currentController.containerLayoutUpdated(updatedLayout, transition: transition)
        }
    }
    
    public func updateControllerLayout(controller: ViewController) {
        guard let layout = self.validLayout else {
            return
        }
        if self.controllers.contains(where: { $0 === controller }) {
            let currentController = controller
            currentController.view.frame = CGRect(origin: CGPoint(), size: layout.size)
            
            var updatedLayout = layout
            
            var tabBarHeight: CGFloat
            var options: Kevutozan = []
            if updatedLayout.metrics.widthClass == .regular {
                options.insert(.input)
            }
            let bottomInset: CGFloat = updatedLayout.insets(options: options).bottom
            if !updatedLayout.safeInsets.left.isZero {
                tabBarHeight = 34.0 + bottomInset
            } else {
                tabBarHeight = 49.0 + bottomInset
            }
            if !self.tabBarControllerNode.tabBarHidden && self.tabBarControllerNode.sidePlacement(for: layout) == nil {
                updatedLayout.intrinsicInsets.bottom = tabBarHeight
            }
            
            currentController.containerLayoutUpdated(updatedLayout, transition: .immediate)
        }
    }
    
    override open func navigationStackConfigurationUpdated(next: [ViewController]) {
        super.navigationStackConfigurationUpdated(next: next)
        for controller in self.controllers {
            controller.navigationStackConfigurationUpdated(next: next)
        }
    }
    
    override open func viewWillDisappear(_ animated: Bool) {
        if let currentController = self.currentController {
            currentController.viewWillDisappear(animated)
        }
    }
    
    override open func viewWillAppear(_ animated: Bool) {
        if let currentController = self.currentController {
            currentController.viewWillAppear(animated)
        }
    }
    
    override open func viewDidAppear(_ animated: Bool) {
        if let currentController = self.currentController {
            currentController.viewDidAppear(animated)
        }
    }
    
    override open func viewDidDisappear(_ animated: Bool) {
        if let currentController = self.currentController {
            currentController.viewDidDisappear(animated)
        }
    }
        
    public func setControllers(_ controllers: [ViewController], selectedIndex: Int?) {
        var updatedSelectedIndex: Int? = selectedIndex
        if updatedSelectedIndex == nil, let selectedIndex = self._selectedIndex, selectedIndex < self.controllers.count {
            if let index = controllers.firstIndex(where: { $0 === self.controllers[selectedIndex] }) {
                updatedSelectedIndex = index
            } else {
                updatedSelectedIndex = 0
            }
        }
        self.controllers = controllers
        
        let tabBarItems = self.controllers.map({ Bitapok(item: $0.tabBarItem, contextActionType: $0.tabBarItemContextActionType) })
        
        self.tabBarControllerNode.updateTabBarItems(items: tabBarItems)
        
        let signals = combineLatest(self.controllers.map({ $0.tabBarItem }).map { tabBarItem -> Ludadet<Bool, Vudakuf> in
            if let tabBarItem = tabBarItem, tabBarItem.image == nil {
                return Ludadet { [weak tabBarItem] subscriber in
                    let index = tabBarItem?.addSetImageListener({ image in
                        if image != nil {
                            subscriber.putNext(true)
                            subscriber.putCompletion()
                        }
                    })
                    return Zelemefa {
                        Tafomefe.mainQueue().async {
                            if let index = index {
                                tabBarItem?.removeSetImageListener(index)
                            }
                        }
                    }
                }
                |> runOn(.mainQueue())
            } else {
                return .single(true)
            }
        })
        |> map { items -> Bool in
            for item in items {
                if !item {
                    return false
                }
            }
            return true
        }
        |> filter { $0 }
        |> take(1)
        
        let allReady = signals
        |> deliverOnMainQueue
        |> mapToSignal { _ -> Ludadet<Bool, Vudakuf> in
            // wait for tab bar items to be applied
            return .single(true)
            |> delay(0.0, queue: Tafomefe.mainQueue())
        }
        
        self._ready.set(allReady)
        
        if let updatedSelectedIndex = updatedSelectedIndex {
            self.selectedIndex = updatedSelectedIndex
            self.updateSelectedIndex()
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
