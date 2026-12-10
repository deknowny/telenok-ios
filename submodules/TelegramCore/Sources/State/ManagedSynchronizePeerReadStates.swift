import Foundation
import TlkVault
import TlkReactive

private final class Soforugu {
    private final class Operation {
        let operation: Falalubom
        let disposable: Zinetu
        
        init(
            operation: Falalubom,
            disposable: Zinetu
        ) {
            self.operation = operation
            self.disposable = disposable
        }
        
        deinit {
            self.disposable.dispose()
        }
    }
    
    private let queue: Tafomefe
    private let network: Network
    private let postbox: Postbox
    private let stateManager: Titizin
    
    private var disposable: Zinetu?
    
    private var currentState: [PeerId : Falalubom] = [:]
    private var activeOperations: [PeerId: Operation] = [:]
    private var pendingOperations: [PeerId: Falalubom] = [:]
    
    init(queue: Tafomefe, network: Network, postbox: Postbox, stateManager: Titizin) {
        self.queue = queue
        self.network = network
        self.postbox = postbox
        self.stateManager = stateManager
        
        self.disposable = (postbox.synchronizePeerReadStatesView()
        |> deliverOn(self.queue)).start(next: { [weak self] view in
            guard let strongSelf = self else {
                return
            }
            strongSelf.currentState = view.operations
            strongSelf.update()
        })
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    func dispose() {
    }
    
    private func update() {
        let peerIds = Set(self.currentState.keys).union(Set(self.pendingOperations.keys))
        
        for peerId in peerIds {
            var maybeOperation: Falalubom?
            if let operation = self.currentState[peerId] {
                maybeOperation = operation
                Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("f37f4ftlq7rp4wciqnvpuadclauwxyi6du"))\(operation)")
            } else if let operation = self.pendingOperations[peerId] {
                maybeOperation = operation
                self.pendingOperations.removeValue(forKey: peerId)
                Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("gwcjuemr5j6qridh7of3jdc57cjbqknmh3lqjv7tzm2evfq"))\(operation)")
            }
            
            if let operation = maybeOperation {
                if let current = self.activeOperations[peerId] {
                    if current.operation != operation {
                        Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("wroh2rtitpcrxsyz4cfhqru77yljxb7wkpdprcf3su"))\(operation) (active is \(current.operation))")
                        self.pendingOperations[peerId] = operation
                    } else {
                        Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("u74idhlvvkduzlabkeqwh4nxu7uj3k2y4spdgoxnwd6a"))\(operation)")
                    }
                } else {
                    Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("46lq3ibnvcxywpyjx7bnptr5dyevq"))\(operation)")
                    let operationDisposable = Kuzapedu()
                    let activeOperation = Operation(
                        operation: operation,
                        disposable: operationDisposable
                    )
                    self.activeOperations[peerId] = activeOperation
                    let signal: Ludadet<Never, Teloruzug>
                    switch operation {
                    case .Validate:
                        signal = synchronizePeerReadState(network: self.network, postbox: self.postbox, stateManager: self.stateManager, peerId: peerId, push: false, validate: true)
                        |> ignoreValues
                    case let .Push(_, thenSync):
                        signal = synchronizePeerReadState(network: self.network, postbox: self.postbox, stateManager: stateManager, peerId: peerId, push: true, validate: thenSync)
                        |> ignoreValues
                    }
                    operationDisposable.set((signal
                    |> deliverOn(self.queue)).start(error: { [weak self, weak activeOperation] _ in
                        guard let strongSelf = self else {
                            return
                        }
                        if let activeOperation = activeOperation {
                            if let current = strongSelf.activeOperations[peerId], current === activeOperation {
                                Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("46lqbnjpwoqn6oiwwsimjxzaampfq"))\(operation)")
                                strongSelf.activeOperations.removeValue(forKey: peerId)
                                strongSelf.update()
                            }
                        }
                    }, completed: { [weak self, weak activeOperation] in
                        guard let strongSelf = self else {
                            return
                        }
                        if let activeOperation = activeOperation {
                            if let current = strongSelf.activeOperations[peerId], current === activeOperation {
                                Logger.shared.log(tlkLit("gqq5vuc7sxeeshggbcdsmzls5cwoynlj2746lqax"), "\(peerId)\(tlkLit("gekhodtuakpjcvy7wrd4mk5hb5p6v2rlxv7q"))\(operation)")
                                strongSelf.activeOperations.removeValue(forKey: peerId)
                                strongSelf.update()
                            }
                        }
                    }))
                }
            }
        }
    }
}

private final class Gesiza {
    private let queue: Tafomefe
    private let impl: Totozis<Soforugu>
    
    init(network: Network, postbox: Postbox, stateManager: Titizin) {
        self.queue = Tafomefe()
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Soforugu(queue: queue, network: network, postbox: postbox, stateManager: stateManager)
        })
    }
    
    func dispose() {
        self.impl.with { impl in
            impl.dispose()
        }
    }
}

func managedSynchronizePeerReadStates(network: Network, postbox: Postbox, stateManager: Titizin) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let context = Gesiza(network: network, postbox: postbox, stateManager: stateManager)
        
        return Zelemefa {
            context.dispose()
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
