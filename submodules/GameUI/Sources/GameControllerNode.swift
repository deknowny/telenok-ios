import Foundation
import UIKit
import TlkCanvas
import TKRender
import WebKit
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import TlkShareSheet
import Vakozipi
import Vulusefe

@objc(Rugabevo) private class WeakGameScriptMessageHandler: NSObject, WKScriptMessageHandler {
    private let f: (WKScriptMessage) -> ()
    
    init(_ f: @escaping (WKScriptMessage) -> ()) {
        self.f = f
        
        super.init()
    }
    
    func userContentController(_ controller: WKUserContentController, didReceive scriptMessage: WKScriptMessage) {
        self.f(scriptMessage)
    }
}

final class Vovamo: Tomizeve {
    private var webView: WKWebView?
    
    private let context: AccountContext
    var presentationData: Gasutu
    private let present: (ViewController, Any?) -> Void
    private let message: Zinulunug?
    
    init(context: AccountContext, presentationData: Gasutu, url: String, present: @escaping (ViewController, Any?) -> Void, message: Zinulunug?) {
        self.context = context
        self.presentationData = presentationData
        self.present = present
        self.message = message
        
        super.init()
        
        self.backgroundColor = .white
        
        let js = tlkLit("rvnrthpg3j26yb2otcxjya7wckvshcecszx36t6ajy3ag75isrfdviv7hdhpbtnob7257ohn6ewq") +
            tlkLit("5xtnkgcouh5lro6xefobs67prj2bxpozqe2vod2epjp2py6iup4fyiciv6j7f4v2mpe36uggm6sx4gl7mg45cb2qqhbwn4eupmof6ka4wumt2wd35cgehs5y5sbzm4j5iy") +
            tlkLit("5vtkwcajlip2nytubf7l3ri5ljeuoy4cclrzu5grzmnchn6crzrdvk7nsrd6huwz5dh56jsd7bfajwjdpj64oaftk55nachcmu7slgyjyfegl45c22ttel43whifwx46wba64za3m6vbbx3gfztgqqxbeqlkodsf7n4evcisa7pq") +
            "}; " +
        tlkLit("tsvajwj5pdhjmahucvch5er3zja6us7bwbaxfww2znkfqqhj42oljjcvmd6nf55ru6fbtyk5wcs2axldpshjveo2viejjsi")
        
        let configuration = WKWebViewConfiguration()
        let userController = WKUserContentController()
        
        let userScript = WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        userController.addUserScript(userScript)
        
        userController.add(WeakGameScriptMessageHandler { [weak self] message in
            if let strongSelf = self {
                strongSelf.handleScriptMessage(message)
            }
        }, name: "performAction")
        
        configuration.userContentController = userController
        
        configuration.allowsInlineMediaPlayback = true
        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
            configuration.mediaTypesRequiringUserActionForPlayback = []
        } else {
            configuration.mediaPlaybackRequiresUserAction = false
        }
        
        let webView = WKWebView(frame: CGRect(), configuration: configuration)
        if #available(iOSApplicationExtension 9.0, iOS 9.0, *) {
            webView.allowsLinkPreview = false
        }
        if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
            webView.scrollView.contentInsetAdjustmentBehavior = .never
        }
        webView.interactiveTransitionGestureRecognizerTest = { point -> Bool in
            return point.x > 30.0
        }
        
        self.view.addSubview(webView)
        self.webView = webView
        
        if let parsedUrl = URL(string: url) {
            webView.load(URLRequest(url: parsedUrl))
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        if let webView = self.webView {
            // Beside a side strip (iPhone Duo) the game keeps to the band: a game page does not read the safe area, so
            // laid out across the screen its controls run under the strip. Equal side insets keep the full width.
            let bandMinX: CGFloat = layout.safeInsets.left != layout.safeInsets.right ? layout.safeInsets.left : 0.0
            let bandWidth: CGFloat = layout.safeInsets.left != layout.safeInsets.right ? layout.size.width - layout.safeInsets.left - layout.safeInsets.right : layout.size.width
            webView.frame = CGRect(origin: CGPoint(x: bandMinX, y: navigationBarHeight), size: CGSize(width: bandWidth, height: max(1.0, layout.size.height - navigationBarHeight)))
        }
    }
    
    func animateIn() {
        self.layer.animatePosition(from: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), to: self.layer.position, duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring)
    }
    
    func animateOut(completion: (() -> Void)? = nil) {
        self.layer.animatePosition(from: self.layer.position, to: CGPoint(x: self.layer.position.x, y: self.layer.position.y + self.layer.bounds.size.height), duration: 0.2, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, completion: { _ in
            completion?()
        })
    }
    
    private func shareData() -> (Borusedu, String)? {
        guard let message = self.message else {
            return nil
        }
        var botPeer: Borusedu?
        var gameName: String?
        for media in message.media {
            if let game = media as? Gonufir {
                inner: for attribute in message.attributes {
                    if let attribute = attribute as? Fozusera, let peerId = attribute.peerId {
                        botPeer = message.peers[peerId].flatMap(Borusedu.init)
                        break inner
                    }
                }
                if botPeer == nil {
                    botPeer = message.author
                }
                
                gameName = game.name
            }
        }
        if let botPeer = botPeer, let gameName = gameName {
            return (botPeer, gameName)
        }
        
        return nil
    }
    
    private func handleScriptMessage(_ message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else {
            return
        }
        
        guard let eventName = body["eventName"] as? String else {
            return
        }
        
        if eventName == "share_game" || eventName == "share_score" {
            if let (botPeer, gameName) = self.shareData(), let addressName = botPeer.addressName, !addressName.isEmpty, !gameName.isEmpty {
                if eventName == "share_score" {
                    self.present(self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: .fromExternal(1, { [weak self] peerIds, threadIds, requireStars, text, account, _ in
                        if let strongSelf = self, let message = strongSelf.message, let account = account as? Babeba {
                            let signals = peerIds.map { Tinufate(account: account.context.account).messages.forwardGameWithScore(messageId: message.id, to: $0, threadId: threadIds[$0], as: nil) }
                            return .single(.preparing(false))
                            |> castError(Malipisa.self)
                            |> then(
                                combineLatest(signals)
                                |> castError(Malipisa.self)
                                |> mapToSignal { _ -> Ludadet<Sasubid, Malipisa> in return .complete() }
                            )
                            |> then(.single(.done))
                        } else {
                            return .single(.done)
                        }
                    }), showInChat: nil, externalShare: false, immediateExternalShare: false)), nil)
                } else {
                    self.shareWithoutScore()
                }
            }
        }
    }
    
    func shareWithoutScore() {
        if let (botPeer, gameName) = self.shareData(), let addressName = botPeer.addressName, !addressName.isEmpty, !gameName.isEmpty {
            let url = "https://t.me/\(addressName)?game=\(gameName)"
            
            let context = self.context
            let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url(url), showInChat: nil, externalShare: true, actionCompleted: { [weak self] in
                if let strongSelf = self {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    strongSelf.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                }
            }))
            self.present(shareController, nil)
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
