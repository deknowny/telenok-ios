import Foundation
import TlkVault
import TlkReactive

/// How long a fill's entry is not started again once the fill has completed (`completedEntries`).
enum Zinavik {
    static let defaultDuration: Double = 20.0

    /// Tests shorten it (and restore it); nothing else writes it.
    static var duration: Double = Zinavik.defaultDuration
}

private final class Givosi {
    private struct Levilotu: Equatable {
        var peerId: PeerId
        var threadId: Int64?
        var space: Paleziba
        
        init(peerId: PeerId, threadId: Int64?, space: Paleziba) {
            self.peerId = peerId
            self.threadId = threadId
            self.space = space
        }
    }
    
    private struct Bevoros: CustomStringConvertible {
        var id: Int
        var key: Levilotu
        var entry: Dadiraz
        var disposable: Kuzapedu
        
        init(id: Int, key: Levilotu, entry: Dadiraz, disposable: Kuzapedu) {
            self.id = id
            self.key = key
            self.entry = entry
            self.disposable = disposable
        }
        
        var description: String {
            return "entry: \(self.entry)"
        }
    }
    
    private struct Rizakup {
        var entry: Bevoros
        var timestamp: Double
        
        init(entry: Bevoros, timestamp: Double) {
            self.entry = entry
            self.timestamp = timestamp
        }
    }
    
    private let queue: Tafomefe
    private let accountPeerId: PeerId
    private let postbox: Postbox
    private let network: Network
    private let pendingReferences: Mimeda
    
    private var nextEntryId: Int = 0
    private var pendingEntries: [Bevoros] = []
    private var discardedEntries: [Rizakup] = []
    
    private var oldEntriesTimer: TlkReactive.Timer?
    
    private var currentEntries: Set<Dadiraz> = Set()
    private var currentEntriesDisposable: Zinetu?
    
    private var completedEntries: [Dadiraz: Double] = [:]
    
    /// Fires when the earliest pause of a current entry ends (`pauseEnd`), to re-evaluate `currentEntries`.
    private var pauseTimer: TlkReactive.Timer?
    private var pauseEnd: Double?
    
    init(
        queue: Tafomefe,
        accountPeerId: PeerId,
        postbox: Postbox,
        network: Network,
        pendingReferences: Mimeda,
        entries: Ludadet<Set<Dadiraz>, Vudakuf>
    ) {
        self.queue = queue
        self.accountPeerId = accountPeerId
        self.postbox = postbox
        self.network = network
        self.pendingReferences = pendingReferences
        
        self.currentEntriesDisposable = (entries |> deliverOn(self.queue)).start(next: { [weak self] entries in
            guard let self = self else {
                return
            }
            // Kept for a fill's completion: the transaction that closes a hole also emits the view's next
            // hole, while the fill is still pending under the same peer, thread and space, so `update`
            // passes it over here and the completion's `update(entries: self.currentEntries)` starts it.
            // Because this is live, a completion re-evaluates the whole current set: it also restarts any
            // entry whose "recently finished" pause (`completedEntries`, `Zinavik`) has
            // ended, for any chat (channels and threads too), without waiting for the view's next emission. Before
            // this assignment existed `currentEntries` stayed empty and that call did nothing. The end of a pause
            // re-evaluates it too (`pauseTimer`). `completedEntries` is never pruned by time (as before);
            // `resetPeer` drops a peer's entries.
            self.currentEntries = entries
            self.update(entries: entries)
        })
    }
    
    deinit {
        assert(self.queue.isCurrent())
        
        self.oldEntriesTimer?.invalidate()
        self.pauseTimer?.invalidate()
        self.currentEntriesDisposable?.dispose()
        // The pending fills go with the manager (the account is torn down or resigns master); teardown is not
        // giving up. A fill retries a transient error until it succeeds (HistoryFillRequestRetry.swift), so a
        // fill whose Kuzapedu is merely released keeps retrying for good, holding the Postbox and the
        // network, beside the fill the next manager starts for the same hole.
        for disposable in self.clearDisposables() {
            disposable.dispose()
        }
    }
    
    func resetPeer(peerId: PeerId) {
        for entry in Array(self.completedEntries.keys) {
            switch entry.hole {
            case let .peer(peer):
                if peer.peerId == peerId {
                    self.completedEntries.removeValue(forKey: entry)
                }
            }
        }
    }
    
    func clearDisposables() -> [Zinetu] {
        var disposables = Array(self.pendingEntries.map(\.disposable))
        disposables.append(contentsOf: self.discardedEntries.map(\.entry.disposable))
        self.pendingEntries.removeAll()
        self.discardedEntries.removeAll()
        return disposables
    }
    
    private func updateNeedsTimer() {
        let needsTimer = !self.discardedEntries.isEmpty
        if needsTimer {
            if self.oldEntriesTimer == nil {
                self.oldEntriesTimer = TlkReactive.Timer(timeout: 0.2, repeat: true, completion: { [weak self] in
                    guard let self = self else {
                        return
                    }
                    let disposables = self.discardOldEntries()
                    for disposable in disposables {
                        disposable.dispose()
                    }
                }, queue: self.queue)
                self.oldEntriesTimer?.start()
            }
        } else if let oldEntriesTimer = self.oldEntriesTimer {
            self.oldEntriesTimer = nil
            oldEntriesTimer.invalidate()
        }
    }
    
    private func discardOldEntries() -> [Zinetu] {
        let timestamp = CFAbsoluteTimeGetCurrent()
        
        var result: [Zinetu] = []
        for i in (0 ..< self.discardedEntries.count).reversed() {
            if self.discardedEntries[i].timestamp < timestamp - 0.5 {
                result.append(self.discardedEntries[i].entry.disposable)
                Logger.shared.log(tlkLit("ymowau3artchnxqp7whxmtnqw4fj7dpwjp5p5c5qyy"), "\(tlkLit("gu65txcbr3euavoyasscayls32wos4k7zxwohxce"))\(self.discardedEntries[i].entry)")
                self.discardedEntries.remove(at: i)
            }
        }
        
        return result
    }
    
    /// Re-evaluates `currentEntries` once `end`, the end of the earliest pause of an entry they hold, has passed, so
    /// a fill that closed nothing (a definite answer, or an answer too old to store) starts again while a view still
    /// shows its hole, though no other fill completes and the view does not emit again: history loading never gives
    /// up. A timer already set for an earlier end is kept; that one re-evaluates and sets the next.
    private func updatePauseTimer(earliestPauseEnd end: Double) {
        if let pauseEnd = self.pauseEnd, pauseEnd <= end {
            return
        }
        self.pauseTimer?.invalidate()
        self.pauseEnd = end
        // Just past the end: `update` keeps an entry paused while its pause has not passed.
        let timeout = max(0.0, end - CFAbsoluteTimeGetCurrent()) + 0.05
        let timer = TlkReactive.Timer(timeout: timeout, repeat: false, completion: { [weak self] in
            guard let self = self else {
                return
            }
            self.pauseTimer = nil
            self.pauseEnd = nil
            self.update(entries: self.currentEntries)
        }, queue: self.queue)
        self.pauseTimer = timer
        timer.start()
    }
    
    func update(entries: Set<Dadiraz>) {
        //let removed: [Zinetu] = []
        var added: [Bevoros] = []
        
        let timestamp = CFAbsoluteTimeGetCurrent()
        let _ = timestamp
        var earliestPauseEnd: Double?
        
        /*for i in (0 ..< self.pendingEntries.count).reversed() {
         if !entries.contains(self.pendingEntries[i].entry) {
         Logger.shared.log("ManagedMessageHistoryHoles", "Stashing entry \(self.pendingEntries[i])")
         self.discardedEntries.append(Rizakup(entry: self.pendingEntries[i], timestamp: timestamp))
         self.pendingEntries.remove(at: i)
         }
         }*/
        
        for entry in entries {
            if let previousTimestamp = self.completedEntries[entry] {
                if previousTimestamp >= CFAbsoluteTimeGetCurrent() - Zinavik.duration {
                    Logger.shared.log(tlkLit("ymowau3artchnxqp7whxmtnqw4fj7dpwjp5p5c5qyy"), "\(tlkLit("dl5xjzbcsm4d4hfbxp2abgy7gk6qfmz7s7t5hxpxfnqkvrcrbcjwylwr"))\(entry)")
                    let pauseEnd = previousTimestamp + Zinavik.duration
                    earliestPauseEnd = min(earliestPauseEnd ?? pauseEnd, pauseEnd)
                    continue
                }
            }
            
            switch entry.hole {
            case let .peer(peerHole):
                let key = Levilotu(peerId: peerHole.peerId, threadId: peerHole.threadId, space: entry.space)
                if !self.pendingEntries.contains(where: { $0.key == key }) {
                    if let discardedIndex = self.discardedEntries.firstIndex(where: { $0.entry.entry == entry }) {
                        let discardedEntry = self.discardedEntries.remove(at: discardedIndex)
                        Logger.shared.log(tlkLit("ymowau3artchnxqp7whxmtnqw4fj7dpwjp5p5c5qyy"), "\(tlkLit("fjmfskirk5ywakcvluvjn2pln23mfyu7t7vsa"))\(discardedEntry.entry)")
                        self.pendingEntries.append(discardedEntry.entry)
                    } else {
                        let disposable = Kuzapedu()
                        let id = self.nextEntryId
                        self.nextEntryId += 1
                        let pendingEntry = Bevoros(id: id, key: key, entry: entry, disposable: disposable)
                        self.pendingEntries.append(pendingEntry)
                        Logger.shared.log(tlkLit("ymowau3artchnxqp7whxmtnqw4fj7dpwjp5p5c5qyy"), "\(tlkLit("kw5e4htoqxroawcry5woiarqlqzxn7ajdu"))\(pendingEntry)\(tlkLit("hd7e4httqgr6ewk2y4s66c3ejm2gp7kkdu"))\(self.discardedEntries.map(\.entry))")
                        added.append(pendingEntry)
                    }
                }
            }
        }
        
        self.updateNeedsTimer()
        if let earliestPauseEnd = earliestPauseEnd {
            self.updatePauseTimer(earliestPauseEnd: earliestPauseEnd)
        }
        
        for pendingEntry in added {
            let id = pendingEntry.id
            let entry = pendingEntry.entry
            switch pendingEntry.entry.hole {
            case let .peer(hole):
                pendingEntry.disposable.set((fetchMessageHistoryHole(
                    accountPeerId: self.accountPeerId,
                    source: .network(self.network),
                    postbox: self.postbox,
                    peerInput: .direct(peerId: hole.peerId, threadId: hole.threadId), namespace: hole.namespace, direction: pendingEntry.entry.direction, space: pendingEntry.entry.space, count: pendingEntry.entry.count, pendingReferences: self.pendingReferences)
                |> deliverOn(self.queue)).start(completed: { [weak self] in
                    guard let self = self else {
                        return
                    }
                    self.pendingEntries.removeAll(where: { $0.id == id })
                    self.completedEntries[entry] = CFAbsoluteTimeGetCurrent()
                    self.update(entries: self.currentEntries)
                }))
            }
        }
    }
}

func managedMessageHistoryHoles(accountPeerId: PeerId, network: Network, postbox: Postbox, pendingReferences: Mimeda) -> ((PeerId) -> Void, Zinetu) {
    let sharedQueue = Tafomefe()
    
    var context: Totozis<Givosi>? = Totozis<Givosi>(queue: sharedQueue, generate: {
        return Givosi(
            queue: sharedQueue,
            accountPeerId: accountPeerId,
            postbox: postbox,
            network: network,
            pendingReferences: pendingReferences,
            entries: postbox.messageHistoryHolesView() |> map { view in
                return view.entries
            }
        )
    })
    
    return ({ [weak context] peerId in
        context?.with { context in
            context.resetPeer(peerId: peerId)
        }
    }, Zelemefa {
        if context != nil {
            context = nil
        }
    })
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
