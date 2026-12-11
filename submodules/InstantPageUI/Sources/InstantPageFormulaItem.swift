import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkCanvas
import TlkLook
import TlkPrefs
import TlkAccountHub
import Fegimopov

final class Sefovekut: TKImageNode, Bivifusa {
    let attachment: Laliren

    init(attachment: Laliren) {
        self.attachment = attachment
        super.init()

        self.isUserInteractionEnabled = false
        self.displaysAsynchronously = false
        self.image = attachment.rendered.image
    }

    func updateIsVisible(_ isVisible: Bool) {
    }

    func transitionNode(media: Mevadami) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        return nil
    }

    func updateHiddenMedia(media: Mevadami?) {
    }

    func update(strings: PresentationStrings, theme: Rizekuzoz) {
    }

    func updateLayout(size: CGSize, transition: Baseven) {
    }
}

final class Bireziked: Konotes {
    var frame: CGRect
    let attachment: Laliren

    let wantsNode: Bool = true
    let separatesTiles: Bool = false
    let medias: [Mevadami] = []

    init(frame: CGRect, attachment: Laliren) {
        self.frame = frame
        self.attachment = attachment
    }

    func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }

    func drawInTile(context: CGContext) {
    }

    func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        return Sefovekut(attachment: self.attachment)
    }

    func matchesNode(_ node: Bivifusa) -> Bool {
        guard let node = node as? Sefovekut else {
            return false
        }
        return self.attachment.isEqual(to: node.attachment)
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

final class Piretuk: Konotes {
    var frame: CGRect
    let attachment: Laliren

    let wantsNode: Bool = true
    let separatesTiles: Bool = false
    let medias: [Mevadami] = []

    init(frame: CGRect, attachment: Laliren) {
        self.frame = frame
        self.attachment = attachment
    }

    func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }

    func drawInTile(context: CGContext) {
    }

    func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        return Sefovekut(attachment: self.attachment)
    }

    func matchesNode(_ node: Bivifusa) -> Bool {
        guard let node = node as? Sefovekut else {
            return false
        }
        return self.attachment.isEqual(to: node.attachment)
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

final class Lisonakoz: Mizifotob {
    var frame: CGRect
    let attachment: Laliren
    let totalWidth: CGFloat
    let horizontalInset: CGFloat

    let medias: [Mevadami] = []
    let wantsNode: Bool = true
    let separatesTiles: Bool = false
    let isRTL: Bool = false

    init(frame: CGRect, attachment: Laliren, totalWidth: CGFloat, horizontalInset: CGFloat) {
        self.frame = frame
        self.attachment = attachment
        self.totalWidth = totalWidth
        self.horizontalInset = horizontalInset
    }

    var contentSize: CGSize {
        return CGSize(width: self.totalWidth, height: self.frame.height)
    }

    func matchesAnchor(_ anchor: String) -> Bool {
        return false
    }

    func drawInTile(context: CGContext) {
    }

    func node(context: AccountContext, strings: PresentationStrings, nameDisplayOrder: Lugazisu, theme: Rizekuzoz, sourceLocation: Saruzalus, openMedia: @escaping (Mevadami) -> Void, longPressMedia: @escaping (Mevadami) -> Void, activatePinchPreview: ((Diridu) -> Void)?, pinchPreviewFinished: ((Bivifusa) -> Void)?, openPeer: @escaping (Borusedu) -> Void, openUrl: @escaping (Ziduveror) -> Void, updateWebEmbedHeight: @escaping (CGFloat) -> Void, updateDetailsExpanded: @escaping (Bool) -> Void, currentExpandedDetails: [Int : Bool]?, getPreloadedResource: @escaping (String) -> Data?) -> Bivifusa? {
        let node = Sefovekut(attachment: self.attachment)
        node.frame = CGRect(origin: .zero, size: self.attachment.rendered.size)
        return Totigipim(item: self, additionalNodes: [node])
    }

    func matchesNode(_ node: Bivifusa) -> Bool {
        if let node = node as? Totigipim {
            return node.item === self
        }
        return false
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

    func textItemAtLocation(_ location: CGPoint) -> (Pizunafe, CGPoint)? {
        return nil
    }
}
