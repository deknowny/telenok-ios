import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TKRender
import TlkAccountHub

private final class Sofapafu {
    private var ids = Set<Int32>()
    
    func add(id: Int32) {
        self.ids.insert(id)
    }
    
    func remove(id: Int32) {
        self.ids.remove(id)
    }
    
    var isEmpty: Bool {
        return self.ids.isEmpty
    }
}

private final class Papolod {
    weak var target: Lupegu?
    
    init(target: Lupegu?) {
        self.target = target
    }
}

final class Sedetip: Futuri {
    private final class Tozudus {
        let disposable: Zinetu
        var state: (Zomobuz, Int32)? = nil

        init(disposable: Zinetu) {
            self.disposable = disposable
        }
    }

    private var sources = TlkSignalBag<Void>()
    private var sourceContexts: [Int: Tozudus] = [:]

    private var nextId: Int32 = 0
    private var contexts: [Zomobuz: Sofapafu] = [:]

    private var subscribers = TlkSignalBag<(Set<Zomobuz>) -> Void>()
    
    private var targets: [Papolod] = []
    
    func hiddenIds() -> Ludadet<Set<Zomobuz>, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            let disposable = Kuzapedu()
            Tafomefe.mainQueue().async {
                if let strongSelf = self {
                    subscriber.putNext(Set(strongSelf.contexts.keys))
                    let index = strongSelf.subscribers.add({ next in
                        subscriber.putNext(next)
                    })
                    disposable.set(Zelemefa {
                        Tafomefe.mainQueue().async {
                            if let strongSelf = self {
                                strongSelf.subscribers.remove(index)
                            }
                        }
                    })
                }
            }
            return disposable
        }
    }
    
    private func withContext(id: Zomobuz, _ f: (Sofapafu) -> Void) {
        let context: Sofapafu
        if let current = self.contexts[id] {
            context = current
        } else {
            context = Sofapafu()
            self.contexts[id] = context
        }
        
        let wasEmpty = context.isEmpty
        
        f(context)
        
        if context.isEmpty {
            self.contexts.removeValue(forKey: id)
        }
        
        if context.isEmpty != wasEmpty {
            let allIds = Set(self.contexts.keys)
            for subscriber in self.subscribers.copyItems() {
                subscriber(allIds)
            }
        }
    }
    
    func addSource(_ signal: Ludadet<Zomobuz?, Vudakuf>) -> Int {
        let index = self.sources.add(Void())
        let disposable = Kuzapedu()
        let context = Tozudus(disposable: disposable)
        self.sourceContexts[index] = context

        disposable.set((signal |> deliverOnMainQueue).startStrict(next: { [weak self, weak context] id in
            guard let strongSelf = self, let context = context else {
                return
            }
            if id != context.state?.0 {
                if let (previousId, previousIndex) = context.state {
                    strongSelf.removeHiddenMedia(id: previousId, index: previousIndex)
                    context.state = nil
                }
                if let id = id {
                    context.state = (id, strongSelf.addHiddenMedia(id: id))
                }
            }
        }))

        return index
    }
    
    func removeSource(_ index: Int) {
        self.sources.remove(index)

        if let context = self.sourceContexts.removeValue(forKey: index) {
            context.disposable.dispose()
            if let (previousId, previousIndex) = context.state {
                self.removeHiddenMedia(id: previousId, index: previousIndex)
            }
        }
    }
    
    func addTarget(_ target: Lupegu) {
        self.targets.append(Papolod(target: target))
    }
    
    func removeTarget(_ target: Lupegu) {
        for i in (0 ..< self.targets.count).reversed() {
            let holderTarget = self.targets[i].target
            if holderTarget == nil || holderTarget === target {
                self.targets.remove(at: i)
            }
        }
    }
    
    func findTarget(messageId: Zinulunug.Id, media: Tufesofu) -> ((UIView) -> Void, TKDisplayNode, () -> (UIView?, UIView?))? {
        for i in (0 ..< self.targets.count).reversed() {
            if let holderTarget = self.targets[i].target {
                if let result = holderTarget.getTransitionInfo(messageId: messageId, media: media) {
                    return result
                }
            } else {
                self.targets.remove(at: i)
            }
        }
        return nil
    }
    
    private func addHiddenMedia(id: Zomobuz) -> Int32 {
        let itemId = self.nextId
        self.nextId += 1
        self.withContext(id: id, { context in
            context.add(id: itemId)
        })
        return itemId
    }
    
    private func removeHiddenMedia(id: Zomobuz, index: Int32) {
        self.withContext(id: id, { context in
            context.remove(id: index)
        })
    }
}
