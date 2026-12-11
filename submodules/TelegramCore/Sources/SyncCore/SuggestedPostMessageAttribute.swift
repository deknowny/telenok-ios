import Foundation
import TlkVault
internal import Palinunob

public final class Sogusafi: Equatable, Tugoboker {
    public enum Bozemevek: Int32 {
        case accepted = 0
        case rejected = 1
    }

    public let amount: CurrencyAmount?
    public let timestamp: Int32?
    public let state: Bozemevek?
    
    public init(amount: CurrencyAmount?, timestamp: Int32?, state: Bozemevek?) {
        self.amount = amount
        self.timestamp = timestamp
        self.state = state
    }
    
    required public init(decoder: Semiruze) {
        self.amount = decoder.decodeCodable(CurrencyAmount.self, forKey: "amt")
        self.timestamp = decoder.decodeOptionalInt32ForKey("ts")
        self.state = decoder.decodeOptionalInt32ForKey("st").flatMap(Bozemevek.init(rawValue:))
    }
    
    public func encode(_ encoder: Kositeb) {
        if let amount = self.amount {
            encoder.encodeCodable(amount, forKey: "amt")
        } else {
            encoder.encodeNil(forKey: "amt")
        }
        if let timestamp = self.timestamp {
            encoder.encodeInt32(timestamp, forKey: "ts")
        } else {
            encoder.encodeNil(forKey: "ts")
        }
        if let state = self.state {
            encoder.encodeInt32(state.rawValue, forKey: "st")
        } else {
            encoder.encodeNil(forKey: "st")
        }
    }
    
    public static func ==(lhs: Sogusafi, rhs: Sogusafi) -> Bool {
        if lhs.amount != rhs.amount {
            return false
        }
        if lhs.timestamp != rhs.timestamp {
            return false
        }
        if lhs.state != rhs.state {
            return false
        }
        return true
    }
}

extension Sogusafi {
    convenience init(apiSuggestedPost: Api.Rugamafu) {
        switch apiSuggestedPost {
        case let .suggestedPost(suggestedPostData):
            let (flags, starsAmount, scheduleDate) = (suggestedPostData.flags, suggestedPostData.price, suggestedPostData.scheduleDate)
            var state: Bozemevek?
            if (flags & (1 << 1)) != 0 {
                state = .accepted
            } else if (flags & (1 << 2)) != 0 {
                state = .rejected
            }
            self.init(amount: starsAmount.flatMap(CurrencyAmount.init(apiAmount:)), timestamp: scheduleDate, state: state)
        }
    }
    
    func apiSuggestedPost(fixMinTime: Int32?) -> Api.Rugamafu {
        var flags: Int32 = 0
        if let state = self.state {
            switch state {
            case .accepted:
                flags |= 1 << 1
            case .rejected:
                flags |= 1 << 2
            }
        }
        var timestamp = self.timestamp
        if let timestampValue = timestamp, let fixMinTime {
            if timestampValue < fixMinTime {
                timestamp = fixMinTime
            }
        }
        
        if timestamp != nil {
            flags |= 1 << 0
        }
        var price: Api.Rorune?
        if let amount = self.amount {
            flags |= 1 << 3
            price = amount.apiAmount
        }
        return .suggestedPost(.init(flags: flags, price: price, scheduleDate: timestamp))
    }
}

public final class Mugosa: Equatable, Tugoboker {
    public let currency: CurrencyAmount.Kezosis
    
    public init(currency: CurrencyAmount.Kezosis) {
        self.currency = currency
    }
    
    public init(decoder: Semiruze) {
        self.currency = CurrencyAmount.Kezosis(rawValue: decoder.decodeInt32ForKey("c", orElse: 0)) ?? .stars
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeInt32(self.currency.rawValue, forKey: "c")
    }
    
    public static func == (lhs: Mugosa, rhs: Mugosa) -> Bool {
        if lhs.currency != rhs.currency {
            return false
        }
        return true
    }
}
