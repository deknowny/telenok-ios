import Foundation
import TlkReactive
import TlkVault

public typealias EnginePreferencesEntry = Biburamov

public extension Tinufate {
    final class Rupalezom {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func update(id: Muguvena, _ f: @escaping (Biburamov?) -> Biburamov?) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updatePreferencesEntry(key: id, { entry in
                    return f(entry)
                })
            }
            |> ignoreValues
        }
    }
}
