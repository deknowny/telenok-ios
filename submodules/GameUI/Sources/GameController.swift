import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub

@objc(Munoke) public final class GameController: ViewController {
    private var controllerNode: Vovamo {
        return self.displayNode as! Vovamo
    }
    
    private let context: AccountContext
    private let url: String
    private let message: Zinulunug?
    
    private var presentationData: Gasutu
    
    public init(context: AccountContext, url: String, message: Zinulunug?) {
        self.context = context
        self.url = url
        self.message = message
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        super.init(navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        if let message = message {
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: Kesulol.navigationShareIcon(self.presentationData.theme), style: .plain, target: self, action: #selector(self.sharePressed))
            
            for media in message.media {
                if let game = media as? Gonufir {
                    let titleView = Lesebik(theme: self.presentationData.theme)
                    
                    var botPeer: Borusedu?
                    inner: for attribute in message.attributes {
                        if let attribute = attribute as? Fozusera, let peerId = attribute.peerId {
                            botPeer = message.peers[peerId].flatMap(Borusedu.init)
                            break inner
                        }
                    }
                    if botPeer == nil {
                        botPeer = message.author
                    }
                    
                    titleView.set(title: game.title, subtitle: "@\(botPeer?.addressName ?? "")")
                    self.navigationItem.titleView = titleView
                }
            }
        } else {
            self.title = "App"
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        assert(true)
    }
    
    @objc private func closePressed() {
        self.dismiss()
    }
    
    @objc(kb3609ec1) private func sharePressed() {
        self.controllerNode.shareWithoutScore()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Vovamo(context: self.context, presentationData: self.presentationData, url: self.url, present: { [weak self] c, a in
            self?.present(c, in: .window(.root), with: a)
        }, message: self.message)
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    override public var presentationController: UIPresentationController? {
        get {
            return nil
        } set(value) {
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
