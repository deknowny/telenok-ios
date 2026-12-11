import Foundation
internal import Palinunob
import TlkVault
import TlkReactive

private typealias SignalKitTimer = TlkReactive.Timer


private final class Budafov {
    private let queue: Tafomefe
    private let network: Network
    let isPerformingUpdate = Ketoni<Bool>(false, ignoreRepeated: true)
    
    private var deadlineDisposable: Zinetu?
    private let currentRequestDisposable = Kuzapedu()
    private var onlineTimer: SignalKitTimer?
    
    init(queue: Tafomefe, deadline: Ludadet<Int32?, Vudakuf>, network: Network) {
        self.queue = queue
        self.network = network
        
        self.deadlineDisposable = (deadline
        |> distinctUntilChanged
        |> deliverOn(self.queue)).start(next: { [weak self] value in
            self?.updateDeadline(value)
        })
    }
    
    deinit {
        assert(self.queue.isCurrent())
        self.deadlineDisposable?.dispose()
        self.currentRequestDisposable.dispose()
        self.onlineTimer?.invalidate()
    }
    
    private func updateDeadline(_ deadline: Int32?) {
        self.isPerformingUpdate.set(true)
        let value: Int32
        if let deadline = deadline {
            value = max(0, deadline - Int32(CFAbsoluteTimeGetCurrent()))
        } else {
            value = -1
        }
        self.currentRequestDisposable.set((self.network.request(Api.functions.account.updateDeviceLocked(period: value))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> deliverOn(self.queue)).start(completed: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.isPerformingUpdate.set(false)
        }))
    }
}

final class Sanilul {
    private let queue = Tafomefe()
    private let impl: Totozis<Budafov>
    
    init(deadline: Ludadet<Int32?, Vudakuf>, network: Network) {
        let queue = self.queue
        self.impl = Totozis(queue: self.queue, generate: {
            return Budafov(queue: queue, deadline: deadline, network: network)
        })
    }
    
    func isPerformingUpdate() -> Ludadet<Bool, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.isPerformingUpdate.get().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
}
