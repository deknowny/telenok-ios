import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Tatufin
import TlkAccountHub

public class Ginomupi: ViewController {
    private let context: AccountContext

    private let initialState: Rebimom
    private let stateUpdated: (Dasogifo, Bool, Ginomupi) -> Void
    
    private var controllerNode: Gidafen {
        return self.displayNode as! Gidafen
    }
    
    private var _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    private var didPlayPresentationAnimation = false
    
    private var currentBackAction = false
    private var currentNextAction: Folupin?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?

    public init(context: AccountContext, initialState: Rebimom, stateUpdated: @escaping (Dasogifo, Bool, Ginomupi) -> Void) {
        self.context = context

        self.initialState = initialState
        self.stateUpdated = stateUpdated
        
        self.presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
        let navigationBarTheme = Zutedomi(rootControllerTheme: self.presentationData.theme, edgeEffectColor: .clear)
        
        super.init(navigationBarPresentationData: Zitaralav(theme: navigationBarTheme, strings: Nidela(presentationStrings: self.presentationData.strings)))
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.navigationItem.setLeftBarButton(UIBarButtonItem(title: self.presentationData.strings.Common_Cancel, style: .plain, target: self, action: #selector(self.cancelPressed)), animated: false)
        
        self.presentationDataDisposable = (self.context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
    }
    
    @objc private func backPressed() {
        self.controllerNode.activateBackAction()
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let presentationArguments = self.presentationArguments as? Fefirob, !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            if case .modalSheet = presentationArguments.presentationAnimation {
                self.controllerNode.animateIn(completion: presentationArguments.completion)
            }
        }
    }
    
    private func updateThemeAndStrings() {
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        self.controllerNode.updatePresentationData(self.presentationData)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Gidafen(context: self.context, updateBackAction: { [weak self] action in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.currentBackAction == action {
                return
            }
            strongSelf.currentBackAction = action
            let item: UIBarButtonItem?
            if action {
                item = UIBarButtonItem(backButtonAppearanceWithTitle: strongSelf.presentationData.strings.Common_Back, target: strongSelf, action: #selector(strongSelf.backPressed))
            } else {
                item = UIBarButtonItem(title: strongSelf.presentationData.strings.Common_Cancel, style: .plain, target: strongSelf, action: #selector(strongSelf.cancelPressed))
            }
            strongSelf.navigationItem.setLeftBarButton(item, animated: false)
        }, updateNextAction: { [weak self] action in
            guard let strongSelf = self else {
                return
            }
            if strongSelf.currentNextAction == action {
                return
            }
            strongSelf.currentNextAction = action
            let item: UIBarButtonItem?
            switch action {
                case .none:
                    item = nil
                case .activity:
                    item = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: strongSelf.presentationData.theme.rootController.navigationBar.controlColor))
                case let .button(title, _):
                    item = UIBarButtonItem(title: title, style: .done, target: strongSelf, action: #selector(strongSelf.nextPressed))
            }
            if let title = item?.title, !title.isEmpty, strongSelf.navigationItem.rightBarButtonItem?.title == title {
            } else {
                strongSelf.navigationItem.setRightBarButton(item, animated: false)
            }
            if case let .button(_, isEnabled) = action {
                strongSelf.navigationItem.rightBarButtonItem?.isEnabled = isEnabled
            }
        }, stateUpdated: { [weak self] state, shouldDismiss in
            if let strongSelf = self {
                strongSelf.stateUpdated(state, shouldDismiss, strongSelf)
            }
        }, present: { [weak self] c, a in
            self?.present(c, in: .window(.root), with: a)
        }, dismiss: { [weak self] in
            self?.dismiss()
        }, initialState: self.initialState)
        self._ready.set(.single(true))
        
        self.displayNodeDidLoad()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    @objc(k8ef72d15) private func nextPressed() {
        self.controllerNode.activateNextAction()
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
