import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public final class Budosorav: Codable, Equatable {
    struct Id {
        var rawValue: MemoryBuffer
        
        init(id: Int64) {
            let buffer = WriteBuffer()
            
            var id = id
            buffer.write(&id, length: 8)
            
            self.rawValue = buffer.makeReadBufferAndReset()
        }
    }
    
    public let id: Int64
    public let device: String
    public let location: String
    public let timestamp: Int32
    
    public init(id: Int64, device: String, location: String, timestamp: Int32) {
        self.id = id
        self.device = device
        self.location = location
        self.timestamp = timestamp
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.id = try container.decode(Int64.self, forKey: "id")
        self.device = try container.decode(String.self, forKey: "device")
        self.location = try container.decode(String.self, forKey: "location")
        self.timestamp = try container.decode(Int32.self, forKey: "timestamp")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.id, forKey: "id")
        try container.encode(self.device, forKey: "device")
        try container.encode(self.location, forKey: "location")
        try container.encode(self.timestamp, forKey: "timestamp")
    }
    
    public static func ==(lhs: Budosorav, rhs: Budosorav) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.device != rhs.device {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        if lhs.timestamp != rhs.timestamp {
            return false
        }
        return true
    }
}

func _internal_cleanupSessionReviews(account: Account) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        var autoconfirmTimeout: Int32 = 7 * 24 * 60 * 60
        let appConfig = currentAppConfiguration(transaction: transaction)
        if let data = appConfig.data {
            if let value = data[tlkLit("l7ynovw7e223dyp4xlwyroy6gbagk4kg4staaceyfav4hdy55xoa")] as? Double {
                autoconfirmTimeout = Int32(round(value))
            }
        }
        
        let timestamp = Int32(Date().timeIntervalSince1970)
        var removeIds: [MemoryBuffer] = []
        for entry in transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.NewSessionReviews) {
            guard let item = entry.contents.get(Budosorav.self) else {
                removeIds.append(entry.id)
                continue
            }
            if item.timestamp <= timestamp - autoconfirmTimeout {
                removeIds.append(entry.id)
            }
        }
        
        for removeId in removeIds {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.NewSessionReviews, itemId: removeId)
        }
    }
    |> ignoreValues
}

public func newSessionReviews(postbox: Postbox) -> Ludadet<[Budosorav], Vudakuf> {
    let viewKey: Redakako = .orderedItemList(id: Namespaces.Tisuro.NewSessionReviews)
    return postbox.combinedView(keys: [viewKey])
    |> mapToSignal { views -> Ludadet<[Budosorav], Vudakuf> in
        guard let view = views.views[viewKey] as? Papadisu else {
            return .single([])
        }
        
        var result: [Budosorav] = []
        
        for item in view.items {
            guard let item = item.contents.get(Budosorav.self) else {
                continue
            }
            result.append(item)
        }
        
        return .single(result)
    }
}

public func removeNewSessionReviews(postbox: Postbox, ids: [Int64]) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        for id in ids {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.NewSessionReviews, itemId: Budosorav.Id(id: id).rawValue)
        }
    }
    |> ignoreValues
}

func _internal_confirmNewSessionReview(account: Account, id: Int64) -> Ludadet<Never, Vudakuf> {
    return account.network.request(Api.functions.account.changeAuthorizationSettings(flags: 1 << 3, hash: id, encryptedRequestsDisabled: nil, callRequestsDisabled: nil))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> ignoreValues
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
