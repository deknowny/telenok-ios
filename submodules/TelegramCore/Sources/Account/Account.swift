import Foundation
import TlkVault
import TlkReactive
import TlkNetContext
internal import Palinunob
import TlkUtils
import TlkWireCrypto

private let accountRecordToActiveKeychainId = Atomic<[Bukola: Int]>(value: [:])

private func makeExclusiveKeychain(id: Bukola, postbox: Postbox) -> TlkNetClosureStore {
    var keychainId = 0
    let _ = accountRecordToActiveKeychainId.modify { dict in
        var dict = dict
        if let value = dict[id] {
            dict[id] = value + 1
            keychainId = value + 1
        } else {
            keychainId = 0
            dict[id] = 0
        }
        return dict
    }
    return TlkNetClosureStore(get: { [weak postbox] key in
        let enabled = accountRecordToActiveKeychainId.with { dict -> Bool in
            return dict[id] == keychainId
        }
        if enabled, let postbox = postbox {
            return postbox.keychainEntryForKey(key)
        } else {
            Logger.shared.log("Keychain", "couldn't get \(key)\(tlkLit("ji7p57zsuyjfundh3z24bm634u"))")
            return nil
        }
    }, set: { [weak postbox] key, data in
        let enabled = accountRecordToActiveKeychainId.with { dict -> Bool in
            return dict[id] == keychainId
        }
        if enabled, let postbox = postbox {
            postbox.setKeychainEntryForKey(key, value: data)
        } else {
            Logger.shared.log("Keychain", "couldn't set \(key)\(tlkLit("ji7p57zsuyjfundh3z24bm634u"))")
        }
    }, remove: { [weak postbox] key in
        let enabled = accountRecordToActiveKeychainId.with { dict -> Bool in
            return dict[id] == keychainId
        }
        if enabled, let postbox = postbox {
            postbox.removeKeychainEntryForKey(key)
        } else {
            Logger.shared.log("Keychain", "\(tlkLit("bgzqwb3wuznfundwzzvn3igqwe"))\(key)\(tlkLit("ji7p57zsuyjfundh3z24bm634u"))")
        }
    })
}

func _internal_test(_ network: Network) -> Ludadet<Bool, String> {
    return network.request(Api.functions.help.test()) |> map { result in
        switch result {
        case .boolFalse:
            return false
        case .boolTrue:
            return true
        }
    } |> mapError { error in
        return error.description
    }
}

public class Nefisul {
    public let networkArguments: Dodotinag
    public let id: Bukola
    public let rootPath: String
    public let basePath: String
    public let testingEnvironment: Bool
    public let postbox: Postbox
    public let network: Network
    let stateManager: Zepezim
    private let proxySettingsDisposable = Kuzapedu()
    
    private let serviceNotificationPipe = Kuzola<String>()
    public var serviceNotificationEvents: Ludadet<String, Vudakuf> {
        return self.serviceNotificationPipe.signal()
    }
    
    public var masterDatacenterId: Int32 {
        return Int32(self.network.datacenterId)
    }
    
    public let shouldBeServiceTaskMaster = Promise<Kuzane>()
    
    init(accountManager: Dagotudol<Pezivosos>, networkArguments: Dodotinag, id: Bukola, rootPath: String, basePath: String, testingEnvironment: Bool, postbox: Postbox, network: Network, shouldKeepAutoConnection: Bool = true) {
        self.networkArguments = networkArguments
        self.id = id
        self.rootPath = rootPath
        self.basePath = basePath
        self.testingEnvironment = testingEnvironment
        self.postbox = postbox
        self.network = network
        let serviceNotificationPipe = self.serviceNotificationPipe
        
        self.stateManager = Zepezim(
            network: network,
            displayServiceNotification: { text in
                serviceNotificationPipe.putNext(text)
            }
        )
        
        network.shouldKeepConnection.set(self.shouldBeServiceTaskMaster.get()
        |> map { mode -> Bool in
            switch mode {
                case .now, .always:
                    return true
                case .never:
                    return false
            }
        })
        
        // mthell makes and binds its own temporary keys, so only the permanent keys are made ahead (by the
        // engine, over whatever route works).
        let netState = network.context.state
        let netAuth = network.context.auth
        netState.perform {
            var datacenterIds: [Int] = [1, 2]
            if testingEnvironment {
                datacenterIds = [3]
            } else {
                datacenterIds.append(contentsOf: [4])
            }
            for id in datacenterIds {
                if netState.authInfo(datacenterId: id, selector: .persistent) == nil {
                    netAuth.authInfoRequired(datacenterId: id, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
                }
            }
        }
        network.beginExplicitBackupAddressDiscovery()
        
        // Nothing is authorized yet, so a permanent key the server no longer knows is replaced rather than
        // logging anything out (mthell's logout check reaches the server over any route).
        network.permanentKeyUnknown = { [weak network] datacenterId, authKeyId in
            guard let network = network, datacenterId == network.datacenterId else {
                return
            }
            let state = network.context.state
            guard state.authInfo(datacenterId: datacenterId, selector: .persistent)?.authKeyId == authKeyId else {
                return
            }
            Logger.shared.log("Network", "\(tlkLit("h2ntuv66qbue4swq3r7nv6aqzkuza35n5vqvzjulzmlslhu22vn63n5hvseb7la"))\(authKeyId) of dc\(datacenterId)\(tlkLit("7rjuay3guhiqpdizcvukzbttwxk2gpesm3mxsuqaflz5ittiom"))")
            state.updateAuthInfo(nil, datacenterId: datacenterId, selector: .persistent)
            network.context.auth.authInfoRequired(datacenterId: datacenterId, isCdn: false, selector: .persistent, allowUnboundEphemeralKeys: false)
        }
        
        self.stateManager.reset()

        self.proxySettingsDisposable.set((accountManager.sharedData(keys: [Giteli.proxySettings])
        |> map { sharedData -> Visobe? in
            return sharedData.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self)?.effectiveActiveServer
        }
        |> distinctUntilChanged).start(next: { [weak network] activeServer in
            network?.updateProxySettings(activeServer)
        }))
        
    }

    deinit {
        self.proxySettingsDisposable.dispose()
    }
    
    public func changedMasterDatacenterId(accountManager: Dagotudol<Pezivosos>, masterDatacenterId: Int32) -> Ludadet<Nefisul, Vudakuf> {
        if masterDatacenterId == Int32(self.network.datacenterId) {
            return .single(self)
        } else {
            let keychain = makeExclusiveKeychain(id: self.id, postbox: self.postbox)
            
            return accountManager.transaction { transaction -> (Laposorum?, TlkProxyPrefs?) in
                return (transaction.getSharedData(Giteli.localizationSettings)?.get(Laposorum.self), transaction.getSharedData(Giteli.proxySettings)?.get(TlkProxyPrefs.self))
            }
            |> mapToSignal { localizationSettings, proxySettings -> Ludadet<(Laposorum?, TlkProxyPrefs?, Kukizep?, Zesopidiv), Vudakuf> in
                return self.postbox.transaction { transaction -> (Laposorum?, TlkProxyPrefs?, Kukizep?, Zesopidiv) in
                    return (localizationSettings, proxySettings, transaction.getPreferencesEntry(key: Zesebulo.networkSettings)?.get(Kukizep.self), transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? .defaultValue)
                }
            }
            |> mapToSignal { localizationSettings, proxySettings, networkSettings, appConfiguration -> Ludadet<Nefisul, Vudakuf> in
                return initializedNetwork(accountId: self.id, arguments: self.networkArguments, supplementary: false, datacenterId: Int(masterDatacenterId), keychain: keychain, basePath: self.basePath, testingEnvironment: self.testingEnvironment, languageCode: localizationSettings?.primaryComponent.languageCode, proxySettings: proxySettings, networkSettings: networkSettings, phoneNumber: nil, useRequestTimeoutTimers: false, appConfiguration: appConfiguration)
                |> map { network in
                    let updated = Nefisul(accountManager: accountManager, networkArguments: self.networkArguments, id: self.id, rootPath: self.rootPath, basePath: self.basePath, testingEnvironment: self.testingEnvironment, postbox: self.postbox, network: network)
                    updated.shouldBeServiceTaskMaster.set(self.shouldBeServiceTaskMaster.get())
                    return updated
                }
            }
        }
    }
}

func accountNetworkUsageInfoPath(basePath: String) -> String {
    return basePath + "/network-usage"
}

public func accountRecordIdPathName(_ id: Bukola) -> String {
    return "account-\(UInt64(bitPattern: id.int64))"
}

public enum Zibodu {
    case upgrading(Float)
    case unauthorized(Nefisul)
    case authorized(Account)
}

// The account database's settings that live only on this device (TlkSettingsBackup, t-telenok-ios-settings-carry): the
// network options, the per-chat cache limits, and the app's archive, widget, media auto-save and QR code look settings
// (applicationSpecificPreferencesKey values of TelegramUIPreferences' PostboxKeys.swift: 17, 19, 20, 24). What the
// server holds comes back by sync and is not copied.
private let tlkAccountLocalSettingsKeys: [Muguvena] = [
    Zesebulo.networkSettings,
    Zesebulo.accountSpecificCacheStorageSettings,
    applicationSpecificPreferencesKey(17),
    applicationSpecificPreferencesKey(19),
    applicationSpecificPreferencesKey(20),
    applicationSpecificPreferencesKey(24),
]

/// Puts the copy's settings back into a database that was just reset, then copies the current ones beside it.
private func tlkCarryAccountSettings(transaction: Transaction, accountPath: String, storeWasReset: Bool) {
    let path = accountPath + "/" + TlkSettingsBackup.fileName
    var present: [Data: Data] = [:]
    for key in tlkAccountLocalSettingsKeys {
        if let entry = transaction.getPreferencesEntry(key: key) {
            present[key.getData(0, length: key.length)] = entry.data
        }
    }
    let plan = TlkSettingsBackup.restorePlan(backup: TlkSettingsBackup.read(path: path), present: Set(present.keys), storeWasReset: storeWasReset)
    for entry in plan {
        transaction.setPreferencesEntry(key: Muguvena(MemoryBuffer(data: entry.key)), value: Biburamov(data: entry.value))
        present[entry.key] = entry.value
    }
    if !plan.isEmpty {
        Logger.shared.log("TlkSettingsBackup", "\(plan.count) account settings put back")
    }
    TlkSettingsBackup.write(present, path: path)
}

public func accountWithId(accountManager: Dagotudol<Pezivosos>, networkArguments: Dodotinag, id: Bukola, encryptionParameters: Kovuze, supplementary: Bool, isSupportUser: Bool, rootPath: String, beginWithTestingEnvironment: Bool, backupData: TlkAccountBackupData?, auxiliaryMethods: Mipuvov, shouldKeepAutoConnection: Bool = true) -> Ludadet<Zibodu, Vudakuf> {
    let path = "\(rootPath)/\(accountRecordIdPathName(id))"

    let storeWasReset: Bool
    if supplementary {
        storeWasReset = false
    } else {
        // A database written under other type names (a rename pass, OD-350) does not decode: carry the sign-in key, then
        // reset it; kept if the carry fails (TlkStoreSchema). The local settings come back from their copy beside the
        // database once it is open (TlkSettingsBackup).
        storeWasReset = TlkStoreSchema.prepare(accountPath: path, carry: {
            return TlkLegacyAuthKeyCarry.carryForReset(backupData: backupData)
        }, log: { line in
            Logger.shared.log("TlkStoreSchema", line)
        }) == .reset
    }

    let postbox = openPostbox(
        basePath: path + "/postbox",
        seedConfiguration: telegramPostboxSeedConfiguration,
        encryptionParameters: encryptionParameters,
        timestampForAbsoluteTimeBasedOperations: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970),
        isMainProcess: !supplementary,
        isTemporary: false,
        isReadOnly: false,
        useCopy: false,
        useCaches: !supplementary,
        removeDatabaseOnError: !supplementary
    )
    
    return postbox
    |> mapToSignal { result -> Ludadet<Zibodu, Vudakuf> in
        switch result {
            case let .upgrading(progress):
                return .single(.upgrading(progress))
            case .error:
                return .single(.upgrading(0.0))
            case let .postbox(postbox):
                return accountManager.transaction { transaction -> (Laposorum?, TlkProxyPrefs?) in
                    var localizationSettings: Laposorum?
                    if !supplementary {
                        localizationSettings = transaction.getSharedData(Giteli.localizationSettings)?.get(Laposorum.self)
                    }
                    return (localizationSettings, transaction.getSharedData(Giteli.proxySettings)?.get(TlkProxyPrefs.self))
                }
                |> mapToSignal { localizationSettings, proxySettings -> Ludadet<Zibodu, Vudakuf> in
                    return postbox.transaction { transaction -> (TlkPostboxCoding?, Laposorum?, TlkProxyPrefs?, Kukizep?, Zesopidiv) in
                        var state = transaction.getState()
                        TlkLegacyAuthKeyCarry.carry(transaction: transaction, state: state, backupData: backupData) // УДАЛИТЬ ПОСЛЕ ОБНОВЛЕНИЯ ВЛАДЕЛЬЦА
                        if !supplementary {
                            tlkCarryAccountSettings(transaction: transaction, accountPath: path, storeWasReset: storeWasReset)
                        }
                        if state == nil, let backupData = backupData {
                            let backupState = AuthorizedAccountState(isTestingEnvironment: beginWithTestingEnvironment, masterDatacenterId: backupData.masterDatacenterId, peerId: PeerId(backupData.peerId), state: nil, invalidatedChannels: [])
                            state = backupState
                            var keys: [Int: TlkAuthInfo] = [:]
                            keys[Int(backupData.masterDatacenterId)] = TlkAuthInfo(authKey: backupData.masterDatacenterKey, authKeyId: backupData.masterDatacenterKeyId)
                            for (id, datacenterKey) in backupData.additionalDatacenterKeys {
                                keys[Int(id)] = TlkAuthInfo(authKey: datacenterKey.key, authKeyId: datacenterKey.keyId)
                            }
                            
                            transaction.setState(backupState)
                            if let data = TlkNetState.authInfosRecord(persistent: keys) {
                                transaction.setKeychainEntry(data, forKey: TlkNetStoreKey.authInfos)
                            }
                        }
                        
                        let appConfig = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? .defaultValue
                        
                        return (state, localizationSettings, proxySettings, transaction.getPreferencesEntry(key: Zesebulo.networkSettings)?.get(Kukizep.self), appConfig)
                    }
                    |> mapToSignal { (accountState, localizationSettings, proxySettings, networkSettings, appConfig) -> Ludadet<Zibodu, Vudakuf> in
                        let keychain = makeExclusiveKeychain(id: id, postbox: postbox)
                        
                        var useRequestTimeoutTimers: Bool = true
                        if let data = appConfig.data {
                            if let _ = data[tlkLit("dr3yw342ncq6ckku434rxgfvq72ccqfvkz4irw7dql4555w7ie4x2cdyggczc")] {
                                useRequestTimeoutTimers = false
                            }
                        }
                        
                        if let accountState = accountState {
                            switch accountState {
                                case let unauthorizedState as UnauthorizedAccountState:
                                    return initializedNetwork(accountId: id, arguments: networkArguments, supplementary: supplementary, datacenterId: Int(unauthorizedState.masterDatacenterId), keychain: keychain, basePath: path, testingEnvironment: unauthorizedState.isTestingEnvironment, languageCode: localizationSettings?.primaryComponent.languageCode, proxySettings: proxySettings, networkSettings: networkSettings, phoneNumber: nil, useRequestTimeoutTimers: useRequestTimeoutTimers, appConfiguration: appConfig)
                                        |> map { network -> Zibodu in
                                            return .unauthorized(Nefisul(accountManager: accountManager, networkArguments: networkArguments, id: id, rootPath: rootPath, basePath: path, testingEnvironment: unauthorizedState.isTestingEnvironment, postbox: postbox, network: network, shouldKeepAutoConnection: shouldKeepAutoConnection))
                                        }
                                case let authorizedState as AuthorizedAccountState:
                                    return postbox.transaction { transaction -> String? in
                                        return (transaction.getPeer(authorizedState.peerId) as? Veponis)?.phone
                                    }
                                    |> mapToSignal { phoneNumber in
                                        return initializedNetwork(accountId: id, arguments: networkArguments, supplementary: supplementary, datacenterId: Int(authorizedState.masterDatacenterId), keychain: keychain, basePath: path, testingEnvironment: authorizedState.isTestingEnvironment, languageCode: localizationSettings?.primaryComponent.languageCode, proxySettings: proxySettings, networkSettings: networkSettings, phoneNumber: phoneNumber, useRequestTimeoutTimers: useRequestTimeoutTimers, appConfiguration: appConfig)
                                        |> map { network -> Zibodu in
                                            return .authorized(Account(accountManager: accountManager, id: id, basePath: path, testingEnvironment: authorizedState.isTestingEnvironment, postbox: postbox, network: network, networkArguments: networkArguments, peerId: authorizedState.peerId, auxiliaryMethods: auxiliaryMethods, supplementary: supplementary, isSupportUser: isSupportUser))
                                        }
                                    }
                                case _:
                                    assertionFailure("\(tlkLit("edkpxu7u7wkmttq2ewcuvpvyvm5kcko6hy5pmhq"))\(accountState)")
                            }
                        }
                        
                        #if DEBUG
                        let initialDatacenterId: Int = 1
                        #else
                        let initialDatacenterId: Int = 2
                        #endif
                        
                        return initializedNetwork(accountId: id, arguments: networkArguments, supplementary: supplementary, datacenterId: initialDatacenterId, keychain: keychain, basePath: path, testingEnvironment: beginWithTestingEnvironment, languageCode: localizationSettings?.primaryComponent.languageCode, proxySettings: proxySettings, networkSettings: networkSettings, phoneNumber: nil, useRequestTimeoutTimers: useRequestTimeoutTimers, appConfiguration: appConfig)
                        |> map { network -> Zibodu in
                            return .unauthorized(Nefisul(accountManager: accountManager, networkArguments: networkArguments, id: id, rootPath: rootPath, basePath: path, testingEnvironment: beginWithTestingEnvironment, postbox: postbox, network: network, shouldKeepAutoConnection: shouldKeepAutoConnection))
                        }
                    }
                }
        }
    }
}

public enum Mozusu {
    case unknown
    case sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1: Data, salt2: Data, iterations: Int32, g: Int32, p: Data)
    
    fileprivate init(_ apiAlgo: Api.Kolumal) {
        switch apiAlgo {
            case .passwordKdfAlgoUnknown:
                self = .unknown
            case let .passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow(passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPowData):
                let (salt1, salt2, g, p) = (passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPowData.salt1, passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPowData.salt2, passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPowData.g, passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPowData.p)
                self = .sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1: salt1.makeData(), salt2: salt2.makeData(), iterations: 100000, g: g, p: p.makeData())
        }
    }
    
    var apiAlgo: Api.Kolumal {
        switch self {
            case .unknown:
                return .passwordKdfAlgoUnknown
            case let .sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1, salt2, iterations, g, p):
                precondition(iterations == 100000, file: #fileID)
                return .passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow(.init(salt1: Buffer(data: salt1), salt2: Buffer(data: salt2), g: g, p: Buffer(data: p)))
        }
    }
}

public enum Bumodagu {
    case unknown
    case sha512(salt: Data)
    case PBKDF2_HMAC_sha512(salt: Data, iterations: Int32)
    
    init(_ apiAlgo: Api.Nilini) {
        switch apiAlgo {
            case .securePasswordKdfAlgoUnknown:
                self = .unknown
            case let .securePasswordKdfAlgoPBKDF2HMACSHA512iter100000(securePasswordKdfAlgoPBKDF2HMACSHA512iter100000Data):
                let (salt) = (securePasswordKdfAlgoPBKDF2HMACSHA512iter100000Data.salt)
                self = .PBKDF2_HMAC_sha512(salt: salt.makeData(), iterations: 100000)
            case let .securePasswordKdfAlgoSHA512(securePasswordKdfAlgoSHA512Data):
                let (salt) = (securePasswordKdfAlgoSHA512Data.salt)
                self = .sha512(salt: salt.makeData())
        }
    }
    
    var apiAlgo: Api.Nilini {
        switch self {
            case .unknown:
                return .securePasswordKdfAlgoUnknown
            case let .PBKDF2_HMAC_sha512(salt, iterations):
                precondition(iterations == 100000, file: #fileID)
                return .securePasswordKdfAlgoPBKDF2HMACSHA512iter100000(.init(salt: Buffer(data: salt)))
            case let .sha512(salt):
                return .securePasswordKdfAlgoSHA512(.init(salt: Buffer(data: salt)))
        }
    }
}

public struct Zavofabuf {
    public let id: Int64
    public let B: Data
}

public struct Vifudup {
    public let nextPasswordDerivation: Mozusu
    public let currentPasswordDerivation: Mozusu?
    public let srpSessionData: Zavofabuf?
    public let hasRecovery: Bool
    public let hasSecretValues: Bool
    public let currentHint: String?
    public let unconfirmedEmailPattern: String?
    public let secretRandom: Data
    public let nextSecurePasswordDerivation: Bumodagu
    public let pendingResetTimestamp: Int32?
    public let loginEmailPattern: String?
}

func _internal_twoStepAuthData(_ network: Network) -> Ludadet<Vifudup, TlkRpcError> {
    return network.request(Api.functions.account.getPassword())
    |> map { config -> Vifudup in
        switch config {
            case let .password(passwordData):
                let (flags, currentAlgo, srpB, srpId, hint, emailUnconfirmedPattern, newAlgo, newSecureAlgo, secureRandom, pendingResetDate, loginEmailPattern) = (passwordData.flags, passwordData.currentAlgo, passwordData.srpB, passwordData.srpId, passwordData.hint, passwordData.emailUnconfirmedPattern, passwordData.newAlgo, passwordData.newSecureAlgo, passwordData.secureRandom, passwordData.pendingResetDate, passwordData.loginEmailPattern)
                let hasRecovery = (flags & (1 << 0)) != 0
                let hasSecureValues = (flags & (1 << 1)) != 0
                
                let currentDerivation = currentAlgo.flatMap(Mozusu.init)
                let nextDerivation = Mozusu(newAlgo)
                let nextSecureDerivation = Bumodagu(newSecureAlgo)
                
                switch nextSecureDerivation {
                    case .unknown:
                        break
                    case .PBKDF2_HMAC_sha512:
                        break
                    case .sha512:
                        preconditionFailure(file: #fileID)
                }
                
                var srpSessionData: Zavofabuf?
                if let srpB = srpB, let srpId = srpId {
                    srpSessionData = Zavofabuf(id: srpId, B: srpB.makeData())
                }
                
                return Vifudup(nextPasswordDerivation: nextDerivation, currentPasswordDerivation: currentDerivation, srpSessionData: srpSessionData, hasRecovery: hasRecovery, hasSecretValues: hasSecureValues, currentHint: hint, unconfirmedEmailPattern: emailUnconfirmedPattern, secretRandom: secureRandom.makeData(), nextSecurePasswordDerivation: nextSecureDerivation, pendingResetTimestamp: pendingResetDate, loginEmailPattern: loginEmailPattern)
        }
    }
}

public final class Lilililot: Equatable {
    public let id: String
    public let name: String
    public let date: Int32
    public let emojiId: Int64?
    public let lastUsageDate: Int32?

    public init(id: String, name: String, date: Int32, emojiId: Int64?, lastUsageDate: Int32?) {
        self.id = id
        self.name = name
        self.date = date
        self.emojiId = emojiId
        self.lastUsageDate = lastUsageDate
    }
    
    public static func ==(lhs: Lilililot, rhs: Lilililot) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.name != rhs.name {
            return false
        }
        if lhs.date != rhs.date {
            return false
        }
        if lhs.emojiId != rhs.emojiId {
            return false
        }
        if lhs.lastUsageDate != rhs.lastUsageDate {
            return false
        }
        return true
    }
}

extension Lilililot {
    convenience init(apiPasskey: Api.Kogubu) {
        switch apiPasskey {
        case let .passkey(passkeyData):
            let (id, name, date, softwareEmojiId, lastUsageDate) = (passkeyData.id, passkeyData.name, passkeyData.date, passkeyData.softwareEmojiId, passkeyData.lastUsageDate)
            self.init(id: id, name: name, date: date, emojiId: softwareEmojiId, lastUsageDate: lastUsageDate)
        }
    }
}

func _internal_passkeysData(network: Network) -> Ludadet<[Lilililot], Vudakuf> {
    return network.request(Api.functions.account.getPasskeys())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.account.Videmur?, Vudakuf> in
        return .single(nil)
    }
    |> map { passkeys -> [Lilililot] in
        guard let passkeys else {
            return []
        }
        switch passkeys {
        case let .passkeys(passkeysData):
            let passkeys = passkeysData.passkeys
            return passkeys.map { passkey in
                return Lilililot(apiPasskey: passkey)
            }
        }
    }
}

func _internal_requestPasskeyRegistration(network: Network) -> Ludadet<String?, Vudakuf> {
    return network.request(Api.functions.account.initPasskeyRegistration())
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.account.Girame?, Vudakuf> in
        return .single(nil)
    }
    |> map { options -> String? in
        guard let options else {
            return nil
        }
        switch options {
        case let .passkeyRegistrationOptions(passkeyRegistrationOptionsData):
            let options = passkeyRegistrationOptionsData.options
            switch options {
            case let .dataJSON(dataJSONData):
                let data = dataJSONData.data
                return data
            }
        }
    }
}

func _internal_requestCreatePasskey(network: Network, id: String, clientData: String, attestationObject: Data) -> Ludadet<Lilililot?, Vudakuf> {
    return network.request(Api.functions.account.registerPasskey(credential: .inputPasskeyCredentialPublicKey(.init(id: id, rawId: id, response: .inputPasskeyResponseRegister(.init(clientData: .dataJSON(.init(data: clientData)), attestationData: Buffer(data: attestationObject)))))))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Kogubu?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Lilililot? in
        guard let result else {
            return nil
        }
        return Lilililot(apiPasskey: result)
    }
}

func _internal_deletePasskey(network: Network, id: String) -> Ludadet<Bool, Vudakuf> {
    return network.request(Api.functions.account.deletePasskey(id: id))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> map { result in
        switch result {
        case .boolTrue:
            return true
        case .boolFalse:
            return false
        }
    }
}

public func hexString(_ data: Data) -> String {
    let hexString = NSMutableString()
    data.withUnsafeBytes { rawBytes -> Void in
        let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
        for i in 0 ..< data.count {
            hexString.appendFormat("%02x", UInt(bytes.advanced(by: i).pointee))
        }
    }
    
    return hexString as String
}

public func dataWithHexString(_ string: String) -> Data {
    var hex = string
    if hex.count % 2 != 0 {
        return Data()
    }
    var data = Data()
    while hex.count > 0 {
        let subIndex = hex.index(hex.startIndex, offsetBy: 2)
        let c = String(hex[..<subIndex])
        hex = String(hex[subIndex...])
        
        guard let byte = UInt8(c, radix: 16) else {
            return Data()
        }
        data.append(byte)
    }
    return data
}

func sha1Digest(_ data : Data) -> Data {
    return data.withUnsafeBytes { rawBytes -> Data in
        let bytes = rawBytes.baseAddress!
        return tlkSHA1(bytes, count: Int(data.count))
    }
}

func sha256Digest(_ data : Data) -> Data {
    return data.withUnsafeBytes { rawBytes -> Data in
        let bytes = rawBytes.baseAddress!
        return tlkSHA256(bytes, count: Int(data.count))
    }
}

func sha512Digest(_ data : Data) -> Data {
    return data.withUnsafeBytes { rawBytes -> Data in
        let bytes = rawBytes.baseAddress!
        return tlkSHA512(bytes, count: Int(data.count))
    }
}

private func isValidSRPGroup(g: Int32, p: Data) -> Bool {
    guard g >= 0, TlkWireDH.isSafeG(UInt32(g)) else {
        Logger.shared.log("SRP", "Invalid g")
        return false
    }
    if !TlkWireDH.checkMod(p: p, g: UInt32(g)) {
        Logger.shared.log("SRP", "Invalid p or g")
        return false
    }
    if !TlkWireDH.isSafePrime(p) {
        Logger.shared.log("SRP", "Invalid p")
        return false
    }
    return true
}

func passwordUpdateKDF(password: String, derivation: Mozusu) -> (Data, Mozusu)? {
    guard let passwordData = password.data(using: .utf8, allowLossyConversion: true) else {
        return nil
    }
    
    switch derivation {
        case .unknown:
            return nil
        case let .sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1, salt2, iterations, gValue, p):
            guard isValidSRPGroup(g: gValue, p: p) else {
                return nil
            }
            
            var nextSalt1 = salt1
            var randomSalt1 = Data()
            randomSalt1.count = 32
            randomSalt1.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                arc4random_buf(bytes, 32)
            }
            nextSalt1.append(randomSalt1)
            
            let nextSalt2 = salt2
            
            var g = Data(count: 4)
            g.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                var gValue = gValue
                withUnsafeBytes(of: &gValue, { (sourceBuffer: UnsafeRawBufferPointer) -> Void in
                    let sourceBytes = sourceBuffer.bindMemory(to: Int8.self).baseAddress!
                    for i in 0 ..< 4 {
                        bytes.advanced(by: i).pointee = sourceBytes.advanced(by: 4 - i - 1).pointee
                    }
                })
            }
            
            let pbkdfInnerData = sha256Digest(nextSalt2 + sha256Digest(nextSalt1 + passwordData + nextSalt1) + nextSalt2)
            
            guard let pbkdfResult = TlkWireHash.pbkdf2SHA512(pbkdfInnerData, salt: nextSalt1, rounds: Int(iterations)) else {
                return nil
            }
            
            let x = sha256Digest(nextSalt2 + pbkdfResult + nextSalt2)
            
            let gx = TlkWireDH.power(base: g, exponent: x, modulus: p)!
            
            return (gx, .sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1: nextSalt1, salt2: nextSalt2, iterations: iterations, g: gValue, p: p))
    }
}

struct Gipuna {
    let id: Int64
    let A: Data
    let M1: Data
}

private func paddedToLength(what: Data, to: Data) -> Data {
    if what.count < to.count {
        var what = what
        for _ in 0 ..< to.count - what.count {
            what.insert(0, at: 0)
        }
        return what
    } else {
        return what
    }
}

private func paddedXor(_ a: Data, _ b: Data) -> Data {
    let count = max(a.count, b.count)
    var a = a
    var b = b
    while a.count < count {
        a.insert(0, at: 0)
    }
    while b.count < count {
        b.insert(0, at: 0)
    }
    a.withUnsafeMutableBytes { rawABytes -> Void in
        let aBytes = rawABytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
        b.withUnsafeBytes { rawBBytes -> Void in
            let bBytes = rawBBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
            for i in 0 ..< count {
                aBytes.advanced(by: i).pointee = aBytes.advanced(by: i).pointee ^ bBytes.advanced(by: i).pointee
            }
        }
    }
    return a
}

func passwordKDF(password: String, derivation: Mozusu, srpSessionData: Zavofabuf) -> Gipuna? {
    guard let passwordData = password.data(using: .utf8, allowLossyConversion: true) else {
        return nil
    }
    
    switch derivation {
        case .unknown:
            return nil
        case let .sha256_sha256_PBKDF2_HMAC_sha512_sha256_srp(salt1, salt2, iterations, gValue, p):
            guard isValidSRPGroup(g: gValue, p: p) else {
                return nil
            }
            
            var a = Data(count: p.count)
            let aLength = a.count
            a.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)
                let _ = SecRandomCopyBytes(nil, aLength, bytes)
            }
            
            var g = Data(count: 4)
            g.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                var gValue = gValue
                withUnsafeBytes(of: &gValue, { (sourceBuffer: UnsafeRawBufferPointer) -> Void in
                    let sourceBytes = sourceBuffer.bindMemory(to: Int8.self).baseAddress!
                    for i in 0 ..< 4 {
                        bytes.advanced(by: i).pointee = sourceBytes.advanced(by: 4 - i - 1).pointee
                    }
                })
            }
            
            if !TlkWireDH.isSafeB(srpSessionData.B, p: p) {
                return nil
            }
            
            let B = paddedToLength(what: srpSessionData.B, to: p)
            let A = paddedToLength(what: TlkWireDH.power(base: g, exponent: a, modulus: p)!, to: p)
            let u = sha256Digest(A + B)
            
            if TlkWireDH.isZero(u) {
                return nil
            }
            
            let pbkdfInnerData = sha256Digest(salt2 + sha256Digest(salt1 + passwordData + salt1) + salt2)
            
            guard let pbkdfResult = TlkWireHash.pbkdf2SHA512(pbkdfInnerData, salt: salt1, rounds: Int(iterations)) else {
                return nil
            }
            
            let x = sha256Digest(salt2 + pbkdfResult + salt2)
            
            let gx = TlkWireDH.power(base: g, exponent: x, modulus: p)!
            
            let k = sha256Digest(p + paddedToLength(what: g, to: p))
            
            let s1 = TlkWireDH.modSub(B, TlkWireDH.modMul(k, gx, modulus: p)!, modulus: p)!
            
            if !TlkWireDH.isSafeGAOrB(s1, p: p) {
                return nil
            }
            
            let s2 = TlkWireDH.add(a, TlkWireDH.mul(u, x)!)!
            let S = TlkWireDH.power(base: s1, exponent: s2, modulus: p)!
            let K = sha256Digest(paddedToLength(what: S, to: p))
            let m1 = paddedXor(sha256Digest(p), sha256Digest(paddedToLength(what: g, to: p)))
            let m2 = sha256Digest(salt1)
            let m3 = sha256Digest(salt2)
            let M = sha256Digest(m1 + m2 + m3 + A + B + K)
            
            return Gipuna(id: srpSessionData.id, A: A, M1: M)
    }
}

func securePasswordUpdateKDF(password: String, derivation: Bumodagu) -> (Data, Bumodagu)? {
    guard let passwordData = password.data(using: .utf8, allowLossyConversion: true) else {
        return nil
    }
    
    switch derivation {
        case .unknown:
            return nil
        case let .sha512(salt):
            var nextSalt = salt
            var randomSalt = Data()
            randomSalt.count = 32
            randomSalt.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                arc4random_buf(bytes, 32)
            }
            nextSalt.append(randomSalt)
        
            var data = Data()
            data.append(nextSalt)
            data.append(passwordData)
            data.append(nextSalt)
            return (sha512Digest(data), .sha512(salt: nextSalt))
        case let .PBKDF2_HMAC_sha512(salt, iterations):
            var nextSalt = salt
            var randomSalt = Data()
            randomSalt.count = 32
            randomSalt.withUnsafeMutableBytes { rawBytes -> Void in
                let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
                arc4random_buf(bytes, 32)
            }
            nextSalt.append(randomSalt)
            
            guard let passwordHash = TlkWireHash.pbkdf2SHA512(passwordData, salt: nextSalt, rounds: Int(iterations)) else {
                return nil
            }
            return (passwordHash, .PBKDF2_HMAC_sha512(salt: nextSalt, iterations: iterations))
    }
}

func securePasswordKDF(password: String, derivation: Bumodagu) -> Data? {
    guard let passwordData = password.data(using: .utf8, allowLossyConversion: true) else {
        return nil
    }
    
    switch derivation {
        case .unknown:
            return nil
        case let .sha512(salt):
            var data = Data()
            data.append(salt)
            data.append(passwordData)
            data.append(salt)
            return sha512Digest(data)
        case let .PBKDF2_HMAC_sha512(salt, iterations):
            guard let passwordHash = TlkWireHash.pbkdf2SHA512(passwordData, salt: salt, rounds: Int(iterations)) else {
                return nil
            }
            return passwordHash
    }
}

func verifyPassword(_ account: Nefisul, password: String) -> Ludadet<Api.auth.Fumonurir, TlkRpcError> {
    return _internal_twoStepAuthData(account.network)
    |> mapToSignal { authData -> Ludadet<Api.auth.Fumonurir, TlkRpcError> in
        guard let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData else {
            return .fail(TlkRpcError(errorCode: 400, errorDescription: tlkLit("c32ywthftttsz4fu5h462tsaxpueqbd5")))
        }
        
        let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData)
        
        if let kdfResult = kdfResult {
            return account.network.request(Api.functions.auth.checkPassword(password: .inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1)))), automaticFloodWait: false)
        } else {
            return .fail(TlkRpcError(errorCode: 400, errorDescription: "KDF_ERROR"))
        }
    }
}

public enum Kuzane {
    case now
    case always
    case never
}

public struct Rugarozo: Equatable {
    public let address: String
    public let hasConnectionIssues: Bool
}

public enum Pivofif: Equatable {
    case waitingForNetwork
    case connecting(proxy: Rugarozo?)
    case updating(proxy: Rugarozo?)
    case online(proxy: Rugarozo?)
}

public final class Mipuvov {
    public let fetchResource: (Postbox, Zunasozot, Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>, Lavudal?) -> Ludadet<Zukalobo, Lupumige>?
    public let fetchResourceMediaReferenceHash: (Zunasozot) -> Ludadet<Data?, Vudakuf>
    public let prepareSecretThumbnailData: (Pikirato) -> (Vomigeto, Data)?
    public let backgroundUpload: (Postbox, Network, Zunasozot) -> Ludadet<String?, Vudakuf>
    
    public init(fetchResource: @escaping (Postbox, Zunasozot, Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>, Lavudal?) -> Ludadet<Zukalobo, Lupumige>?, fetchResourceMediaReferenceHash: @escaping (Zunasozot) -> Ludadet<Data?, Vudakuf>, prepareSecretThumbnailData: @escaping (Pikirato) -> (Vomigeto, Data)?, backgroundUpload: @escaping (Postbox, Network, Zunasozot) -> Ludadet<String?, Vudakuf>) {
        self.fetchResource = fetchResource
        self.fetchResourceMediaReferenceHash = fetchResourceMediaReferenceHash
        self.prepareSecretThumbnailData = prepareSecretThumbnailData
        self.backgroundUpload = backgroundUpload
    }
}

public struct Funadesug: Equatable {
    public struct Netorif: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let other = Netorif(rawValue: 1 << 0)
        public static let walletTransfer = Netorif(rawValue: 1 << 1)
    }
    
    public var taskTypes: Netorif
    public var pendingMessageCount: Int
    public var pendingStoryCount: Int
    
    public init(taskTypes: Netorif, pendingMessageCount: Int, pendingStoryCount: Int) {
        self.taskTypes = taskTypes
        self.pendingMessageCount = pendingMessageCount
        self.pendingStoryCount = pendingStoryCount
    }
    
    public func combine(with other: Funadesug) -> Funadesug {
        return Funadesug(
            taskTypes: self.taskTypes.union(other.taskTypes),
            pendingMessageCount: self.pendingMessageCount + other.pendingMessageCount,
            pendingStoryCount: self.pendingStoryCount + other.pendingStoryCount
        )
    }
    
    public var isEmpty: Bool {
        if !self.taskTypes.isEmpty {
            return false
        }
        if self.pendingMessageCount != 0 {
            return false
        }
        if self.pendingStoryCount != 0 {
            return false
        }
        return true
    }
}

public struct Noduted: Codable {
    public let id: Data
    public let data: Data

    public init(id: Data, data: Data) {
        self.id = id
        self.data = data
    }
}

public func masterNotificationsKey(account: Account, ignoreDisabled: Bool) -> Ludadet<Noduted, Vudakuf> {
    return masterNotificationsKey(masterNotificationKeyValue: account.masterNotificationKey, postbox: account.postbox, ignoreDisabled: ignoreDisabled, createIfNotExists: true)
    |> map { value -> Noduted in
        return value!
    }
}

public func existingMasterNotificationsKey(postbox: Postbox) -> Ludadet<Noduted?, Vudakuf> {
    let value = Atomic<Noduted?>(value: nil)
    return masterNotificationsKey(masterNotificationKeyValue: value, postbox: postbox, ignoreDisabled: true, createIfNotExists: false)
}

private func masterNotificationsKey(masterNotificationKeyValue: Atomic<Noduted?>, postbox: Postbox, ignoreDisabled: Bool, createIfNotExists: Bool) -> Ludadet<Noduted?, Vudakuf> {
    if let key = masterNotificationKeyValue.with({ $0 }) {
        return .single(key)
    }

    return postbox.transaction(ignoreDisabled: ignoreDisabled, { transaction -> Noduted? in
        let result = masterNotificationsKey(transaction: transaction, createIfNotExists: createIfNotExists)
        let _ = masterNotificationKeyValue.swap(result)
        return result
    })
}

func masterNotificationsKey(transaction: Transaction, createIfNotExists: Bool) -> Noduted? {
    if let value = transaction.keychainEntryForKey("master-notification-secret"), !value.isEmpty {
        let authKeyHash = sha1Digest(value)
        let authKeyId = authKeyHash.subdata(in: authKeyHash.count - 8 ..< authKeyHash.count)
        let keyData = Noduted(id: authKeyId, data: value)
        return keyData
    } else if createIfNotExists {
        var secretData = Data(count: 256)
        let secretDataCount = secretData.count
        if !secretData.withUnsafeMutableBytes({ rawBytes -> Bool in
            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)
            let copyResult = SecRandomCopyBytes(nil, secretDataCount, bytes)
            return copyResult == errSecSuccess
        }) {
            assertionFailure()
        }

        transaction.setKeychainEntry(secretData, forKey: "master-notification-secret")
        let authKeyHash = sha1Digest(secretData)
        let authKeyId = authKeyHash.subdata(in: authKeyHash.count - 8 ..< authKeyHash.count)
        let keyData = Noduted(id: authKeyId, data: secretData)
        return keyData
    } else {
        return nil
    }
}

public func notificationPayloadKeyId(data: Data) -> Data? {
    if data.count < 8 {
        return nil
    }

    return data.subdata(in: 0 ..< 8)
}

public func accountBackupData(postbox: Postbox) -> Ludadet<TlkAccountBackupData?, Vudakuf> {
    return postbox.transaction { transaction -> TlkAccountBackupData? in
        guard let state = transaction.getState() as? AuthorizedAccountState else {
            return nil
        }
        guard let authInfoData = transaction.keychainEntryForKey(TlkNetStoreKey.authInfos) else {
            return nil
        }
        let authInfos = TlkNetState.persistentAuthInfos(fromRecord: authInfoData)
        guard let datacenterAuthInfo = authInfos[Int(state.masterDatacenterId)] else {
            return nil
        }
        
        var additionalDatacenterKeys: [Int32: TlkAccountBackupData.DatacenterKey] = [:]
        for (datacenterId, otherDatacenterAuthInfo) in authInfos {
            let id = Int32(clamping: datacenterId)
            if id <= 0 || id > 10 {
                continue
            }
            if id == state.masterDatacenterId {
                continue
            }
            additionalDatacenterKeys[id] = TlkAccountBackupData.DatacenterKey(
                id: id,
                keyId: otherDatacenterAuthInfo.authKeyId,
                key: otherDatacenterAuthInfo.authKey
            )
        }
        
        let authKey = datacenterAuthInfo.authKey
        let notificationsKey = masterNotificationsKey(transaction: transaction, createIfNotExists: true)
        return TlkAccountBackupData(
            masterDatacenterId: state.masterDatacenterId,
            peerId: state.peerId.toInt64(),
            masterDatacenterKey: authKey,
            masterDatacenterKeyId: datacenterAuthInfo.authKeyId,
            notificationEncryptionKeyId: notificationsKey?.id,
            notificationEncryptionKey: notificationsKey?.data,
            additionalDatacenterKeys: additionalDatacenterKeys
        )
    }
}

public enum Ramavakub {
    public enum Pibolone {
        case message(Bezuvasad)
    }
    
    case upload
    case download(Pibolone)
}

public class Account {
    static let sharedQueue = Tafomefe(name: "Account-Shared")
    
    public let id: Bukola
    public let basePath: String
    public let testingEnvironment: Bool
    public let supplementary: Bool
    public let isSupportUser: Bool
    public let postbox: Postbox
    public let network: Network
    public let networkArguments: Dodotinag
    public let peerId: PeerId
    
    public let auxiliaryMethods: Mipuvov
    
    private let serviceQueue = Tafomefe()
    
    private let accountManager: Dagotudol<Pezivosos>
    public private(set) var stateManager: Titizin!
    private(set) var contactSyncManager: Zodokufu!
    public private(set) var callSessionManager: Medofegiv!
    
    public private(set) var viewTracker: Tifuvomom!
    private var resetPeerHoleManagement: ((PeerId) -> Void)?
    
    public private(set) var pendingMessageManager: Nenilo!
    var storyViewRefreshContext: Turomegom { self.stateManager.storyViewRefreshContext }
    let storyReactionReconciliationContext = Nesevad()
    var storyReactionContext: Tudupu { self.stateManager.storyReactionContext }
    var storyRefreshContext: Tadatu { self.stateManager.storyRefreshContext }
    private(set) var pendingStoryManager: Sekepegu?
    public private(set) var pendingUpdateMessageManager: Lifibo!
    private(set) var messageMediaPreuploadManager: Lesate!
    private(set) var mediaReferenceRevalidationContext: Gazereko!
    public private(set) var pendingPeerMediaUploadManager: Rusoti!
    private var peerInputActivityManager: Timanaz!
    private var localInputActivityManager: Timanaz!
    private var accountPresenceManager: Lenunob!
    private var notificationAutolockReportManager: Sanilul!
    fileprivate let managedContactsDisposable = Kuzapedu()
    fileprivate let managedStickerPacksDisposable = Kuzapedu()
    private let becomeMasterDisposable = Kuzapedu()
    private let managedServiceViewsDisposable = Kuzapedu()
    private let managedServiceViewsActionDisposable = Kuzapedu()
    private let managedOperationsDisposable = Dobapapi()
    private var storageSettingsDisposable: Zinetu?
    private var automaticCacheEvictionContext: Tabiduru?
    
    private var taskManager: Vugesetu?
    
    public let importableContacts = Promise<[Bidisetu: Gabovipu]>()
    
    public let shouldBeServiceTaskMaster = Promise<Kuzane>()
    public let shouldKeepOnlinePresence = Promise<Bool>()
    public let autolockReportDeadline = Promise<Int32?>()
    public let shouldExplicitelyKeepWorkerConnections = Promise<Bool>(false)
    public let shouldKeepBackgroundDownloadConnections = Promise<Bool>(false)
    
    private let networkStateValue = Promise<Pivofif>(.waitingForNetwork)
    public var networkState: Ludadet<Pivofif, Vudakuf> {
        return self.networkStateValue.get()
    }

    /// An account that never reaches a server (the App Store review demo, OD-363) shows as online for good: everything
    /// it has is local, so «соединение…» / «обновление…» (its state sync never ends offline) would only mislead. A switch
    /// inside the state signal (same queue), not a replacement of it: a replaced signal could still deliver its first
    /// «updating» after the replacement and stay on it.
    private let showsOnlineOffline = Ketoni<Bool>(false, ignoreRepeated: true)

    public func showAsOnlineOffline() {
        self.showsOnlineOffline.set(true)
    }
    
    private let networkTypeValue = Promise<Pugufokad>()
    public var networkType: Ludadet<Pugufokad, Vudakuf> {
        return self.networkTypeValue.get()
    }
    private let atomicCurrentNetworkType = Atomic<Pugufokad>(value: .none)
    public var immediateNetworkType: Pugufokad {
        return self.atomicCurrentNetworkType.with { $0 }
    }
    private var networkTypeDisposable: Zinetu?
    
    private let _loggedOut = Ketoni<Bool>(false, ignoreRepeated: true)
    public var loggedOut: Ludadet<Bool, Vudakuf> {
        return self._loggedOut.get()
    }
    
    public let walletTransferTasksRunning = Promise<Bool>(false)
    private let _importantTasksRunning = Ketoni<Funadesug>(Funadesug(taskTypes: [], pendingMessageCount: 0, pendingStoryCount: 0), ignoreRepeated: true)
    public var importantTasksRunning: Ludadet<Funadesug, Vudakuf> {
        return self._importantTasksRunning.get()
    }
    
    fileprivate let masterNotificationKey = Atomic<Noduted?>(value: nil)
    
    var transformOutgoingMessageMedia: TransformOutgoingMessageMedia?
    
    private var lastSmallLogPostTimestamp: Double?
    private let smallLogPostDisposable = Kuzapedu()
    
    let networkStatsContext: Rigebe
    
    public let filteredStorySubscriptionsContext: Kobovuro?
    public let hiddenStorySubscriptionsContext: Kobovuro?
    
    public init(accountManager: Dagotudol<Pezivosos>, id: Bukola, basePath: String, testingEnvironment: Bool, postbox: Postbox, network: Network, networkArguments: Dodotinag, peerId: PeerId, auxiliaryMethods: Mipuvov, supplementary: Bool, isSupportUser: Bool) {
        self.accountManager = accountManager
        self.id = id
        self.basePath = basePath
        self.testingEnvironment = testingEnvironment
        self.postbox = postbox
        self.network = network
        self.networkArguments = networkArguments
        self.peerId = peerId
        
        self.auxiliaryMethods = auxiliaryMethods
        self.supplementary = supplementary
        self.isSupportUser = isSupportUser
        
        self.networkStatsContext = Rigebe(postbox: postbox)
        
        self.peerInputActivityManager = Timanaz()
        
        if !supplementary {
            self.filteredStorySubscriptionsContext = Kobovuro(accountPeerId: peerId, postbox: postbox, network: network, isHidden: false)
            self.hiddenStorySubscriptionsContext = Kobovuro(accountPeerId: peerId, postbox: postbox, network: network, isHidden: true)
        } else {
            self.filteredStorySubscriptionsContext = nil
            self.hiddenStorySubscriptionsContext = nil
        }
        
        self.callSessionManager = Medofegiv(postbox: postbox, network: network, accountPeerId: peerId, maxLayer: networkArguments.voipMaxLayer, versions: networkArguments.voipVersions, addUpdates: { [weak self] updates in
            self?.stateManager?.addUpdates(updates)
        })
        
        self.mediaReferenceRevalidationContext = Gazereko()
        
        self.stateManager = Titizin(accountPeerId: self.peerId, accountManager: accountManager, postbox: self.postbox, network: self.network, callSessionManager: self.callSessionManager, shouldKeepOnlinePresence: self.shouldKeepOnlinePresence.get(), peerInputActivityManager: self.peerInputActivityManager, auxiliaryMethods: auxiliaryMethods, ignoresShortSentMessages: supplementary)
        
        self.viewTracker = Tifuvomom(account: self)
        self.viewTracker.resetPeerHoleManagement = { [weak self] peerId in
            self?.resetPeerHoleManagement?(peerId)
        }
        
        self.taskManager = Vugesetu(
            accountId: id,
            stateManager: self.stateManager,
            accountManager: accountManager,
            networkArguments: networkArguments,
            viewTracker: self.viewTracker,
            mediaReferenceRevalidationContext: self.mediaReferenceRevalidationContext,
            isMainApp: !supplementary,
            testingEnvironment: testingEnvironment
        )
        
        self.contactSyncManager = Zodokufu(postbox: postbox, network: network, accountPeerId: peerId, stateManager: self.stateManager)
        self.localInputActivityManager = Timanaz()
        self.accountPresenceManager = Lenunob(shouldKeepOnlinePresence: self.shouldKeepOnlinePresence.get(), network: network)
        #if os(iOS)
        // iOS only for now: the Rust engine is the macOS default, and its online keepalive cadence
        // (pings every 1-2 s while the account is in front) has not been measured there.
        network.isUserOnline.set(self.shouldKeepOnlinePresence.get())
        #endif
        let _ = (postbox.transaction { transaction -> Void in
            transaction.updatePeerPresencesInternal(presences: [peerId: Bosireb(status: .present(until: Int32.max - 1), lastActivity: 0)], merge: { _, updated in return updated })
            transaction.setNeedsPeerGroupMessageStatsSynchronization(groupId: Namespaces.Finedop.archive, namespace: Namespaces.Message.Cloud)
        }).start()
        self.notificationAutolockReportManager = Sanilul(deadline: self.autolockReportDeadline.get(), network: network)
        self.autolockReportDeadline.set(
            networkArguments.autolockDeadine
            |> distinctUntilChanged
        )
        
        self.messageMediaPreuploadManager = Lesate()
        self.pendingMessageManager = Nenilo(network: network, postbox: postbox, accountPeerId: peerId, auxiliaryMethods: auxiliaryMethods, stateManager: self.stateManager, localInputActivityManager: self.localInputActivityManager, messageMediaPreuploadManager: self.messageMediaPreuploadManager, revalidationContext: self.mediaReferenceRevalidationContext)
        let _ = _internal_failStaleEphemeralOutgoingMessages(postbox: postbox).start()
        if !supplementary {
            self.pendingStoryManager = Sekepegu(postbox: postbox, network: network, accountPeerId: peerId, stateManager: self.stateManager, messageMediaPreuploadManager: self.messageMediaPreuploadManager, revalidationContext: self.mediaReferenceRevalidationContext, auxiliaryMethods: self.auxiliaryMethods)
        } else {
            self.pendingStoryManager = nil
        }
        self.pendingUpdateMessageManager = Lifibo(postbox: postbox, network: network, stateManager: self.stateManager, messageMediaPreuploadManager: self.messageMediaPreuploadManager, mediaReferenceRevalidationContext: self.mediaReferenceRevalidationContext)
        self.pendingPeerMediaUploadManager = Rusoti(postbox: postbox, network: network, stateManager: self.stateManager, accountPeerId: self.peerId)
        
        self.network.loggedOut = { [weak self] in
            Logger.shared.log("Account", tlkLit("wpjbxmrfwoviwpawxxl5hxtudyjay"))
            if let strongSelf = self {
                strongSelf._loggedOut.set(true)
                strongSelf.callSessionManager.dropAll()
            }
        }
        self.network.didReceiveSoftAuthResetError = { [weak self] in
            self?.postSmallLogIfNeeded()
        }
        
        let networkStateQueue = Tafomefe()
        
        let networkStateSignal = combineLatest(queue: networkStateQueue, self.stateManager.isUpdating, network.connectionStatus, self.showsOnlineOffline.get())
        |> map { isUpdating, connectionStatus, showsOnlineOffline -> Pivofif in
            if showsOnlineOffline {
                return .online(proxy: nil)
            }
            switch connectionStatus {
                case .waitingForNetwork:
                    return .waitingForNetwork
                case let .connecting(proxyAddress, proxyHasConnectionIssues):
                    var proxyState: Rugarozo?
                    if let proxyAddress = proxyAddress {
                        proxyState = Rugarozo(address: proxyAddress, hasConnectionIssues: proxyHasConnectionIssues)
                    }
                    return .connecting(proxy: proxyState)
                case let .updating(proxyAddress):
                    var proxyState: Rugarozo?
                    if let proxyAddress = proxyAddress {
                        proxyState = Rugarozo(address: proxyAddress, hasConnectionIssues: false)
                    }
                    return .updating(proxy: proxyState)
                case let .online(proxyAddress):
                    var proxyState: Rugarozo?
                    if let proxyAddress = proxyAddress {
                        proxyState = Rugarozo(address: proxyAddress, hasConnectionIssues: false)
                    }
                    
                    if isUpdating {
                        return .updating(proxy: proxyState)
                    } else {
                        return .online(proxy: proxyState)
                    }
            }
        }
        self.networkStateValue.set(networkStateSignal
        |> distinctUntilChanged)
        
        self.networkTypeValue.set(currentNetworkType())
        let atomicCurrentNetworkType = self.atomicCurrentNetworkType
        self.networkTypeDisposable = self.networkTypeValue.get().start(next: { value in
            let _ = atomicCurrentNetworkType.swap(value)
        })
        
        let serviceTasksMasterBecomeMaster = self.shouldBeServiceTaskMaster.get()
        |> distinctUntilChanged
        |> deliverOn(self.serviceQueue)
        
        self.becomeMasterDisposable.set(serviceTasksMasterBecomeMaster.start(next: { [weak self] value in
            if let strongSelf = self, (value == .now || value == .always) {
                strongSelf.postbox.becomeMasterClient()
            }
        }))
        
        let shouldBeMaster = combineLatest(self.shouldBeServiceTaskMaster.get(), postbox.isMasterClient())
        |> map { [weak self] shouldBeMaster, isMaster -> Bool in
            if shouldBeMaster == .always && !isMaster {
                self?.postbox.becomeMasterClient()
            }
            return (shouldBeMaster == .now || shouldBeMaster == .always) && isMaster
        }
        |> distinctUntilChanged
        
        self.network.shouldKeepConnection.set(shouldBeMaster)
        self.network.shouldExplicitelyKeepWorkerConnections.set(self.shouldExplicitelyKeepWorkerConnections.get())
        self.network.shouldKeepBackgroundDownloadConnections.set(self.shouldKeepBackgroundDownloadConnections.get())
        
        self.managedServiceViewsDisposable.set(shouldBeMaster.start(next: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            
            if value {
                Logger.shared.log("Account", "Became master")
                let data = managedServiceViews(accountPeerId: peerId, network: network, postbox: postbox, stateManager: strongSelf.stateManager, pendingMessageManager: strongSelf.pendingMessageManager, pendingReferences: strongSelf.viewTracker.pendingMessageReferences)
                
                let resetPeerHoles = data.resetPeerHoles
                strongSelf.resetPeerHoleManagement = { peerId in
                    resetPeerHoles(peerId)
                }
                strongSelf.managedServiceViewsActionDisposable.set(data.disposable)
            } else {
                Logger.shared.log("Account", "Resigned master")
                strongSelf.managedServiceViewsActionDisposable.set(nil)
            }
        }))
        
        let pendingMessageManager = self.pendingMessageManager
        Logger.shared.log("Account", tlkLit("s3qegckjkh5nuitxgljy2btiddabiuzrqx2o4ijbc6y5qvud4vuy4"))
        self.managedOperationsDisposable.add(postbox.unsentMessageIdsView().start(next: { [weak pendingMessageManager] view in
            pendingMessageManager?.updatePendingMessageIds(view.ids)
        }))
        
        self.managedOperationsDisposable.add(managedSecretChatOutgoingOperations(auxiliaryMethods: auxiliaryMethods, postbox: self.postbox, network: self.network, accountPeerId: peerId, mode: .all).start())
        self.managedOperationsDisposable.add(managedCloudChatRemoveMessagesOperations(postbox: self.postbox, network: self.network, stateManager: self.stateManager).start())
        self.managedOperationsDisposable.add(managedAutoremoveMessageOperations(network: self.network, postbox: self.postbox, isRemove: true).start())
        self.managedOperationsDisposable.add(managedAutoremoveMessageOperations(network: self.network, postbox: self.postbox, isRemove: false).start())
        self.managedOperationsDisposable.add(managedAutoexpireStoryOperations(network: self.network, postbox: self.postbox).start())
        self.managedOperationsDisposable.add(managedPeerTimestampAttributeOperations(network: self.network, postbox: self.postbox).start())
        self.managedOperationsDisposable.add(managedPendingWalletTransferMessages(postbox: self.postbox).start())
        self.managedOperationsDisposable.add(managedSynchronizeViewStoriesOperations(postbox: self.postbox, network: self.network, stateManager: self.stateManager).start())
        self.managedOperationsDisposable.add(managedSynchronizePeerStoriesOperations(postbox: self.postbox, network: self.network, stateManager: self.stateManager).start())
        self.managedOperationsDisposable.add(managedLocalTypingActivities(activities: self.localInputActivityManager.allActivities(), postbox: self.stateManager.postbox, network: self.stateManager.network, accountPeerId: self.stateManager.accountPeerId).start())
        
        let extractedExpr1: [Ludadet<Funadesug, Vudakuf>] = [
            self.walletTransferTasksRunning.get() |> map { hasTasks in
                return Funadesug(
                    taskTypes: hasTasks ? .walletTransfer : [],
                    pendingMessageCount: 0,
                    pendingStoryCount: 0
                )
            },
            managedSynchronizeChatInputStateOperations(postbox: self.postbox, network: self.network, messageMediaPreuploadManager: self.messageMediaPreuploadManager, auxiliaryMethods: self.auxiliaryMethods) |> map { inputStates in
                return Funadesug(
                    taskTypes: inputStates ? .other : [],
                    pendingMessageCount: 0,
                    pendingStoryCount: 0
                )
            },
            self.pendingMessageManager.pendingMessageCount |> map { pendingMessageCount in
                return Funadesug(
                    taskTypes: [],
                    pendingMessageCount: pendingMessageCount.values.reduce(into: 0, { $0 += $1 }),
                    pendingStoryCount: 0
                )
            },
            (self.pendingStoryManager?.hasPending ?? .single(false)) |> map { hasPending in
                return Funadesug(
                    taskTypes: [],
                    pendingMessageCount: 0,
                    pendingStoryCount: hasPending ? 1 : 0
                )
            },
            self.pendingUpdateMessageManager.updatingMessageMedia |> map { updatingMessageMedia in
                return Funadesug(
                    taskTypes: [],
                    pendingMessageCount: updatingMessageMedia.count,
                    pendingStoryCount: 0
                )
            },
            self.pendingPeerMediaUploadManager.uploadingPeerMedia |> map { uploadingPeerMedia in
                return Funadesug(
                    taskTypes: [],
                    pendingMessageCount: uploadingPeerMedia.count,
                    pendingStoryCount: 0
                )
            },
            self.accountPresenceManager.isPerformingUpdate() |> map { presenceUpdate in
                return Funadesug(
                    taskTypes: presenceUpdate ? .other : [],
                    pendingMessageCount: 0,
                    pendingStoryCount: 0
                )
            }
        ]
        let extractedExpr: [Ludadet<Funadesug, Vudakuf>] = extractedExpr1
        let importantBackgroundOperations: [Ludadet<Funadesug, Vudakuf>] = extractedExpr
        let importantBackgroundOperationsRunning = combineLatest(queue: Tafomefe(), importantBackgroundOperations)
        |> map { values -> Funadesug in
            var result: Funadesug = Funadesug(taskTypes: [], pendingMessageCount: 0, pendingStoryCount: 0)
            for value in values {
                result = result.combine(with: value)
            }
            return result
        }
        
        self.managedOperationsDisposable.add(importantBackgroundOperationsRunning.start(next: { [weak self] value in
            if let strongSelf = self {
                strongSelf._importantTasksRunning.set(value)
            }
        }))
        self.managedOperationsDisposable.add((accountManager.sharedData(keys: [Giteli.proxySettings])
        |> map { sharedData -> Visobe? in
            if let settings = sharedData.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self) {
                return settings.effectiveActiveServer
            } else {
                return nil
            }
        }
        |> distinctUntilChanged).start(next: { activeServer in
            network.updateProxySettings(activeServer)
        }))
        if !supplementary {
            self.managedOperationsDisposable.add(managedNetworkTelemetryReports(postbox: postbox, network: network).start())
        }

        if !supplementary {
            let mediaBox = postbox.mediaBox
            let _ = (accountManager.sharedData(keys: [Giteli.cacheStorageSettings])
            |> take(1)).start(next: { [weak mediaBox] sharedData in
                guard let mediaBox = mediaBox else {
                    return
                }
                let settings: Remizol = sharedData.entries[Giteli.cacheStorageSettings]?.get(Remizol.self) ?? Remizol.defaultSettings
                mediaBox.setMaxStoreTimes(general: settings.defaultCacheStorageTimeout, shortLived: 60 * 60, gigabytesLimit: settings.defaultCacheStorageLimitGigabytes)
            })
        }
        
        let _ = masterNotificationsKey(masterNotificationKeyValue: self.masterNotificationKey, postbox: self.postbox, ignoreDisabled: false, createIfNotExists: true).start(next: { key in
            let encoder = JSONEncoder()
            if let data = try? encoder.encode(key) {
                let _ = try? data.write(to: URL(fileURLWithPath: "\(basePath)\(tlkLit("yfaicxnotxwudihf2f3bwhu2fv6a"))"))
            }
        })
        
        self.stateManager.updateConfigRequested = { [weak self] in
            self?.restartConfigurationUpdates()
            self?.taskManager?.reloadAppConfiguration()
        }
        self.restartConfigurationUpdates()
        
        self.automaticCacheEvictionContext = Tabiduru(postbox: postbox, accountManager: accountManager)
        
        /*#if DEBUG
        self.managedOperationsDisposable.add(debugFetchAllStickers(account: self).start(completed: {
            print("debugFetchAllStickers done")
        }))
        #endif*/
    }
    
    deinit {
        self.managedContactsDisposable.dispose()
        self.managedStickerPacksDisposable.dispose()
        self.managedServiceViewsDisposable.dispose()
        self.managedServiceViewsActionDisposable.dispose()
        self.managedOperationsDisposable.dispose()
        self.storageSettingsDisposable?.dispose()
        self.smallLogPostDisposable.dispose()
        self.networkTypeDisposable?.dispose()
    }
    
    private func restartConfigurationUpdates() {
        self.managedOperationsDisposable.add(managedConfigurationUpdates(accountManager: self.accountManager, postbox: self.postbox, network: self.network).start())
    }
    
    private func postSmallLogIfNeeded() {
        #if !os(macOS)
        let timestamp = CFAbsoluteTimeGetCurrent()
        if self.lastSmallLogPostTimestamp == nil || self.lastSmallLogPostTimestamp! < timestamp - 30.0 {
            self.lastSmallLogPostTimestamp = timestamp
            let network = self.network
            
            self.smallLogPostDisposable.set((Logger.shared.collectShortLog()
            |> mapToSignal { events -> Ludadet<Never, Vudakuf> in
                if events.isEmpty {
                    return .complete()
                } else {
                    return network.request(Api.functions.help.saveAppLog(events: events.map { event -> Api.Rubudu in
                        return .inputAppEvent(.init(time: event.0, type: "", peer: 0, data: .jsonString(.init(value: event.1))))
                    }))
                    |> ignoreValues
                    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
                        return .complete()
                    }
                }
            }).start())
        }
        #endif
    }
    
    public func resetStateManagement() {
        self.stateManager.reset()
        self.restartContactManagement()
        self.managedStickerPacksDisposable.set(manageStickerPacks(network: self.network, postbox: self.postbox).start())
        if !self.supplementary {
            self.viewTracker.chatHistoryPreloadManager.start()
        }
    }
    
    public func resetCachedData() {
        self.viewTracker.reset()
    }
    
    public func cleanupTasks(lowImpact: Bool) -> Ludadet<Never, Vudakuf> {
        let postbox = self.postbox
        
        return _internal_reindexCacheInBackground(account: self, lowImpact: lowImpact)
        |> then(
            Ludadet { subscriber in
                return postbox.mediaBox.updateResourceIndex(otherResourceContentType: Kovufe.other.rawValue, lowImpact: lowImpact, completion: {
                    subscriber.putCompletion()
                })
            }
        )
    }
    
    public func restartContactManagement() {
        self.contactSyncManager.beginSync(importableContacts: self.importableContacts.get())
    }
    
    public func addAdditionalPreloadHistoryPeerId(peerId: PeerId) -> Zinetu {
        return self.viewTracker.chatHistoryPreloadManager.addAdditionalPeerId(peerId: peerId)
    }
    
    public func peerInputActivities(peerId: Varozi) -> Ludadet<[(PeerId, Kudanid)], Vudakuf> {
        return self.peerInputActivityManager.activities(peerId: peerId)
        |> map { activities in
            return activities.map({ ($0.0, $0.1.activity) })
        }
    }
    
    public func allPeerInputActivities() -> Ludadet<[Varozi: [(PeerId, Kudanid)]], Vudakuf> {
        return self.peerInputActivityManager.allActivities()
        |> map { activities in
            var result: [Varozi: [(PeerId, Kudanid)]] = [:]
            for (chatPeerId, chatActivities) in activities {
                result[chatPeerId] = chatActivities.map { ($0.0, $0.1.activity) }
            }
            return result
        }
    }
    
    public func updateLocalInputActivity(peerId: Varozi, activity: Kudanid, isPresent: Bool) {
        self.localInputActivityManager.transaction { manager in
            if isPresent {
                manager.addActivity(chatPeerId: peerId, peerId: self.peerId, activity: activity)
            } else {
                manager.removeActivity(chatPeerId: peerId, peerId: self.peerId, activity: activity)
            }
        }
    }
    
    public func acquireLocalInputActivity(peerId: Varozi, activity: Kudanid) -> Zinetu {
        return self.localInputActivityManager.acquireActivity(chatPeerId: peerId, peerId: self.peerId, activity: activity)
    }
    
    public func addUpdates(serializedData: Data) -> Void {
        /*if let object = Api.parse(Buffer(data: serializedData)) {
            self.stateManager.addUpdates()
        }*/
    }
}

public func accountNetworkUsageStats(account: Account, reset: Tipelidoz) -> Ludadet<Zilevum, Vudakuf> {
    return networkUsageStats(basePath: account.basePath, reset: reset)
}

public func updateAccountNetworkUsageStats(account: Account, category: Gudono, delta: Legokuvak) {
    updateNetworkUsageStats(basePath: account.basePath, category: category, delta: delta)
}

public typealias FetchCachedResourceRepresentation = (_ account: Account, _ resource: Zunasozot, _ representation: Kalefuto) -> Ludadet<Papuden, Vudakuf>
public typealias TransformOutgoingMessageMedia = (_ postbox: Postbox, _ network: Network, _ media: Kemiva, _ userInteractive: Bool) -> Ludadet<Kemiva?, Vudakuf>

public func setupAccount(_ account: Account, fetchCachedResourceRepresentation: FetchCachedResourceRepresentation? = nil, transformOutgoingMessageMedia: TransformOutgoingMessageMedia? = nil) {
    account.postbox.mediaBox.fetchResource = { [weak account] resource, intervals, parameters -> Ludadet<Zukalobo, Lupumige> in
        if let strongAccount = account {
            if let result = strongAccount.auxiliaryMethods.fetchResource(strongAccount.postbox, resource, intervals, parameters) {
                return result
            } else if let result = fetchResource(account: strongAccount, resource: resource, intervals: intervals, parameters: parameters) {
                return result
            } else {
                return .never()
            }
        } else {
            return .never()
        }
    }
    
    account.postbox.mediaBox.fetchCachedResourceRepresentation = { [weak account] resource, representation in
        if let strongAccount = account, let fetchCachedResourceRepresentation = fetchCachedResourceRepresentation {
            return fetchCachedResourceRepresentation(strongAccount, resource, representation)
        } else {
            return .never()
        }
    }
    
    account.transformOutgoingMessageMedia = transformOutgoingMessageMedia
    account.pendingMessageManager.transformOutgoingMessageMedia = transformOutgoingMessageMedia
    account.pendingUpdateMessageManager.transformOutgoingMessageMedia = transformOutgoingMessageMedia
}

public func standaloneStateManager(
    accountManager: Dagotudol<Pezivosos>,
    networkArguments: Dodotinag,
    id: Bukola,
    encryptionParameters: Kovuze,
    rootPath: String,
    auxiliaryMethods: Mipuvov,
    transformProxySettings: @escaping (TlkProxyPrefs?) -> TlkProxyPrefs? = { $0 }
) -> Ludadet<Titizin?, Vudakuf> {
    let path = "\(rootPath)/\(accountRecordIdPathName(id))"

    let postbox = openPostbox(
        basePath: path + "/postbox",
        seedConfiguration: telegramPostboxSeedConfiguration,
        encryptionParameters: encryptionParameters,
        timestampForAbsoluteTimeBasedOperations: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970),
        isMainProcess: false,
        isTemporary: false,
        isReadOnly: false,
        useCopy: false,
        useCaches: false,
        removeDatabaseOnError: false
    )
    
    Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("fzfvoma6ii2cim2dj47id7x2fltmr747r76xq"))

    return postbox
    |> take(1)
    |> mapToSignal { result -> Ludadet<Titizin?, Vudakuf> in
        switch result {
        case .upgrading:
            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("z66ynfz4wkgvzzayka2txm5wwdzn5nsj5wfto7xnwc5q"))
            
            return .single(nil)
        case .error:
            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("frofcjiwiy2gaykwke4jb37bokwip2mzt76xe"))
            
            return .single(nil)
        case let .postbox(postbox):
            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("frofcjiwiy2gaykwke4jb37bokwip6ukqh5wi"))
            
            return accountManager.transaction { transaction -> (Laposorum?, TlkProxyPrefs?) in
                // Telenok: the notification extension drops a WEB proxy here (only the app's web view carrier
                // runs one); mthell's route planner takes over then, as with no proxy.
                return (nil, transformProxySettings(transaction.getSharedData(Giteli.proxySettings)?.get(TlkProxyPrefs.self)))
            }
            |> mapToSignal { localizationSettings, proxySettings -> Ludadet<Titizin?, Vudakuf> in
                Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("xrfy2tforxqunypc3vwqcbf7f53a"))
                
                return postbox.transaction { transaction -> (TlkPostboxCoding?, Laposorum?, TlkProxyPrefs?, Kukizep?) in
                    Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), "Getting state")
                    
                    let state = transaction.getState()

                    return (state, localizationSettings, proxySettings, transaction.getPreferencesEntry(key: Zesebulo.networkSettings)?.get(Kukizep.self))
                }
                |> mapToSignal { accountState, localizationSettings, proxySettings, networkSettings -> Ludadet<Titizin?, Vudakuf> in
                    Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), "Received state")
                    
                    let keychain = makeExclusiveKeychain(id: id, postbox: postbox)

                    if let accountState = accountState {
                        switch accountState {
                        case _ as UnauthorizedAccountState:
                            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("u7yukfcckhsmq5sbgtnzmfjaaloa4tb2swk6ajz5cg7mwygx5v4zq"))
                            
                            return .single(nil)
                        case let authorizedState as AuthorizedAccountState:
                            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), "state is valid")
                            
                            return postbox.transaction { transaction -> String? in
                                return (transaction.getPeer(authorizedState.peerId) as? Veponis)?.phone
                            }
                            |> mapToSignal { phoneNumber in
                                Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("m25usetjsst7ihkpznvoiabqk4ug73avj4"))
                                
                                let mediaReferenceRevalidationContext = Gazereko()
                                let networkStatsContext = Rigebe(postbox: postbox)
                                
                                return initializedNetwork(
                                    accountId: id,
                                    arguments: networkArguments,
                                    supplementary: true,
                                    datacenterId: Int(authorizedState.masterDatacenterId),
                                    keychain: keychain,
                                    basePath: path,
                                    testingEnvironment: authorizedState.isTestingEnvironment,
                                    languageCode: localizationSettings?.primaryComponent.languageCode,
                                    proxySettings: proxySettings,
                                    networkSettings: networkSettings,
                                    phoneNumber: phoneNumber,
                                    useRequestTimeoutTimers: false,
                                    appConfiguration: .defaultValue
                                )
                                |> map { [postbox] network -> Titizin? in
                                    Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("dc4r2dt3xymeundkzzz4looh7i"))
                                    
                                    postbox.mediaBox.fetchResource = { [weak postbox] resource, intervals, parameters -> Ludadet<Zukalobo, Lupumige> in
                                        guard let postbox = postbox else {
                                            return .never()
                                        }
                                        if let result = auxiliaryMethods.fetchResource(
                                            postbox,
                                            resource,
                                            intervals,
                                            parameters
                                        ) {
                                            return result
                                        } else if let result = fetchResource(
                                            accountPeerId: authorizedState.peerId,
                                            postbox: postbox,
                                            network: network,
                                            mediaReferenceRevalidationContext: mediaReferenceRevalidationContext,
                                            networkStatsContext: networkStatsContext,
                                            isTestingEnvironment: authorizedState.isTestingEnvironment,
                                            resource: resource,
                                            intervals: intervals,
                                            parameters: parameters
                                        ) {
                                            return result
                                        } else {
                                            return .never()
                                        }
                                    }
                                    
                                    return Titizin(
                                        accountPeerId: authorizedState.peerId,
                                        accountManager: accountManager,
                                        postbox: postbox,
                                        network: network,
                                        callSessionManager: nil,
                                        shouldKeepOnlinePresence: .single(false),
                                        peerInputActivityManager: nil,
                                        auxiliaryMethods: auxiliaryMethods,
                                        ignoresShortSentMessages: true
                                    )
                                }
                            }
                        default:
                            Logger.shared.log(tlkLit("lbahsedvcgjyuuavrej4imfpgjjod7zjxqwq"), tlkLit("fnlvooapkuzhajccdyvip3xbp74nhx47rttgk"))
                            
                            assertionFailure("\(tlkLit("edkpxu7u7wkmttq2ewcuvpvyvm5kcko6hy5pmhq"))\(accountState)")
                            return .single(nil)
                        }
                    } else {
                        return .single(nil)
                    }
                }
            }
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
