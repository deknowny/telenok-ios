import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import Delaba
import TlkAccountHub
import Zutozu
import Bikuma
import Tilunat
import Rosite

public final class Nazoni: Pirozutar {
    public enum Sizirilur: Equatable {
        case generic
        case noChat
        case chatOnly
    }
    
    private let queue = Tafomefe()
    
    private let context: AccountContext
    private let peer: Borusedu?
    private let query: String
    let mode: Sizirilur
    let publicPosts: Bool
    let stories: Bool
    let forceDark: Bool
    
    private var transitionDisposable: Zinetu?
    private let openMessageFromSearchDisposable = Kuzapedu()
    
    private(set) var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private let animationCache: AnimationCache
    private let animationRenderer: MultiAnimationRenderer
    
    private var controllerNode: Mogaba {
        return self.displayNode as! Mogaba
    }
    
    public init(context: AccountContext, peer: Borusedu?, query: String, mode: Sizirilur = .generic, publicPosts: Bool = false, stories: Bool = false, forceDark: Bool = false) {
        self.context = context
        self.peer = peer
        self.query = query
        self.mode = mode
        self.publicPosts = publicPosts
        self.stories = stories
        self.forceDark = forceDark
        
        self.animationCache = context.animationCache
        self.animationRenderer = context.animationRenderer
        
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if forceDark {
            presentationData = presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
        }
        self.presentationData = presentationData
        
        super.init(context: context, navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        var title = query
        if case .chatOnly = mode, let addressName = peer?.addressName {
            title = "\(query)@\(addressName)"
        }
        
        self.title = title
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
                        
        self.presentationDataDisposable = (self.context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let self {
                let previousTheme = self.presentationData.theme
                let previousStrings = self.presentationData.strings
                
                var presentationData = presentationData
                if forceDark {
                    presentationData = presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
                }
                
                self.presentationData = presentationData
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
                    
                    self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
                    self.controllerNode.updatePresentationData(self.presentationData)
                }
            }
        })
        
        self.scrollToTop = { [weak self] in
            self?.controllerNode.scrollToTop()
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.openMessageFromSearchDisposable.dispose()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Mogaba(context: self.context, controller: self, peer: self.peer, query: self.query, navigationBar: self.navigationBar, navigationController: self.navigationController as? NavigationController)
        if let chatController = self.controllerNode.currentController {
            chatController.parentController = self
        }
        
        self.displayNodeDidLoad()
    }
        
    public override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        let _ = self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.cleanNavigationHeight, transition: transition)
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
