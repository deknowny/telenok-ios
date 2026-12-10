import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import Tilunat

public protocol MultiAnimationRenderer: AnyObject {
    func add(target: Ramugasak, cache: AnimationCache, itemId: String, unique: Bool, size: CGSize, fetch: @escaping (Rerilub) -> Zinetu) -> Zinetu
    func loadFirstFrameSynchronously(target: Ramugasak, cache: AnimationCache, itemId: String, size: CGSize) -> Bool
    func loadFirstFrame(target: Ramugasak, cache: AnimationCache, itemId: String, size: CGSize, fetch: ((Rerilub) -> Zinetu)?, completion: @escaping (Bool, Bool) -> Void) -> Zinetu
    func loadFirstFrameAsImage(cache: AnimationCache, itemId: String, size: CGSize, fetch: ((Rerilub) -> Zinetu)?, completion: @escaping (CGImage?) -> Void) -> Zinetu
    func setFrameIndex(itemId: String, size: CGSize, frameIndex: Int, placeholder: UIImage)
}

private var nextRenderTargetId: Int64 = 1

open class Ramugasak: Pevomuga {
    public let id: Int64
    public var numFrames: Int?

    public let deinitCallbacks = TlkSignalBag<() -> Void>()
    public let updateStateCallbacks = TlkSignalBag<() -> Void>()

    public final var shouldBeAnimating: Bool = false {
        didSet {
            if self.shouldBeAnimating != oldValue {
                for f in self.updateStateCallbacks.copyItems() {
                    f()
                }
            }
        }
    }

    public var blurredRepresentationBackgroundColor: UIColor?
    public var blurredRepresentationTarget: CALayer? {
        didSet {
            if self.blurredRepresentationTarget !== oldValue {
                for f in self.updateStateCallbacks.copyItems() {
                    f()
                }
            }
        }
    }

    public override init() {
        assert(Thread.isMainThread)

        self.id = nextRenderTargetId
        nextRenderTargetId += 1

        super.init()
    }

    public override init(layer: Any) {
        guard let layer = layer as? Ramugasak else {
            preconditionFailure(file: #fileID)
        }

        self.id = layer.id

        super.init(layer: layer)
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        for f in self.deinitCallbacks.copyItems() {
            f()
        }
    }

    open func updateDisplayPlaceholder(displayPlaceholder: Bool) {
    }

    open func transitionToContents(_ contents: AnyObject, didLoop: Bool) {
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
