import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private typealias SignalKitTimer = TlkReactive.Timer

private final class Vetuben {
    struct Zofupoto: Equatable {
        var peerId: PeerId
        var timestamp: UInt32
    }
    
    var entry: (Zofupoto, Kuzapedu)?
    
    func update(_ head: Zofupoto?) -> (disposeOperations: [Zinetu], beginOperations: [(Zofupoto, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(Zofupoto, Kuzapedu)] = []
        
        if self.entry?.0 != head {
            if let (_, disposable) = self.entry {
                self.entry = nil
                disposeOperations.append(disposable)
            }
            if let head = head {
                let disposable = Kuzapedu()
                self.entry = (head, disposable)
                beginOperations.append((head, disposable))
            }
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        if let entry = entry {
            return [entry.1]
        } else {
            return []
        }
    }
}

func managedPeerTimestampAttributeOperations(network: Network, postbox: Postbox) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic(value: Vetuben())
        
        let timeOffsetOnce = Ludadet<Double, Vudakuf> { subscriber in
            subscriber.putNext(network.globalTimeDifference)
            return EmptyDisposable
        }
        
        let timeOffset = (
            timeOffsetOnce
            |> then(
                Ludadet<Double, Vudakuf>.complete()
                |> delay(1.0, queue: .mainQueue())
            )
        )
        |> restart
        |> map { value -> Double in
            round(value)
        }
        |> distinctUntilChanged

        let disposable = combineLatest(timeOffset, postbox.combinedView(keys: [Redakako.peerTimeoutAttributes])).start(next: { timeOffset, views in
            guard let view = views.views[Redakako.peerTimeoutAttributes] as? Momiso else {
                return
            }
            let topEntry = view.minValue.flatMap { value in
                return Vetuben.Zofupoto(peerId: value.peerId, timestamp: value.timestamp)
            }
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(Vetuben.Zofupoto, Kuzapedu)]) in
                return helper.update(topEntry)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (entry, disposable) in beginOperations {
                let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970 + timeOffset
                let delay = max(0.0, Double(entry.timestamp) - timestamp)
                let signal = Ludadet<Void, Vudakuf>.complete()
                |> suspendAwareDelay(delay, queue: Tafomefe.concurrentDefaultQueue())
                |> then(postbox.transaction { transaction -> Void in
                    if let peer = transaction.getPeer(entry.peerId) {
                        if let user = peer as? Veponis {
                            updatePeersCustom(transaction: transaction, peers: [user.withUpdatedEmojiStatus(nil)], update: { _, updated in updated })
                        }
                    }
                    //failsafe
                    transaction.removePeerTimeoutAttributeEntry(peerId: entry.peerId, timestamp: entry.timestamp)
                })
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            disposable.dispose()
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
        }
    }
}
