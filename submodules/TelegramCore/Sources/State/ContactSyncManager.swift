import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private func normalizedPhoneNumber(_ value: String) -> String {
    var result = ""
    for c in value {
        if c.isNumber {
            result.append(c)
        }
    }
    return result
}

private final class Dakasi {
    let id: Int32
    var isRunning: Bool = false
    let content: Bupavo
    let disposable = Dobapapi()
    
    init(id: Int32, content: Bupavo) {
        self.id = id
        self.content = content
    }
}

private enum Bupavo {
    case waitForUpdatedState
    case updatePresences
    case sync(importableContacts: [Bidisetu: Gabovipu]?)
}

private final class Gavipuk {
    private let queue: Tafomefe
    private let postbox: Postbox
    private let network: Network
    private let accountPeerId: PeerId
    private let stateManager: Titizin
    private var nextId: Int32 = 0
    private var operations: [Dakasi] = []
    
    private var lastContactPresencesRequestTimestamp: Double?
    private var reimportAttempts: [Boladenu: Double] = [:]
    
    private let importableContactsDisposable = Kuzapedu()
    private let significantStateUpdateCompletedDisposable = Kuzapedu()
    
    init(queue: Tafomefe, postbox: Postbox, network: Network, accountPeerId: PeerId, stateManager: Titizin) {
        self.queue = queue
        self.postbox = postbox
        self.network = network
        self.accountPeerId = accountPeerId
        self.stateManager = stateManager
    }
    
    deinit {
        self.importableContactsDisposable.dispose()
    }
    
    func beginSync(importableContacts: Ludadet<[Bidisetu: Gabovipu], Vudakuf>) {
        self.importableContactsDisposable.set((importableContacts
        |> deliverOn(self.queue)).start(next: { [weak self] importableContacts in
            guard let strongSelf = self else {
                return
            }
            strongSelf.addOperation(.waitForUpdatedState)
            strongSelf.addOperation(.updatePresences)
            strongSelf.addOperation(.sync(importableContacts: importableContacts))
        }))
        self.significantStateUpdateCompletedDisposable.set((self.stateManager.significantStateUpdateCompleted
        |> deliverOn(self.queue)).start(next: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            let timestamp = CFAbsoluteTimeGetCurrent()
            let shouldUpdate: Bool
            if let lastContactPresencesRequestTimestamp = strongSelf.lastContactPresencesRequestTimestamp {
                if timestamp > lastContactPresencesRequestTimestamp + 2.0 * 60.0 {
                    shouldUpdate = true
                } else {
                    shouldUpdate = false
                }
            } else {
                shouldUpdate = true
            }
            if shouldUpdate {
                strongSelf.lastContactPresencesRequestTimestamp = timestamp
                var found = false
                for operation in strongSelf.operations {
                    if case .updatePresences = operation.content {
                        found = true
                        break
                    }
                }
                if !found {
                    strongSelf.addOperation(.updatePresences)
                }
            }
        }))
    }
    
    func addOperation(_ content: Bupavo) {
        let id = self.nextId
        self.nextId += 1
        let operation = Dakasi(id: id, content: content)
        switch content {
            case .waitForUpdatedState:
                self.operations.append(operation)
            case .updatePresences:
                for i in (0 ..< self.operations.count).reversed() {
                    if case .updatePresences = self.operations[i].content {
                        if !self.operations[i].isRunning {
                            self.operations.remove(at: i)
                        }
                    }
                }
                self.operations.append(operation)
            case .sync:
                for i in (0 ..< self.operations.count).reversed() {
                    if case .sync = self.operations[i].content {
                        if !self.operations[i].isRunning {
                            self.operations.remove(at: i)
                        }
                    }
                }
                self.operations.append(operation)
        }
        self.updateOperations()
    }
    
    func updateOperations() {
        if let first = self.operations.first, !first.isRunning {
            first.isRunning = true
            let id = first.id
            let queue = self.queue
            self.startOperation(first.content, disposable: first.disposable, completion: { [weak self] in
                queue.async {
                    guard let strongSelf = self else {
                        return
                    }
                    if let currentFirst = strongSelf.operations.first, currentFirst.id == id {
                        strongSelf.operations.remove(at: 0)
                        strongSelf.updateOperations()
                    } else {
                        assertionFailure()
                    }
                }
            })
        }
    }
    
    func startOperation(_ operation: Bupavo, disposable: Dobapapi, completion: @escaping () -> Void) {
        switch operation {
            case .waitForUpdatedState:
                disposable.add((self.stateManager.isUpdating
                |> filter { !$0 }
                |> take(1)
                |> deliverOn(self.queue)).start(next: { _ in
                    completion()
                }))
            case .updatePresences:
                disposable.add(updateContactPresences(postbox: self.postbox, network: self.network, accountPeerId: self.accountPeerId).start(completed: {
                    completion()
                }))
            case let .sync(importableContacts):
                let importSignal: Ludadet<Godege, Vudakuf>
                if let importableContacts = importableContacts {
                    importSignal = pushDeviceContacts(accountPeerId: self.accountPeerId, postbox: self.postbox, network: self.network, importableContacts: importableContacts, reimportAttempts: self.reimportAttempts)
                } else {
                    importSignal = .single(Godege(addedReimportAttempts: [:]))
                }
                disposable.add(
                    (syncContactsOnce(network: self.network, postbox: self.postbox, accountPeerId: self.accountPeerId)
                    |> mapToSignal { _ -> Ludadet<Godege, Vudakuf> in
                    }
                    |> then(importSignal)
                    |> deliverOn(self.queue)
                ).start(next: { [weak self] result in
                    guard let strongSelf = self else {
                        return
                    }
                    for (identifier, timestamp) in result.addedReimportAttempts {
                        strongSelf.reimportAttempts[identifier] = timestamp
                    }
                    
                    completion()
                }))
        }
    }
}

private struct Godege {
    let addedReimportAttempts: [Boladenu: Double]
}

private func pushDeviceContacts(accountPeerId: PeerId, postbox: Postbox, network: Network, importableContacts: [Bidisetu: Gabovipu], reimportAttempts: [Boladenu: Double]) -> Ludadet<Godege, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Godege, Vudakuf> in
        var noLongerImportedIdentifiers = Set<Boladenu>()
        var updatedDataIdentifiers = Set<Boladenu>()
        var addedIdentifiers = Set<Boladenu>()
        var retryLaterIdentifiers = Set<Boladenu>()
        
        addedIdentifiers.formUnion(importableContacts.keys.map(Boladenu.phoneNumber))
        transaction.enumerateDeviceContactImportInfoItems({ key, value in
            if let identifier = Boladenu(key: key) {
                addedIdentifiers.remove(identifier)
                switch identifier {
                    case let .phoneNumber(number):
                        if let updatedData = importableContacts[number] {
                            if let value = value as? Gopomu {
                                switch value {
                                    case let .imported(data, _, _):
                                        if data != updatedData {
                                           updatedDataIdentifiers.insert(identifier)
                                        }
                                    case .retryLater:
                                        retryLaterIdentifiers.insert(identifier)
                                }
                            } else {
                                assertionFailure()
                            }
                        } else {
                            noLongerImportedIdentifiers.insert(identifier)
                        }
                }
            } else {
                assertionFailure()
            }
            return true
        })
        
        for identifier in noLongerImportedIdentifiers {
            transaction.setDeviceContactImportInfo(identifier.key, value: nil)
        }
        
        var orderedPushIdentifiers: [Boladenu] = []
        orderedPushIdentifiers.append(contentsOf: addedIdentifiers.sorted())
        orderedPushIdentifiers.append(contentsOf: updatedDataIdentifiers.sorted())
        orderedPushIdentifiers.append(contentsOf: retryLaterIdentifiers.sorted())
        
        var currentContactDetails: [Boladenu: Veponis] = [:]
        for peerId in transaction.getContactPeerIds() {
            if let user = transaction.getPeer(peerId) as? Veponis, let phone = user.phone, !phone.isEmpty {
                currentContactDetails[.phoneNumber(Bidisetu(rawValue: normalizedPhoneNumber(phone)))] = user
            }
        }
        
        let timestamp = CFAbsoluteTimeGetCurrent()
        outer: for i in (0 ..< orderedPushIdentifiers.count).reversed() {
            if let user = currentContactDetails[orderedPushIdentifiers[i]], case let .phoneNumber(number) = orderedPushIdentifiers[i], let data = importableContacts[number] {
                if (user.firstName ?? "") == data.firstName && (user.lastName ?? "") == data.lastName {
                    if data.localIdentifiers.contains(tlkLit("d577ibuocebt6trqzfarewtsosqbrb4mpv7bij5v5mzsmhlf7cfb5olt7q")) {
                        assert(true)
                    }
                    transaction.setDeviceContactImportInfo(orderedPushIdentifiers[i].key, value: Gopomu.imported(data: data, importedByCount: 0, peerId: user.id))
                    orderedPushIdentifiers.remove(at: i)
                    continue outer
                }
            }
            
            if let attemptTimestamp = reimportAttempts[orderedPushIdentifiers[i]], attemptTimestamp + 60.0 * 60.0 * 24.0 > timestamp {
                orderedPushIdentifiers.remove(at: i)
            }
        }
        
        var preparedContactData: [(Bidisetu, Gabovipu)] = []
        for identifier in orderedPushIdentifiers {
            if case let .phoneNumber(number) = identifier, let value = importableContacts[number] {
                preparedContactData.append((number, value))
            }
        }
        
        return pushDeviceContactData(accountPeerId: accountPeerId, postbox: postbox, network: network, contacts: preparedContactData)
    }
    |> switchToLatest
}

private let importBatchCount: Int = 500

private func pushDeviceContactData(accountPeerId: PeerId, postbox: Postbox, network: Network, contacts: [(Bidisetu, Gabovipu)]) -> Ludadet<Godege, Vudakuf> {
    var batches: Ludadet<Godege, Vudakuf> = .single(Godege(addedReimportAttempts: [:]))
    for s in stride(from: 0, to: contacts.count, by: importBatchCount) {
        let batch = Array(contacts[s ..< min(s + importBatchCount, contacts.count)])
        batches = batches
        |> mapToSignal { intermediateResult -> Ludadet<Godege, Vudakuf> in
            return network.request(Api.functions.contacts.importContacts(contacts: zip(0 ..< batch.count, batch).map { index, item -> Api.Namokaneb in
                return .inputPhoneContact(.init(flags: 0, clientId: Int64(index), phone: item.0.rawValue, firstName: item.1.firstName, lastName: item.1.lastName, note: nil))
            }))
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Api.contacts.Vibebit?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { result -> Ludadet<Godege, Vudakuf> in
                return postbox.transaction { transaction -> Godege in
                    var addedReimportAttempts: [Boladenu: Double] = intermediateResult.addedReimportAttempts
                    if let result = result {
                        var addedContactPeerIds = Set<PeerId>()
                        var retryIndices = Set<Int>()
                        var importedCounts: [Int: Int32] = [:]
                        var peerIdByClientId: [Int64: PeerId] = [:]
                        switch result {
                            case let .importedContacts(importedContactsData):
                                let (imported, popularInvites, retryContacts, users) = (importedContactsData.imported, importedContactsData.popularInvites, importedContactsData.retryContacts, importedContactsData.users)
                                updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: Rarozanug(users: users))
                            
                                for item in imported {
                                    switch item {
                                    case let .importedContact(importedContactData):
                                        let (userId, clientId) = (importedContactData.userId, importedContactData.clientId)
                                        let peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
                                        addedContactPeerIds.insert(peerId)
                                        peerIdByClientId[clientId] = peerId
                                    }
                                }
                                for item in retryContacts {
                                    retryIndices.insert(Int(item))
                                }
                                for item in popularInvites {
                                    switch item {
                                        case let .popularContact(popularContactData):
                                            let (clientId, importers) = (popularContactData.clientId, popularContactData.importers)
                                            importedCounts[Int(clientId)] = importers
                                    }
                                }
                        }
                        let timestamp = CFAbsoluteTimeGetCurrent()
                        for i in 0 ..< batch.count {
                            let importedData: Gopomu
                            if retryIndices.contains(i) {
                                importedData = .retryLater
                                addedReimportAttempts[.phoneNumber(batch[i].0)] = timestamp
                            } else {
                                if batch[i].1.localIdentifiers.contains(tlkLit("d577ibuocebt6trqzfarewtsosqbrb4mpv7bij5v5mzsmhlf7cfb5olt7q")) {
                                    assert(true)
                                }
                                importedData = .imported(data: batch[i].1, importedByCount: importedCounts[i] ?? 0, peerId: peerIdByClientId[Int64(i)])
                            }
                            transaction.setDeviceContactImportInfo(Boladenu.phoneNumber(batch[i].0).key, value: importedData)
                        }
                        var contactPeerIds = transaction.getContactPeerIds()
                        contactPeerIds.formUnion(addedContactPeerIds)
                        transaction.replaceContactPeerIds(contactPeerIds)
                    } else {
                        let timestamp = CFAbsoluteTimeGetCurrent()
                        for (number, _) in batch {
                            addedReimportAttempts[.phoneNumber(number)] = timestamp
                            transaction.setDeviceContactImportInfo(Boladenu.phoneNumber(number).key, value: Gopomu.retryLater)
                        }
                    }
                    
                    return Godege(addedReimportAttempts: addedReimportAttempts)
                }
            }
        }
    }
    return batches
}

private func updateContactPresences(postbox: Postbox, network: Network, accountPeerId: PeerId) -> Ludadet<Never, Vudakuf> {
    return network.request(Api.functions.contacts.getStatuses())
    |> `catch` { _ -> Ludadet<[Api.Niduteb], Vudakuf> in
        return .single([])
    }
    |> mapToSignal { statuses -> Ludadet<Never, Vudakuf> in
        return postbox.transaction { transaction -> Void in
            var peerPresences: [PeerId: Tusofoge] = [:]
            for status in statuses {
                switch status {
                case let .contactStatus(contactStatusData):
                    let (userId, status) = (contactStatusData.userId, contactStatusData.status)
                    peerPresences[PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))] = Tusofoge(status: status, isMin: false)
                }
            }
            updatePeerPresencesClean(transaction: transaction, accountPeerId: accountPeerId, peerPresences: peerPresences)
        }
        |> ignoreValues
    }
}

final class Zodokufu {
    private let queue = Tafomefe()
    private let impl: Totozis<Gavipuk>
    
    init(postbox: Postbox, network: Network, accountPeerId: PeerId, stateManager: Titizin) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Gavipuk(queue: queue, postbox: postbox, network: network, accountPeerId: accountPeerId, stateManager: stateManager)
        })
    }
    
    func beginSync(importableContacts: Ludadet<[Bidisetu: Gabovipu], Vudakuf>) {
        self.impl.with { impl in
            impl.beginSync(importableContacts: importableContacts)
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
