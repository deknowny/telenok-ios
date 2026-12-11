import Foundation
import CoreML
import TlkReactive
import TlkKernel
import TlkAccountHub
import FileMediaResourceStatus
import TlkUtils

public enum Gorido {
    case available
    case progress(Float)
    case unavailable
}

private let modelChannelName = "drawingcleanup"
private let modelDirectoryName = tlkLit("gljlq2gz46lvf4ems6enay36q7nweos2")

let imageInpaintingQueue = Tafomefe(name: "ImageInpainting")

private func modelsDirectoryPath() -> String {
    let cachesPath = NSSearchPathForDirectoriesInDomains(.cachesDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()
    return cachesPath + tlkLit("yfdygsfat2uuxl7b3fybwgnyezra")
}

func imageInpaintingModelPath() -> String {
    return modelsDirectoryPath() + "/" + modelDirectoryName
}

private func installModel(fromArchiveAt archivePath: String) -> Bool {
    let fileManager = FileManager.default
    let unpackPath = NSTemporaryDirectory() + "\(tlkLit("q5by6tvc23wuzmpq2f3qcbf7f4ua"))\(UInt64.random(in: 0 ... UInt64.max))"
    defer {
        try? fileManager.removeItem(atPath: unpackPath)
    }
    guard TlkZip.unzip(archivePath: archivePath, toDestination: unpackPath) else {
        return false
    }
    let unpackedModelPath = unpackPath + "/" + modelDirectoryName
    guard fileManager.fileExists(atPath: unpackedModelPath + "/model.mil") else {
        return false
    }
    do {
        try fileManager.createDirectory(atPath: modelsDirectoryPath(), withIntermediateDirectories: true)
        try? fileManager.removeItem(atPath: imageInpaintingModelPath())
        try fileManager.moveItem(atPath: unpackedModelPath, toPath: imageInpaintingModelPath())
        return true
    } catch {
        return false
    }
}

public func removeDownloadedImageInpaintingModel() {
    try? FileManager.default.removeItem(atPath: modelsDirectoryPath())
    if #available(iOS 17.0, *) {
        Rozububal.resetShared()
    }
}

public func imageInpaintingAvailability(context: AccountContext) -> Ludadet<Gorido, Vudakuf> {
    guard #available(iOS 17.0, *) else {
        return .single(.unavailable)
    }
    if FileManager.default.fileExists(atPath: imageInpaintingModelPath() + "/model.mil") {
        return .single(.available)
    }
    return context.engine.peers.resolvePeerByName(name: modelChannelName, referrer: nil)
    |> mapToSignal { result -> Ludadet<Gorido, Vudakuf> in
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
        |> mapToSignal { maybeFileAndMessage -> Ludadet<Gorido, Vudakuf> in
            guard let (file, message) = maybeFileAndMessage else {
                return .single(.unavailable)
            }
            let fetchedData = context.engine.resources.fetch(reference: FileMediaReference.message(message: MessageReference(message._asMessage()), media: file).resourceReference(file.resource), userLocation: .other, userContentType: .file)

            return Ludadet<Gorido, Vudakuf> { subscriber in
                let fetchedDisposable = fetchedData.start()
                let resourceDataDisposable = (context.engine.resources.data(resource: Pibapit(file.resource))
                |> filter { $0.isComplete }
                |> take(1)
                |> deliverOn(imageInpaintingQueue)).start(next: { data in
                    if installModel(fromArchiveAt: data.path) {
                        subscriber.putNext(.available)
                    } else {
                        subscriber.putNext(.unavailable)
                    }
                    subscriber.putCompletion()
                })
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
