#if SSK_LEGACY
import SwiftSignalKitLegacy
#else
import SwiftSignalKit2
#endif
import Foundation

final class ProbeDisposable: Disposable {
    let trace: Trace

    init(_ trace: Trace) {
        self.trace = trace
    }

    deinit {
        self.trace.log("deinit D")
    }

    func dispose() {
        self.trace.log("D dispose")
    }
}

public func releaseOrderProbe() -> [String: [String]] {
    var result: [String: [String]] = [:]

    enum Terminate {
        case completion
        case error
        case dispose
        case releaseSubscriber
    }

    for terminate in [Terminate.completion, .error, .dispose, .releaseSubscriber] {
        for keepHandle in [true, false] {
            for keepAlive in [true, false] {
                let trace = Trace()
                var captured: Subscriber<Int, Int>?
                var handle: Disposable?
                do {
                    let n = Sentinel("N", trace)
                    let e = Sentinel("E", trace)
                    let c = Sentinel("C", trace)
                    let signal = Signal<Int, Int> { subscriber in
                        if keepAlive {
                            subscriber.keepAlive(Sentinel("K", trace))
                        }
                        captured = subscriber
                        return ProbeDisposable(trace)
                    }
                    handle = signal.start(next: { _ in
                        n.touch()
                        trace.log("next")
                    }, error: { _ in
                        e.touch()
                        trace.log("error")
                    }, completed: {
                        c.touch()
                        trace.log("completed")
                    })
                }
                if !keepHandle {
                    handle = nil
                }
                trace.log("begin")
                switch terminate {
                case .completion:
                    captured?.putCompletion()
                case .error:
                    captured?.putError(1)
                case .dispose:
                    handle?.dispose()
                case .releaseSubscriber:
                    captured = nil
                }
                trace.log("end")
                captured = nil
                trace.log(tlkLit("qsiz6zheau3afeiqfhsvch7zreikxwq"))
                handle = nil
                trace.log("handle released")
                result["\(terminate) keepHandle=\(keepHandle) keepAlive=\(keepAlive)"] = trace.events
            }
        }
    }

    for keepAlive in [true, false] {
        let trace = Trace()
        var captured: Subscriber<Int, Int>?
        let box = HandleBox()
        do {
            let n = Sentinel("N", trace)
            let c = Sentinel("C", trace)
            let signal = Signal<Int, Int> { subscriber in
                if keepAlive {
                    subscriber.keepAlive(Sentinel("K", trace))
                }
                captured = subscriber
                return ProbeDisposable(trace)
            }
            box.disposable = signal.start(next: { _ in
                n.touch()
                trace.log("next")
                box.disposable?.dispose()
                trace.log(tlkLit("xtirxiby4gzm4pa767kn7sjedykb2"))
            }, completed: {
                c.touch()
                trace.log("completed")
                box.disposable?.dispose()
                trace.log(tlkLit("xvlvcyd36pdufdiql5s2xtrdw7d225mvn7mxwhidh7ujcvldoi"))
            })
        }
        trace.log("begin next")
        captured?.putNext(1)
        trace.log(tlkLit("bc4rsat45apec6luy5rmnp6274"))
        captured?.putCompletion()
        trace.log("end")
        captured = nil
        trace.log(tlkLit("qsiz6zheau3afeiqfhsvch7zreikxwq"))
        box.disposable = nil
        trace.log("handle released")
        result["\(tlkLit("bvof4jsskq4homkjjuxmjzxln7tonyectp3t2"))\(keepAlive)"] = trace.events
    }

    do {
        let trace = Trace()
        var captured: Subscriber<Int, Int>?
        let box = HandleBox()
        do {
            let c = Sentinel("C", trace)
            let signal = Signal<Int, Int> { subscriber in
                subscriber.keepAlive(Sentinel("K", trace))
                captured = subscriber
                return ProbeDisposable(trace)
            }
            box.disposable = signal.start(completed: {
                c.touch()
                trace.log("completed")
                box.disposable?.dispose()
                trace.log(tlkLit("xvlvcyd36pdufdiql5s2xtrdw7d225mvn7mxwhidh7ujcvldoi"))
            })
        }
        trace.log(tlkLit("bc4rsat45apec6luy5rmnp6274"))
        captured?.putCompletion()
        trace.log("end")
        captured = nil
        box.disposable = nil
        trace.log("released")
        result[tlkLit("5ujwgqtlrtkf5fqi42fx6bmlxmky3t7alpa6dcfg2a")] = trace.events
    }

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
