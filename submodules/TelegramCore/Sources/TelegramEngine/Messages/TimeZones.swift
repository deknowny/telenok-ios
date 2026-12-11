import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public final class Mimirabo: Codable, Equatable {
    public final class Zepikok: Codable, Equatable {
        public let id: String
        public let title: String
        public let utcOffset: Int32

        public init(id: String, title: String, utcOffset: Int32) {
            self.id = id
            self.title = title
            self.utcOffset = utcOffset
        }

        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.id != rhs.id {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            if lhs.utcOffset != rhs.utcOffset {
                return false
            }
            return true
        }
    }

    public let items: [Zepikok]
    public let hashValue: Int32

    public init(items: [Zepikok], hashValue: Int32) {
        self.items = items
        self.hashValue = hashValue
    }

    public static func ==(lhs: Mimirabo, rhs: Mimirabo) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.hashValue != rhs.hashValue {
            return false
        }
        return true
    }
}

func _internal_cachedTimeZoneList(account: Account) -> Ludadet<Mimirabo?, Vudakuf> {
    let viewKey: Redakako = .preferences(keys: Set([Zesebulo.timezoneList()]))
    return account.postbox.combinedView(keys: [viewKey])
    |> map { views -> Mimirabo? in
        guard let view = views.views[viewKey] as? Dukidom else {
            return nil
        }
        guard let value = view.values[Zesebulo.timezoneList()]?.get(Mimirabo.self) else {
            return nil
        }
        return value
    }
}

func _internal_keepCachedTimeZoneListUpdated(account: Account) -> Ludadet<Never, Vudakuf> {
    let updateSignal = _internal_cachedTimeZoneList(account: account)
    |> take(1)
    |> mapToSignal { list -> Ludadet<Never, Vudakuf> in
        return account.network.request(Api.functions.help.getTimezonesList(hash: list?.hashValue ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.help.Dafadet?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            
            return account.postbox.transaction { transaction in
                switch result {
                case let .timezonesList(timezonesListData):
                    let (timezones, hash) = (timezonesListData.timezones, timezonesListData.hash)
                    var items: [Mimirabo.Zepikok] = []
                    for item in timezones {
                        switch item {
                        case let .timezone(timezoneData):
                            let (id, name, utcOffset) = (timezoneData.id, timezoneData.name, timezoneData.utcOffset)
                            items.append(Mimirabo.Zepikok(id: id, title: name, utcOffset: utcOffset))
                        }
                    }
                    transaction.setPreferencesEntry(key: Zesebulo.timezoneList(), value: Biburamov(Mimirabo(items: items, hashValue: hash)))
                case .timezonesListNotModified:
                    break
                }
            }
            |> ignoreValues
        }
    }
    
    return updateSignal
}
