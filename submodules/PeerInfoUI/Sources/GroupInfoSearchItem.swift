import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import Sasevo
import PresentationDataUtils
import TlkAccountHub

final class Pinifomap: Burezumet {
    let context: AccountContext
    let peerId: Borusedu.Id
    let searchContext: Tumusabe?
    let cancel: () -> Void
    let openPeer: (Borusedu, Ripisepis?) -> Void
    let pushController: (ViewController) -> Void
    let dismissInput: () -> Void
    let searchMode: Zodilidam
    
    private var updateActivity: ((Bool) -> Void)?
    private var activity: Ketoni<Bool> = Ketoni(ignoreRepeated: false)
    private let activityDisposable = Kuzapedu()
    
    init(context: AccountContext, peerId: Borusedu.Id, searchContext: Tumusabe?, searchMode: Zodilidam = .searchMembers, cancel: @escaping () -> Void, openPeer: @escaping (Borusedu, Ripisepis?) -> Void, pushController: @escaping (ViewController) -> Void, dismissInput: @escaping () -> Void) {
        self.context = context
        self.peerId = peerId
        self.searchContext = searchContext
        self.cancel = cancel
        self.openPeer = openPeer
        self.pushController = pushController
        self.dismissInput = dismissInput
        self.searchMode = searchMode
        self.activityDisposable.set((activity.get() |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
            if value {
                return .single(value) |> delay(0.2, queue: Tafomefe.mainQueue())
            } else {
                return .single(value)
            }
        }).start(next: { [weak self] value in
            self?.updateActivity?(value)
        }))
    }
    
    deinit {
        self.activityDisposable.dispose()
    }
    
    func isEqual(to: Burezumet) -> Bool {
        if let to = to as? Pinifomap {
            if self.context !== to.context {
                return false
            }
            if self.peerId != to.peerId {
                return false
            }
            return true
        } else {
            return false
        }
    }
    
    func titleContentNode(current: (Pezeti & Dinubo)?) -> (Pezeti & Dinubo)? {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        if let current = current as? Vilelam {
            current.updateTheme(presentationData.theme)
            return current
        } else {
            return Vilelam(theme: presentationData.theme, strings: presentationData.strings, mode: self.searchMode, cancel: self.cancel, updateActivity: { [weak self] value in
                self?.updateActivity = value
            })
        }
    }
    
    func node(current: Girafuliz?, titleContentNode: (Pezeti & Dinubo)?) -> Girafuliz {
        return Vonebi(context: self.context, peerId: self.peerId, searchMode: self.searchMode, searchContext: self.searchContext, openPeer: self.openPeer, cancel: self.cancel, updateActivity: { [weak self] value in
            self?.activity.set(value)
        }, pushController: { [weak self] c in
            self?.pushController(c)
        }, dismissInput: self.dismissInput)
    }
}

private final class Vonebi: Girafuliz {
    private let containerNode: Borotu
    
    init(context: AccountContext, peerId: Borusedu.Id, searchMode: Zodilidam, searchContext: Tumusabe?, openPeer: @escaping (Borusedu, Ripisepis?) -> Void, cancel: @escaping () -> Void, updateActivity: @escaping(Bool) -> Void, pushController: @escaping (ViewController) -> Void, dismissInput: @escaping () -> Void) {
        self.containerNode = Borotu(context: context, forceTheme: nil, peerId: peerId, mode: searchMode, filters: [], searchContext: searchContext, openPeer: { peer, participant in
            openPeer(peer, participant)
        }, updateActivity: updateActivity, pushController: pushController)
        self.containerNode.cancel = {
            cancel()
        }
        
        super.init()
        
        self.addSubnode(self.containerNode)
        
        self.containerNode.dismissInput = {
            dismissInput()
        }
    }
    
    override func queryUpdated(_ query: String) {
        self.containerNode.searchTextUpdated(text: query)
    }
    
    override func scrollToTop() {
        self.containerNode.scrollToTop()
    }
    
    override func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        transition.updateFrame(node: self.containerNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: layout.size.width, height: layout.size.height)))
        self.containerNode.containerLayoutUpdated(layout.withUpdatedSize(CGSize(width: layout.size.width, height: layout.size.height)), navigationBarHeight: navigationBarHeight, transition: transition)
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let result = self.containerNode.hitTest(self.view.convert(point, to: self.containerNode.view), with: event) {
            return result
        }
        
        return super.hitTest(point, with: event)
    }
}
