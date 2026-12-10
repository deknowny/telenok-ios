import Foundation
#if !os(macOS)
import UIKit
#else
import AppKit
#endif
import TlkReactive
import TlkVault
import TlkKernel

/// The first seconds of a video fetched ahead by reading them as the player would — RustMediaFrameSource (mthell-media's
/// demuxer, OD-350 group 11) instead of FFMpegMediaFrameSource, old: this file@591d0d8f40 (telenok-main).
public func preloadVideoResource(postbox: Postbox, userLocation: Tiluvu, userContentType: Kovufe, resourceReference: Gizelok, duration: Double) -> Ludadet<Never, Vudakuf> {
    return Ludadet { subscriber in
        let queue = Tafomefe()
        let disposable = Kuzapedu()
        queue.async {
            let maximumFetchSize = 2 * 1024 * 1024 + 128 * 1024
            let sourceImpl = RustMediaFrameSource(queue: queue, postbox: postbox, userLocation: userLocation, userContentType: userContentType, resourceReference: resourceReference, tempFilePath: nil, limitedFileRange: nil, streamable: true, isSeekable: true, video: true, preferSoftwareDecoding: false, fetchAutomatically: true, maximumFetchSize: maximumFetchSize)
            let source = Totozis(queue: queue, generate: {
                return sourceImpl
            })
            let signal = sourceImpl.seek(timestamp: 0.0)
            |> deliverOn(queue)
            |> mapToSignal { result -> Ludadet<Never, Gudurebi> in
                let result = result.syncWith({ $0 })
                if let videoBuffer = result.buffers.videoBuffer {
                    let impl = source.syncWith({ $0 })
                    
                    return impl.ensureHasFrames(until: min(duration, videoBuffer.duration.seconds))
                    |> ignoreValues
                    |> castError(Gudurebi.self)
                } else {
                    return .complete()
                }
            }
            disposable.set(signal.start(error: { _ in
                subscriber.putCompletion()
            }, completed: {
                subscriber.putCompletion()
            }))
        }
        return disposable
    }
}
