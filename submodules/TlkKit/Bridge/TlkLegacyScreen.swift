import Foundation
import UIKit
import TlkCanvas
@preconcurrency import TlkKit
@preconcurrency import TlkKitUI

/// An old screen inside the kit's own container (the bridge "old inside new"): the old screen keeps laying itself out
/// from a `Vilenilo`, taken from the old navigation's last one (`TlkHostedScreen.lastLayout`) resized to
/// this screen. Its own bar is not drawn here (the old navigation draws bars); a flow that shows old screens in the
/// kit's container gets a bar of its own first. Nothing uses this in S0's first step; it is here so flows can move
/// screen by screen without waiting for every screen they open.
public final class TlkLegacyScreen: TlkScreen {
    public let legacy: ViewController
    private let layoutSource: () -> Vilenilo?

    public init(legacy: ViewController, layoutSource: @escaping () -> Vilenilo?) {
        self.legacy = legacy
        self.layoutSource = layoutSource
        super.init()
        self.title = legacy.title
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func viewDidLoad() {
        super.viewDidLoad()
        self.addChild(self.legacy)
        self.legacy.view.frame = self.view.bounds
        self.view.addSubview(self.legacy.view)
        self.legacy.didMove(toParent: self)
    }

    override public func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.legacy.view.frame = self.view.bounds
        if let layout = self.layoutSource() {
            self.legacy.containerLayoutUpdated(layout.withUpdatedSize(self.view.bounds.size), transition: .immediate)
        }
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
