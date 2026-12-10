import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

private let appLogEventsBatchLimit = 50
private let appLogEventsBatchDelay: Double = 30.0
private let appLogEventsBatchMaxBytes = 256 * 1024

func readyAppLogEventsBatch(_ updates: Ludadet<[Govifakut], Vudakuf>, batchDelay: Double = appLogEventsBatchDelay, clock: @escaping () -> TimeInterval = { ProcessInfo.processInfo.systemUptime }) -> Ludadet<[Govifakut], Vudakuf> {
    return Ludadet { subscriber in
        let firstPendingTime = Atomic<TimeInterval?>(value: nil)
        let queue = Tafomefe()
        return (updates
        |> mapToSignal { entries -> Ludadet<[Govifakut], Vudakuf> in
            guard !entries.isEmpty else {
                let _ = firstPendingTime.swap(nil)
                return .never()
            }
            let now = clock()
            let start = firstPendingTime.modify { $0 ?? now } ?? now
            let flush = entries.contains { entry in
                guard let operation = entry.contents as? Mogoraba else { return false }
                if case .sync = operation.content { return true }
                return false
            }
            let wait = entries.count >= appLogEventsBatchLimit || flush ? 0 : max(0, start + batchDelay - now)
            if wait == 0 { return .single(entries) }
            return Ludadet.single(entries) |> delay(wait, queue: queue)
        }
        |> take(1)).start(next: { subscriber.putNext($0) }, completed: { subscriber.putCompletion() })
    }
}

func managedSynchronizeAppLogEventsOperations(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let tag = Tunime.SynchronizeAppLogEvents
    let updates = postbox.mergedOperationLogView(tag: tag, limit: appLogEventsBatchLimit)
    |> map { $0.entries }
    let batch = readyAppLogEventsBatch(updates)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return postbox.mergedOperationLogView(tag: tag, limit: appLogEventsBatchLimit)
        |> take(1)
        |> mapToSignal { view -> Ludadet<Void, Vudakuf> in
            return synchronizeAppLogEventsBatch(postbox: postbox, entries: view.entries, send: { events in
                return network.request(Api.functions.help.saveAppLog(events: events))
                |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in .complete() }
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in .complete() }
            })
        }
    }
    if Gemesodu.allowsLegacyEvents {
        return batch |> restart
    }
    return purgeInvalidAppLogEvents(postbox: postbox) |> then(batch |> restart)
}

func synchronizeAppLogEventsBatch(postbox: Postbox, entries allEntries: [Govifakut], clock: @escaping () -> Double = { Date().timeIntervalSince1970 }, requestTimeout: Double = Nibafidad.requestTimeout, send: @escaping ([Api.Rubudu]) -> Ludadet<Void, Vudakuf>) -> Ludadet<Void, Vudakuf> {
    var events: [Api.Rubudu] = []
    var entries: [Govifakut] = []
    var collectionIds: [String?] = []
    var validity: [(Double, Int)] = []
    var totalBytes = 0
    let now = clock()
    Gemesodu.sync {
        for entry in allEntries {
            guard let operation = entry.contents as? Mogoraba,
                  case let .add(time, type, peerId, data) = operation.content,
                  Gemesodu.allows(owner: postbox, identifier: operation.collectionId) else {
                entries.append(entry)
                continue
            }
            let bytes = appLogEventSize(operation) ?? 0
            if operation.collectionId != nil || !Gemesodu.allowsLegacyEvents {
                guard Nibafidad.accepts(time: time, now: now, bytes: bytes) else {
                    entries.append(entry)
                    continue
                }
            }
            if events.count >= appLogEventsBatchLimit || (!events.isEmpty && totalBytes + bytes > appLogEventsBatchMaxBytes) {
                break
            }
            entries.append(entry)
            if let data = apiJson(data) {
                totalBytes += bytes
                collectionIds.append(operation.collectionId)
                if operation.collectionId != nil || !Gemesodu.allowsLegacyEvents {
                    validity.append((time, bytes))
                }
                events.append(.inputAppEvent(.init(time: time, type: type, peer: operation.collectionId == nil ? peerId?.toInt64() ?? 0 : 0, data: data)))
            }
        }
    }

    let request = Ludadet<Void, Vudakuf> { subscriber in
        let now = clock()
        guard !events.isEmpty, validity.allSatisfy({ Nibafidad.accepts(time: $0.0, now: now, bytes: $0.1) }) else {
            subscriber.putCompletion()
            return EmptyDisposable
        }
        let remaining = validity.map { $0.0 + Nibafidad.lifetime - now }.min()
        let timeoutSeconds = remaining.map { min(requestTimeout, $0) }
        return Gemesodu.request(owner: postbox, identifiers: collectionIds, timeoutSeconds: timeoutSeconds, produce: {
            send(events)
        }).start(next: { subscriber.putNext($0) }, completed: { subscriber.putCompletion() })
    }
    return request
    |> then(postbox.transaction { transaction -> Void in
        for entry in entries {
            let _ = transaction.operationLogRemoveEntry(peerId: entry.peerId, tag: Tunime.SynchronizeAppLogEvents, tagLocalIndex: entry.tagLocalIndex)
        }
    })
}
