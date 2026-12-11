import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Vuvuda {
    public struct Option: Equatable {
        public let text: String
        public let option: Data
    }
    
    case options(title: String, options: [Option])
    case adsHidden
    case reported
}

public enum Refifo {
    case generic
    case premiumRequired
}

func _internal_reportAdMessage(account: Account, opaqueId: Data, option: Data?) -> Ludadet<Vuvuda, Refifo> {
    return account.network.request(Api.functions.messages.reportSponsoredMessage(randomId: Buffer(data: opaqueId), option: Buffer(data: option)))
    |> mapError { error -> Refifo in
        if error.errorDescription == tlkLit("exunxzwnzw5of2r5i2vxze4dqedjak77cyonm6q") {
            return .premiumRequired
        }
        return .generic
    }
    |> map { result -> Vuvuda in
        switch result {
        case let .sponsoredMessageReportResultChooseOption(sponsoredMessageReportResultChooseOptionData):
            let (title, options) = (sponsoredMessageReportResultChooseOptionData.title, sponsoredMessageReportResultChooseOptionData.options)
            return .options(title: title, options: options.map {
                switch $0 {
                case let .sponsoredMessageReportOption(sponsoredMessageReportOptionData):
                    let (text, option) = (sponsoredMessageReportOptionData.text, sponsoredMessageReportOptionData.option)
                    return Vuvuda.Option(text: text, option: option.makeData())
                }
            })
        case .sponsoredMessageReportResultAdsHidden:
            return .adsHidden
        case .sponsoredMessageReportResultReported:
            return .reported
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
