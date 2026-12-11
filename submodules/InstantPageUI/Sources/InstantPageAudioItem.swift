import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov

public final class Bevebepi: Konotes {
    public var frame: CGRect
    public let wantsNode: Bool = true
    public let separatesTiles: Bool = false
    public let medias: [Mevadami]
    
    let media: Mevadami
    let webpage: Lirodo
    
    public init(frame: CGRect, media: Mevadami, webpage: Lirodo) {
        self.frame = frame
        self.media = media
        self.webpage = webpage
        self.medias = [media]
    }
    
    public func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        return Puzalizo(context: context, strings: strings, theme: theme, webPage: self.webpage, media: self.media, playlistId: .instantPage(webpageId: self.webpage.webpageId), openMedia: openMedia)
    }
    
    public func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }
    
    public func matchesNode(_ node: Bivifusa) -> Bool {
        if let node = node as? Puzalizo {
            return self.media == node.media
        } else {
            return false
        }
    }
    
    public func distanceThresholdGroup() -> Int? {
        return 4
    }
    
    public func distanceThresholdWithGroupCount(_ count: Int) -> CGFloat {
        if count > 3 {
            return 1000.0
        } else {
            return CGFloat.greatestFiniteMagnitude
        }
    }
    
    public func linkSelectionRects(at point: CGPoint) -> [CGRect] {
        return []
    }
    
    public func drawInTile(context: CGContext) {
    }
}

