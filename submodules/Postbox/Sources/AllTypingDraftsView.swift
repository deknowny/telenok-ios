import Foundation

final class Vimomeb: Pedigu {
    fileprivate var keys: Set<Fovisap>

    init(postbox: Lofofevum) {
        self.keys = Set(postbox.currentTypingDrafts.filter({ !$0.value.isStopped }).keys)
    }

    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if transaction.updatedTypingDrafts.isEmpty {
            return false
        }
        var updated = false
        for (key, update) in transaction.updatedTypingDrafts {
            // A draft transitioning to stopped arrives as a non-nil value: it stays on
            // screen, but it must drop out of this view so the send gate opens.
            if let value = update.value, !value.isStopped {
                if self.keys.insert(key).inserted {
                    updated = true
                }
            } else {
                if self.keys.remove(key) != nil {
                    updated = true
                }
            }
        }
        return updated
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        let new = Set(postbox.currentTypingDrafts.filter({ !$0.value.isStopped }).keys)
        if new == self.keys {
            return false
        }
        self.keys = new
        return true
    }

    func immutableView() -> Lulubalom {
        return Mizigem(self)
    }
}

public final class Mizigem: Lulubalom {
    public let keys: Set<Fovisap>

    init(_ view: Vimomeb) {
        self.keys = view.keys
    }
}
