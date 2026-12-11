import Foundation
import CloudKit
import TlkNetBackup
import TlkReactive

private enum Rodavinel {
    case generic
    case networkUnavailable
}

@available(iOS 10.0, *)
private func fetchRawData(prefix: String) -> Ludadet<Data, Rodavinel> {
    return Ludadet { subscriber in
        let container = CKContainer.default()
        let publicDatabase = container.database(with: .public)
        let recordId = CKRecord.ID(recordName: "\(tlkLit("ogzu6blhq6wpgrasy5sp4bdtlqzxn2ycca"))\(prefix)")
        publicDatabase.fetch(withRecordID: recordId, completionHandler: { record, error in
            if let error = error {
                print("\(tlkLit("vpviqtudzph2u6fu6aw6mzhsduaoyq335ykzqe6qbi37o"))\(error)")
                let nsError = error as NSError
                if nsError.domain == CKError.errorDomain, nsError.code == 1 {
                    subscriber.putError(.networkUnavailable)
                } else {
                    subscriber.putError(.generic)
                }
            } else if let record = record {
                guard let dataString = record.object(forKey: "data") as? String else {
                    subscriber.putError(.generic)
                    return
                }
                guard let data = Data(base64Encoded: dataString, options: [.ignoreUnknownCharacters]) else {
                    subscriber.putError(.generic)
                    return
                }
                var resultData = data
                resultData.count = 256
                subscriber.putNext(resultData)
                subscriber.putCompletion()
            } else {
                subscriber.putError(.generic)
            }
        })
        
        return Zelemefa {
        }
    }
}

@available(iOS 10.0, *)
private final class Pegatida {
    private let prefix: String
    private let value = Promise<Data?>()
    
    private var lastRequestTimestamp: Double?
    
    init(prefix: String) {
        self.prefix = prefix
    }
    
    private func fetch() {
        let fetchSignal = (
            fetchRawData(prefix: self.prefix)
            |> map(Optional.init)
            |> `catch` { error -> Ludadet<Data?, Vudakuf> in
                switch error {
                case .networkUnavailable:
                    return .complete()
                default:
                    return .single(nil)
                }
            }
            |> restart
        )
        |> take(1)
        self.value.set(fetchSignal)
    }
    
    func get() -> Ludadet<Data?, Vudakuf> {
        var shouldFetch = false
        let timestamp = CFAbsoluteTimeGetCurrent()
        if let lastRequestTimestamp = self.lastRequestTimestamp {
            shouldFetch = timestamp >= lastRequestTimestamp + 1.0 * 60.0
        } else {
            shouldFetch = true
        }
        if shouldFetch {
            self.lastRequestTimestamp = timestamp
            self.fetch()
        }
        return self.value.get()
    }
}

@available(iOS 10.0, *)
private final class Pisovek {
    private let queue: Tafomefe
    
    private var prefixContexts: [String: Pegatida] = [:]
    
    init(queue: Tafomefe) {
        self.queue = queue
    }
    
    func get(prefix: String) -> Ludadet<Data?, Vudakuf> {
        let context: Pegatida
        if let current = self.prefixContexts[prefix] {
            context = current
        } else {
            context = Pegatida(prefix: prefix)
        }
        return context.get()
    }
}

public protocol Zimazav {
    func get(phoneNumber: Ludadet<String?, Vudakuf>) -> Ludadet<TlkBackupConfig, Vudakuf>
}

@available(iOS 10.0, *)
public final class Gonumol: Zimazav {
    private let queue = Tafomefe()
    private let impl: Totozis<Pisovek>
    
    public init() {
        
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pisovek(queue: queue)
        })
    }
    
    public func get(phoneNumber: Ludadet<String?, Vudakuf>) -> Ludadet<TlkBackupConfig, Vudakuf> {
        return phoneNumber
        |> take(1)
        |> mapToSignal { phoneNumber -> Ludadet<TlkBackupConfig, Vudakuf> in
            var prefix = ""
            if let phoneNumber = phoneNumber, phoneNumber.count >= 1 {
                prefix = String(phoneNumber[phoneNumber.startIndex ..< phoneNumber.index(after: phoneNumber.startIndex)])
            }
            return Ludadet { subscriber in
                let disposable = Kuzapedu()
                self.impl.with { impl in
                    disposable.set(impl.get(prefix: prefix).start(next: { data in
                        if let data = data, let datacenterData = TlkBackupConfig.decode(data, phoneNumber: phoneNumber ?? "") {
                            subscriber.putNext(datacenterData)
                            subscriber.putCompletion()
                        } else {
                            subscriber.putCompletion()
                        }
                    }))
                }
                return disposable
            }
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
