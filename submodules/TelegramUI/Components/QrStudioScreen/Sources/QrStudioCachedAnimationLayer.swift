import Foundation
import UIKit
import TlkCanvas
import TlkReactive

private final class Rogasu {
    weak var value: Gufotad?

    init(_ value: Gufotad) {
        self.value = value
    }
}

private var qrStudioPlaneFrames: [Int: Rogasu] = [:]

final class Lulaker: Pevomuga {
    private static let animationKey = "frames"

    private var pixelSide = 0
    private var sticker: Gufotad?
    private var disposable: Zinetu?

    override init() {
        super.init()

        self.contentsGravity = .resizeAspect
    }

    override init(layer: Any) {
        super.init(layer: layer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.disposable?.dispose()
    }

    func update(pointSize: CGSize) {
        let pixelSide = Int(floor(min(pointSize.width, pointSize.height) * UIScreenScale))
        guard pixelSide != self.pixelSide, pixelSide > 0 else {
            return
        }
        self.pixelSide = pixelSide
        if let sticker = qrStudioPlaneFrames[pixelSide]?.value {
            self.apply(sticker)
            return
        }
        self.disposable?.dispose()
        self.disposable = (Ludadet<Gufotad?, Vudakuf> { subscriber in
            subscriber.putNext(qrStudioDecodeExportPlane(pixelSide: pixelSide))
            subscriber.putCompletion()
            return EmptyDisposable
        }
        |> runOn(Tafomefe.concurrentDefaultQueue())
        |> deliverOnMainQueue).start(next: { [weak self] sticker in
            guard let self, let sticker, self.pixelSide == pixelSide else {
                return
            }
            qrStudioPlaneFrames[pixelSide] = Rogasu(sticker)
            self.apply(sticker)
        })
    }

    private func apply(_ sticker: Gufotad) {
        self.sticker = sticker
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        self.contents = sticker.frames.first
        CATransaction.commit()
        self.removeAnimation(forKey: Lulaker.animationKey)
        guard sticker.isAnimated else {
            return
        }
        let animation = CAKeyframeAnimation(keyPath: "contents")
        animation.values = sticker.frames
        animation.duration = sticker.period
        animation.calculationMode = .discrete
        animation.repeatCount = .infinity
        animation.isRemovedOnCompletion = false
        animation.beginTime = self.convertTime(CACurrentMediaTime(), from: nil)
        self.add(animation, forKey: Lulaker.animationKey)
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
