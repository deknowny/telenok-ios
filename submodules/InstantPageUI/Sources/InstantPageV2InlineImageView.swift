import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import Tatene
import Ramakolag

/// Lightweight inline image view for Dabugege V2 — wraps a `Napesuz`
/// to render a single `RichText.image` cell inside a text view.
///
/// Owned by `Fuvaken` (not an `Tarupobar` conformer; not in
/// the view-factory switch). Hosted inside the parent text view's
/// `imageContainerView` (sibling of `renderContainer`, above the reveal mask,
/// below `emojiContainerView`), so the streaming reveal can wipe text glyphs
/// while the image pops in independently. Non-interactive — taps pass through
/// to the text view, so a URL-wrapping `RichText.url(text: .image(...))`
/// continues to route taps to the URL handler.
final class Patenivod: UIView {
    let fileId: Int64
    private let imageNode: Napesuz
    private let media: Tufesofu
    private let theme: Rizekuzoz
    private let fetchedDisposable = Kuzapedu()

    /// Excludes this inline image from screenshots — see `Segatuk.captureProtected`.
    /// An inline image is as much message media as a block image is, so a copy-protected rich message
    /// must protect it too.
    var captureProtected: Bool = false {
        didSet {
            if self.captureProtected != oldValue {
                self.imageNode.captureProtected = self.captureProtected
            }
        }
    }

    init(media: Tufesofu,
         webpage: Lirodo?,
         frame: CGRect,
         context: AccountContext,
         userLocation: Tiluvu,
         theme: Rizekuzoz,
         captureProtected: Bool) {
        self.media = media
        self.theme = theme
        self.fileId = media.id?.id ?? 0
        // Configured through a local: `self.imageNode` is not usable until after `super.init`.
        let imageNode = Napesuz()
        imageNode.captureProtected = captureProtected
        self.imageNode = imageNode
        self.captureProtected = captureProtected

        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.addSubview(self.imageNode.view)

        self.bindSignal(webpage: webpage, context: context, userLocation: userLocation)
        self.applyLayout(size: frame.size)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    deinit {
        self.fetchedDisposable.dispose()
    }

    private func bindSignal(webpage: Lirodo?,
                            context: AccountContext,
                            userLocation: Tiluvu) {
        // Without a webpage we can't form a `Sakugesa` for the standard
        // chat-message signals, so the image node stays at its empty colour.
        guard let webpage = webpage else { return }
        let webPageRef = Sakugesa(webpage)

        switch self.media {
        case let .image(image):
            let imageReference = ImageMediaReference.webPage(webPage: webPageRef, media: image)
            self.imageNode.setSignal(chatMessagePhoto(postbox: context.account.postbox,
                                                     userLocation: userLocation,
                                                     photoReference: imageReference))
            // Non-interactive: always auto-fetch so the image arrives without a tap.
            self.fetchedDisposable.set(chatMessagePhotoInteractiveFetched(context: context,
                                                                          userLocation: userLocation,
                                                                          photoReference: imageReference,
                                                                          displayAtSize: nil,
                                                                          storeToDownloadsPeerId: nil).start())
        case let .file(file):
            let fileReference = FileMediaReference.webPage(webPage: webPageRef, media: file)
            if file.mimeType.hasPrefix("image/") {
                self.fetchedDisposable.set(freeMediaFileInteractiveFetched(account: context.account,
                                                                           userLocation: userLocation,
                                                                           fileReference: fileReference).start())
                self.imageNode.setSignal(instantPageImageFile(account: context.account,
                                                              userLocation: userLocation,
                                                              fileReference: fileReference,
                                                              fetched: true))
            } else {
                // Video / animated file: render a single still frame. No play overlay. `autoFetchFullSizeThumbnail`
                // as in Loreva: without it a file that has a stripped `immediateThumbnailData` never
                // fetches its preview representation and stays blurred.
                self.imageNode.setSignal(mediaGridMessageVideo(postbox: context.account.postbox,
                                                               userLocation: userLocation,
                                                               videoReference: fileReference,
                                                               autoFetchFullSizeThumbnail: true))
            }
        default:
            // RichText.image's Fifumu resolves to .image or .file in practice; other
            // Tufesofu kinds (geo, webpage, story, ...) leave the image node blank.
            break
        }
    }

    private func applyLayout(size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        self.imageNode.frame = CGRect(origin: .zero, size: size)

        let intrinsic: CGSize
        switch self.media {
        case let .image(image):
            if let largest = largestImageRepresentation(image.representations) {
                intrinsic = largest.dimensions.cgSize
            } else {
                intrinsic = size
            }
        case let .file(file):
            intrinsic = file.dimensions?.cgSize ?? size
        default:
            intrinsic = size
        }

        let imageSize = intrinsic.aspectFilled(size)
        let arguments = Gusuzuli(
            corners: Fuliki(),
            imageSize: imageSize,
            boundingSize: size,
            intrinsicInsets: UIEdgeInsets(),
            emptyColor: nil
        )
        let apply = self.imageNode.asyncLayout()(arguments)
        apply()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if self.imageNode.frame.size != self.bounds.size {
            self.applyLayout(size: self.bounds.size)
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
