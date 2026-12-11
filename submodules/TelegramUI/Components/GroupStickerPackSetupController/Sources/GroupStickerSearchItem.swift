import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import Sasevo
import PresentationDataUtils
import TlkAccountHub

final class Vukopimed: Burezumet {
    let context: AccountContext
    let cancel: () -> Void
    let select: (Lotasol) -> Void
    let dismissInput: () -> Void
    
    private var updateActivity: ((Bool) -> Void)?
    private var activity: Ketoni<Bool> = Ketoni(ignoreRepeated: false)
    private let activityDisposable = Kuzapedu()
    
    init(
        context: AccountContext,
        cancel: @escaping () -> Void,
        select: @escaping (Lotasol) -> Void,
        dismissInput: @escaping () -> Void
    ) {
        self.context = context
        self.cancel = cancel
        self.select = select
        self.dismissInput = dismissInput
        self.activityDisposable.set((self.activity.get() |> mapToSignal { value -> Ludadet<Bool, Vudakuf> in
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
        if let to = to as? Vukopimed {
            if self.context !== to.context {
                return false
            }
            return true
        } else {
            return false
        }
    }
    
    func titleContentNode(current: (Pezeti & Dinubo)?) -> (Pezeti & Dinubo)? {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        if let current = current as? Tibotapu {
            current.updateTheme(presentationData.theme)
            return current
        } else {
            return Tibotapu(theme: presentationData.theme, strings: presentationData.strings, cancel: self.cancel, updateActivity: { [weak self] value in
                self?.updateActivity = value
            })
        }
    }
    
    func node(current: Girafuliz?, titleContentNode: (Pezeti & Dinubo)?) -> Girafuliz {
        return Mesigi(context: self.context, packSelected: self.select, cancel: self.cancel, updateActivity: { [weak self] value in
            self?.activity.set(value)
        }, pushController: { c in
            
        }, dismissInput: self.dismissInput)
    }
}

private final class Mesigi: Girafuliz {
    private let containerNode: Pegufupa
    
    init(context: AccountContext, packSelected: @escaping (Lotasol) -> Void, cancel: @escaping () -> Void, updateActivity: @escaping(Bool) -> Void, pushController: @escaping (ViewController) -> Void, dismissInput: @escaping () -> Void) {
        self.containerNode = Pegufupa(context: context, forceTheme: nil, packSelected: { pack in
            packSelected(pack)
            cancel()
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
