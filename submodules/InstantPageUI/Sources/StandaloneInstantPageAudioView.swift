import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkAccountHub
import TlkKernel
import TlkLook

/// A self-contained, host-embeddable view that renders ONE standalone audio file (music or voice) as a
/// playable music/voice row, mirroring `Vidasesi`. Built for the RichTextEditor,
/// which shows a freshly-picked (or edit-loaded) audio file outside any web page / message. Playback runs
/// through the shared `mediaManager` against a single-item, file-id-keyed `Dibokaf` (each
/// view plays independently; document-wide sequential play is deferred). The underlying
/// `Zadefifup` is music-styled today, so a voice file renders as a music-style row
/// (waveform deferred); playback still uses the `.voice` player type.
@available(iOS 13.0, *)
public final class Domata: UIView {
    private let audioNode: Zadefifup

    public init(context: AccountContext, file: Zozomeki, colorOverride: Vubukenu? = nil) {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        // Authoring: always outgoing, no message reference. `colorOverride` (when the host supplies it) makes the
        // row track the editor's accent/text scheme instead of the outgoing-bubble palette (see the struct).
        self.audioNode = Zadefifup(context: context, message: nil, file: file, incoming: false, presentationData: presentationData, colorOverride: colorOverride)
        super.init(frame: .zero)
        self.addSubview(self.audioNode.view)

        // A synthetic, content-free webpage — the playlist only needs it for media-reference plumbing.
        let webpage = Lirodo(webpageId: Tufesofu.Id(namespace: 0, id: 0), content: .Loaded(Mufeve(
            url: "", displayUrl: "", hash: 0, type: nil, websiteName: nil, title: nil, text: nil,
            embedUrl: nil, embedType: nil, embedSize: nil, duration: nil, author: nil,
            isMediaLargeByDefault: nil, imageIsVideoCover: false, image: nil, file: nil, story: nil,
            attributes: [], instantPage: nil)))
        // File-id-derived, stable playlist id so a re-layout doesn't reset playback state.
        let playlistId = Muvisukof.instantPage(webpageId: Tufesofu.Id(namespace: 0, id: file.fileId.id))
        let pageMedia = Mevadami(index: 0, media: .file(file), url: nil, caption: nil, credit: nil)
        let playlistType: Bofimu = file.isVoice ? .voice : .music

        self.audioNode.play = {
            let playlist = Dibokaf(playlistId: playlistId, webPage: webpage, messageReference: nil, items: [pageMedia], initialItemIndex: 0)
            context.sharedContext.mediaManager.setPlaylist((context, playlist), type: playlistType, control: .playback(.play))
        }
        self.audioNode.togglePlayPause = {
            context.sharedContext.mediaManager.playlistControl(.playback(.togglePlayPause), type: playlistType)
        }
        // Defensive hook, currently UNREACHED in this standalone view: `Zadefifup`
        // only invokes `fetch` from `controlTapped` when its `fetchStatus` is non-nil, and `fetchStatus`
        // is populated only when constructed with a non-nil `message` (we pass `message: nil`). Actual
        // resource fetching is done by the universal media player itself on `play` (it fetches the playlist
        // item automatically), so both a freshly-picked local file and an edit-loaded cloud audio play
        // without this closure. Kept (using the message-free `.standalone(media:)` reference) so the node's
        // fetch path is wired correctly should a future change start surfacing `fetchStatus` here.
        self.audioNode.fetch = {
            let _ = freeMediaFileInteractiveFetched(account: context.account, userLocation: .other, fileReference: .standalone(media: file)).startStandalone()
        }
        let stateSignal = context.sharedContext.mediaManager.filteredPlaylistState(accountId: context.account.id, playlistId: playlistId, itemId: Subove(index: 0), type: playlistType)
        self.audioNode.setPlaybackStatusSignal(stateSignal)
    }
    required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

    public func update(size: CGSize) {
        self.audioNode.frame = CGRect(origin: .zero, size: size)
        self.audioNode.updateLayout(width: size.width)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        self.audioNode.frame = self.bounds
        self.audioNode.updateLayout(width: self.bounds.width)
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
