import Foundation

/// A cancellable observation of a `TlkPickSelection` or `TlkPickEdits`. Dropping the token does not cancel;
/// call `cancel()` (callers wrap it in their disposable).
public final class TlkPickObservation {
    private var onCancel: (() -> Void)?

    init(onCancel: @escaping () -> Void) {
        self.onCancel = onCancel
    }

    public func cancel() {
        let onCancel = self.onCancel
        self.onCancel = nil
        onCancel?()
    }
}

/// Plain observer list: no queues, observers run synchronously on the caller's thread (the picker and the
/// editor use the models on the main thread only, as LegacyComponents' contexts did).
final class TlkPickObservers<Value> {
    private var nextId = 0
    private var observers: [(Int, (Value) -> Void)] = []

    func add(_ observer: @escaping (Value) -> Void) -> TlkPickObservation {
        let id = self.nextId
        self.nextId += 1
        self.observers.append((id, observer))
        return TlkPickObservation(onCancel: { [weak self] in
            self?.observers.removeAll(where: { $0.0 == id })
        })
    }

    func notify(_ value: Value) {
        for (_, observer) in self.observers {
            observer(value)
        }
    }

    var isEmpty: Bool {
        return self.observers.isEmpty
    }
}
