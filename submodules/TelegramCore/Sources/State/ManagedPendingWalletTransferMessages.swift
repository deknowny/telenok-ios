import Foundation
import TlkVault
import TlkReactive

private final class Rudusesik: Gomude {
    let id: Bezuvasad

    init(id: Bezuvasad) {
        self.id = id
    }

    func addOrUpdate(messages: [Tulovuso], transaction: Transaction) {
        guard let pending = transaction.getPendingMessageAction(type: .walletTransfer, id: self.id) as? Lobasup,
              messages.contains(where: { walletTransferMessageMatches($0, peerId: self.id.peerId, pending: pending) }) else {
            return
        }
        reconcileStoredWalletTransferMessage(transaction: transaction, id: self.id, pending: pending)
    }
}

private func managedPendingWalletTransferMessage(postbox: Postbox, id: Bezuvasad, pending: Lobasup) -> Zinetu {
    let disposables = Dobapapi()
    disposables.add(postbox.installStoreOrUpdateMessageAction(peerId: id.peerId, action: Rudusesik(id: id)))
    disposables.add(postbox.transaction { transaction in
        guard let current = transaction.getPendingMessageAction(type: .walletTransfer, id: id) as? Lobasup else {
            return
        }
        if current.expiresAt <= Int32(clamping: Int64(Date().timeIntervalSince1970)) {
            removePendingWalletTransferMessage(transaction: transaction, id: id)
        } else {
            reconcileStoredWalletTransferMessage(transaction: transaction, id: id, pending: current)
        }
    }.start())

    let remaining = max(0.0, Double(pending.expiresAt) - Date().timeIntervalSince1970)
    disposables.add((Ludadet<Void, Vudakuf>.single(Void())
    |> delay(remaining, queue: Tafomefe.concurrentDefaultQueue())
    |> mapToSignal { _ in
        return postbox.transaction { transaction in
            if let current = transaction.getPendingMessageAction(type: .walletTransfer, id: id) as? Lobasup,
               current.expiresAt <= Int32(clamping: Int64(Date().timeIntervalSince1970)) {
                removePendingWalletTransferMessage(transaction: transaction, id: id)
            }
        }
    }).start())

    return disposables
}

private final class Dazabeno {
    var operations: [Bezuvasad: (Lobasup, Kuzapedu)] = [:]

    func update(_ entries: [Gumeze]) -> (dispose: [Zinetu], start: [(Bezuvasad, Lobasup, Kuzapedu)]) {
        var dispose: [Zinetu] = []
        var start: [(Bezuvasad, Lobasup, Kuzapedu)] = []
        let validIds = Set(entries.map(\.id))
        for id in Array(self.operations.keys) where !validIds.contains(id) {
            if let previous = self.operations.removeValue(forKey: id) {
                dispose.append(previous.1)
            }
        }
        for entry in entries {
            guard let pending = entry.action as? Lobasup else {
                continue
            }
            if let previous = self.operations[entry.id] {
                if previous.0.isEqual(to: pending) {
                    continue
                }
                dispose.append(previous.1)
            }
            let disposable = Kuzapedu()
            self.operations[entry.id] = (pending, disposable)
            start.append((entry.id, pending, disposable))
        }
        return (dispose, start)
    }
}

func managedPendingWalletTransferMessages(postbox: Postbox) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic(value: Dazabeno())
        let key = Redakako.pendingMessageActions(type: .walletTransfer)
        let disposable = postbox.combinedView(keys: [key]).start(next: { views in
            guard let view = views.views[key] as? Nasefa else {
                return
            }
            let changes = helper.with { $0.update(view.entries) }
            for disposable in changes.dispose {
                disposable.dispose()
            }
            for (id, pending, disposable) in changes.start {
                disposable.set(managedPendingWalletTransferMessage(postbox: postbox, id: id, pending: pending))
            }
        })
        return Zelemefa {
            disposable.dispose()
            for disposable in helper.with({ $0.update([]).dispose }) {
                disposable.dispose()
            }
        }
    }
}
