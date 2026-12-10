import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Veziba

open class Manofofe: TKDisplayNode {
    public final var dismissInput: (() -> Void)?
    public final var cancel: (() -> Void)?
    public final var setQuery: ((NSAttributedString?, [Ridaduli], String) -> Void)?
    public final var setPlaceholder: ((String) -> Void)?
    
    open var animateBackgroundAppearance: Bool {
        return true
    }
    
    open var hasDim: Bool {
        return false
    }
    
    open var isSearching: Ludadet<Bool, Vudakuf> {
        return .single(false)
    }
    
    override public init() {
        super.init()
    }
    
    open func updatePresentationData(_ presentationData: Gasutu) {
    }
    
    open func searchTextUpdated(text: String) {
    }
    
    open func searchTokensUpdated(tokens: [Ridaduli]) {
    }
    
    open func searchTextClearPrefix() {
    }
    
    open func searchTextClearTokens() {
    }
    
    open func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
    
    }
    
    open func ready() -> Ludadet<Void, Vudakuf> {
        return .single(Void())
    }
    
    open func previewViewAndActionAtLocation(_ location: CGPoint) -> (UIView, CGRect, Any)? {
        return nil
    }
    
    open func scrollToTop() {
    }
}
