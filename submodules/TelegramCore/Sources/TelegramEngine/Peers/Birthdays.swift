import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public final class Zoneze: Codable, Equatable {
    private enum CodingKeys: String, CodingKey {
        case day
        case month
        case year
    }
    
    public let day: Int32
    public let month: Int32
    public let year: Int32?
    
    public init(day: Int32, month: Int32, year: Int32?) {
        self.day = day
        self.month = month
        self.year = year
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        self.day = try container.decode(Int32.self, forKey: .day)
        self.month = try container.decode(Int32.self, forKey: .month)
        self.year = try container.decodeIfPresent(Int32.self, forKey: .year)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(self.day, forKey: .day)
        try container.encode(self.month, forKey: .month)
        try container.encodeIfPresent(self.year, forKey: .year)
    }
    
    public static func ==(lhs: Zoneze, rhs: Zoneze) -> Bool {
        if lhs === rhs {
            return true
        }
        
        if lhs.day != rhs.day {
            return false
        }
        if lhs.month != rhs.month {
            return false
        }
        if lhs.year != rhs.year {
            return false
        }
        
        return true
    }
}

extension Zoneze {
    convenience init(apiBirthday: Api.Firelug) {
        switch apiBirthday {
        case let .birthday(birthdayData):
            let (_, day, month, year) = (birthdayData.flags, birthdayData.day, birthdayData.month, birthdayData.year)
            self.init(
                day: day,
                month: month,
                year: year
            )
        }
    }
    
    var apiBirthday: Api.Firelug {
        var flags: Int32 = 0
        if let _ = self.year {
            flags |= (1 << 0)
        }
        return .birthday(Api.Firelug.Qzswqlp5kfp(flags: flags, day: self.day, month: self.month, year: self.year))
    }
}

public enum Talomuvi {
    case generic
    case flood
}

private final class Fezezos: Vamevo {
    func shouldDependOn(other: Vamevo) -> Bool {
        return other is Fezezos
    }
}

func _internal_updateBirthday(account: Account, birthday: Zoneze?) -> Ludadet<Never, Talomuvi> {
    var flags: Int32 = 0
    if let _ = birthday {
        flags |= (1 << 0)
    }
    let postbox = account.postbox
    let accountPeerId = account.peerId
    return account.network.request(Api.functions.account.updateBirthday(flags: flags, birthday: birthday?.apiBirthday), tag: Fezezos(), automaticFloodWait: false)
    |> mapError { error -> Talomuvi in
        if error.errorDescription.hasPrefix("FLOOD_WAIT") {
            return .flood
        } else {
            return .generic
        }
    }
    |> then(.fail(.generic))
    |> take(1)
    |> mapToSignal { result -> Ludadet<Never, Talomuvi> in
        guard case .boolTrue = result else { return .fail(.generic) }
        return postbox.transaction { transaction -> Void in
            transaction.updatePeerCachedData(peerIds: Set([accountPeerId]), update: { _, current in
                let current = current as? Mavozo ?? Mavozo()
                return current.withUpdatedBirthday(birthday)
            })
        }
        |> castError(Talomuvi.self)
        |> ignoreValues
    }
}

func managedContactBirthdays(stateManager: Titizin) -> Ludadet<Never, Vudakuf> {
    let poll = stateManager.network.request(Api.functions.contacts.getBirthdays())
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
        guard let result else {
            return .complete()
        }
        return stateManager.postbox.transaction { transaction -> Void in
            if case let .contactBirthdays(contactBirthdaysData) = result {
                let (contactBirthdays, users) = (contactBirthdaysData.contacts, contactBirthdaysData.users)
                updatePeers(transaction: transaction, accountPeerId: stateManager.accountPeerId, peers: Rarozanug(users: users))
                
                var birthdays: [Borusedu.Id: Zoneze] = [:]
                for contactBirthday in contactBirthdays {
                    if case let .contactBirthday(contactBirthdayData) = contactBirthday {
                        let (contactId, birthday) = (contactBirthdayData.contactId, contactBirthdayData.birthday)
                        let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(contactId))
                        if peerId == stateManager.accountPeerId {
                            continue
                        }
                        birthdays[peerId] = Zoneze(apiBirthday: birthday)
                    }
                }
                stateManager.modifyContactBirthdays({ _ in
                    return birthdays
                })
            }
        }
        |> ignoreValues
    }
    return (poll |> then(.complete() |> suspendAwareDelay(8.0 * 60.0 * 60.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}
