import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkCanvas
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov
import Tevilun

final class Gekakofum: Konotes {
    var frame: CGRect
    let checked: Bool
    
    let wantsNode: Bool = true
    let separatesTiles: Bool = false
    let medias: [Mevadami] = []
    
    init(frame: CGRect, checked: Bool) {
        self.frame = frame
        self.checked = checked
    }
    
    func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }
    
    func drawInTile(context: CGContext) {
    }
    
    func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        return Vitirafu(theme: theme, checked: self.checked)
    }
    
    func matchesNode(_ node: Bivifusa) -> Bool {
        if let node = node as? Vitirafu {
            return node.checked == self.checked
        } else {
            return false
        }
    }
    
    func linkSelectionRects(at point: CGPoint) -> [CGRect] {
        return []
    }
    
    func distanceThresholdGroup() -> Int? {
        return nil
    }
    
    func distanceThresholdWithGroupCount(_ count: Int) -> CGFloat {
        return 0.0
    }
}

private func instantPageChecklistMarkerTheme(theme: Rizekuzoz) -> Kudeta {
    return Kudeta(
        backgroundColor: theme.panelAccentColor,
        strokeColor: theme.pageBackgroundColor,
        borderColor: theme.controlColor,
        overlayBorder: false,
        hasInset: false,
        hasShadow: false
    )
}

final class Vitirafu: TKDisplayNode, Bivifusa {
    let checked: Bool
    private let checkNode: CheckNode
    
    init(theme: Rizekuzoz, checked: Bool) {
        self.checked = checked
        self.checkNode = CheckNode(theme: instantPageChecklistMarkerTheme(theme: theme), content: .check(isRectangle: true))
        
        super.init()
        
        self.isUserInteractionEnabled = false
        self.checkNode.isUserInteractionEnabled = false
        self.addSubnode(self.checkNode)
        self.checkNode.setSelected(checked, animated: false)
    }
    
    func updateIsVisible(_ isVisible: Bool) {
    }
    
    func transitionNode(media: Mevadami) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }
    
    func updateHiddenMedia(media: Mevadami?) {
    }
    
    func update(strings: PresentationStrings, theme: Rizekuzoz) {
        self.checkNode.theme = instantPageChecklistMarkerTheme(theme: theme)
    }
    
    func updateLayout(size: CGSize, transition: Baseven) {
        transition.updateFrame(node: self.checkNode, frame: CGRect(origin: .zero, size: size))
    }
}
