import Foundation
import TlkCircle

/// A server in memory for contacts, privacy, the block list and the profile. It answers the way Telegram documents
/// `contacts.*` / `account.*`: the contacts hash, `contactsNotModified`, imports with retries, rule sets stored as
/// sent, `contacts.blockedSlice` pages, username errors.
actor TlkCircleFakeServer: TlkCircleTransport {
    var calls: [TlkCircleCall] = []
    var contacts: [TlkCircleUser] = []
    var savedCount: Int32 = 0
    /// Phone → the account that has that number.
    var accounts: [String: TlkCircleUser] = [:]
    /// Phones the server defers on import.
    var deferPhones: Set<String> = []
    var failImports = false
    var privacy: [TlkPrivacyKey: [TlkPrivacyRule]] = [:]
    var failPrivacyWrites = false
    var accountTTL: Int32 = 180
    var blocked: [TlkCircleUser] = []
    var failBlock = false
    var me = TlkCircleUser(id: 1, firstName: "Ann", lastName: "Lee", username: "annlee")
    var takenUsernames: Set<String> = ["taken1"]
    var fragmentUsernames: Set<String> = ["fragment"]

    func setContacts(_ users: [TlkCircleUser], savedCount: Int32) {
        self.contacts = users
        self.savedCount = savedCount
    }

    func setAccounts(_ users: [String: TlkCircleUser]) {
        self.accounts = users
    }

    func setDeferred(_ phones: Set<String>) {
        self.deferPhones = phones
    }

    func setFailImports(_ value: Bool) {
        self.failImports = value
    }

    func setPrivacy(_ key: TlkPrivacyKey, _ rules: [TlkPrivacyRule]) {
        self.privacy[key] = rules
    }

    func setFailPrivacyWrites(_ value: Bool) {
        self.failPrivacyWrites = value
    }

    func setBlocked(_ users: [TlkCircleUser]) {
        self.blocked = users
    }

    func setFailBlock(_ value: Bool) {
        self.failBlock = value
    }

    func recorded() -> [TlkCircleCall] {
        return self.calls
    }

    func clearCalls() {
        self.calls = []
    }

    func importBatchSizes() -> [Int] {
        return self.calls.compactMap { call in
            if case let .importContacts(batch) = call {
                return batch.count
            }
            return nil
        }
    }

    func send(_ call: TlkCircleCall) async throws -> TlkCircleReply {
        self.calls.append(call)
        switch call {
        case let .getContacts(hash):
            if hash == TlkContactHash.make(savedCount: self.savedCount, userIDs: self.contacts.map(\.id)) {
                return .contactsNotModified
            }
            return .contacts(self.contacts, savedCount: self.savedCount)
        case let .importContacts(batch):
            if self.failImports {
                throw TlkCircleServerError(code: 500, message: "INTERNAL")
            }
            var result = TlkImportResult()
            for contact in batch {
                if self.deferPhones.contains(contact.phone) {
                    result.retry.insert(contact.clientID)
                    continue
                }
                self.savedCount += 1
                if var user = self.accounts[contact.phone] {
                    user.firstName = contact.firstName
                    user.lastName = contact.lastName
                    user.phone = contact.phone
                    result.imported[contact.clientID] = user.id
                    result.users.append(user)
                    if !self.contacts.contains(where: { $0.id == user.id }) {
                        self.contacts.append(user)
                    }
                } else {
                    result.importers[contact.clientID] = 2
                }
            }
            return .imported(result)
        case let .addContact(userID, firstName, lastName, _):
            let user = TlkCircleUser(id: userID, firstName: firstName, lastName: lastName, isContact: true)
            self.contacts.append(user)
            return .user(user)
        case let .deleteContacts(ids):
            self.contacts.removeAll { ids.contains($0.id) }
            return .bool(true)
        case .resetSavedContacts:
            self.savedCount = 0
            return .bool(true)
        case let .getPrivacy(key):
            return .privacy(self.privacy[key] ?? [.allowAll])
        case let .setPrivacy(key, rules):
            if self.failPrivacyWrites {
                throw TlkCircleServerError(code: 400, message: "PRIVACY_VALUE_INVALID")
            }
            self.privacy[key] = rules
            return .privacy(rules)
        case .getAccountTTL:
            return .accountTTL(days: self.accountTTL)
        case let .setAccountTTL(days):
            self.accountTTL = days
            return .bool(true)
        case let .getBlocked(offset, limit):
            let start = min(Int(offset), self.blocked.count)
            let end = min(start + Int(limit), self.blocked.count)
            return .blocked(Array(self.blocked[start ..< end]), total: Int32(self.blocked.count))
        case let .block(userID):
            if self.failBlock {
                throw TlkCircleServerError(code: 400, message: "INPUT_USER_DEACTIVATED")
            }
            self.blocked.removeAll { $0.id == userID }
            self.blocked.insert(TlkCircleUser(id: userID), at: 0)
            return .bool(true)
        case let .unblock(userID):
            self.blocked.removeAll { $0.id == userID }
            return .bool(true)
        case let .updateProfile(firstName, lastName, about):
            _ = about
            if let firstName {
                self.me.firstName = firstName
            }
            if let lastName {
                self.me.lastName = lastName
            }
            return .user(self.me)
        case let .checkUsername(name):
            if self.fragmentUsernames.contains(name) {
                throw TlkCircleServerError(code: 400, message: "USERNAME_PURCHASE_AVAILABLE")
            }
            return .bool(!self.takenUsernames.contains(name.lowercased()))
        case let .updateUsername(name):
            if name == (self.me.username ?? "") {
                throw TlkCircleServerError(code: 400, message: "USERNAME_NOT_MODIFIED")
            }
            if self.takenUsernames.contains(name.lowercased()) {
                throw TlkCircleServerError(code: 400, message: "USERNAME_OCCUPIED")
            }
            self.me.username = name.isEmpty ? nil : name
            return .user(self.me)
        }
    }
}
