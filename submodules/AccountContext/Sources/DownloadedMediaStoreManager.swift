import Foundation
import TlkKernel
import TlkPrefs
import TlkReactive

public protocol Tofevapip: AnyObject {
    func store(_ media: Kemiva, timestamp: Int32, peerId: Borusedu.Id)
}

public func storeDownloadedMedia(storeManager: Tofevapip?, media: Kemiva, peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    guard case let .message(message, _) = media, let timestamp = message.timestamp, let incoming = message.isIncoming, incoming, let secret = message.isSecret, !secret else {
        return .complete()
    }
    
    return Ludadet { [weak storeManager] subscriber in
        storeManager?.store(media, timestamp: timestamp, peerId: peerId)
        subscriber.putCompletion()
        return EmptyDisposable
    }
}
