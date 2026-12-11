import Foundation
import UIKit
import QuartzCore

// AsyncDisplayKit in Swift (OD-352, group 13): the node hierarchy walks of Source/ASDisplayNodeExtras.h, for
// TKDisplayNode (Swift/Node). Nodes are AnyObject here: this module sits below AsyncDisplayKit.
// Replaced: submodules/AsyncDisplayKit/Source/ASDisplayNodeExtras.mm at telenok-main 42591cffda.

private func asdkLayerToDisplayNode(_ layer: CALayer?) -> AnyObject? {
    return asdkMessageObject(layer, TKRNodeSelector.asyncdisplaykitNode)
}

private func asdkSubnodes(_ node: AnyObject?) -> [AnyObject] {
    return (asdkMessageObject(node, TKRNodeSelector.subnodes) as? NSArray).map { $0.map { $0 as AnyObject } } ?? []
}

private func asdkSupernode(_ node: AnyObject?) -> AnyObject? {
    return asdkMessageObject(node, TKRNodeSelector.supernode)
}

public func asdkDisplayNodePerformBlockOnEveryNode(_ layer: CALayer?, _ node: AnyObject?, _ traverseSublayers: ObjCBool, _ block: @convention(block) (AnyObject) -> Void) {
    var layer = layer
    var node = node
    if node == nil {
        assert(layer != nil, tlkLit("rqnjzantrh6rz5tzviy7xcdu6k7g7eag4g6uaffob2gzkebp6vsmvng6zvbxjxbhgfz5xvrzofpqln7y5hazgky"))
        assert(pthread_main_np() != 0, tlkLit("4gri2zlskwtwfasyn5kwsurqfcz6umb3gbyhda4qwabcb54v6437s3vfsh6x2azpo7vnzvov"))
        node = asdkLayerToDisplayNode(layer)
    }

    if let node {
        block(node)
    }
    if traverseSublayers.boolValue && layer == nil && asdkMessageBool(node, TKRNodeSelector.isNodeLoaded) && pthread_main_np() != 0 {
        layer = asdkMessageObject(node, TKRNodeSelector.layer) as? CALayer
    }

    if traverseSublayers.boolValue, let layer {
        // NOTE: The docs say `sublayers` returns a copy, but it does not (the stock's note): bridging to a Swift array
        // copies the NSArray once, as the stock's -copy, so mutation while walking is safe.
        let sublayers: [CALayer] = layer.sublayers ?? []
        for sublayer in sublayers {
            asdkDisplayNodePerformBlockOnEveryNode(sublayer, nil, traverseSublayers, block)
        }
    } else if let node {
        for subnode in asdkSubnodes(node) {
            asdkDisplayNodePerformBlockOnEveryNode(nil, subnode, traverseSublayers, block)
        }
    }
}

// MARK: - Find first subnode

private func asdkFindFirstNode(_ startNode: AnyObject, _ includeStartNode: Bool, _ block: @convention(block) (AnyObject) -> ObjCBool) -> AnyObject? {
    for subnode in asdkSubnodes(startNode) {
        if let foundNode = asdkFindFirstNode(subnode, true, block) {
            return foundNode
        }
    }

    if includeStartNode && block(startNode).boolValue {
        return startNode
    }

    return nil
}

public func asdkDisplayNodeFindFirstSubnode(_ startNode: AnyObject, _ block: @convention(block) (AnyObject) -> ObjCBool) -> AnyObject? {
    return asdkFindFirstNode(startNode, false, block)
}

private func asdkDisplayNodeIsAncestor(_ possibleAncestor: AnyObject, of possibleDescendant: AnyObject?) -> Bool {
    var supernode = possibleDescendant
    while let current = supernode {
        if current === possibleAncestor {
            return true
        }
        supernode = asdkSupernode(current)
    }
    return false
}

private func asdkFindClosestView(ofLayer layer: CALayer?) -> UIView? {
    var layer = layer
    while let current = layer {
        if let view = current.delegate as? UIView {
            return view
        }
        layer = current.superlayer
    }
    return nil
}

public func asdkFindWindow(ofLayer layer: CALayer) -> UIWindow? {
    let view = asdkFindClosestView(ofLayer: layer)
    if let window = view as? UIWindow {
        return window
    } else {
        return view?.window
    }
}

public func asdkDisplayNodeFindClosestCommonAncestor(_ node1: AnyObject, _ node2: AnyObject) -> AnyObject? {
    var possibleAncestor: AnyObject? = node1
    while let current = possibleAncestor {
        if asdkDisplayNodeIsAncestor(current, of: node2) {
            break
        }
        possibleAncestor = asdkSupernode(current)
    }

    assert(possibleAncestor != nil, "Could not find a common ancestor between node1: \(node1) and node2: \(node2)")
    return possibleAncestor
}

public func asdkDisplayNodeUltimateParent(ofNode node: AnyObject) -> AnyObject {
    // previous is the final non-nil value of supernode, i.e. the root node.
    var previousNode = node
    while let supernode = asdkSupernode(previousNode) {
        previousNode = supernode
    }
    return previousNode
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
