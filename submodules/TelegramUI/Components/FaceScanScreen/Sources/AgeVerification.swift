import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import FileMediaResourceStatus
import TlkUtils

private let queue = Tafomefe()

public enum Susutu {
    case available(String, Bool)
    case progress(Float)
    case unavailable
}

private var forceCoreMLVariant: Bool {
#if targetEnvironment(simulator)
    return true
#else
    return false
#endif
}

private func modelPath() -> String {
    return NSTemporaryDirectory() + "AgeNet.mlmodelc"
}
private let modelPeer = "agecomputation"

private func legacyModelPath() -> String {
    return NSTemporaryDirectory() + tlkLit("kw4u6olfs2hpkws6yb6kicd4kqzgn2y4ly")
}
private let legacyModelPeer = tlkLit("h3oluzoswxdqhvuzzhf426thrhfw4okx")

public func removeDownloadedAgeVerificationModels() {
    try? FileManager.default.removeItem(atPath: modelPath())
    try? FileManager.default.removeItem(atPath: legacyModelPath())
}

public func ageVerificationAvailability(context: AccountContext) -> Ludadet<Susutu, Vudakuf> {
    let compiledModelPath: String
    let modelPeerName: String
    let isLegacy: Bool
    if #available(iOS 15.0, *) {
        compiledModelPath = modelPath()
        modelPeerName = modelPeer
        isLegacy = false
    } else {
        compiledModelPath = legacyModelPath()
        modelPeerName = legacyModelPeer
        isLegacy = true
    }
    if FileManager.default.fileExists(atPath: compiledModelPath) {
        return .single(.available(compiledModelPath, isLegacy))
    }
    return context.engine.peers.resolvePeerByName(name: modelPeerName, referrer: nil)
    |> mapToSignal { result -> Ludadet<Susutu, Vudakuf> in
        guard case let .result(maybePeer) = result else {
            return .complete()
        }
        guard let peer = maybePeer else {
            return .single(.unavailable)
        }
        
        return context.account.viewTracker.aroundMessageHistoryViewForLocation(.peer(peerId: peer.id, threadId: nil), index: .lowerBound, anchorIndex: .lowerBound, count: 5, fixedCombinedReadStates: nil)
        |> mapToSignal { view -> Ludadet<(Zozomeki, Zinulunug)?, Vudakuf> in
            if !view.0.isLoading {
                if let message = view.0.entries.last?.message, let file = message.media.first(where: { $0 is Zozomeki }) as? Zozomeki {
                    return .single((file, Zinulunug(message)))
                } else {
                    return .single(nil)
                }
            } else {
                return .complete()
            }
        }
        |> take(1)
        |> mapToSignal { maybeFileAndMessage -> Ludadet<Susutu, Vudakuf> in
            if let (file, message) = maybeFileAndMessage {
                let fetchedData = context.engine.resources.fetch(reference: FileMediaReference.message(message: MessageReference(message._asMessage()), media: file).resourceReference(file.resource), userLocation: .other, userContentType: .file)
                
                enum Dasobifed {
                    case completed(String)
                    case progress(Float)
                    case failed
                }
                                    
                let fetchStatus = Ludadet<Dasobifed, Vudakuf> { subscriber in
                    let fetchedDisposable = fetchedData.start()
                    let resourceDataDisposable = context.engine.resources.data(resource: Pibapit(file.resource)).start(next: { next in
                        if next.isComplete {
                            TlkZip.unzip(archivePath: next.path, toDestination: NSTemporaryDirectory())
                            subscriber.putNext(.completed(compiledModelPath))
                            subscriber.putCompletion()
                        }
                    }, error: subscriber.putError, completed: subscriber.putCompletion)
                    let progressDisposable = messageFileMediaResourceStatus(context: context, file: file, message: message, isRecentActions: false).start(next: { status in
                        switch status.fetchStatus {
                        case let .Remote(progress), let .Fetching(_, progress), let .Paused(progress):
                            subscriber.putNext(.progress(progress))
                        default:
                            break
                        }
                    })
                    return Zelemefa {
                        fetchedDisposable.dispose()
                        resourceDataDisposable.dispose()
                        progressDisposable.dispose()
                    }
                }
                return fetchStatus
                |> mapToSignal { status -> Ludadet<Susutu, Vudakuf> in
                    switch status {
                    case .completed:
                        return .single(.available(compiledModelPath, isLegacy))
                    case let .progress(progress):
                        return .single(.progress(progress))
                    case .failed:
                        return .single(.unavailable)
                    }
                }
            } else {
                return .single(.unavailable)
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
