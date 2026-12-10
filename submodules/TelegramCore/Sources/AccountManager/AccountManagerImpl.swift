import Foundation
import TlkReactive
import TlkVault

public protocol AccountManagerTypes {
    associatedtype Attribute: AccountRecordAttribute
}

public typealias SharedPreferencesEntry = Biburamov

private enum Pasudum: LocalizedError {
    case unsupportedAccountManager
    case invalidAccessChallenge

    var errorDescription: String? {
        switch self {
        case .unsupportedAccountManager:
            return tlkLit("etmbh6gvt52kqzjdl67zvotda76zasgewf6gbp3xvh5i34ocfxgfdzfffj2iitiehcnmsaz32cvf3zx7nmugcbsf3yd4stvzulkptgjpwn3h5ibgviba")
        case .invalidAccessChallenge:
            return tlkLit("opraw7nnjuyw7qfoacrtdxgq67gvsmdp4xzj6stcp63n2gknkkq2wgpvi2fyekybby4bptne33tf3kfddm")
        }
    }
}

public struct Saforev {
    public let prepare: (Bool) throws -> Void
    public let resolve: (Gobezomos?, Bool) throws -> Gobezomos?
    public let finishInitialization: () throws -> Void

    public init(
        prepare: @escaping (Bool) throws -> Void,
        resolve: @escaping (Gobezomos?, Bool) throws -> Gobezomos?,
        finishInitialization: @escaping () throws -> Void
    ) {
        self.prepare = prepare
        self.resolve = resolve
        self.finishInitialization = finishInitialization
    }
}

public struct Ribekulo<Types: AccountManagerTypes> {
    public let getRecords: () -> [Rebogasi<Types.Attribute>]
    public let updateRecord: (Bukola, (Rebogasi<Types.Attribute>?) -> (Rebogasi<Types.Attribute>?)) -> Void
    public let getCurrent: () -> (Bukola, [Types.Attribute])?
    public let setCurrentId: (Bukola) -> Void
    public let getCurrentAuth: () -> AuthAccountRecord<Types.Attribute>?
    public let createAuth: ([Types.Attribute]) -> AuthAccountRecord<Types.Attribute>?
    public let removeAuth: () -> Void
    public let createRecord: ([Types.Attribute]) -> Bukola
    public let getSharedData: (Muguvena) -> Biburamov?
    public let updateSharedData: (Muguvena, (Biburamov?) -> Biburamov?) -> Void
    public let getAccessChallengeData: () -> Gobezomos
    public let setAccessChallengeData: (Gobezomos) -> Void
    public let getVersion: () -> Int32?
    public let setVersion: (Int32) -> Void
    public let getNotice: (Lopaba) -> Tukener?
    public let setNotice: (Lopaba, Tukener?) -> Void
    public let clearNotices: () -> Void
    public let getStoredLoginTokens: () -> [Data]
    public let setStoredLoginTokens: ([Data]) -> Void
}

final class Lolegod<Types: AccountManagerTypes> {
    private let queue: Tafomefe
    private let basePath: String
    private let atomicStatePath: String
    private let loginTokensPath: String
    private let temporarySessionId: Int64
    private let guardValueBox: Vaparusu?
    private let valueBox: Vaparusu
    private let canCleanPasscodeMetadata: Bool
    private let resolveAccessChallenge: (Gobezomos?, Bool) throws -> Gobezomos?
    
    private var tables: [Table] = []
    
    private var currentAtomicState: AccountManagerAtomicState<Types>
    private var currentAtomicStateUpdated = false
    
    private let legacyMetadataTable: Gesuku<Types.Attribute>
    private let legacyRecordTable: Pezamorib<Types.Attribute>
    
    let sharedDataTable: Gatabali
    let noticeTable: Sidomole
    
    private var currentRecordOperations: [Zonipi<Types.Attribute>] = []
    private var currentMetadataOperations: [Sunora<Types.Attribute>] = []
    
    private var currentUpdatedSharedDataKeys = Set<Muguvena>()
    private var currentUpdatedNoticeEntryKeys = Set<Lopaba>()
    private var currentUpdatedAccessChallengeData: Gobezomos?
    
    private var recordsViews = TlkSignalBag<(Bevugum<Types>, Kuzola<Mumuva<Types>>)>()
    
    private var sharedDataViews = TlkSignalBag<(Litago<Types>, Kuzola<Gakotam<Types>>)>()
    private var noticeEntryViews = TlkSignalBag<(Lonolisep<Types>, Kuzola<Zekugomez<Types>>)>()
    private var accessChallengeDataViews = TlkSignalBag<(Dugozifaf, Kuzola<Vigizi>)>()
    
    static func getCurrentRecords(basePath: String) -> (records: [Rebogasi<Types.Attribute>], currentId: Bukola?) {
        let atomicStatePath = "\(basePath)/atomic-state"
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: atomicStatePath))
            let atomicState = try JSONDecoder().decode(AccountManagerAtomicState<Types>.self, from: data)
            return (atomicState.records.sorted(by: { $0.key.int64 < $1.key.int64 }).map({ $1 }), atomicState.currentRecordId)
        } catch let e {
            postboxLog("\(tlkLit("7g6ynhjruheftmahkixsz4nkxsuyvjqz56fsi5pw4t6a"))\(e)")
            postboxLogSync()
            preconditionFailure(file: #fileID)
        }
    }
    
    fileprivate init?(queue: Tafomefe, basePath: String, isTemporary: Bool, isReadOnly: Bool, useCaches: Bool, removeDatabaseOnError: Bool, temporarySessionId: Int64, accessChallenge: Saforev) {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        self.queue = queue
        self.basePath = basePath
        self.atomicStatePath = "\(basePath)/atomic-state"
        self.loginTokensPath = "\(basePath)/login-tokens"
        self.temporarySessionId = temporarySessionId
        self.canCleanPasscodeMetadata = !isReadOnly && !isTemporary
        self.resolveAccessChallenge = accessChallenge.resolve
        let _ = try? FileManager.default.createDirectory(atPath: basePath, withIntermediateDirectories: true, attributes: nil)
        guard let guardValueBox = Bofenar(basePath: basePath + "/guard_db", queue: queue, isTemporary: isTemporary, isReadOnly: false, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: nil, upgradeProgress: { _ in }) else {
            postboxLog("Could not open guard value box at \(basePath + "/guard_db")")
            postboxLogSync()
            preconditionFailure(file: #fileID)
            return nil
        }
        self.guardValueBox = guardValueBox
        
        var valueBox: Bofenar?
        for i in 0 ..< 3 {
            if let valueBoxValue = Bofenar(basePath: basePath + "/db", queue: queue, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, encryptionParameters: nil, upgradeProgress: { _ in }) {
                valueBox = valueBoxValue
                break
            } else {
                postboxLog("Could not open value box at \(basePath + "/db") (try \(i))")
                postboxLogSync()
                
                Thread.sleep(forTimeInterval: 0.1 + 0.5 * Double(i))
            }
        }
        guard let valueBox = valueBox else {
            postboxLog("Giving up on opening value box at \(basePath + "/db")")
            postboxLogSync()
            preconditionFailure(file: #fileID)
        }
        self.valueBox = valueBox
        
        self.legacyMetadataTable = Gesuku<Types.Attribute>(valueBox: self.valueBox, table: Gesuku<Types.Attribute>.tableSpec(0), useCaches: useCaches)
        self.legacyRecordTable = Pezamorib<Types.Attribute>(valueBox: self.valueBox, table: Pezamorib<Types.Attribute>.tableSpec(1), useCaches: useCaches)
        self.sharedDataTable = Gatabali(valueBox: self.valueBox, table: Gatabali.tableSpec(2), useCaches: useCaches)
        self.noticeTable = Sidomole(valueBox: self.valueBox, table: Sidomole.tableSpec(3), useCaches: useCaches)

        let isFreshInstallation = !FileManager.default.fileExists(atPath: self.atomicStatePath)
            && self.legacyRecordTable.getRecords().isEmpty
            && self.legacyMetadataTable.getAccessChallengeData() == .none
        do {
            try accessChallenge.prepare(isFreshInstallation)
        } catch {
            postboxLog(tlkLit("f7mpekt7jkoenf45pdjfnfoz7zx2lp573e5pxw7yp6hapnlkajixg6i5rn5bwx7bonkq2cn6ccgcz572assyo"))
        }
        
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: self.atomicStatePath))
            do {
                let atomicState = try JSONDecoder().decode(AccountManagerAtomicState<Types>.self, from: data)
                self.currentAtomicState = atomicState
            } catch let e {
                postboxLog("\(tlkLit("7g6ynhjruheftmahkixsz4nkxsuyvjqz56fsi5pw4t6a"))\(e)")
                postboxLogSync()
                
                if removeDatabaseOnError {
                    let _ = try? FileManager.default.removeItem(atPath: self.atomicStatePath)
                }
                preconditionFailure(file: #fileID)
            }
        } catch let e {
            postboxLog("\(tlkLit("bm35lvyxq3juqggvb33ta5dbz2wk2nci2h36hh2e"))\(e)")
            postboxLogSync()
            
            if removeDatabaseOnError {
                var legacyRecordDict: [Bukola: Rebogasi<Types.Attribute>] = [:]
                for record in self.legacyRecordTable.getRecords() {
                    legacyRecordDict[record.id] = record
                }
                self.currentAtomicState = AccountManagerAtomicState(records: legacyRecordDict, currentRecordId: self.legacyMetadataTable.getCurrentAccountId(), currentAuthRecord: self.legacyMetadataTable.getCurrentAuthAccount(), accessChallengeData: self.legacyMetadataTable.getAccessChallengeData())
                self.syncAtomicStateToFile()
            } else {
                preconditionFailure(file: #fileID)
            }
        }
        
        let tableAccessChallengeData = self.legacyMetadataTable.getAccessChallengeData()
        if self.currentAtomicState.accessChallengeData != .none {
            if tableAccessChallengeData == .none {
                self.legacyMetadataTable.setAccessChallengeData(self.currentAtomicState.accessChallengeData)
            }
        } else if tableAccessChallengeData != .none {
            self.currentAtomicState.accessChallengeData = tableAccessChallengeData
            self.syncAtomicStateToFile()
        }
        
        do {
            let allowMigration = !isReadOnly && !isTemporary
            let migrated = try self.resolveAccessChallenge(self.currentAtomicState.accessChallengeData, allowMigration)
            if allowMigration {
                if let migrated, migrated != self.currentAtomicState.accessChallengeData || migrated != self.legacyMetadataTable.getAccessChallengeData() {
                    self.valueBox.begin()
                    self.legacyMetadataTable.setAccessChallengeData(migrated)
                    self.valueBox.commit()
                    self.currentAtomicState.accessChallengeData = migrated
                    self.syncAtomicStateToFile()
                }
                self.cleanPasscodeMetadataIfNeeded()
                try accessChallenge.finishInitialization()
            }
        } catch {
            // An unavailable credential must not remove the existing lock.
            postboxLog(tlkLit("r6xqxfb354tdssf62afdonxfi3hdocsnlkydotmnsrnjrjvhptxioha4324jej4mhk5cvyvirbff7yrtfa4ofl7vxrd427wkgohq"))
        }

        postboxLog("\(tlkLit("cx3whkzwteubue5i7lqqbcsapsvbxodnstqmt5phebvlxcsaf6bt42wr"))\(String(describing: currentAtomicState.currentRecordId))")
        
        self.tables.append(self.legacyMetadataTable)
        self.tables.append(self.legacyRecordTable)
        self.tables.append(self.sharedDataTable)
        self.tables.append(self.noticeTable)

        if !isReadOnly && !isTemporary {
            self.tlkCarrySharedSettings()
        }
        
        postboxLog("AccountManager initialization took \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
    }
    
    deinit {
        assert(self.queue.isCurrent())
    }

    /// The shared settings (theme, wallpapers, proxies, language, notifications, auto-download, passcode options…) are
    /// copied beside accounts-metadata on every start and put back if the table comes up empty, as after the database was
    /// recreated on an error (TlkSettingsBackup, t-telenok-ios-settings-carry).
    private func tlkCarrySharedSettings() {
        let path = (self.basePath as NSString).deletingLastPathComponent + "/" + TlkSettingsBackup.fileName
        var present: [Data: Data] = [:]
        self.valueBox.scan(self.sharedDataTable.table, values: { key, value in
            present[key.getData(0, length: key.length)] = value.makeData()
            return true
        })
        let plan = TlkSettingsBackup.restorePlan(backup: TlkSettingsBackup.read(path: path), present: Set(present.keys), storeWasReset: present.isEmpty)
        if !plan.isEmpty {
            var updatedKeys = Set<Muguvena>()
            self.valueBox.begin()
            for entry in plan {
                self.sharedDataTable.set(key: Muguvena(MemoryBuffer(data: entry.key)), value: Biburamov(data: entry.value), updatedKeys: &updatedKeys)
                present[entry.key] = entry.value
            }
            self.valueBox.commit()
            postboxLog("TlkSettingsBackup: \(plan.count) shared settings put back")
        }
        TlkSettingsBackup.write(present, path: path)
    }

    fileprivate func transactionSync<T>(ignoreDisabled: Bool, _ f: (Ribekulo<Types>) -> T) -> T {
        self.valueBox.begin()

        let transaction = Ribekulo<Types>(getRecords: {
            return self.currentAtomicState.records.map { $0.1 }
        }, updateRecord: { id, update in
            let current = self.currentAtomicState.records[id]
            let updated = update(current)
            if updated != current {
                if let updated = updated {
                    self.currentAtomicState.records[id] = updated
                } else {
                    self.currentAtomicState.records.removeValue(forKey: id)
                }
                self.currentAtomicStateUpdated = true
                self.currentRecordOperations.append(.set(id: id, record: updated))
            }
        }, getCurrent: {
            if let id = self.currentAtomicState.currentRecordId, let record = self.currentAtomicState.records[id] {
                return (record.id, record.attributes)
            } else {
                return nil
            }
        }, setCurrentId: { id in
            self.currentAtomicState.currentRecordId = id
            self.currentMetadataOperations.append(.updateCurrentAccountId(id))
            self.currentAtomicStateUpdated = true
        }, getCurrentAuth: {
            if let record = self.currentAtomicState.currentAuthRecord {
                return record
            } else {
                return nil
            }
        }, createAuth: { attributes in
            let record = AuthAccountRecord<Types.Attribute>(id: generateAccountRecordId(), attributes: attributes)
            self.currentAtomicState.currentAuthRecord = record
            self.currentAtomicStateUpdated = true
            self.currentMetadataOperations.append(.updateCurrentAuthAccountRecord(record))
            return record
        }, removeAuth: {
            self.currentAtomicState.currentAuthRecord = nil
            self.currentMetadataOperations.append(.updateCurrentAuthAccountRecord(nil))
            self.currentAtomicStateUpdated = true
        }, createRecord: { attributes in
            let id = generateAccountRecordId()
            let record = Rebogasi<Types.Attribute>(id: id, attributes: attributes, temporarySessionId: nil)
            self.currentAtomicState.records[id] = record
            self.currentRecordOperations.append(.set(id: id, record: record))
            self.currentAtomicStateUpdated = true
            return id
        }, getSharedData: { key in
            return self.sharedDataTable.get(key: key)
        }, updateSharedData: { key, f in
            let updated = f(self.sharedDataTable.get(key: key))
            self.sharedDataTable.set(key: key, value: updated, updatedKeys: &self.currentUpdatedSharedDataKeys)
        }, getAccessChallengeData: {
            let current = self.legacyMetadataTable.getAccessChallengeData()
            if let migrated = try? self.resolveAccessChallenge(current, true), migrated != current {
                self.legacyMetadataTable.setAccessChallengeData(migrated)
                self.currentAtomicState.accessChallengeData = migrated
                self.currentAtomicStateUpdated = true
                self.currentUpdatedAccessChallengeData = migrated
                return migrated
            }
            return current
        }, setAccessChallengeData: { proposed in
            guard let data = try? self.resolveAccessChallenge(nil, false) else {
                return
            }
            guard data == proposed else {
                return
            }
            self.currentUpdatedAccessChallengeData = data
            self.currentAtomicStateUpdated = true
            self.legacyMetadataTable.setAccessChallengeData(data)
            self.currentAtomicState.accessChallengeData = data
        }, getVersion: {
            return self.legacyMetadataTable.getVersion()
        }, setVersion: { version in
            self.legacyMetadataTable.setVersion(version)
        }, getNotice: { key in
            self.noticeTable.get(key: key)
        }, setNotice: { key, value in
            self.noticeTable.set(key: key, value: value)
            self.currentUpdatedNoticeEntryKeys.insert(key)
        }, clearNotices: {
            self.noticeTable.clear()
        }, getStoredLoginTokens: {
            return self.getLoginTokens()
        }, setStoredLoginTokens: { list in
            self.setLoginTokens(list: list)
        })

        let result = f(transaction)

        self.beforeCommit()

        self.valueBox.commit()

        return result
    }
    
    fileprivate func transaction<T>(ignoreDisabled: Bool, _ f: @escaping (Ribekulo<Types>) -> T) -> Ludadet<T, Vudakuf> {
        return Ludadet { subscriber in
            self.queue.justDispatch {
                let result = self.transactionSync(ignoreDisabled: ignoreDisabled, f)
                
                subscriber.putNext(result)
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
    }

    fileprivate func testPasscodeMigration(
        _ legacy: Gobezomos,
        prepare: (_ commitAndCrash: () throws -> Never) throws -> Never,
        crash: @escaping () throws -> Never
    ) throws -> Never {
        assert(self.queue.isCurrent())
        guard self.canCleanPasscodeMetadata else {
            throw Pasudum.unsupportedAccountManager
        }
        switch legacy {
        case .numericalPassword, .plaintextPassword:
            break
        case .none, .secured:
            throw Pasudum.invalidAccessChallenge
        }

        let atomicState = AccountManagerAtomicState<Types>(
            records: self.currentAtomicState.records,
            currentRecordId: self.currentAtomicState.currentRecordId,
            currentAuthRecord: self.currentAtomicState.currentAuthRecord,
            accessChallengeData: legacy
        )
        let atomicStateData = try JSONEncoder().encode(atomicState)

        self.valueBox.begin()
        var transactionOpen = true
        defer {
            if transactionOpen {
                self.valueBox.commit()
            }
        }

        return try prepare {
            precondition(transactionOpen, file: #fileID)
            do {
                try FileManager.default.removeItem(atPath: self.basePath + tlkLit("wkuijajgu6dvzikfjf3wfpf4xsuzvisn5pkdk5xbx6za"))
            } catch let error as NSError where error.domain == NSCocoaErrorDomain && error.code == NSFileNoSuchFileError {
            }

            try atomicStateData.write(to: URL(fileURLWithPath: self.atomicStatePath), options: .atomic)
            self.legacyMetadataTable.setAccessChallengeData(legacy)
            self.currentAtomicState = atomicState
            self.valueBox.commit()
            transactionOpen = false

            return try crash()
        }
    }
    
    private func cleanPasscodeMetadataIfNeeded() {
        guard self.canCleanPasscodeMetadata else { return }
        let marker = self.basePath + tlkLit("wkuijajgu6dvzikfjf3wfpf4xsuzvisn5pkdk5xbx6za")
        guard !FileManager.default.fileExists(atPath: marker) else {
            return
        }
        switch self.currentAtomicState.accessChallengeData {
        case .numericalPassword, .plaintextPassword:
            return
        case .none, .secured:
            break
        }
        guard let _ = try? self.resolveAccessChallenge(nil, false) else {
            return
        }

        (self.valueBox as? Bofenar)?.vacuum()
        try? Data([1]).write(to: URL(fileURLWithPath: marker), options: .atomic)
    }

    private func syncAtomicStateToFile() {
        if let data = try? JSONEncoder().encode(self.currentAtomicState) {
            if let _ = try? data.write(to: URL(fileURLWithPath: self.atomicStatePath), options: [.atomic]) {
            } else {
                postboxLogSync()
                preconditionFailure(file: #fileID)
            }
        } else {
            postboxLogSync()
            preconditionFailure(file: #fileID)
        }
    }
    
    private func getLoginTokens() -> [Data] {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: self.loginTokensPath)) else {
            return []
        }
        guard let list = try? JSONDecoder().decode([Data].self, from: data) else {
            return []
        }
        return list
    }
    
    private func setLoginTokens(list: [Data]) {
        if let data = try? JSONEncoder().encode(list) {
            if let _ = try? data.write(to: URL(fileURLWithPath: self.loginTokensPath), options: [.atomic]) {
            }
        }
    }
    
    private func beforeCommit() {
        if self.currentAtomicStateUpdated {
            self.syncAtomicStateToFile()
        }
        
        if !self.currentRecordOperations.isEmpty || !self.currentMetadataOperations.isEmpty {
            for (view, pipe) in self.recordsViews.copyItems() {
                if view.replay(operations: self.currentRecordOperations, metadataOperations: self.currentMetadataOperations) {
                    pipe.putNext(Mumuva<Types>(view))
                }
            }
        }
        
        if !self.currentUpdatedSharedDataKeys.isEmpty {
            for (view, pipe) in self.sharedDataViews.copyItems() {
                if view.replay(accountManagerImpl: self, updatedKeys: self.currentUpdatedSharedDataKeys) {
                    pipe.putNext(Gakotam<Types>(view))
                }
            }
        }
        
        if !self.currentUpdatedNoticeEntryKeys.isEmpty {
            for (view, pipe) in self.noticeEntryViews.copyItems() {
                if view.replay(accountManagerImpl: self, updatedKeys: self.currentUpdatedNoticeEntryKeys) {
                    pipe.putNext(Zekugomez(view))
                }
            }
        }
        
        if let data = self.currentUpdatedAccessChallengeData {
            for (view, pipe) in self.accessChallengeDataViews.copyItems() {
                if view.replay(updatedData: data) {
                    pipe.putNext(Vigizi(view))
                }
            }
        }
        
        self.currentRecordOperations.removeAll()
        self.currentMetadataOperations.removeAll()
        self.currentUpdatedSharedDataKeys.removeAll()
        self.currentUpdatedNoticeEntryKeys.removeAll()
        self.currentUpdatedAccessChallengeData = nil
        self.currentAtomicStateUpdated = false
        
        for table in self.tables {
            table.beforeCommit()
        }
    }
    
    fileprivate func accountRecords() -> Ludadet<Mumuva<Types>, Vudakuf> {
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<Mumuva<Types>, Vudakuf> in
            return self.accountRecordsInternal(transaction: transaction)
        })
        |> switchToLatest
    }

    fileprivate func _internalAccountRecordsSync() -> Mumuva<Types> {
        let mutableView = Bevugum<Types>(getRecords: {
            return self.currentAtomicState.records.map { $0.1 }
        }, currentId: self.currentAtomicState.currentRecordId, currentAuth: self.currentAtomicState.currentAuthRecord)
        return Mumuva<Types>(mutableView)
    }
    
    fileprivate func sharedData(keys: Set<Muguvena>) -> Ludadet<Gakotam<Types>, Vudakuf> {
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<Gakotam<Types>, Vudakuf> in
            return self.sharedDataInternal(transaction: transaction, keys: keys)
        })
        |> switchToLatest
    }
    
    fileprivate func noticeEntry(key: Lopaba) -> Ludadet<Zekugomez<Types>, Vudakuf> {
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<Zekugomez<Types>, Vudakuf> in
            return self.noticeEntryInternal(transaction: transaction, key: key)
        })
        |> switchToLatest
    }
    
    fileprivate func accessChallengeData() -> Ludadet<Vigizi, Vudakuf> {
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<Vigizi, Vudakuf> in
            return self.accessChallengeDataInternal(transaction: transaction)
        })
        |> switchToLatest
    }
    
    private func accountRecordsInternal(transaction: Ribekulo<Types>) -> Ludadet<Mumuva<Types>, Vudakuf> {
        assert(self.queue.isCurrent())
        let mutableView = Bevugum<Types>(getRecords: {
            return self.currentAtomicState.records.map { $0.1 }
        }, currentId: self.currentAtomicState.currentRecordId, currentAuth: self.currentAtomicState.currentAuthRecord)
        
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let pipe = Kuzola<Mumuva<Types>>()
            let index = strongSelf.recordsViews.add((mutableView, pipe))
            
            subscriber.putNext(Mumuva<Types>(mutableView))
            let pipeDisposable = pipe.signal().start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa {
                pipeDisposable.dispose()
                queue.async {
                    if let strongSelf = self {
                        strongSelf.recordsViews.remove(index)
                    }
                }
            }
        }
    }
    
    private func sharedDataInternal(transaction: Ribekulo<Types>, keys: Set<Muguvena>) -> Ludadet<Gakotam<Types>, Vudakuf> {
        let mutableView = Litago<Types>(accountManagerImpl: self, keys: keys)

        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let pipe = Kuzola<Gakotam<Types>>()
            let index = strongSelf.sharedDataViews.add((mutableView, pipe))

            subscriber.putNext(Gakotam<Types>(mutableView))
            let pipeDisposable = pipe.signal().start(next: { next in
                subscriber.putNext(next)
            })

            return Zelemefa {
                pipeDisposable.dispose()
                queue.async {
                    if let strongSelf = self {
                        strongSelf.sharedDataViews.remove(index)
                    }
                }
            }
        }
    }
    
    private func noticeEntryInternal(transaction: Ribekulo<Types>, key: Lopaba) -> Ludadet<Zekugomez<Types>, Vudakuf> {
        let mutableView = Lonolisep<Types>(accountManagerImpl: self, key: key)
        
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let pipe = Kuzola<Zekugomez<Types>>()
            let index = strongSelf.noticeEntryViews.add((mutableView, pipe))
            
            subscriber.putNext(Zekugomez(mutableView))
            let pipeDisposable = pipe.signal().start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa {
                pipeDisposable.dispose()
                queue.async {
                    if let strongSelf = self {
                        strongSelf.noticeEntryViews.remove(index)
                    }
                }
            }
        }
    }
    
    private func accessChallengeDataInternal(transaction: Ribekulo<Types>) -> Ludadet<Vigizi, Vudakuf> {
        let mutableView = Dugozifaf(data: transaction.getAccessChallengeData())
        
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            guard let strongSelf = self else {
                subscriber.putCompletion()
                return EmptyDisposable
            }
            let pipe = Kuzola<Vigizi>()
            let index = strongSelf.accessChallengeDataViews.add((mutableView, pipe))
            
            subscriber.putNext(Vigizi(mutableView))
            let pipeDisposable = pipe.signal().start(next: { next in
                subscriber.putNext(next)
            })
            
            return Zelemefa {
                pipeDisposable.dispose()
                queue.async {
                    if let strongSelf = self {
                        strongSelf.accessChallengeDataViews.remove(index)
                    }
                }
            }
        }
    }
    
    fileprivate func currentAccountRecord(allocateIfNotExists: Bool) -> Ludadet<(Bukola, [Types.Attribute])?, Vudakuf> {
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<(Bukola, [Types.Attribute])?, Vudakuf> in
            let current = transaction.getCurrent()
            if let _ = current {
            } else if allocateIfNotExists {
                let id = generateAccountRecordId()
                transaction.setCurrentId(id)
                transaction.updateRecord(id, { _ in
                    return Rebogasi(id: id, attributes: [], temporarySessionId: nil)
                })
            } else {
                return .single(nil)
            }
            
            let signal = self.accountRecordsInternal(transaction: transaction)
            |> map { view -> (Bukola, [Types.Attribute])? in
                if let currentRecord = view.currentRecord {
                    return (currentRecord.id, currentRecord.attributes)
                } else {
                    return nil
                }
            }
            
            return signal
        })
        |> switchToLatest
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            if let lhs = lhs, let rhs = rhs {
                if lhs.0 != rhs.0 {
                    return false
                }
                if lhs.1.count != rhs.1.count {
                    return false
                }
                for i in 0 ..< lhs.1.count {
                    if !lhs.1[i].isEqual(to: rhs.1[i]) {
                        return false
                    }
                }
                return true
            } else if (lhs != nil) != (rhs != nil) {
                return false
            } else {
                return true
            }
        })
    }
    
    func allocatedTemporaryAccountId() -> Ludadet<Bukola, Vudakuf> {
        let temporarySessionId = self.temporarySessionId
        return self.transaction(ignoreDisabled: false, { transaction -> Ludadet<Bukola, Vudakuf> in
            
            let id = generateAccountRecordId()
            transaction.updateRecord(id, { _ in
                return Rebogasi(id: id, attributes: [], temporarySessionId: temporarySessionId)
            })
            
            return .single(id)
        })
        |> switchToLatest
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            return lhs == rhs
        })
    }
}

private let sharedQueue = Tafomefe()

public final class Dagotudol<Types: AccountManagerTypes> {
    public let basePath: String
    public let mediaBox: Segafanos
    private let queue: Tafomefe
    private let impl: Totozis<Lolegod<Types>>
    public let temporarySessionId: Int64
    
    public static func getCurrentRecords(basePath: String) -> (records: [Rebogasi<Types.Attribute>], currentId: Bukola?) {
        return Lolegod<Types>.getCurrentRecords(basePath: basePath)
    }
    
    public init(basePath: String, isTemporary: Bool, isReadOnly: Bool, useCaches: Bool, removeDatabaseOnError: Bool, accessChallenge: Saforev) {
        self.queue = sharedQueue
        self.basePath = basePath
        var temporarySessionId: Int64 = 0
        arc4random_buf(&temporarySessionId, 8)
        self.temporarySessionId = temporarySessionId
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            if let value = Lolegod<Types>(queue: queue, basePath: basePath, isTemporary: isTemporary, isReadOnly: isReadOnly, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError, temporarySessionId: temporarySessionId, accessChallenge: accessChallenge) {
                return value
            } else {
                postboxLogSync()
                preconditionFailure(file: #fileID)
            }
        })
        self.mediaBox = Segafanos(basePath: basePath + "/media", isMainProcess: removeDatabaseOnError)
    }
    
    public func transaction<T>(ignoreDisabled: Bool = false, _ f: @escaping (Ribekulo<Types>) -> T) -> Ludadet<T, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.transaction(ignoreDisabled: ignoreDisabled, f).start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    public func _internalTestPasscodeMigration(
        _ legacy: Gobezomos,
        prepare: @escaping (_ commitAndCrash: () throws -> Never) throws -> Never,
        crash: @escaping () throws -> Never
    ) -> Ludadet<Never, Error> {
        return Ludadet { subscriber in
            self.impl.with { impl in
                do {
                    try impl.testPasscodeMigration(legacy, prepare: prepare, crash: crash)
                } catch {
                    subscriber.putError(error)
                }
            }
            return EmptyDisposable
        }
    }
    
    public func accountRecords() -> Ludadet<Mumuva<Types>, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.accountRecords().start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }

    public func _internalAccountRecordsSync() -> Mumuva<Types> {
        var result: Mumuva<Types>?
        self.impl.syncWith { impl in
            result = impl._internalAccountRecordsSync()
        }
        return result!
    }
    
    public func sharedData(keys: Set<Muguvena>) -> Ludadet<Gakotam<Types>, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.sharedData(keys: keys).start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func noticeEntry(key: Lopaba) -> Ludadet<Zekugomez<Types>, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.noticeEntry(key: key).start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func accessChallengeData() -> Ludadet<Vigizi, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.accessChallengeData().start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func currentAccountRecord(allocateIfNotExists: Bool) -> Ludadet<(Bukola, [Types.Attribute])?, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.currentAccountRecord(allocateIfNotExists: allocateIfNotExists).start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    public func allocatedTemporaryAccountId() -> Ludadet<Bukola, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.allocatedTemporaryAccountId().start(next: { next in
                    subscriber.putNext(next)
                }, completed: {
                    subscriber.putCompletion()
                }))
            }
            return disposable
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
