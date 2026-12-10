import Foundation
import UIKit
import TlkCanvas
import WebKit
import TlkReactive
import TlkKernel

private let findActiveElementY = """
function getOffset(el) {
    const rect = el.getBoundingClientRect();
    return {
        left: rect.left + window.scrollX,
        top: rect.top + window.scrollY
    };
}
getOffset(document.activeElement).top;
"""

@objc(Mitafa) private class WeakGameScriptMessageHandler: NSObject, WKScriptMessageHandler {
    private let f: (WKScriptMessage) -> ()
    
    init(_ f: @escaping (WKScriptMessage) -> ()) {
        self.f = f
        
        super.init()
    }
    
    func userContentController(_ controller: WKUserContentController, didReceive scriptMessage: WKScriptMessage) {
        self.f(scriptMessage)
    }
}

private class Zikizezoz: UITapGestureRecognizer {
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        self.state = .began
    }
}

private func jsStringLiteral(_ value: String) -> String {
    if let data = try? JSONSerialization.data(withJSONObject: [value], options: []), let string = String(data: data, encoding: .utf8), string.hasPrefix("["), string.hasSuffix("]") {
        return String(string.dropFirst().dropLast())
    }
    return "\"\""
}

private func eventProxySource() -> String {
    return """
    (function() {
        var TelegramWebviewProxyProto = function() {};
        TelegramWebviewProxyProto.prototype.postEvent = function(eventName, eventData) {
            window.webkit.messageHandlers.performAction.postMessage({'eventName': eventName, 'eventData': eventData});
        };
        window.TelegramWebviewProxy = new TelegramWebviewProxyProto();
    })();
    """
}

private func securedEventProxySource(trustedOrigin: String) -> String {
    return """
    (function() {
        if (window.location.origin !== \(jsStringLiteral(trustedOrigin))) {
            return;
        }
        var TelegramWebviewProxyProto = function() {};
        TelegramWebviewProxyProto.prototype.postEvent = function(eventName, eventData) {
            window.webkit.messageHandlers.performAction.postMessage({'eventName': eventName, 'eventData': eventData});
        };
        window.TelegramWebviewProxy = new TelegramWebviewProxyProto();
    })();
    """
}

private let selectionSource = tlkLit("b5r47enlgo6cdyu7wvdm66qif7uge4pktluyhzerzjynkn267jxk6ruor6bmlhw35aemc6zaqgpyxv2efvchovmzilwgkhu6annuw3vtkxuzmqfs437kt2s2grj2d7zobj5nrnzihcf5z3benay463nzhhi4mf2brrnrq4bxor5shyiddj6mmvx6ucciiz6t7cj757th5i")
        + tlkLit("wdjdi2wxik6iwhwmjy7mzi2ke6dgplafnuantjruqwkfpwafoyvahpe2bk66fgqv2nkefae5f5yxuuvttb5mqeljisiewro756pdyqot56qtczll")
        + tlkLit("wdjdi2wxlgwzgfujkmryrkcgggpg7jy7g5dn7njvysoe5pinpqsbhp4ljtxl7cijzn2attglnjwhuwe5qqan2d2xidorgto76opckuo3uwexeh3l") +
        tlkLit("6jrkb4ig2lpvvza73xbhm5c5unfz5fauujd5isjso2hzr5mbpkbtlo4ntnjc6tgu6yjeidc5nmlffljolvqwfdwjnrhc2nlc775sdcvl7v55aqbmxtqwfai")

private let videoSource = """
document.addEventListener('DOMContentLoaded', () => {
function tlkBrowserDisableWebkitEnterFullscreen(videoElement) {
  if (videoElement && videoElement.webkitEnterFullscreen) {
    videoElement.setAttribute('playsinline', '');
  }
}

function tlkBrowserDisableFullscreenOnExistingVideos() {
  document.querySelectorAll('video').forEach(tlkBrowserDisableWebkitEnterFullscreen);
}

function tlkBrowserHandleMutations(mutations) {
  mutations.forEach((mutation) => {
    if (mutation.addedNodes && mutation.addedNodes.length > 0) {
      mutation.addedNodes.forEach((newNode) => {
        if (newNode.tagName === 'VIDEO') {
          tlkBrowserDisableWebkitEnterFullscreen(newNode);
        }
        if (newNode.querySelectorAll) {
          newNode.querySelectorAll('video').forEach(tlkBrowserDisableWebkitEnterFullscreen);
        }
      });
    }
  });
}

tlkBrowserDisableFullscreenOnExistingVideos();

const _tlkbrowser_observer = new MutationObserver(tlkBrowserHandleMutations);

_tlkbrowser_observer.observe(document.body, {
  childList: true,
  subtree: true
});

function tlkBrowserDisconnectObserver() {
  _tlkbrowser_observer.disconnect();
}
});
"""

final class Legize: WKWebView {
    var handleScriptMessage: (WKScriptMessage) -> Void = { _ in }
    private(set) var trustedOrigin: String?

    var customInsets: UIEdgeInsets = .zero {
        didSet {
            if self.customInsets != oldValue {
                self.setNeedsLayout()
            }
        }
    }
        
    override var safeAreaInsets: UIEdgeInsets {
        return UIEdgeInsets(top: self.customInsets.top, left: self.customInsets.left, bottom: self.customInsets.bottom, right: self.customInsets.right)
    }
    
    init(account: Account) {
        let configuration = WKWebViewConfiguration()
                
        if #available(iOS 17.0, *) {
            var uuid: UUID?
            if let current = UserDefaults.standard.object(forKey: "TlkWebStoreUUID_\(account.id.int64)") as? String {
                uuid = UUID(uuidString: current)!
            } else {
                let mainAccountId: Int64
                if let current = UserDefaults.standard.object(forKey: "TlkWebStoreMainAccountId") as? Int64 {
                    mainAccountId = current
                } else {
                    mainAccountId = account.id.int64
                    UserDefaults.standard.set(mainAccountId, forKey: "TlkWebStoreMainAccountId")
                }
                
                if account.id.int64 != mainAccountId {
                    uuid = UUID()
                    UserDefaults.standard.set(uuid!.uuidString, forKey: "TlkWebStoreUUID_\(account.id.int64)")
                }
            }
            
            if let uuid {
                configuration.websiteDataStore = WKWebsiteDataStore(forIdentifier: uuid)
            }
        }
        
        let contentController = WKUserContentController()
                           
        var handleScriptMessageImpl: ((WKScriptMessage) -> Void)?
        contentController.add(WeakGameScriptMessageHandler { message in
            handleScriptMessageImpl?(message)
        }, name: "performAction")
        
        let selectionScript = WKUserScript(source: selectionSource, injectionTime: .atDocumentEnd, forMainFrameOnly: true)
        contentController.addUserScript(selectionScript)
        
        let videoScript = WKUserScript(source: videoSource, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        contentController.addUserScript(videoScript)
        
        configuration.userContentController = contentController
        
        configuration.allowsInlineMediaPlayback = true
        configuration.allowsPictureInPictureMediaPlayback = false
        if #available(iOS 10.0, *) {
            configuration.mediaTypesRequiringUserActionForPlayback = []
        } else {
            configuration.mediaPlaybackRequiresUserAction = false
        }
        
        super.init(frame: CGRect(), configuration: configuration)
        
        self.disablesInteractiveKeyboardGestureRecognizer = true
        
        self.isOpaque = false
        self.backgroundColor = .clear
        self.allowsLinkPreview = false
        self.scrollView.contentInsetAdjustmentBehavior = .never
        self.interactiveTransitionGestureRecognizerTest = { point -> Bool in
            return point.x > 30.0
        }
        self.allowsBackForwardNavigationGestures = false
        if #available(iOS 16.4, *) {
            self.isInspectable = true
        } 
        
        handleScriptMessageImpl = { [weak self] message in
            if let strongSelf = self {
                strongSelf.handleScriptMessage(message)
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        print()
    }
    
    var useSecuredEventProxy = true
    func bindTrustedOrigin(from url: URL) {
        guard self.trustedOrigin == nil else {
            return
        }
        guard let origin = normalizedOrigin(url: url) else {
            return
        }

        self.trustedOrigin = origin

        let eventProxyScript = WKUserScript(source: securedEventProxySource(trustedOrigin: origin), injectionTime: .atDocumentStart, forMainFrameOnly: true)
        self.configuration.userContentController.addUserScript(eventProxyScript)
    }
    
    func setupEventProxySource() {
        self.useSecuredEventProxy = false
        
        let eventProxyScript = WKUserScript(source: eventProxySource(), injectionTime: .atDocumentStart, forMainFrameOnly: true)
        self.configuration.userContentController.addUserScript(eventProxyScript)
    }

    func isTrustedMainFrameMessage(_ message: WKScriptMessage) -> Bool {
        guard message.frameInfo.isMainFrame else {
            return false
        }
        if !self.useSecuredEventProxy {
            return true
        }
        guard let trustedOrigin = self.trustedOrigin else {
            return false
        }
        guard message.frameInfo.securityOriginString == trustedOrigin else {
            return false
        }
        if let currentOrigin = self.origin, currentOrigin != trustedOrigin {
            return false
        }
        return true
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        
        if #available(iOS 11.0, *) {
            let webScrollView = self.subviews.compactMap { $0 as? UIScrollView }.first
            Tafomefe.mainQueue().after(0.1, {
                let contentView = webScrollView?.subviews.first(where: { $0.interactions.count > 1 })
                guard let dragInteraction = (contentView?.interactions.compactMap { $0 as? UIDragInteraction }.first) else {
                    return
                }
                contentView?.removeInteraction(dragInteraction)
            })
            
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
            NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        }
    }
    
    func hideScrollIndicators() {
        var hiddenViews: [UIView] = []
        for view in self.scrollView.subviews.reversed() {
            let minSize = min(view.frame.width, view.frame.height)
            if minSize < 4.0 {
                view.isHidden = true
                hiddenViews.append(view)
            }
        }
        Tafomefe.mainQueue().after(2.0) {
            for view in hiddenViews {
                view.isHidden = false
            }
        }
    }
    
    func sendEvent(name: String, data: String?) {
        // WebKit on iOS 27 kills an app built against the iOS 27 SDK that uses a web view off the main thread.
        if !Thread.isMainThread {
            Tafomefe.mainQueue().async { [weak self] in
                self?.sendEvent(name: name, data: data)
            }
            return
        }
        if self.useSecuredEventProxy {
            guard let trustedOrigin = self.trustedOrigin, self.origin == trustedOrigin else {
                return
            }
        }
        let script = "\(tlkLit("5pln5sza6vvoixqnrzuyrhlaixfu6uikic7ixihex3seggu2e3dzqhrjge3wz5ie5d7nme6qtuvudpmeaoy5ttqlwkpq43zltojqfy3mkjb4pnjzrs4aqc7uryumo7j4gwtqbudtqmqxbz54bjgnmo3jmndr4qvpbaxc2yl25gwuw"))\(name)\", \(data ?? "null"))"
        self.evaluateJavaScript(script, completionHandler: { _, _ in
        })
    }
        
    func updateMetrics(height: CGFloat, isExpanded: Bool, isStable: Bool, transition: Baseven) {
        let viewportData = "{height:\(height), is_expanded:\(isExpanded ? "true" : "false")\(tlkLit("6glqnnqvwk24uja4qxb4fwzwdubee"))\(isStable ? "true" : "false")}"
        self.sendEvent(name: tlkLit("ds2rwhdcu4hvus3hyntnzmoq6u"), data: viewportData)
        
        let safeInsetsData = "{top:\(self.customInsets.top), bottom:\(self.customInsets.bottom), left:\(self.customInsets.left), right:\(self.customInsets.right)}"
        self.sendEvent(name: tlkLit("tvhyqteytl3epigo3nyria5wfvqq"), data: safeInsetsData)
    }
    
    var lastTouchTimestamp: Double?
    private(set) var didTouchOnce = false
    var onFirstTouch: () -> Void = {}
    
    func scrollToActiveElement(layout: Vilenilo, completion: @escaping (CGPoint) -> Void, transition: Baseven) {
        self.evaluateJavaScript(findActiveElementY, completionHandler: { result, _ in
            if let result = result as? CGFloat {
                Tafomefe.mainQueue().async {
                    let convertedY = result - self.scrollView.contentOffset.y
                    let viewportHeight = self.frame.height
                    if convertedY < 0.0 || (convertedY + 44.0) > viewportHeight {
                        let targetOffset: CGFloat
                        if convertedY < 0.0 {
                            targetOffset = max(0.0, result - 36.0)
                        } else {
                            targetOffset = max(0.0, result + 60.0 - viewportHeight)
                        }
                        let contentOffset = CGPoint(x: 0.0, y: targetOffset)
                        completion(contentOffset)
                        transition.animateView({
                            self.scrollView.contentOffset = contentOffset
                        })
                    }
                }
            }
        })
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        self.lastTouchTimestamp = CACurrentMediaTime()
        if result != nil && !self.didTouchOnce {
            self.didTouchOnce = true
            self.onFirstTouch()
        }
        return result
    }
    
    override var inputAccessoryView: UIView? {
        return nil
    }
    
    var origin: String? {
        guard let url = self.url else {
            return nil
        }
        return normalizedOrigin(url: url)
    }
}

extension WKFrameInfo {
    var securityOriginString: String {
        let securityOrigin = self.securityOrigin
        return normalizedOrigin(scheme: securityOrigin.protocol, host: securityOrigin.host, port: securityOrigin.port == 0 ? nil : securityOrigin.port) ?? ""
    }
}

private func normalizedOrigin(url: URL) -> String? {
    return normalizedOrigin(scheme: url.scheme, host: url.host, port: url.port)
}

private func normalizedOrigin(scheme: String?, host: String?, port: Int?) -> String? {
    guard let scheme = scheme?.lowercased(), !scheme.isEmpty, let host = host?.lowercased(), !host.isEmpty else {
        return nil
    }

    let includePort: Bool
    if let port {
        includePort = !(scheme == "http" && port == 80) && !(scheme == "https" && port == 443)
    } else {
        includePort = false
    }

    if includePort, let port {
        return "\(scheme)://\(host):\(port)"
    } else {
        return "\(scheme)://\(host)"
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
