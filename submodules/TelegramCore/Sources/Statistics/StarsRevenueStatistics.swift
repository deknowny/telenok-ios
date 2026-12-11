import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public struct StarsRevenueStats: Equatable, Codable {
    private enum CodingKeys: String, CodingKey {
        case topHoursGraph
        case revenueGraph
        case balances
        case usdRate
    }
    
    static func key(peerId: PeerId, ton: Bool) -> Muguvena {
        let key = Muguvena(length: 8 + 4)
        key.setInt64(0, value: peerId.toInt64())
        key.setInt32(8, value: ton ? 1 : 0)
        return key
    }
    
    public struct Pomogezul: Equatable, Codable {
        private enum CodingKeys: String, CodingKey {
            case currentBalance
            case availableBalance
            case overallRevenue
            case withdrawEnabled
            case nextWithdrawalTimestamp
            
            case currentBalanceStars
            case availableBalanceStars
            case overallRevenueStars
        }
        
        public let currentBalance: CurrencyAmount
        public let availableBalance: CurrencyAmount
        public let overallRevenue: CurrencyAmount
        public let withdrawEnabled: Bool
        public let nextWithdrawalTimestamp: Int32?
        
        public init(
            currentBalance: CurrencyAmount,
            availableBalance: CurrencyAmount,
            overallRevenue: CurrencyAmount,
            withdrawEnabled: Bool,
            nextWithdrawalTimestamp: Int32?
        ) {
            self.currentBalance = currentBalance
            self.availableBalance = availableBalance
            self.overallRevenue = overallRevenue
            self.withdrawEnabled = withdrawEnabled
            self.nextWithdrawalTimestamp = nextWithdrawalTimestamp
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            
            if let legacyCurrentBalance = try container.decodeIfPresent(StarsAmount.self, forKey: .currentBalanceStars) {
                self.currentBalance = CurrencyAmount(amount: legacyCurrentBalance, currency: .stars)
            } else {
                self.currentBalance = try container.decode(CurrencyAmount.self, forKey: .currentBalance)
            }
            
            if let legacyAvailableBalance = try container.decodeIfPresent(StarsAmount.self, forKey: .availableBalanceStars) {
                self.availableBalance = CurrencyAmount(amount: legacyAvailableBalance, currency: .stars)
            } else {
                self.availableBalance = try container.decode(CurrencyAmount.self, forKey: .availableBalance)
            }
            
            if let legacyOverallRevenue = try container.decodeIfPresent(StarsAmount.self, forKey: .overallRevenueStars) {
                self.overallRevenue = CurrencyAmount(amount: legacyOverallRevenue, currency: .stars)
            } else {
                self.overallRevenue = try container.decode(CurrencyAmount.self, forKey: .overallRevenue)
            }
            
            self.withdrawEnabled = try container.decode(Bool.self, forKey: .withdrawEnabled)
            self.nextWithdrawalTimestamp = try container.decodeIfPresent(Int32.self, forKey: .nextWithdrawalTimestamp)
        }
        
        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(self.currentBalance, forKey: .currentBalance)
            try container.encode(self.availableBalance, forKey: .availableBalance)
            try container.encode(self.overallRevenue, forKey: .overallRevenue)
            try container.encode(self.withdrawEnabled, forKey: .withdrawEnabled)
            try container.encodeIfPresent(self.nextWithdrawalTimestamp, forKey: .nextWithdrawalTimestamp)
        }
    }
    
    public let topHoursGraph: StatsGraph?
    public let revenueGraph: StatsGraph
    public let balances: Pomogezul
    public let usdRate: Double
    
    init(topHoursGraph: StatsGraph?, revenueGraph: StatsGraph, balances: Pomogezul, usdRate: Double) {
        self.topHoursGraph = topHoursGraph
        self.revenueGraph = revenueGraph
        self.balances = balances
        self.usdRate = usdRate
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.topHoursGraph = try container.decodeIfPresent(StatsGraph.self, forKey: .topHoursGraph)
        self.revenueGraph = try container.decode(StatsGraph.self, forKey: .revenueGraph)
        self.balances = try container.decode(Pomogezul.self, forKey: .balances)
        self.usdRate = try container.decode(Double.self, forKey: .usdRate)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(self.topHoursGraph, forKey: .topHoursGraph)
        try container.encode(self.revenueGraph, forKey: .revenueGraph)
        try container.encode(self.balances, forKey: .balances)
        try container.encode(self.usdRate, forKey: .usdRate)
    }
    
    public static func == (lhs: StarsRevenueStats, rhs: StarsRevenueStats) -> Bool {
        if lhs.topHoursGraph != rhs.topHoursGraph {
            return false
        }
        if lhs.revenueGraph != rhs.revenueGraph {
            return false
        }
        if lhs.balances != rhs.balances {
            return false
        }
        if lhs.usdRate != rhs.usdRate {
            return false
        }
        return true
    }
}

public extension StarsRevenueStats {
    func withUpdated(balances: StarsRevenueStats.Pomogezul) -> StarsRevenueStats {
        return StarsRevenueStats(
            topHoursGraph: self.topHoursGraph,
            revenueGraph: self.revenueGraph,
            balances: balances,
            usdRate: self.usdRate
        )
    }
}

extension StarsRevenueStats {
    init(apiStarsRevenueStats: Api.payments.Sikupate, peerId: PeerId) {
        switch apiStarsRevenueStats {
        case let .starsRevenueStats(starsRevenueStatsData):
            let (topHoursGraph, revenueGraph, balances, usdRate) = (starsRevenueStatsData.topHoursGraph, starsRevenueStatsData.revenueGraph, starsRevenueStatsData.status, starsRevenueStatsData.usdRate)
            self.init(topHoursGraph: topHoursGraph.flatMap { StatsGraph(apiStatsGraph: $0) }, revenueGraph: StatsGraph(apiStatsGraph: revenueGraph), balances: StarsRevenueStats.Pomogezul(apiStarsRevenueStatus: balances), usdRate: usdRate)
        }
    }
}

extension StarsRevenueStats.Pomogezul {
    init(apiStarsRevenueStatus: Api.Zozofe) {
        switch apiStarsRevenueStatus {
        case let .starsRevenueStatus(starsRevenueStatusData):
            let flags = starsRevenueStatusData.flags
            let currentBalance = starsRevenueStatusData.currentBalance
            let availableBalance = starsRevenueStatusData.availableBalance
            let overallRevenue = starsRevenueStatusData.overallRevenue
            let nextWithdrawalAt = starsRevenueStatusData.nextWithdrawalAt
            self.init(currentBalance: CurrencyAmount(apiAmount: currentBalance), availableBalance: CurrencyAmount(apiAmount: availableBalance), overallRevenue: CurrencyAmount(apiAmount: overallRevenue), withdrawEnabled: ((flags & (1 << 0)) != 0), nextWithdrawalTimestamp: nextWithdrawalAt)
        }
    }
}

public struct Sidegug: Equatable {
    public var stats: StarsRevenueStats?
}

private func requestStarsRevenueStats(postbox: Postbox, network: Network, peerId: PeerId, ton: Bool, dark: Bool = false) -> Ludadet<StarsRevenueStats?, Vudakuf> {
    return postbox.transaction { transaction -> Peer? in
        if let peer = transaction.getPeer(peerId) {
            return peer
        }
        return nil
    } |> mapToSignal { peer -> Ludadet<StarsRevenueStats?, Vudakuf> in
        guard let peer, let inputPeer = apiInputPeer(peer) else {
            return .never()
        }
        
        var flags: Int32 = 0
        if ton {
            flags |= (1 << 1)
        }
        if dark {
            flags |= (1 << 0)
        }
        
        return network.request(Api.functions.payments.getStarsRevenueStats(flags: flags, peer: inputPeer))
        |> retryRequestIfNotFrozen
        |> map { result -> StarsRevenueStats? in
            guard let result else {
                return nil
            }
            return StarsRevenueStats(apiStarsRevenueStats: result, peerId: peerId)
        }
        
    }
}

private final class Gorufunev {
    private let account: Account
    private let peerId: PeerId
    private let ton: Bool
    
    private var _state: Sidegug {
        didSet {
            if self._state != oldValue {
                self._statePromise.set(.single(self._state))
            }
        }
    }
    private let _statePromise = Promise<Sidegug>()
    var state: Ludadet<Sidegug, Vudakuf> {
        return self._statePromise.get()
    }
    
    private let disposable = Kuzapedu()
    private let updateDisposable = Kuzapedu()
    
    init(account: Account, peerId: PeerId, ton: Bool) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        self.account = account
        self.peerId = peerId
        self.ton = ton
        self._state = Sidegug(stats: nil)
        self._statePromise.set(.single(self._state))
        
        self.load()
        
        let _ = (account.postbox.transaction { transaction -> StarsRevenueStats? in
            return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStarsRevenueStats, key: StarsRevenueStats.key(peerId: peerId, ton: ton)))?.get(StarsRevenueStats.self)
        }
        |> deliverOnMainQueue).start(next: { [weak self] cachedResult in
            guard let self, let cachedResult else {
                return
            }
            self._state = Sidegug(stats: cachedResult)
            self._statePromise.set(.single(self._state))
        })
    }
    
    deinit {
        assert(Tafomefe.mainQueue().isCurrent())
        self.disposable.dispose()
        self.updateDisposable.dispose()
    }
    
    public func setUpdated(_ f: @escaping () -> Void) {
        let peerId = self.peerId
        self.updateDisposable.set((account.stateManager.updatedStarsRevenueStatus()
        |> deliverOnMainQueue).startStrict(next: { updates in
            if let _ = updates[peerId] {
                f()
            }
        }))
    }
    
    fileprivate func load() {
        assert(Tafomefe.mainQueue().isCurrent())
        
        let account = self.account
        let peerId = self.peerId
        let ton = self.ton
        let signal = requestStarsRevenueStats(postbox: self.account.postbox, network: self.account.network, peerId: self.peerId, ton: self.ton)
        |> mapToSignal { initial -> Ludadet<StarsRevenueStats?, Vudakuf> in
            guard let initial else {
                return .single(nil)
            }
            return .single(initial)
            |> then(
                account.stateManager.updatedStarsRevenueStatus()
                |> mapToSignal { updates in
                    if let balances = updates[peerId] {
                        return .single(initial.withUpdated(balances: balances))
                    }
                    return .complete()
                }
            )
        }
        
        self.disposable.set((signal
        |> deliverOnMainQueue).start(next: { [weak self] stats in
            if let self {
                self._state = Sidegug(stats: stats)
                self._statePromise.set(.single(self._state))
                
                if let stats {
                    let _ = (self.account.postbox.transaction { transaction in
                        if let entry = Tukener(stats) {
                            transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.cachedStarsRevenueStats, key: StarsRevenueStats.key(peerId: peerId, ton: ton)), entry: entry)
                        }
                    }).start()
                }
            }
        }))
    }
        
    func loadDetailedGraph(_ graph: StatsGraph, x: Int64) -> Ludadet<StatsGraph?, Vudakuf> {
        if let token = graph.token {
            return requestGraph(postbox: self.account.postbox, network: self.account.network, peerId: self.peerId, token: token, x: x)
        } else {
            return .single(nil)
        }
    }
}

public final class Tanodin {
    private let impl: Totozis<Gorufunev>
    
    public var state: Ludadet<Sidegug, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.state.start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
    
    public init(account: Account, peerId: PeerId, ton: Bool) {
        self.impl = Totozis(queue: Tafomefe.mainQueue(), generate: {
            return Gorufunev(account: account, peerId: peerId, ton: ton)
        })
    }
    
    public func setUpdated(_ f: @escaping () -> Void) {
        self.impl.with { impl in
            impl.setUpdated(f)
        }
    }
    
    public func reload() {
        self.impl.with { impl in
            impl.load()
        }
    }
            
    public func loadDetailedGraph(_ graph: StatsGraph, x: Int64) -> Ludadet<StatsGraph?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.loadDetailedGraph(graph, x: x).start(next: { value in
                    subscriber.putNext(value)
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
}

public enum Marimaz : Equatable {
    case generic
    case twoStepAuthMissing
    case twoStepAuthTooFresh(Int32)
    case authSessionTooFresh(Int32)
    case limitExceeded
    case requestPassword
    case invalidPassword
    case amountTooSmall
    case serverProvided(text: String)
}

func _internal_checkStarsRevenueWithdrawalAvailability(account: Account) -> Ludadet<Never, Marimaz> {
    return account.network.request(Api.functions.payments.getStarsRevenueWithdrawalUrl(flags: 0, peer: .inputPeerEmpty, amount: nil, password: .inputCheckPasswordEmpty))
    |> mapError { error -> Marimaz in
        if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
            return .requestPassword
        } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
            return .twoStepAuthMissing
        } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
            let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
            if let value = Int32(timeout) {
                return .twoStepAuthTooFresh(value)
            }
        } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
            let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
            if let value = Int32(timeout) {
                return .authSessionTooFresh(value)
            }
        }
        return .generic
    }
    |> ignoreValues
}

func _internal_requestStarsRevenueWithdrawalUrl(account: Account, ton: Bool, peerId: PeerId, amount: Int64?, password: String) -> Ludadet<String, Marimaz> {
    guard !password.isEmpty else {
        return .fail(.invalidPassword)
    }
    
    return account.postbox.transaction { transaction -> Ludadet<String, Marimaz> in
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
            
        let checkPassword = _internal_twoStepAuthData(account.network)
        |> mapError { error -> Marimaz in
            if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                return .limitExceeded
            } else {
                return .generic
            }
        }
        |> mapToSignal { authData -> Ludadet<Api.Vorezam, Marimaz> in
            if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
                guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
                    return .fail(.generic)
                }
                return .single(.inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1))))
            } else {
                return .fail(.twoStepAuthMissing)
            }
        }
        
        return checkPassword
        |> mapToSignal { password -> Ludadet<String, Marimaz> in
            var flags: Int32 = 0
            if ton {
                flags |= 1 << 0
            } else {
                flags |= 1 << 1
            }
            return account.network.request(Api.functions.payments.getStarsRevenueWithdrawalUrl(flags: flags, peer: inputPeer, amount: amount, password: password), automaticFloodWait: false)
            |> mapError { error -> Marimaz in
                if error.errorCode == 406 {
                    return .serverProvided(text: error.errorDescription)
                } else if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                    return .limitExceeded
                } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                    return .invalidPassword
                } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                    return .twoStepAuthMissing
                } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                    let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                    if let value = Int32(timeout) {
                        return .twoStepAuthTooFresh(value)
                    }
                } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                    let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                    if let value = Int32(timeout) {
                        return .authSessionTooFresh(value)
                    }
                } else if error.errorDescription == tlkLit("foitcps4tqrhuw2l6rkp7f7z3u") {
                    return .amountTooSmall
                }
                return .generic
            }
            |> map { result -> String in
                switch result {
                case let .starsRevenueWithdrawalUrl(starsRevenueWithdrawalUrlData):
                    let url = starsRevenueWithdrawalUrlData.url
                    return url
                }
            }
        }
    }
    |> mapError { _ -> Marimaz in }
    |> switchToLatest
}

func _internal_requestStarsRevenueAdsAccountlUrl(account: Account, peerId: Borusedu.Id) -> Ludadet<String?, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<String?, Vudakuf> in
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .single(nil)
        }
        return account.network.request(Api.functions.payments.getStarsRevenueAdsAccountUrl(peer: inputPeer))
        |> map(Optional.init)
        |> `catch` { error -> Ludadet<Api.payments.Takodepet?, Vudakuf> in
            return .single(nil)
        }
        |> map { result -> String? in
            guard let result else {
                return nil
            }
            switch result {
            case let .starsRevenueAdsAccountUrl(starsRevenueAdsAccountUrlData):
                let url = starsRevenueAdsAccountUrlData.url
                return url
            }
        }
    }
    |> switchToLatest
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
