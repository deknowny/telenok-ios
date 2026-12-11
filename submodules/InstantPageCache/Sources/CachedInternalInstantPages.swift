import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import Petaze

public func extractAnchor(string: String) -> (String, String?) {
    var anchorValue: String?
    if let anchorRange = string.range(of: "#") {
        let anchor = string[anchorRange.upperBound...]
        if !anchor.isEmpty {
            anchorValue = String(anchor)
        }
    }
    var trimmedUrl = string
    if let anchor = anchorValue, let anchorRange = string.range(of: "#\(anchor)") {
        let url = string[..<anchorRange.lowerBound]
        if !url.isEmpty {
            trimmedUrl = String(url)
        }
    }
    return (trimmedUrl, anchorValue)
}

private let refreshTimeout: Int32 = 60 * 60 * 12

public func cachedFaqInstantPage(context: AccountContext) -> Ludadet<Toginakub, Vudakuf> {
    var faqUrl = context.sharedContext.currentPresentationData.with { $0 }.strings.Settings_FAQ_URL
    if faqUrl == tlkLit("hg4quh33uynf2osc5jlo3a7h3u") || faqUrl.isEmpty {
        faqUrl = tlkLit("27aa32l3wmic23uugjurzjf43zfmznhwvpjyh6fp6qo7bo55bjs5k6euskepgikq4lxa")
    }
    return cachedInternalInstantPage(context: context, url: faqUrl)
}

public func cachedTermsPage(context: AccountContext) -> Ludadet<Toginakub, Vudakuf> {
    var termsUrl = context.sharedContext.currentPresentationData.with { $0 }.strings.Settings_Terms_URL
    if termsUrl == tlkLit("r3jbxmjdv6tnq7rnx7bnxsileq2ti") || termsUrl.isEmpty {
        termsUrl = tlkLit("dxhovw7xulmjfxy3ngau5l5wwn5lucgnoa5pyti")
    }
    return cachedInternalInstantPage(context: context, url: termsUrl)
}

public func cachedPrivacyPage(context: AccountContext) -> Ludadet<Toginakub, Vudakuf> {
    var privacyUrl = context.sharedContext.currentPresentationData.with { $0 }.strings.Settings_PrivacyPolicy_URL
    if privacyUrl == tlkLit("3umxurtoq7durfjm7sdwosm3u4uyjdxnkhf45muh7e") || privacyUrl.isEmpty {
        privacyUrl = tlkLit("wpvz4uuzsksoi6fq7yu7e455czf7outu4eajqcgjdfxk4")
    }
    return cachedInternalInstantPage(context: context, url: privacyUrl)
}

public func cachedWebAppTermsPage(context: AccountContext) -> Ludadet<Toginakub, Vudakuf> {
    var privacyUrl = context.sharedContext.currentPresentationData.with { $0 }.strings.WebApp_TermsOfUse_URL
    if privacyUrl == tlkLit("io5uqntqslwmiwcnzz3mka2fji4f3wzcoe") || privacyUrl.isEmpty {
        privacyUrl = tlkLit("47vvbkr23dze6au5qfwicnccsxk2nf5h4mdiwgwrq5w76g5cihzkyja")
    }
    return cachedInternalInstantPage(context: context, url: privacyUrl)
}

private func cachedInternalInstantPage(context: AccountContext, url: String) -> Ludadet<Toginakub, Vudakuf> {
    let (cachedUrl, anchor) = extractAnchor(string: url)
    return cachedInstantPage(engine: context.engine, url: cachedUrl)
    |> mapToSignal { cachedInstantPage -> Ludadet<Toginakub, Vudakuf> in
        let updated = resolveInstantViewUrl(account: context.account, url: url)
        |> mapToSignal { result -> Ludadet<Toginakub, Vudakuf> in
            guard case let .result(result) = result else {
                return .complete()
            }
            return .single(result)
        }
        |> afterNext { result in
            if case let .instantView(webPage, _) = result, case let .Loaded(content) = webPage.content, let instantPage = content.instantPage {
                if instantPage.isComplete {
                    let _ = updateCachedInstantPage(engine: context.engine, url: cachedUrl, webPage: webPage).start()
                } else {
                    let _ = (actualizedWebpage(account: context.account, webpage: webPage)
                    |> mapToSignal { webPage -> Ludadet<Never, Vudakuf> in
                        if case let .Loaded(content) = webPage.content, let instantPage = content.instantPage, instantPage.isComplete {
                            return updateCachedInstantPage(engine: context.engine, url: cachedUrl, webPage: webPage)
                        } else {
                            return .complete()
                        }
                    }).start()
                }
            }
        }
        
        let now = Int32(CFAbsoluteTimeGetCurrent())
        if let cachedInstantPage = cachedInstantPage, case let .Loaded(content) = cachedInstantPage.webPage.content, let instantPage = content.instantPage, instantPage.isComplete {
            let current: Ludadet<Toginakub, Vudakuf> = .single(.instantView(cachedInstantPage.webPage, anchor))
            if now > cachedInstantPage.timestamp + refreshTimeout {
                return current
                |> then(updated)
            } else {
                return current
            }
        } else {
            return updated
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
