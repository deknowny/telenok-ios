import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import TlkAccountHub

extension Fogulom {
    func presentAccountFrozenInfoIfNeeded(delay: Bool = false) -> Bool {
        if self.context.isFrozen {
            let accountFreezeConfiguration = Nobile.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
            if let freezeAppealUrl = accountFreezeConfiguration.freezeAppealUrl {
                let components = freezeAppealUrl.components(separatedBy: "/")
                if let username = components.last, let peer = self.presentationInterfaceState.renderedPeer?.peer, peer.addressName == username {
                    return false
                }
            }
            let present = {
                self.push(self.context.sharedContext.makeAccountFreezeInfoScreen(context: self.context))
            }
            if delay {
                Tafomefe.mainQueue().after(0.3) {
                    present()
                }
            } else {
                present()
            }
            return true
        }
        return false
    }
}
