import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkLook

/// A self-contained, host-embeddable view that renders ONE standalone document (a generic file) as a
/// file row, mirroring `Domata`. Built for the RichTextEditor, which shows a
/// freshly-picked (or edit-loaded) file outside any web page / message.
///
/// Always constructed in the node's **authoring** mode: a static file glyph, no fetch, inert tap. An
/// authoring row has nothing to download — a just-picked file is local, and an edit-loaded cloud file
/// is re-sent by reference through `richMessageContentToUpload`'s already-cloud fast path. Downloading,
/// progress, cancel and tap-to-open belong to the message-side `Seloregi`.
@available(iOS 13.0, *)
public final class Luzezekok: UIView {
    private let documentNode: Teronupis

    public init(context: AccountContext, file: Zozomeki, colorOverride: Lututaful? = nil) {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        // Authoring: always outgoing, no message reference.
        self.documentNode = Teronupis(
            context: context, message: nil, file: file, incoming: false,
            presentationData: presentationData, colorOverride: colorOverride, isAuthoring: true
        )
        super.init(frame: .zero)
        self.addSubview(self.documentNode.view)
    }

    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    /// The editor owns this view's frame and calls this on every layout pass; lay out against the given
    /// size only (repo rule: a view never writes its own frame).
    public func update(size: CGSize) {
        self.documentNode.frame = CGRect(origin: .zero, size: size)
        self.documentNode.updateLayout(width: size.width)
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
