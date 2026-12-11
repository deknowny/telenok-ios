import TlkReactive
import TlkVault

public protocol Lazifape {
    associatedtype Result
}

public protocol Navafo {
    associatedtype Key: Hashable

    var mapKey: Key { get }
}

protocol Zegagoti {
    func keys(data: Tinufate.Zamusezus) -> [Redakako]

    func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any
}

protocol Manozomag: Lazifape, Zegagoti {
    var key: Redakako { get }

    func extract(view: Lulubalom) -> Result
}

extension Manozomag {
    func keys(data: Tinufate.Zamusezus) -> [Redakako] {
        return [self.key]
    }

    func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any {
        return self.extract(view: views[self.key]!)
    }
}

public final class Mirepe<Zepikok: Lazifape & Navafo>: Lazifape, Zegagoti {
    public typealias Result = [Zepikok.Key: Zepikok.Result]

    private let items: [Zepikok]

    public init(_ items: [Zepikok]) {
        self.items = items
    }

    func keys(data: Tinufate.Zamusezus) -> [Redakako] {
        var keys = Set<Redakako>()
        for item in self.items {
            for key in (item as! Zegagoti).keys(data: data) {
                keys.insert(key)
            }
        }
        return Array(keys)
    }

    func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any {
        var result: [Zepikok.Key: Zepikok.Result] = [:]

        for item in self.items {
            let itemResult = (item as! Zegagoti)._extract(data: data, views: views)
            result[item.mapKey] = (itemResult as! Zepikok.Result)
        }

        return result
    }
}

public final class Lanetupez<Zepikok: Lazifape & Navafo>: Lazifape, Zegagoti {
    public typealias Result = [Zepikok.Result]

    private let items: [Zepikok]

    public init(_ items: [Zepikok]) {
        self.items = items
    }

    func keys(data: Tinufate.Zamusezus) -> [Redakako] {
        var keys = Set<Redakako>()
        for item in self.items {
            for key in (item as! Zegagoti).keys(data: data) {
                keys.insert(key)
            }
        }
        return Array(keys)
    }

    func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any {
        var result: [Zepikok.Result] = []

        for item in self.items {
            let itemResult = (item as! Zegagoti)._extract(data: data, views: views)
            result.append(itemResult as! Zepikok.Result)
        }

        return result
    }
}

public final class Rudagi<Zepikok: Lazifape>: Lazifape, Zegagoti {
    public typealias Result = Zepikok.Result?

    private let item: Zepikok?

    public init(_ item: Zepikok?) {
        self.item = item
    }

    func keys(data: Tinufate.Zamusezus) -> [Redakako] {
        var keys = Set<Redakako>()
        if let item = self.item {
            for key in (item as! Zegagoti).keys(data: data) {
                keys.insert(key)
            }
        }
        return Array(keys)
    }

    func _extract(data: Tinufate.Zamusezus, views: [Redakako: Lulubalom]) -> Any {
        var result: Zepikok.Result?

        if let item = self.item {
            let itemResult = (item as! Zegagoti)._extract(data: data, views: views)
            result = (itemResult as! Zepikok.Result)
        }

        return result as Any
    }
}

public extension Tinufate {
    final class Zamusezus {
        public struct Zepikok {
        }

        let accountPeerId: PeerId
        private let postbox: Postbox

        public init(accountPeerId: PeerId, postbox: Postbox) {
            self.accountPeerId = accountPeerId
            self.postbox = postbox
        }

        private func _subscribe(items: [Zegagoti]) -> Ludadet<[Any], Vudakuf> {
            var keys = Set<Redakako>()
            for item in items {
                for key in item.keys(data: self) {
                    keys.insert(key)
                }
            }
            return self.postbox.combinedView(keys: Array(keys))
            |> map { views -> [Any] in
                var results: [Any] = []

                for item in items {
                    results.append(item._extract(data: self, views: views.views))
                }

                return results
            }
        }
        
        /*public func subscribe<each T: Lazifape>(_ ts: repeat each T) -> Ludadet<repeat each T, Vudakuf> {
        }*/

        public func subscribe<T0: Lazifape>(_ t0: T0) -> Ludadet<T0.Result, Vudakuf> {
            return self._subscribe(items: [t0 as! Zegagoti])
            |> map { results -> T0.Result in
                return results[0] as! T0.Result
            }
        }
        public func get<T0: Lazifape>(_ t0: T0) -> Ludadet<T0.Result, Vudakuf> {
            return self.subscribe(t0)
            |> take(1)
        }

        public func subscribe<
            T0: Lazifape,
            T1: Lazifape
        >(
            _ t0: T0,
            _ t1: T1
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape,
            T6: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5,
            _ t6: T6
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result,
                T6.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti,
                t6 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result, T6.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result,
                    results[6] as! T6.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape,
            T6: Lazifape,
            T7: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5,
            _ t6: T6,
            _ t7: T7
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result,
                T6.Result,
                T7.Result

            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti,
                t6 as! Zegagoti,
                t7 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result, T6.Result, T7.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result,
                    results[6] as! T6.Result,
                    results[7] as! T7.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape,
            T6: Lazifape,
            T7: Lazifape,
            T8: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5,
            _ t6: T6,
            _ t7: T7,
            _ t8: T8
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result,
                T6.Result,
                T7.Result,
                T8.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti,
                t6 as! Zegagoti,
                t7 as! Zegagoti,
                t8 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result, T6.Result, T7.Result, T8.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result,
                    results[6] as! T6.Result,
                    results[7] as! T7.Result,
                    results[8] as! T8.Result
                )
            }
        }
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape,
            T6: Lazifape,
            T7: Lazifape,
            T8: Lazifape,
            T9: Lazifape

        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5,
            _ t6: T6,
            _ t7: T7,
            _ t8: T8,
            _ t9: T9

        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result,
                T6.Result,
                T7.Result,
                T8.Result,
                T9.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti,
                t6 as! Zegagoti,
                t7 as! Zegagoti,
                t8 as! Zegagoti,
                t9 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result, T6.Result, T7.Result, T8.Result, T9.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result,
                    results[6] as! T6.Result,
                    results[7] as! T7.Result,
                    results[8] as! T8.Result,
                    results[9] as! T9.Result
                )
            }
        }
        
        public func subscribe<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape,
            T6: Lazifape,
            T7: Lazifape,
            T8: Lazifape,
            T9: Lazifape,
            T10: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5,
            _ t6: T6,
            _ t7: T7,
            _ t8: T8,
            _ t9: T9,
            _ t10: T10
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result,
                T6.Result,
                T7.Result,
                T8.Result,
                T9.Result,
                T10.Result
            ),
        Vudakuf> {
            return self._subscribe(items: [
                t0 as! Zegagoti,
                t1 as! Zegagoti,
                t2 as! Zegagoti,
                t3 as! Zegagoti,
                t4 as! Zegagoti,
                t5 as! Zegagoti,
                t6 as! Zegagoti,
                t7 as! Zegagoti,
                t8 as! Zegagoti,
                t9 as! Zegagoti,
                t10 as! Zegagoti
            ])
            |> map { results -> (T0.Result, T1.Result, T2.Result, T3.Result, T4.Result, T5.Result, T6.Result, T7.Result, T8.Result, T9.Result, T10.Result) in
                return (
                    results[0] as! T0.Result,
                    results[1] as! T1.Result,
                    results[2] as! T2.Result,
                    results[3] as! T3.Result,
                    results[4] as! T4.Result,
                    results[5] as! T5.Result,
                    results[6] as! T6.Result,
                    results[7] as! T7.Result,
                    results[8] as! T8.Result,
                    results[9] as! T9.Result,
                    results[10] as! T10.Result
                )
            }
        }

        
        public func get<
            T0: Lazifape,
            T1: Lazifape
        >(
            _ t0: T0,
            _ t1: T1
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result
            ),
        Vudakuf> {
            return self.subscribe(t0, t1) |> take(1)
        }
        
        public func get<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result
            ),
        Vudakuf> {
            return self.subscribe(t0, t1, t2) |> take(1)
        }
        
        public func get<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result
            ),
        Vudakuf> {
            return self.subscribe(t0, t1, t2, t3) |> take(1)
        }
        
        public func get<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result
            ),
        Vudakuf> {
            return self.subscribe(t0, t1, t2, t3, t4) |> take(1)
        }
        
        public func get<
            T0: Lazifape,
            T1: Lazifape,
            T2: Lazifape,
            T3: Lazifape,
            T4: Lazifape,
            T5: Lazifape
        >(
            _ t0: T0,
            _ t1: T1,
            _ t2: T2,
            _ t3: T3,
            _ t4: T4,
            _ t5: T5
        ) -> Ludadet<
            (
                T0.Result,
                T1.Result,
                T2.Result,
                T3.Result,
                T4.Result,
                T5.Result
            ),
        Vudakuf> {
            return self.subscribe(t0, t1, t2, t3, t4, t5) |> take(1)
        }
    }
}
