#if SSK_LEGACY
import SwiftSignalKitLegacy
#else
import SwiftSignalKit2
#endif
import Foundation

public struct Workload {
    public let name: String
    public let operations: Int
    public let run: () -> Void
}

@inline(never)
func blackHole<T>(_ value: T) {
}

final class Counter {
    var value = 0
}

public func memoryWorkloads() -> [(String, Int, (Int) -> [AnyObject])] {
    return [
        (tlkLit("whpbtidkv6sn2nil6kmzrsjacakqy"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count)
            let signal = Signal<Int, NoError>.never()
            for _ in 0 ..< count {
                result.append(signal.start(next: { blackHole($0) }))
            }
            return result
        }),
        (tlkLit("klwnkw4qes23xzniv66mnci6gukhejyj7g2qwcmwauznnci55xla"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count + 1)
            let pipe = ValuePipe<Int>()
            result.append(pipe)
            let signal = pipe.signal() |> map { $0 + 1 } |> map { $0 + 1 } |> map { $0 + 1 } |> map { $0 + 1 } |> map { $0 + 1 }
            for _ in 0 ..< count {
                result.append(signal.start(next: { blackHole($0) }))
            }
            return result
        }),
        (tlkLit("6vbvdsiivpnf6uypug6perw76dod3vkgys6gjfqxu2amxxbv"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count + 3)
            let a = ValuePromise<Int>(1)
            let b = ValuePromise<Int>(2)
            let c = ValuePromise<Int>(3)
            result.append(a)
            result.append(b)
            result.append(c)
            let signal = combineLatest(a.get(), b.get(), c.get())
            for _ in 0 ..< count {
                result.append(signal.start(next: { blackHole($0) }))
            }
            return result
        }),
        (tlkLit("wbmfgybjx3kvpnizefukluzswsolqpemmtmtktcoehqyerduh4"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count + 1)
            let promise = ValuePromise<Int>(1)
            result.append(promise)
            let signal = promise.get() |> mapToSignal { value -> Signal<Int, NoError> in
                return Signal<Int, NoError>.never() |> map { $0 + value }
            }
            for _ in 0 ..< count {
                result.append(signal.start(next: { blackHole($0) }))
            }
            return result
        }),
        (tlkLit("w5yjmqrnljarxgtp25cnekhz5pwh3tpvnew2v5wpj7nlt5rpa6slhqjxtqlq"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count)
            let signal = Signal<Int, NoError>.single(1)
            for _ in 0 ..< count {
                result.append(signal.start(next: { blackHole($0) }))
            }
            return result
        }),
        (tlkLit("thqfaalddd7mwolhhpmi6bdii2hcmvjltc562ab3c6qnaqgc5zqzq"), 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count)
            for i in 0 ..< count {
                let meta = MetaDisposable()
                meta.set(ActionDisposable {
                    blackHole(i)
                })
                result.append(meta)
            }
            return result
        }),
        ("Atomic<Int>", 20000, { count in
            var result: [AnyObject] = []
            result.reserveCapacity(count)
            for i in 0 ..< count {
                result.append(Atomic<Int>(value: i))
            }
            return result
        }),
    ]
}

public func workloads(scale: Int) -> [Workload] {
    var result: [Workload] = []

    let n = 200_000 * scale

    result.append(Workload(name: tlkLit("a3j7bthi7xpzjbinogcvxkpx6v2lce6zf4q6awy"), operations: n, run: {
        let signal = Signal<Int, NoError>.single(1)
        for _ in 0 ..< n {
            signal.start(next: { blackHole($0) }).dispose()
        }
    }))

    result.append(Workload(name: tlkLit("cboeijindb4cumssl44zblnfflzm5743qlqwk"), operations: n, run: {
        let signal = Signal<Int, NoError>.never()
        for _ in 0 ..< n {
            signal.start(next: { blackHole($0) }).dispose()
        }
    }))

    result.append(Workload(name: tlkLit("52wypajww2avvikijqxsdnvvvxuif7iz46mcmox457wa"), operations: n / 4, run: {
        var signal = Signal<Int, NoError>.single(1)
        for _ in 0 ..< 10 {
            signal = signal |> map { $0 &+ 1 }
        }
        for _ in 0 ..< n / 4 {
            let _ = signal.start(next: { blackHole($0) })
        }
    }))

    result.append(Workload(name: tlkLit("axj65tve4tez3rq7oxcfd3hh6j2kkd66cev6wsq"), operations: n * 2, run: {
        let pipe = ValuePipe<Int>()
        var signal = pipe.signal()
        for _ in 0 ..< 10 {
            signal = signal |> map { $0 &+ 1 }
        }
        let disposable = signal.start(next: { blackHole($0) })
        for i in 0 ..< n * 2 {
            pipe.putNext(i)
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("z7oqt7bi6uase7eygj4b5jh5z5nihixy67ayxz7p45mofyhpazuiqjobq6hpgbs26tuq"), operations: n * 2, run: {
        let pipe = ValuePipe<Int>()
        let signal = pipe.signal() |> filter { $0 % 3 != 0 } |> map { $0 / 2 } |> distinctUntilChanged |> map { $0 &* 2 }
        let disposable = signal.start(next: { blackHole($0) })
        for i in 0 ..< n * 2 {
            pipe.putNext(i)
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("r2uyh2ciwfkl2nry4zpnrmglrvmdfi5nhhbim32j2h5hiegyqq5awcgicifgejkyrtr3k"), operations: n, run: {
        let pipe = ValuePipe<Int>()
        let signal = pipe.signal() |> mapToSignal { value -> Signal<Int, NoError> in
            return .single(value) |> map { $0 &+ 1 }
        }
        let disposable = signal.start(next: { blackHole($0) })
        for i in 0 ..< n {
            pipe.putNext(i)
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("r2uyh2ciwfkl2nry4zpnrmglrvmdfi5nhlmyozkmy67smsm5tvzvecgicifgejkyrtr3k"), operations: n, run: {
        let pipe = ValuePipe<Int>()
        let promise = ValuePromise<Int>(1)
        let signal = pipe.signal() |> mapToSignal { value -> Signal<Int, NoError> in
            return promise.get() |> map { $0 &+ value }
        }
        let disposable = signal.start(next: { blackHole($0) })
        for i in 0 ..< n {
            pipe.putNext(i)
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("7jcuvtsbu3ih4uasvkvmud4ywxptxeqyrw7xhcst4pj53sti"), operations: n, run: {
        let a = ValuePromise<Int>(0)
        let b = ValuePromise<Int>(0)
        let c = ValuePromise<Int>(0)
        let disposable = combineLatest(a.get(), b.get(), c.get()).start(next: { blackHole($0) })
        for i in 0 ..< n {
            switch i % 3 {
            case 0:
                a.set(i)
            case 1:
                b.set(i)
            default:
                c.set(i)
            }
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("5tyetobars4cyf4mrb5je3q33cekbc5hualzoqg6tfy7gapmklv34mq"), operations: n / 8, run: {
        let signals = (0 ..< 8).map { Signal<Int, NoError>.single($0) }
        let signal = combineLatest(signals[0], signals[1], signals[2], signals[3], signals[4], signals[5], signals[6], signals[7])
        for _ in 0 ..< n / 8 {
            let _ = signal.start(next: { blackHole($0) })
        }
    }))

    result.append(Workload(name: tlkLit("lxvm4xgzhk4ypyp4w3yzftbeoqbcuys34wwqacmqaqdi7xih47ga"), operations: n / 2, run: {
        let promises = (0 ..< 16).map { ValuePromise<Int>($0) }
        let disposable = combineLatest(promises.map { $0.get() }).start(next: { blackHole($0) })
        for i in 0 ..< n / 2 {
            promises[i % 16].set(i)
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("evvjoxmyokukgkkg7osqxgmeqtytochxjv2khqngycwmr4gjnuxgmdd7hobjm"), operations: n, run: {
        let promise = Promise<Int>()
        let d1 = promise.get().start(next: { blackHole($0) })
        let d2 = promise.get().start(next: { blackHole($0) })
        let d3 = promise.get().start(next: { blackHole($0) })
        for i in 0 ..< n {
            promise.set(.single(i))
        }
        d1.dispose()
        d2.dispose()
        d3.dispose()
    }))

    result.append(Workload(name: tlkLit("en4zirmukg76en2k7tufnf4ps62xwanej572jsxutlxn5jmahyux2ftnggbya"), operations: n, run: {
        let promise = ValuePromise<Int>(1)
        let signal = promise.get()
        for _ in 0 ..< n {
            signal.start(next: { blackHole($0) }).dispose()
        }
    }))

    result.append(Workload(name: tlkLit("5vfuzsia7gobexqqvkvz4v6z7lbcbdqqys7whgyjvsa4ptlz"), operations: n, run: {
        let promise = ValuePromise<Int>(1)
        let signal = promise.get() |> take(1)
        for _ in 0 ..< n {
            let _ = signal.start(next: { blackHole($0) })
        }
    }))

    result.append(Workload(name: tlkLit("r5ja5u453r4p2a2u22t24cx5ckttjmf4vfq24wfql4yrm6pgremstnnchdepbqffa72jfixzuqsa"), operations: n / 4, run: {
        let signal = (Signal<Int, Int>.fail(1) |> `catch` { _ in Signal<Int, Int>.single(2) }) |> then(.single(3)) |> deliverOnMainQueue |> mapError { $0 }
        for _ in 0 ..< n / 4 {
            let _ = signal.start(next: { blackHole($0) })
        }
    }))

    result.append(Workload(name: tlkLit("m5pmmip3hrdasdd35mjt6etih6dflaxvfy5dszm5tmmbalr7wkuezebd4u"), operations: n * 2, run: {
        let meta = MetaDisposable()
        for i in 0 ..< n * 2 {
            meta.set(ActionDisposable {
                blackHole(i)
            })
        }
        meta.dispose()
    }))

    result.append(Workload(name: tlkLit("tbmfm5lgudkulditefslnhjsxtioqlong7mtguqke33yittvom"), operations: n, run: {
        for _ in 0 ..< n / 16 {
            let set = DisposableSet()
            for _ in 0 ..< 16 {
                set.add(EmptyDisposable)
            }
            set.dispose()
        }
    }))

    result.append(Workload(name: "Atomic.modify", operations: n * 4, run: {
        let atomic = Atomic<Int>(value: 0)
        for _ in 0 ..< n * 4 {
            let _ = atomic.modify { $0 &+ 1 }
        }
    }))

    result.append(Workload(name: tlkLit("th7i2aulztx6i7vq74r6gzh4bqgoysbt7bcmucgldvqki"), operations: n, run: {
        let bag = Bag<Int>()
        var indices: [Int] = []
        for i in 0 ..< 64 {
            indices.append(bag.add(i))
        }
        for i in 0 ..< n {
            let slot = i % 64
            bag.remove(indices[slot])
            indices[slot] = bag.add(i)
        }
        blackHole(bag.copyItems())
    }))

    result.append(Workload(name: tlkLit("rvcea4dm7xovjiqdabz2puzh7cokknevn7mtguqnhl3yattlh4"), operations: n * 4, run: {
        let queue = Queue()
        let main = Queue.mainQueue()
        var count = 0
        for _ in 0 ..< n * 2 {
            if queue.isCurrent() {
                count += 1
            }
            if main.isCurrent() {
                count += 1
            }
        }
        blackHole(count)
    }))

    result.append(Workload(name: tlkLit("qowg43bhq4ywm2quwu7ataam574d35zw7i4bmqsw7ksturwlme6x3btw6dfugl3d"), operations: n / 2, run: {
        let queue = Queue()
        let pipe = ValuePipe<Int>()
        let done = DispatchSemaphore(value: 0)
        let total = n / 2
        let counter = Counter()
        let disposable = (pipe.signal() |> deliverOn(queue)).start(next: { _ in
            counter.value += 1
            if counter.value == total {
                done.signal()
            }
        })
        for i in 0 ..< total {
            pipe.putNext(i)
        }
        done.wait()
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("w67vbmr3q66aiboysuuzml2ttxn3lw7auejzismg3ysocb73n3t2iiy"), operations: n * 2, run: {
        let pipe = ValuePipe<Int>()
        let signal = pipe.signal() |> map { $0 &+ 1 } |> map { $0 &+ 1 } |> map { $0 &+ 1 } |> map { $0 &+ 1 }
        let disposable = signal.start(next: { blackHole($0) })
        let per = n * 2 / 8
        DispatchQueue.concurrentPerform(iterations: 8) { t in
            for i in 0 ..< per {
                pipe.putNext(i &+ t)
            }
        }
        disposable.dispose()
    }))

    result.append(Workload(name: tlkLit("rxvja7ralwrxfgixonkxouzcf3t2omlsebqxfheq6rhs52mv7nwlyin6sxtdguzjod25br6u"), operations: n, run: {
        let promise = ValuePromise<Int>(1)
        let signal = promise.get() |> map { $0 &+ 1 } |> map { $0 &+ 1 } |> map { $0 &+ 1 }
        let per = n / 8
        DispatchQueue.concurrentPerform(iterations: 8) { _ in
            for _ in 0 ..< per {
                signal.start(next: { blackHole($0) }).dispose()
            }
        }
    }))

    return result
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
