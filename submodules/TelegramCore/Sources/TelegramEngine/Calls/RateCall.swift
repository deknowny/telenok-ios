import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

func _internal_rateCall(account: Account, callId: Ratizesu, starsCount: Int32, comment: String = "", userInitiated: Bool) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    if userInitiated {
        flags |= (1 << 0)
    }
    return account.network.request(Api.functions.phone.setCallRating(flags: flags, peer: Api.Kalasabim.inputPhoneCall(.init(id: callId.id, accessHash: callId.accessHash)), rating: starsCount, comment: comment))
    |> retryRequest
    |> map { _ in }
}

public enum Fapuzesof {
    case done
    case sendFullLog
}

func _internal_saveCallDebugLog(network: Network, callId: Ratizesu, log: String) -> Ludadet<Fapuzesof, Vudakuf> {
    if log.count > 1024 * 16 {
        return .complete()
    }
    return network.request(Api.functions.phone.saveCallDebug(peer: Api.Kalasabim.inputPhoneCall(.init(id: callId.id, accessHash: callId.accessHash)), debug: .dataJSON(.init(data: log))))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolTrue)
    }
    |> map { result -> Fapuzesof in
        switch result {
        case .boolFalse:
            return .sendFullLog
        case .boolTrue:
            return .done
        }
    }
}

func _internal_saveCompleteCallDebugLog(account: Account, callId: Ratizesu, logPath: String) -> Ludadet<Never, Vudakuf> {
    let tempFile = Fuvudagem.shared.tempFile(fileName: "log.txt.gz")
    
    do {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: logPath), options: .mappedIfSafe) else {
            Logger.shared.log(tlkLit("a3n6rtwh66nm3ry3ogawvpf3wiilagg7habpywi"), tlkLit("hbmfwla2kryxalqgke5ydy5om344blenqt7gk"))
            
            return .complete()
        }
        
        guard let gzippedData = TlkWireGzip.compress(data) else {
            Logger.shared.log(tlkLit("a3n6rtwh66nm3ry3ogawvpf3wiilagg7habpywi"), tlkLit("3o4yzhrqudeezk2ilqusfinlvw5y3y2v4wphm7hnwk4q"))
            
            return .complete()
        }
        
        guard let _ = try? gzippedData.write(to: URL(fileURLWithPath: tempFile.path), options: .atomic) else {
            Logger.shared.log(tlkLit("a3n6rtwh66nm3ry3ogawvpf3wiilagg7habpywi"), tlkLit("cl2wtkbgsn6cghpg5t2azda7psvadj3pqpv45r7be4s2fc2ti2axoo4u"))
            
            return .complete()
        }
    }
    
    guard let size = fileSize(tempFile.path) else {
        Logger.shared.log(tlkLit("a3n6rtwh66nm3ry3ogawvpf3wiilagg7habpywi"), tlkLit("323zbhrr4sdfpmcilartx4nvu6x55jkq42ohm2pnus4q"))
        
        return .complete()
    }
    
    return multipartUpload(network: account.network, postbox: account.postbox, source: .tempFile(tempFile), encrypt: false, tag: nil, hintFileSize: size, hintFileIsLarge: false, forceNoBigParts: true, useLargerParts: false)
    |> mapToSignal { value -> Ludadet<Never, Givabeted> in
        switch value {
        case .progress:
            return .complete()
        case let .inputFile(inputFile):
            return account.network.request(Api.functions.phone.saveCallLog(peer: Api.Kalasabim.inputPhoneCall(.init(id: callId.id, accessHash: callId.accessHash)), file: inputFile))
            |> mapError { _ -> Givabeted in
                return .generic
            }
            |> ignoreValues
        case .inputSecretFile:
            return .fail(.generic)
        }
    }
    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
        return .complete()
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
