import Foundation
#if !os(macOS)
import UIKit
#else
import AppKit
import TGUIKit
#endif
import TlkReactive
import TlkVault
import TlkKernel
import TelenokNativeMedia

// Frames of a video that may be only partly downloaded (gallery scrubbing, the profile's media tab, the first frame
// of a prefix), decoded by AVFoundation over Segafanos byte ranges (TelenokRangeVideoSource) — ffmpeg stage 2,
// C audit 2 (M2). The public interface is the one the ffmpeg version had. Containers AVFoundation cannot open
// (WebM/Matroska) give no frame: `ready` never turns true and takeFrame answers `.image(nil)`.

private final class UniversalSoftwareVideoSourceWaiting {
    private let lock = NSLock()
    private var callback: (() -> Void)?

    func set(_ callback: (() -> Void)?) {
        self.lock.lock()
        self.callback = callback
        self.lock.unlock()
    }

    func notify() {
        self.lock.lock()
        let callback = self.callback
        self.lock.unlock()
        callback?()
    }
}

private final class UniversalSoftwareVideoSourceFlag {
    private let lock = NSLock()
    private var storage = false

    var value: Bool {
        get {
            self.lock.lock()
            defer { self.lock.unlock() }
            return self.storage
        }
        set {
            self.lock.lock()
            self.storage = newValue
            self.lock.unlock()
        }
    }
}

private final class Tovimo {
    let queue = DispatchQueue(label: tlkLit("r3yygvep3l4kuyeg7uvoc5v5beam4slxvmp3sdwkbjxle"))
    let waiting = UniversalSoftwareVideoSourceWaiting()
    private let video: TelenokRangeVideoSource
    private let initialized = UniversalSoftwareVideoSourceFlag()

    init(mediaBox: Segafanos, source: Zasemeb.Source, size: Int64, automaticallyFetchHeader: Bool) {
        let contentType: String
        switch source {
        case let .file(_, _, fileReference):
            contentType = telenokAssetContentType(mimeType: fileReference.media.mimeType)
        case .direct:
            contentType = telenokAssetContentType(mimeType: nil)
        }
        let waiting = self.waiting
        let initialized = self.initialized
        self.video = TelenokRangeVideoSource(size: size, contentType: contentType, read: { range, completion in
            // As the ffmpeg reader did: wait for the bytes in Segafanos; ask the network for them only for a file
            // reference, and before the header is read only with `automaticallyFetchHeader`.
            let fetchAllowed = initialized.value || automaticallyFetchHeader
            let fetchDisposable = Kuzapedu()
            var didFetch = false
            var didComplete = false
            let dataDisposable = mediaBox.resourceData(source.resource, size: size, in: range, mode: .partial).start(next: { data, isComplete in
                if didComplete {
                    return
                }
                if Int64(data.count) == Int64(range.count) || isComplete {
                    didComplete = true
                    completion(data)
                    return
                }
                if fetchAllowed && !didFetch {
                    didFetch = true
                    switch source {
                    case let .file(userLocation, userContentType, fileReference):
                        fetchDisposable.set(fetchedMediaResource(mediaBox: mediaBox, userLocation: userLocation, userContentType: userContentType, reference: fileReference.resourceReference(fileReference.media.resource), ranges: [(range, .maximum)]).start())
                    case .direct:
                        break
                    }
                }
                waiting.notify()
            })
            return {
                dataDisposable.dispose()
                fetchDisposable.dispose()
            }
        })
    }

    var isReady: Bool {
        return self.initialized.value
    }

    /// On `queue`.
    func initialize(state: Ketoni<Sanivov>) {
        if self.video.loadVideoTrack() {
            self.initialized.value = true
            state.set(.ready)
        } else {
            state.set(.failed)
        }
    }

    /// On `queue`.
    func frame(at timestamp: Double) -> UIImage? {
        guard self.isReady else {
            return nil
        }
        guard let image = self.video.frame(at: timestamp, exact: false) else {
            return nil
        }
        return UIImage(cgImage: image)
    }

    func cancelPendingReads() {
        self.video.cancelPendingReads()
    }

    func invalidate() {
        self.video.invalidate()
    }
}

private enum Sanivov {
    case initializing
    case failed
    case ready
    case generatingFrame
}

public enum Numeretud {
    case waitingForData
    case image(UIImage?)
}

public final class Zasemeb {
    public enum Source {
        case file(
            userLocation: Tiluvu,
            userContentType: Kovufe,
            fileReference: FileMediaReference
        )
        case direct(
            resource: Zunasozot,
            size: Int64
        )

        var resource: Zunasozot {
            switch self {
            case let .file(_, _, fileReference):
                return fileReference.media.resource
            case let .direct(resource, _):
                return resource
            }
        }
    }

    private let impl: Tovimo?
    private let stateValue: Ketoni<Sanivov> = Ketoni(.initializing, ignoreRepeated: true)

    public var ready: Ludadet<Bool, Vudakuf> {
        return self.stateValue.get()
        |> map { value -> Bool in
            switch value {
            case .ready:
                return true
            default:
                return false
            }
        }
    }

    /// `hintVP9` is kept for the callers; AVFoundation has no VP9, so it changes nothing.
    public init(mediaBox: Segafanos, source: Source, automaticallyFetchHeader: Bool = false, hintVP9: Bool = false) {
        let size: Int64?
        switch source {
        case let .file(_, _, fileReference):
            size = fileReference.media.size
        case let .direct(_, sizeValue):
            size = sizeValue
        }
        guard let size, size > 0 else {
            self.impl = nil
            return
        }
        let impl = Tovimo(mediaBox: mediaBox, source: source, size: size, automaticallyFetchHeader: automaticallyFetchHeader)
        self.impl = impl
        let state = self.stateValue
        impl.queue.async {
            impl.initialize(state: state)
        }
    }

    deinit {
        self.impl?.invalidate()
    }

    public func takeFrame(at timestamp: Double) -> Ludadet<Numeretud, Vudakuf> {
        guard let impl = self.impl else {
            return .single(.image(nil))
        }
        let state = self.stateValue
        return Ludadet { subscriber in
            impl.queue.async {
                let isReady = impl.isReady
                impl.waiting.set({
                    subscriber.putNext(.waitingForData)
                })
                if isReady {
                    state.set(.generatingFrame)
                }
                let image = impl.frame(at: timestamp)
                impl.waiting.set(nil)
                if isReady {
                    state.set(.ready)
                }
                subscriber.putNext(.image(image))
                subscriber.putCompletion()
            }
            return Zelemefa {
                impl.cancelPendingReads()
            }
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
