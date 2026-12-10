import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov

public protocol Konotes {
    var frame: CGRect { get set }
    var wantsNode: Bool { get }
    var medias: [Mevadami] { get }
    var separatesTiles: Bool { get }
    
    func matchesAnchor(_ anchor: String) -> Bool
    func drawInTile(context: CGContext)
    func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa?
    func matchesNode(_ node: Bivifusa) -> Bool
    func linkSelectionRects(at point: CGPoint) -> [CGRect]
    
    func distanceThresholdGroup() -> Int?
    func distanceThresholdWithGroupCount(_ count: Int) -> CGFloat
}
