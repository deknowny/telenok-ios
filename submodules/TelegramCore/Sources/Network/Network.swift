import Foundation
import TlkWebRelay
import TlkVault
internal import Palinunob
import TlkReactive

#if os(iOS)
    import Memofedes
#endif

import TlkWireCrypto
import TlkNetworkUsage
import TlkNetContext
import TlkNetBackup

public enum Vototu: Equatable {
    case waitingForNetwork
    case connecting(proxyAddress: String?, proxyHasConnectionIssues: Bool)
    case updating(proxyAddress: String?)
    case online(proxyAddress: String?)
}

/// An `NSKeyedArchiver` archive of any class (LegacyComponents' video adjustments); nil when it does not decode.
public func legacy_unarchiveDeprecated(data: Data) -> Any? {
    guard let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else {
        return nil
    }
    unarchiver.requiresSecureCoding = false
    defer {
        unarchiver.finishDecoding()
    }
    return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey)
}

final class Gifipimiz: CustomStringConvertible {
    private let desc: FunctionDescription
    
    init(_ desc: FunctionDescription) {
        self.desc = desc
    }
    
    var description: String {
        return apiFunctionDescription(of: self.desc)
    }
    
    var name: String {
        return self.desc.name
    }
}

final class Sesavu: CustomStringConvertible {
    private let desc: FunctionDescription
    
    init(_ desc: FunctionDescription) {
        self.desc = desc
    }
    
    var description: String {
        return apiShortFunctionDescription(of: self.desc)
    }
    
    var name: String {
        return self.desc.name
    }
}

public class Rimubo: NSObject {
    let metadata: CustomStringConvertible
    let tag: Vamevo?
    
    init(metadata: CustomStringConvertible, tag: Vamevo?) {
        self.metadata = metadata
        self.tag = tag
    }
    
    override public var description: String {
        return self.metadata.description
    }
}

public class Negegi: NSObject {
    let shortMetadata: CustomStringConvertible
    
    init(shortMetadata: CustomStringConvertible) {
        self.shortMetadata = shortMetadata
    }
    
    override public var description: String {
        return self.shortMetadata.description
    }
    
    /// The API method name alone, without parameters, or nil when the request is not an API function.
    var functionName: String? {
        if let value = self.shortMetadata as? Sesavu {
            return value.name
        } else if let value = self.shortMetadata as? Gifipimiz {
            return value.name
        } else {
            return nil
        }
    }
}

public protocol Vamevo {
    func shouldDependOn(other: Vamevo) -> Bool
}

private var registeredLoggingFunctions: Void = {
    registerLoggingFunctions()
}()

private enum Dekumopi: Int32 {
    case cellular = 0
    case wifi = 1
}

private enum Vurevokir: Int32 {
    case incoming = 0
    case outgoing = 1
}

private struct Pepofavov {
    let connection: Dekumopi
    let direction: Vurevokir
    let category: Gudono
    
    var key: Int32 {
        switch category {
            case .generic:
                return 0 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .image:
                return 1 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .video:
                return 2 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .audio:
                return 3 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .file:
                return 4 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .call:
                return 5 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .stickers:
                return 6 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
            case .voiceMessages:
                return 7 * 4 + self.connection.rawValue * 2 + self.direction.rawValue * 1
        }
    }
}

private enum Borulam: Int32 {
    case wifi = 80 //20 * 4 + 0
    case cellular = 81 //20 * 4 + 2
}

private func usageCalculationInfo(basePath: String, category: Gudono?) -> TlkNetworkUsageInfo {
    let categoryValue: Gudono
    if let category = category {
        categoryValue = category
    } else {
        categoryValue = .generic
    }
    return TlkNetworkUsageInfo(filePath: basePath + "/network-stats", incomingCellularKey: Pepofavov(connection: .cellular, direction: .incoming, category: categoryValue).key, outgoingCellularKey: Pepofavov(connection: .cellular, direction: .outgoing, category: categoryValue).key, incomingOtherKey: Pepofavov(connection: .wifi, direction: .incoming, category: categoryValue).key, outgoingOtherKey: Pepofavov(connection: .wifi, direction: .outgoing, category: categoryValue).key)
}

public struct Zelogev: Equatable {
    public let incoming: Int64
    public let outgoing: Int64
    
    public init(incoming: Int64, outgoing: Int64) {
        self.incoming = incoming
        self.outgoing = outgoing
    }
    
    public static func ==(lhs: Zelogev, rhs: Zelogev) -> Bool {
        return lhs.incoming == rhs.incoming && lhs.outgoing == rhs.outgoing
    }
}

public struct Legokuvak: Equatable {
    public let cellular: Zelogev
    public let wifi: Zelogev
    
    public init(cellular: Zelogev, wifi: Zelogev) {
        self.cellular = cellular
        self.wifi = wifi
    }
    
    public static func ==(lhs: Legokuvak, rhs: Legokuvak) -> Bool {
        return lhs.cellular == rhs.cellular && lhs.wifi == rhs.wifi
    }
}

public struct Zilevum: Equatable {
    public var generic: Legokuvak
    public var image: Legokuvak
    public var video: Legokuvak
    public var audio: Legokuvak
    public var file: Legokuvak
    public var call: Legokuvak
    public var sticker: Legokuvak
    public var voiceMessage: Legokuvak
    
    public var resetWifiTimestamp: Int32
    public var resetCellularTimestamp: Int32
}

public struct Tipelidoz: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let wifi = Tipelidoz(rawValue: 1 << 0)
    public static let cellular = Tipelidoz(rawValue: 1 << 1)
}

private func interfaceForConnection(_ connection: Dekumopi) -> TlkNetworkUsageInterface {
    switch connection {
    case .cellular:
        return .cellular
    case .wifi:
        return .other
    }
}

func updateNetworkUsageStats(basePath: String, category: Gudono, delta: Legokuvak) {
    let info = usageCalculationInfo(basePath: basePath, category: category)
    let manager = TlkNetworkUsageManager(info: info)
    
    manager.addIncomingBytes(Int(clamping: delta.wifi.incoming), interface: interfaceForConnection(.wifi))
    manager.addOutgoingBytes(Int(clamping: delta.wifi.outgoing), interface: interfaceForConnection(.wifi))
    
    manager.addIncomingBytes(Int(clamping: delta.cellular.incoming), interface: interfaceForConnection(.cellular))
    manager.addOutgoingBytes(Int(clamping: delta.cellular.outgoing), interface: interfaceForConnection(.cellular))
}

func networkUsageStats(basePath: String, reset: Tipelidoz) -> Ludadet<Zilevum, Vudakuf> {
    return ((Ludadet<Zilevum, Vudakuf> { subscriber in
        let info = usageCalculationInfo(basePath: basePath, category: nil)
        let manager = TlkNetworkUsageManager(info: info)
        
        let rawKeys: [Pepofavov] = [
            Pepofavov(connection: .cellular, direction: .incoming, category: .generic),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .generic),
            Pepofavov(connection: .wifi, direction: .incoming, category: .generic),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .generic),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .image),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .image),
            Pepofavov(connection: .wifi, direction: .incoming, category: .image),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .image),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .video),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .video),
            Pepofavov(connection: .wifi, direction: .incoming, category: .video),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .video),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .audio),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .audio),
            Pepofavov(connection: .wifi, direction: .incoming, category: .audio),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .audio),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .file),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .file),
            Pepofavov(connection: .wifi, direction: .incoming, category: .file),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .file),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .call),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .call),
            Pepofavov(connection: .wifi, direction: .incoming, category: .call),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .call),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .stickers),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .stickers),
            Pepofavov(connection: .wifi, direction: .incoming, category: .stickers),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .stickers),
            
            Pepofavov(connection: .cellular, direction: .incoming, category: .voiceMessages),
            Pepofavov(connection: .cellular, direction: .outgoing, category: .voiceMessages),
            Pepofavov(connection: .wifi, direction: .incoming, category: .voiceMessages),
            Pepofavov(connection: .wifi, direction: .outgoing, category: .voiceMessages)
        ]
        
        var keys: [Int32] = rawKeys.map { $0.key }
        
        var resetKeys: [Int32] = []
        var resetAddKeys: [Int32: Int64] = [:]
        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        if reset.contains(.wifi) {
            resetKeys += rawKeys.filter({ $0.connection == .wifi }).map({ $0.key })
            resetAddKeys[Borulam.wifi.rawValue] = Int64(timestamp)
        }
        if reset.contains(.cellular) {
            resetKeys += rawKeys.filter({ $0.connection == .cellular }).map({ $0.key })
            resetAddKeys[Borulam.cellular.rawValue] = Int64(timestamp)
        }
        if !resetKeys.isEmpty {
            manager.reset(keys: resetKeys, setKeys: resetAddKeys)
        }
        keys.append(Borulam.cellular.rawValue)
        keys.append(Borulam.wifi.rawValue)
        
        // As before (MtProtoKit's stats signal was started with next only): one value, no completion.
        let statsKeys = keys
        let cancelled = Atomic<Bool>(value: false)
        manager.currentStats(keys: statsKeys, completion: { next in
            if cancelled.with({ $0 }) {
                return
            }
            var dict: [Int32: Int64] = [:]
            for key in statsKeys {
                dict[key] = 0
            }
            for (key, value) in next {
                dict[key] = value
            }
            subscriber.putNext(Zilevum(
                generic: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .generic).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .generic).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .generic).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .generic).key]!)),
                image: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .image).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .image).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .image).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .image).key]!)),
                video: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .video).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .video).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .video).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .video).key]!)),
                audio: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .audio).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .audio).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .audio).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .audio).key]!)),
                file: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .file).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .file).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .file).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .file).key]!)),
                call: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .call).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .call).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .call).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .call).key]!)),
                sticker: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .stickers).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .stickers).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .stickers).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .stickers).key]!)),
                voiceMessage: Legokuvak(
                    cellular: Zelogev(
                        incoming: dict[Pepofavov(connection: .cellular, direction: .incoming, category: .voiceMessages).key]!,
                        outgoing: dict[Pepofavov(connection: .cellular, direction: .outgoing, category: .voiceMessages).key]!),
                    wifi: Zelogev(
                        incoming: dict[Pepofavov(connection: .wifi, direction: .incoming, category: .voiceMessages).key]!,
                        outgoing: dict[Pepofavov(connection: .wifi, direction: .outgoing, category: .voiceMessages).key]!)),
                resetWifiTimestamp: Int32(dict[Borulam.wifi.rawValue]!),
                resetCellularTimestamp: Int32(clamping: dict[Borulam.cellular.rawValue]!)
            ))
        })
        return Zelemefa {
            let _ = cancelled.swap(true)
        }
    }) |> then(Ludadet<Zilevum, Vudakuf>.complete() |> delay(5.0, queue: Tafomefe.concurrentDefaultQueue()))) |> restart
}

public struct Dodotinag {
    public let apiId: Int32
    public let apiHash: String
    public let languagesCategory: String
    public let appVersion: String
    public let voipMaxLayer: Int32
    public let voipVersions: [Lenosude]
    public let appData: Ludadet<Data?, Vudakuf>
    public let externalRequestVerificationStream: Ludadet<[String: String], Vudakuf>
    public let autolockDeadine: Ludadet<Int32?, Vudakuf>
    public let deviceModelName: String?
    public let useBetaFeatures: Bool
    public let isICloudEnabled: Bool
    /// mthell's factory (MTHellEngine.RustNetworkEngineFactory): every process passes it, the app and its
    /// extensions alike (OD-342, plan 1.1 step 1); there is no other engine.
    public let networkEngineFactory: Popovedo
    
    public init(apiId: Int32, apiHash: String, languagesCategory: String, appVersion: String, voipMaxLayer: Int32, voipVersions: [Lenosude], appData: Ludadet<Data?, Vudakuf>, externalRequestVerificationStream: Ludadet<[String: String], Vudakuf>, autolockDeadine: Ludadet<Int32?, Vudakuf>, deviceModelName: String?, useBetaFeatures: Bool, isICloudEnabled: Bool, networkEngineFactory: Popovedo) {
        self.apiId = apiId
        self.apiHash = apiHash
        self.languagesCategory = languagesCategory
        self.appVersion = appVersion
        self.voipMaxLayer = voipMaxLayer
        self.voipVersions = voipVersions
        self.appData = appData
        self.externalRequestVerificationStream = externalRequestVerificationStream
        self.autolockDeadine = autolockDeadine
        self.deviceModelName = deviceModelName
        self.useBetaFeatures = useBetaFeatures
        self.isICloudEnabled = isICloudEnabled
        self.networkEngineFactory = networkEngineFactory
    }
}
#if os(iOS)
private let cloudDataContext = Atomic<Zimazav?>(value: nil)
#endif

/// OD-342: every network runs the engine of the factory its process passes in (mthell), with no
/// switch and no fallback to another engine. The app extensions pass the same factory (plan 1.1 step 1):
/// MtProtoKit's transport carries no network any more.
func resolveNetworkEngine(accountId: Bukola, context: TlkNetAccount, factory: Popovedo) -> Mosoragav {
    let engine = factory.makeEngine(context: context)
    Logger.shared.log("Network", "Account \(accountId.int64): engine \(engine.kind.rawValue)")
    return engine
}

private final class Defere: Nemuma {
    private weak var connectionStatus: Promise<Vototu>?
    weak var network: Network?
    
    init(connectionStatus: Promise<Vototu>) {
        self.connectionStatus = connectionStatus
    }
    
    func networkSessionConnectionStateChanged(_ state: Mukebofad) {
        let connectionStatus = self.connectionStatus
        if state.isConnected {
            if state.isUpdatingConnectionContext || state.isPerformingServiceTasks {
                connectionStatus?.set(.single(.updating(proxyAddress: state.proxyAddress)))
            } else {
                connectionStatus?.set(.single(.online(proxyAddress: state.proxyAddress)))
            }
        } else {
            if !state.isNetworkAvailable {
                connectionStatus?.set(.single(Vototu.waitingForNetwork))
            } else if !state.isConnected {
                connectionStatus?.set(.single(.connecting(proxyAddress: state.proxyAddress, proxyHasConnectionIssues: state.proxyHasConnectionIssues)))
            } else if state.isUpdatingConnectionContext || state.isPerformingServiceTasks {
                connectionStatus?.set(.single(.updating(proxyAddress: state.proxyAddress)))
            } else {
                connectionStatus?.set(.single(.online(proxyAddress: state.proxyAddress)))
            }
        }
    }
    
    func networkSessionAuthorizationRequired() {
        self.network?.mainSessionAuthorizationRequired()
    }
    
    func networkSessionSoftAuthReset() {
        self.network?.didReceiveSoftAuthResetError?()
    }
}

func initializedNetwork(accountId: Bukola, arguments: Dodotinag, supplementary: Bool, datacenterId: Int, keychain: TlkNetStore, basePath: String, testingEnvironment: Bool, languageCode: String?, proxySettings: TlkProxyPrefs?, networkSettings: Kukizep?, phoneNumber: String?, useRequestTimeoutTimers: Bool, appConfiguration: Zesopidiv) -> Ludadet<Network, Vudakuf> {
    // TelegramApi's field accessors are inlined into this module; trap if it was built against a
    // different TelegramApi layout (stale objects from an incremental non-Bazel build).
    tlVerifyClientLayout()
    return Ludadet { subscriber in
        let queue = Tafomefe()
        queue.async {
            let _ = registeredLoggingFunctions
            
            let serialization = Sunufugu()
            
            var apiEnvironment = TlkApiEnvironment(deviceModelName: arguments.deviceModelName)
            
            apiEnvironment.apiId = arguments.apiId
            apiEnvironment.langPack = arguments.languagesCategory
            apiEnvironment.layer = serialization.currentLayer
            apiEnvironment.disableUpdates = supplementary
            apiEnvironment.langPackCode = languageCode ?? "en"
            
            let isAppExtension = Bundle.main.bundlePath.hasSuffix(".appex")
            let initialActiveServer = networkActiveServer(proxySettings?.effectiveActiveServer, isAppExtension: isAppExtension)
            if let initialActiveServer {
                apiEnvironment.proxySettings = initialActiveServer.mtProxySettings
            }
            
            apiEnvironment.networkSettings = TlkNetworkSettings(reducedBackupDiscoveryTimeout: (networkSettings ?? Kukizep.defaultSettings).reducedBackupDiscoveryTimeout)
            apiEnvironment.accessHostOverride = networkSettings?.backupHostOverride
            
            var appDataUpdatedImpl: ((Data?) -> Void)?
            let syncValue = Atomic<Data?>(value: nil)
            let appDataDisposable = (arguments.appData
            |> deliverOn(queue)).start(next: { value in
                let _ = syncValue.swap(value)
                appDataUpdatedImpl?(value)
            })
            if let currentAppData = syncValue.swap(Data()) {
                if let jsonData = Tepokiku(data: currentAppData) {
                    if let value = apiJson(jsonData) {
                        let buffer = Buffer()
                        value.serialize(buffer, true)
                        apiEnvironment.systemCode = buffer.makeData()
                    }
                }
            }
            
            // Keys, addresses and the time difference live in the account's Postbox keychain table under
            // `tlknet:*` (OD-342, plan 1.1 step 3; no migration of MtProtoKit's records, hub 15492).
            // The App Store review account goes to our own server (TelenokReviewServer, OD-363): its datacenters,
            // its RSA key, no backup address discovery. Every other account is Telegram, unchanged.
            let reviewServer = !testingEnvironment && TelenokReviewServer.isOn(accountId: accountId.rawValue, store: keychain)
            let state = TlkNetState(store: keychain, isTestingEnvironment: testingEnvironment, useTempAuthKeys: true, apiEnvironment: apiEnvironment, serverPublicKeysOverride: reviewServer ? TelenokReviewServer.publicKeys : nil)
            let context = TlkNetAccount(state: state, serialization: serialization)
            
            let initialWebProxyConfiguration = initialActiveServer?.webProxyConfiguration
            // The web proxy is one per process (WebProxyTransport.shared): only the app's own accounts drive it. A
            // supplementary network keeps its proxy to itself — the App Store review demo's offline account (a closed
            // loopback SOCKS5 proxy, OD-363) switched the web proxy off for the real account it was opened over, which
            // then stayed «connecting» with no dialogs; a logged-out account's cleanup has the same settings anyway.
            if !supplementary || isAppExtension {
                WebProxyTransport.shared.apply(configuration: isAppExtension ? nil : initialWebProxyConfiguration)
            }
            
            for (id, addressSet) in (reviewServer ? TelenokReviewServer.seedAddressSets() : networkSeedAddressSets(testingEnvironment: testingEnvironment)) {
                state.setSeedAddressSet(addressSet, datacenterId: id)
            }
            
            var backupDiscovery: TlkBackupAddressDiscovery?
            if !supplementary {
                var sources: [TlkBackupAddressDiscovery.ConfigSource] = [
                    TlkBackupAddressDiscovery.dnsSource(isTestingEnvironment: testingEnvironment, accessHostOverride: apiEnvironment.accessHostOverride, phoneNumber: phoneNumber)
                ]
                #if os(iOS)
                if arguments.isICloudEnabled {
                    var cloudDataContextValue: Zimazav?
                    if let value = cloudDataContext.with({ $0 }) {
                        cloudDataContextValue = value
                    } else {
                        cloudDataContextValue = makeCloudDataContext()
                        let _ = cloudDataContext.swap(cloudDataContextValue)
                    }
                    if let cloudDataContext = cloudDataContextValue {
                        sources.append(networkCloudDataBackupSource(cloudDataContext, phoneNumber: phoneNumber))
                    }
                }
                #endif
                let factory = arguments.networkEngineFactory
                if !reviewServer {
                    backupDiscovery = TlkBackupAddressDiscovery(state: state, sources: sources, fetchConfig: { address, completion in
                        return networkFetchBackupConfig(factory: factory, address: address, apiEnvironment: state.apiEnvironment, isTestingEnvironment: testingEnvironment, serialization: serialization, completion: completion)
                    })
                }
                
                let externalRequestVerificationStream = arguments.externalRequestVerificationStream
                context.setVerification({ verification, completion in
                    let signal: Ludadet<String?, Vudakuf>
                    switch verification {
                    case let .apns(nonce):
                        signal = externalRequestVerificationStream
                        |> map { dict -> String? in
                            return dict[nonce]
                        }
                        |> filter { $0 != nil }
                        |> take(1)
                        |> timeout(15.0, queue: .mainQueue(), alternate: .single(tlkLit("v57ka6uyvpixdcoo5ridqke6dviq")))
                    }
                    let disposable = signal.start(next: { value in
                        completion(value)
                    })
                    return {
                        disposable.dispose()
                    }
                })
            }
            
            let baseEngine = resolveNetworkEngine(accountId: accountId, context: context, factory: arguments.networkEngineFactory)
            baseEngine.activate()
            let telemetryDirectory = basePath + tlkLit("6lmqvmj5v2z4a7inx7onhvzraukqc")
            let telemetryConfiguration = Dugibedu.with(appConfiguration: appConfiguration)
            let telemetry: NetworkTelemetry?
            if networkTelemetryShouldRecord(supplementary: supplementary, isAppExtension: isAppExtension, configuration: telemetryConfiguration) {
                telemetry = NetworkTelemetry.shared(directory: telemetryDirectory, layer: serialization.currentLayer, app: arguments.appVersion, system: networkTelemetrySystemVersion(), variant: telemetryConfiguration.variant, stalledAfter: networkTelemetryOverrides.stalledAfter ?? NetworkTelemetry.stalledAfter, watchEvery: networkTelemetryOverrides.watchEvery ?? NetworkTelemetry.watchEvery)
            } else {
                telemetry = nil
                if !supplementary && !isAppExtension {
                    Tafomefe.concurrentBackgroundQueue().async {
                        try? FileManager.default.removeItem(atPath: telemetryDirectory)
                    }
                }
            }
            let engine: Mosoragav = telemetry.flatMap { Rivobena(engine: baseEngine, telemetry: $0) } ?? baseEngine
            
            let connectionStatus = Promise<Vototu>(.waitingForNetwork)
            
            let mainSessionDelegate = Defere(connectionStatus: connectionStatus)
            let mainSession = engine.makeSession(datacenterId: datacenterId, role: .main, usageCalculationInfo: usageCalculationInfo(basePath: basePath, category: nil), delegate: mainSessionDelegate)
            
            var useExperimentalFeatures = networkSettings?.useExperimentalDownload ?? true
            if let data = appConfiguration.data, let _ = data[tlkLit("xxvfop2mddq5ojldgphiacixbhdrivz5twy5yib5co7ngxgc5b546")] {
                useExperimentalFeatures = false
            }
            
            let network = Network(queue: queue, datacenterId: datacenterId, context: context, engine: engine, mainSession: mainSession, mainSessionDelegate: mainSessionDelegate, telemetry: telemetry, _connectionStatus: connectionStatus, basePath: basePath, appDataDisposable: appDataDisposable, useRequestTimeoutTimers: useRequestTimeoutTimers, useBetaFeatures: arguments.useBetaFeatures, useExperimentalFeatures: useExperimentalFeatures, backupDiscovery: backupDiscovery, isAppExtension: isAppExtension, initialWebProxyActive: initialActiveServer?.isWebProxy == true, drivesProcessWebProxy: !supplementary || isAppExtension)
            
            if let data = appConfiguration.data, let notifyInterval = data[tlkLit("l5f54l66gfvaseln44mcmgqzh6jujt6qha7a6ze4vmmakjypwgwfzfjjva")] as? Double {
                network.updateNetworkSpeedLimitedEventNotifyInterval(value: notifyInterval)
            }
            
            appDataUpdatedImpl = { [weak network] data in
                guard let data = data else {
                    return
                }
                guard let jsonData = Tepokiku(data: data) else {
                    return
                }
                guard let value = apiJson(jsonData) else {
                    return
                }
                let buffer = Buffer()
                value.serialize(buffer, true)
                let systemCode = buffer.makeData()
                
                network?.context.state.updateApiEnvironment { environment in
                    if environment.systemCode == systemCode {
                        return nil
                    }
                    var updated = environment
                    updated.systemCode = systemCode
                    return updated
                }
            }
            subscriber.putNext(network)
            subscriber.putCompletion()
        }
        
        return EmptyDisposable
    }
}

/// The addresses built in for each datacenter, used until `help.getConfig` or a backup config brings others.
func networkSeedAddressSets(testingEnvironment: Bool) -> [Int: TlkDatacenterAddressSet] {
    let seedAddressList: [Int: [String]]
    if testingEnvironment {
        seedAddressList = [
            1: ["149.154.175.10"],
            2: ["149.154.167.40"],
            3: ["149.154.175.117"]
        ]
    } else {
        seedAddressList = [
            1: ["149.154.175.50", tlkLit("e3xburr2qdykqb2zse3o4x3wbfwthncklq")],
            2: ["149.154.167.50", "95.161.76.100", tlkLit("nwf66oen4siqhfooyopio2jd3cgt23cy")],
            3: ["149.154.175.100", tlkLit("e3xburr2qdykqb2zse3o4x3wbfwtdncklq")],
            4: ["149.154.167.91", tlkLit("nwf66oen4siqhfooyopio2jd3cft23cy")],
            5: ["149.154.171.5", tlkLit("e3xburr2qdykqb2zse3oyx3wbfwtpncklq")]
        ]
    }
    return seedAddressList.mapValues { ips in
        return TlkDatacenterAddressSet(addressList: ips.map { TlkDatacenterAddress(ip: $0, port: 443) })
    }
}

/// What the network hears from the account's `TlkNetState` and key coordinator (MtProtoKit's
/// `MTContextChangeListener` part that TelegramCore used). Called on `TlkNetState.queue`.
private final class Razodor: TlkNetStateListener, TlkNetAuthListener {
    private let contextProxyIdUpdated: (Runebun?) -> Void
    private let contextLoggedOutUpdated: () -> Void
    private let contextPermanentKeyUnknown: (Int, Int64) -> Void
    private let addressSetRequired: (Int) -> Void
    
    init(contextProxyIdUpdated: @escaping (Runebun?) -> Void, contextLoggedOutUpdated: @escaping () -> Void, contextPermanentKeyUnknown: @escaping (Int, Int64) -> Void, addressSetRequired: @escaping (Int) -> Void) {
        self.contextProxyIdUpdated = contextProxyIdUpdated
        self.contextLoggedOutUpdated = contextLoggedOutUpdated
        self.contextPermanentKeyUnknown = contextPermanentKeyUnknown
        self.addressSetRequired = addressSetRequired
    }
    
    func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
        self.contextProxyIdUpdated(apiEnvironment.proxySettings.flatMap(Runebun.init(settings:)))
    }
    
    func netStateAddressSetRequired(datacenterId: Int) {
        self.addressSetRequired(datacenterId)
    }
    
    /// MTContext's `checkIfLoggedOut:` verdict: the key is still in place; then the account logs out.
    func netPermanentKeyUnknown(datacenterId: Int, authKeyId: Int64) {
        self.contextPermanentKeyUnknown(datacenterId, authKeyId)
        self.contextLoggedOutUpdated()
    }
    
    func netAuthInfoRequestFailed(datacenterId: Int, selector: TlkAuthKeySelector) {
    }
    
    func netAuthTokenTransferFailed(datacenterId: Int) {
    }
}

struct Runebun: Equatable {
    private let ip: String
    private let port: Int
    private let secret: Data
}

private extension Runebun {
    init?(settings: TlkProxySettings) {
        if let secret = settings.secret, !secret.isEmpty {
            self.init(ip: settings.ip, port: Int(settings.port), secret: secret)
        } else {
            return nil
        }
    }
}

public struct Vokolemev: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let acknowledgement = Vokolemev(rawValue: 1 << 0)
    public static let progress = Vokolemev(rawValue: 1 << 1)
}

public enum Gevufamu<T> {
    case result(T)
    case acknowledged
    case progress(Float, Int32)
}

private final class Vemavile {
    var notifyInterval: Double = 60.0 * 60.0
    var lastNotifyTimestamp: Double = 0.0
    
    func add(event: Ramavakub) -> Bool {
        let timestamp = CFAbsoluteTimeGetCurrent()
        
        if self.lastNotifyTimestamp + self.notifyInterval < timestamp {
            return true
        } else {
            return false
        }
    }
    
    func markNotifyTimestamp() {
        let timestamp = CFAbsoluteTimeGetCurrent()
        self.lastNotifyTimestamp = timestamp
    }
}

public final class Network: NSObject {
    
    private let queue: Tafomefe
    public let datacenterId: Int
    public let context: TlkNetAccount
    private var networkHelper: Razodor?
    private let backupDiscovery: TlkBackupAddressDiscovery?
    private let addressDiscoveryDisposables = Kusabiko<Int>()
    private let addressDiscoveryInFlight = Atomic<Set<Int>>(value: Set())
    private let cdnPublicKeysDisposables = Kusabiko<Int>()
    private let engine: Mosoragav
    let mainSession: Meregob
    let requestService: Tomoli
    let basePath: String
    private let mainSessionDelegate: Defere
    public let telemetry: NetworkTelemetry?
    private let useRequestTimeoutTimers: Bool
    private let isAppExtension: Bool
    /// Whether this network's proxy settings go to the process-wide web proxy (see `initializedNetwork`).
    private let drivesProcessWebProxy: Bool
    private let webProxyLeaseToken = UUID()
    private let webProxyActive: Ketoni<Bool>
    private let webProxyCarrierDemandDisposable = Kuzapedu()
    public let useBetaFeatures: Bool
    public let useExperimentalFeatures: Bool
    
    private let appDataDisposable: Zinetu
    
    private var _multiplexedRequestManager: Pikakuk?
    var multiplexedRequestManager: Pikakuk {
        return self._multiplexedRequestManager!
    }

    // Fed by FetchV2's media part requests.
    let downloadThroughputMeter = Guvamo()

    private let _contextProxyId: Ketoni<Runebun?>
    var contextProxyId: Ludadet<Runebun?, Vudakuf> {
        return self._contextProxyId.get()
    }
    
    private let _connectionStatus: Promise<Vototu>
    public var connectionStatus: Ludadet<Vototu, Vudakuf> {
        return self._connectionStatus.get() |> distinctUntilChanged
    }
    
    public var networkSpeedLimitedEvents: Ludadet<Ramavakub, Vudakuf> {
        return self.networkSpeedLimitedEventPipe.signal()
    }
    private let networkSpeedLimitedEventPipe = Kuzola<Ramavakub>()
    private let networkSpeedLimitedEventState = Atomic<Vemavile>(value: Vemavile())
    
    public func dropConnectionStatus() {
        _connectionStatus.set(.single(.waitingForNetwork))
    }
    
    public let shouldKeepConnection = Promise<Bool>(false)
    private let shouldKeepConnectionDisposable = Kuzapedu()
    
    public let shouldExplicitelyKeepWorkerConnections = Promise<Bool>(false)
    public let shouldKeepBackgroundDownloadConnections = Promise<Bool>(false)

    /// The user is actively using this account: the app is in the foreground and this is the
    /// primary account (`Account.shouldKeepOnlinePresence`). Forwarded to every session through
    /// `Meregob.setOnline`, which engines use to choose keepalive timing.
    public let isUserOnline = Promise<Bool>(false)
    private let isUserOnlineDisposable = Kuzapedu()
    
    public var mockConnectionStatus: Vototu? {
        didSet {
            if let mockConnectionStatus = self.mockConnectionStatus {
                self._connectionStatus.set(.single(mockConnectionStatus))
            }
        }
    }
    
    var loggedOut: (() -> Void)?
    /// The logout check found that the server no longer knows this permanent key of the datacenter (called
    /// on the context queue right before `loggedOut`, with the key still in place). A login replaces the
    /// key instead of logging out.
    var permanentKeyUnknown: ((Int, Int64) -> Void)?
    var didReceiveSoftAuthResetError: (() -> Void)?
    
    override public var description: String {
        return "Network dc\(self.datacenterId)"
    }
    
    public var engineKind: Dikegopaf {
        return self.engine.kind
    }
    
    fileprivate init(queue: Tafomefe, datacenterId: Int, context: TlkNetAccount, engine: Mosoragav, mainSession: Meregob, mainSessionDelegate: Defere, telemetry: NetworkTelemetry?, _connectionStatus: Promise<Vototu>, basePath: String, appDataDisposable: Zinetu, useRequestTimeoutTimers: Bool, useBetaFeatures: Bool, useExperimentalFeatures: Bool, backupDiscovery: TlkBackupAddressDiscovery?, isAppExtension: Bool, initialWebProxyActive: Bool, drivesProcessWebProxy: Bool = true) {
        
        self.queue = queue
        self.datacenterId = datacenterId
        self.context = context
        self._contextProxyId = Ketoni(context.state.apiEnvironment.proxySettings.flatMap(Runebun.init(settings:)), ignoreRepeated: true)
        self.backupDiscovery = backupDiscovery
        self.engine = engine
        self.mainSession = mainSession
        self.requestService = mainSession.requestService
        self.mainSessionDelegate = mainSessionDelegate
        self.telemetry = telemetry
        self._connectionStatus = _connectionStatus
        self.appDataDisposable = appDataDisposable
        self.basePath = basePath
        self.useRequestTimeoutTimers = useRequestTimeoutTimers
        self.isAppExtension = isAppExtension
        self.drivesProcessWebProxy = drivesProcessWebProxy
        self.webProxyActive = Ketoni<Bool>(initialWebProxyActive, ignoreRepeated: true)
        self.useBetaFeatures = useBetaFeatures
        self.useExperimentalFeatures = useExperimentalFeatures
        
        super.init()
        
        mainSessionDelegate.network = self
        
        let _contextProxyId = self._contextProxyId
        let networkHelper = Razodor(contextProxyIdUpdated: { value in
            _contextProxyId.set(value)
        }, contextLoggedOutUpdated: { [weak self] in
            Logger.shared.log("Network", tlkLit("bgzrah3xwaewe63dzrrnngoa4u"))
            self?.loggedOut?()
        }, contextPermanentKeyUnknown: { [weak self] datacenterId, authKeyId in
            self?.permanentKeyUnknown?(datacenterId, authKeyId)
        }, addressSetRequired: { [weak self] datacenterId in
            self?.discoverDatacenterAddress(datacenterId: datacenterId)
        })
        self.networkHelper = networkHelper
        context.state.addListener(networkHelper)
        context.auth.addListener(networkHelper)
        context.setPublicKeysProvider({ [weak self] datacenterId in
            self?.fetchCdnPublicKeys(datacenterId: datacenterId)
        })
        if let backupDiscovery = backupDiscovery {
            context.setTransportObserver(failed: { _ in
                backupDiscovery.transportFailed()
            }, works: { _ in
                backupDiscovery.transportWorks()
            })
        }
        
        let fastDownloads = engine.kind == .rust
        self._multiplexedRequestManager = Pikakuk(cdnMaxRequestsPerWorker: fastDownloads ? 4 : 3, cdnMaxWorkersPerTarget: fastDownloads ? 8 : 4, takeWorker: { [weak self] target, tag, continueInBackground in
            if let strongSelf = self {
                let datacenterId: Int
                let isCdn: Bool
                let isMedia: Bool = true
                switch target {
                case let .main(id):
                    datacenterId = id
                    isCdn = false
                case let .cdn(id):
                    datacenterId = id
                    isCdn = true
                }
                if datacenterId != 0 {
                    return strongSelf.makeWorker(datacenterId: datacenterId, isCdn: isCdn, isMedia: isMedia, tag: tag, continueInBackground: continueInBackground)
                } else {
                    return nil
                }
            }
            return nil
        })
        

        let shouldKeepConnectionSignal = self.shouldKeepConnection.get()
        |> distinctUntilChanged |> deliverOn(queue)
        self.shouldKeepConnectionDisposable.set(shouldKeepConnectionSignal.start(next: { [weak self] value in
            if let strongSelf = self {
                if value {
                    Logger.shared.log("Network", tlkLit("gu64prs2qkdusegidk4dc2za3gtogp27ydwprsqk"))
                    strongSelf.mainSession.setPaused(false)
                } else {
                    Logger.shared.log("Network", tlkLit("exn6xwhbxcm5rxyjnklef7nuwe5lwh6jfmt7yua"))
                    strongSelf.mainSession.setPaused(true)
                }
            }
        }))

        self.isUserOnlineDisposable.set((self.isUserOnline.get() |> distinctUntilChanged |> deliverOn(queue)).start(next: { [weak self] value in
            self?.mainSession.setOnline(value)
        }))

        // The carrier runs exactly while MTProto does. SharedWakeupManager already folds
        // foreground state, audio sessions, background extensions, processing tasks and the
        // explicit-extension grace timer into shouldBeServiceTaskMaster, which reaches us as
        // shouldKeepConnection - so riding it inherits every grace window that machinery
        // implements, without a background mode or a timer of our own.
        let webProxyCarrierDemand = combineLatest(queue: queue, self.webProxyActive.get(), self.shouldKeepConnection.get())
        |> map { active, keepConnection -> Bool in
            return active && keepConnection
        }
        |> distinctUntilChanged
        let leaseToken = self.webProxyLeaseToken
        let leaseIsAppExtension = self.isAppExtension
        self.webProxyCarrierDemandDisposable.set(webProxyCarrierDemand.start(next: { wanted in
            WebProxyTransport.shared.setCarrierDemand(leaseToken, wanted: wanted && !leaseIsAppExtension)
        }))
    }

    /// The user's active proxy changed.
    public func updateProxySettings(_ userActiveServer: Visobe?) {
        let activeServer = networkActiveServer(userActiveServer, isAppExtension: self.isAppExtension)
        let webConfiguration = activeServer?.webProxyConfiguration
        if self.drivesProcessWebProxy {
            WebProxyTransport.shared.apply(configuration: self.isAppExtension ? nil : webConfiguration)
        }
        self.webProxyActive.set(activeServer?.isWebProxy == true)

        let updated = activeServer?.mtProxySettings
        self.context.state.updateApiEnvironment { environment in
            if environment.proxySettings == updated {
                return nil
            }
            self.dropConnectionStatus()
            var result = environment
            result.proxySettings = updated
            return result
        }
    }
    
    deinit {
        self.shouldKeepConnectionDisposable.dispose()
        self.isUserOnlineDisposable.dispose()
        self.webProxyCarrierDemandDisposable.dispose()
        self.addressDiscoveryDisposables.dispose()
        self.cdnPublicKeysDisposables.dispose()
        self.context.setTransportObserver(failed: nil, works: nil)
        self.context.setPublicKeysProvider(nil)
        WebProxyTransport.shared.setCarrierDemand(self.webProxyLeaseToken, wanted: false)
        self.appDataDisposable.dispose()
    }
    
    public var globalTime: TimeInterval {
        return self.context.state.globalTime()
    }

    /// The language pack code `initConnection` names (a localization was applied).
    func updateLangPackCode(_ code: String) {
        self.context.state.updateApiEnvironment { current in
            var updated = current
            updated.langPackCode = code
            return updated
        }
    }

    /// `help.getConfig`'s «blocked mode» and the backup host override changed.
    func updateNetworkSettings(_ settings: Kukizep) {
        self.context.state.updateApiEnvironment { current in
            var updated = current
            updated.networkSettings = TlkNetworkSettings(reducedBackupDiscoveryTimeout: settings.reducedBackupDiscoveryTimeout)
            return updated
        }
    }

    /// The datacenter addresses of `help.getConfig` (`dc_options`), learned in one batch.
    func updateDatacenterAddresses(_ addresses: [Int: [TlkDatacenterAddress]]) {
        let state = self.context.state
        state.perform {
            for (id, list) in addresses {
                state.updateAddressSet(TlkDatacenterAddressSet(addressList: list), datacenterId: id, forceUpdateSchemes: false)
            }
        }
    }

    /// An account starts up: backup address discovery runs at once (MTContext's `beginExplicitBackupAddressDiscovery`).
    func beginExplicitBackupAddressDiscovery() {
        self.backupDiscovery?.beginExplicit()
    }

    /// A datacenter without any address (MTContext's `MTDiscoverDatacenterAddressAction`): its addresses come
    /// from `help.getConfig` on the main session. One request per datacenter at a time.
    private func discoverDatacenterAddress(datacenterId: Int) {
        if datacenterId == self.datacenterId || datacenterId == 0 {
            return
        }
        let inFlight = self.addressDiscoveryInFlight
        var alreadyRunning = false
        let _ = inFlight.modify { current -> Set<Int> in
            if current.contains(datacenterId) {
                alreadyRunning = true
                return current
            }
            var updated = current
            updated.insert(datacenterId)
            return updated
        }
        if alreadyRunning {
            return
        }
        let disposables = self.addressDiscoveryDisposables
        let state = self.context.state
        Logger.shared.log("Network", "dc\(datacenterId) has no address; asking help.getConfig")
        disposables.set((self.request(Api.functions.help.getConfig())
        |> retryRequest
        |> take(1)).start(next: { config in
            switch config {
            case let .config(configData):
                var addresses: [Int: [TlkDatacenterAddress]] = [:]
                for option in configData.dcOptions {
                    switch option {
                    case let .dcOption(dcOptionData):
                        let flags = dcOptionData.flags
                        addresses[Int(dcOptionData.id), default: []].append(TlkDatacenterAddress(ip: dcOptionData.ipAddress, port: UInt16(clamping: dcOptionData.port), preferForMedia: (flags & (1 << 1)) != 0, restrictToTcp: (flags & (1 << 2)) != 0, cdn: (flags & (1 << 3)) != 0, preferForProxy: (flags & (1 << 4)) != 0, secret: dcOptionData.secret?.makeData()))
                    }
                }
                if let list = addresses[datacenterId], !list.isEmpty {
                    state.updateAddressSet(TlkDatacenterAddressSet(addressList: list), datacenterId: datacenterId, forceUpdateSchemes: true)
                }
            }
        }, completed: {
            let _ = inFlight.modify { current -> Set<Int> in
                var updated = current
                updated.remove(datacenterId)
                return updated
            }
        }), forKey: datacenterId)
    }

    /// The RSA keys of a CDN datacenter (`help.getCdnConfig`), for its key exchange.
    private func fetchCdnPublicKeys(datacenterId: Int) {
        let state = self.context.state
        let disposables = self.cdnPublicKeysDisposables
        disposables.set((self.request(Api.functions.help.getCdnConfig())
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Tubebu?, Vudakuf> in
            return .single(nil)
        }).start(next: { result in
            guard let result = result else {
                return
            }
            var keys: [TlkDatacenterPublicKey] = []
            switch result {
            case let .cdnConfig(cdnConfigData):
                for key in cdnConfigData.publicKeys {
                    switch key {
                    case let .cdnPublicKey(cdnPublicKeyData):
                        if Int(cdnPublicKeyData.dcId) == datacenterId {
                            keys.append(TlkDatacenterPublicKey(key: cdnPublicKeyData.publicKey, fingerprint: Int64(bitPattern: rsaPublicKeyFingerprint(cdnPublicKeyData.publicKey))))
                        }
                    }
                }
            }
            if !keys.isEmpty {
                state.updatePublicKeys(keys, datacenterId: datacenterId)
            }
        }), forKey: datacenterId)
    }
    
    public var globalTimeDifference: TimeInterval {
        return self.context.state.globalTimeDifference()
    }
    
    public var currentGlobalTime: Ludadet<Double, Vudakuf> {
        let state = self.context.state
        return Ludadet { subscriber in
            state.perform {
                subscriber.putNext(state.globalTime())
                subscriber.putCompletion()
            }
            return EmptyDisposable
        }
    }
    
    fileprivate func mainSessionAuthorizationRequired() {
        Logger.shared.log("Network", tlkLit("zxiqr3dn7jfu674cfvwrzm4o2ylnll7s4h2jp7pe7qfppjfod5qjoz5tskfpeikn5h4q"))
        self.loggedOut?()
    }
    
    func addUpdateSink(_ sink: Kiviril) {
        self.mainSession.addUpdateSink(sink)
    }
    
    func download(datacenterId: Int, isMedia: Bool, isCdn: Bool = false, tag: Digerop?) -> Ludadet<Mezusepo, Vudakuf> {
        return self.worker(datacenterId: datacenterId, isCdn: isCdn, isMedia: isMedia, tag: tag)
    }
    
    func upload(tag: Digerop?) -> Ludadet<Mezusepo, Vudakuf> {
        return self.worker(datacenterId: self.datacenterId, isCdn: false, isMedia: false, tag: tag)
    }
    
    func background() -> Ludadet<Mezusepo, Vudakuf> {
        return self.worker(datacenterId: self.datacenterId, isCdn: false, isMedia: false, tag: nil)
    }

    /// The proxy list's check of one proxy to the home datacenter, on the network's engine.
    func probeProxy(_ settings: TlkProxySettings) -> Ludadet<Double?, Vudakuf> {
        return self.engine.probeProxy(datacenterId: self.datacenterId, settings: settings)
    }
    
    private func makeWorker(datacenterId: Int, isCdn: Bool, isMedia: Bool, tag: Digerop?, continueInBackground: Bool = false) -> Mezusepo {
        let queue = Tafomefe.mainQueue()
        let shouldKeepWorkerConnection: Ludadet<Bool, Vudakuf> = combineLatest(queue: queue, self.shouldKeepConnection.get(), self.shouldExplicitelyKeepWorkerConnections.get(), self.shouldKeepBackgroundDownloadConnections.get())
        |> map { shouldKeepConnection, shouldExplicitelyKeepWorkerConnections, shouldKeepBackgroundDownloadConnections -> Bool in
            return shouldKeepConnection || shouldExplicitelyKeepWorkerConnections || (continueInBackground && shouldKeepBackgroundDownloadConnections)
        }
        |> distinctUntilChanged
        return Mezusepo(queue: self.queue, engine: self.engine, datacenterId: datacenterId, isMedia: isMedia, isCdn: isCdn, context: self.context, masterDatacenterId: self.datacenterId, usageInfo: usageCalculationInfo(basePath: self.basePath, category: (tag as? Kisopemur)?.statsCategory), shouldKeepConnection: shouldKeepWorkerConnection, isUserOnline: self.isUserOnline.get(), useRequestTimeoutTimers: self.useRequestTimeoutTimers)
    }
    
    private func worker(datacenterId: Int, isCdn: Bool, isMedia: Bool, tag: Digerop?) -> Ludadet<Mezusepo, Vudakuf> {
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                subscriber.putNext(strongSelf.makeWorker(datacenterId: datacenterId, isCdn: isCdn, isMedia: isMedia, tag: tag))
            }
            subscriber.putCompletion()
            
            return Zelemefa {
                
            }
        }
    }
    
    public func getApproximateRemoteTimestamp() -> Int32 {
        return Int32(self.context.state.globalTime())
    }
    
    public func mergeBackupDatacenterAddress(datacenterId: Int32, host: String, port: Int32, secret: Data?) {
        let state = self.context.state
        let id = Int(datacenterId)
        let address = TlkDatacenterAddress(ip: host, port: UInt16(clamping: port), secret: secret)
        state.perform {
            state.addAddress(address, datacenterId: id)
            let currentSchemes = state.transportSchemes(datacenterId: id, media: false, enforceMedia: false, isProxy: false)
            if !currentSchemes.contains(where: { $0.address == address }) {
                state.updateTransportScheme(TlkTransportScheme(address: address, media: false), datacenterId: id, media: false, isProxy: false)
            }
        }
    }
    
    public func getAuthKeyId() -> Ludadet<Int64, Vudakuf> {
        let state = self.context.state
        let datacenterId = self.datacenterId
        return Ludadet { subscriber in
            state.perform {
                subscriber.putNext(state.authInfo(datacenterId: datacenterId, selector: .persistent)?.authKeyId ?? 0)
            }
            return EmptyDisposable
        }
    }
    
    func requestWithAdditionalInfo<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>), info: Vokolemev, tag: Vamevo? = nil, automaticFloodWait: Bool = true, onFloodWaitError: ((String) -> Void)? = nil) -> Ludadet<Gevufamu<T>, TlkRpcError> {
        let requestService = self.requestService
        return Ludadet { [requestService] subscriber in
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: tag),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: automaticFloodWait, onFloodWaitError: onFloodWaitError, failOnServerErrors: false),
                dependsOn: networkRequestDependency(tag: tag),
                acknowledged: {
                    if info.contains(.acknowledgement) {
                        subscriber.putNext(.acknowledged)
                    }
                },
                progress: { progress, packetSize in
                    if info.contains(.progress) {
                        subscriber.putNext(.progress(progress, Int32(clamping: packetSize)))
                    }
                },
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? T {
                            subscriber.putNext(.result(result))
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError(TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")))
                        }
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return requestService.add(request)
        }
    }
    
    func request<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>), tag: Vamevo? = nil, automaticFloodWait: Bool = true, onFloodWaitError: ((String) -> Void)? = nil) -> Ludadet<T, TlkRpcError> {
        let requestService = self.requestService
        return Ludadet { [requestService] subscriber in
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: tag),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: automaticFloodWait, onFloodWaitError: onFloodWaitError, failOnServerErrors: false),
                dependsOn: networkRequestDependency(tag: tag),
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? T {
                            subscriber.putNext(result)
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError(TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")))
                        }
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return requestService.add(request)
        }
    }
    
    func updateNetworkSpeedLimitedEventNotifyInterval(value: Double) {
        let _ = self.networkSpeedLimitedEventState.with { state in
            state.notifyInterval = value
        }
    }
    
    func addNetworkSpeedLimitedEvent(event: Ramavakub) {
        let notify = self.networkSpeedLimitedEventState.with { state in
            return state.add(event: event)
        }
        if notify {
            self.networkSpeedLimitedEventPipe.putNext(event)
        }
    }
    
    public func markNetworkSpeedLimitDisplayed() {
        self.networkSpeedLimitedEventState.with { state in
            return state.markNotifyTimestamp()
        }
    }
}

func networkRequestErrorPolicy(automaticFloodWait: Bool, onFloodWaitError: ((String) -> Void)?, failOnServerErrors: Bool) -> (Gerafabum) -> Bool {
    return { errorContext in
        if let onFloodWaitError, errorContext.floodWaitSeconds > 0, let errorText = errorContext.floodWaitErrorText {
            onFloodWaitError(errorText)
        }
        if errorContext.floodWaitSeconds > 0 && !automaticFloodWait {
            return false
        }
        if errorContext.internalServerErrorCount > 0 && failOnServerErrors {
            return false
        }
        return true
    }
}

private func networkRequestDependency(tag: Vamevo?) -> ((Rimubo) -> Bool)? {
    guard let tag = tag else {
        return nil
    }
    return { metadata in
        if let otherTag = metadata.tag {
            return tag.shouldDependOn(other: otherTag)
        }
        return false
    }
}

public func retryRequest<T>(signal: Ludadet<T, TlkRpcError>) -> Ludadet<T, Vudakuf> {
    return signal
    |> retry(0.2, maxDelay: 5.0, onQueue: Tafomefe.concurrentDefaultQueue())
}

public func retryRequestIfNotFrozen<T>(signal: Ludadet<T, TlkRpcError>) -> Ludadet<T?, Vudakuf> {
    return signal
    |> retry(retryOnError: { error in
        if error.errorDescription == tlkLit("kkggklkfvso526dl5nfm4oszo4fuhqrzpe") {
            return false
        }
        return true
    }, delayIncrement: 0.2, maxDelay: 5.0, maxRetries: nil, onQueue: .concurrentDefaultQueue())
    |> map(Optional.init)
    |> `catch` { _ in
        return .single(nil)
    }
}

#if os(iOS)
func makeCloudDataContext() -> Zimazav? {
    if #available(iOS 10.0, *) {
        return Gonumol()
    } else {
        return nil
    }
}
#endif

extension Network {
    /// A network carried by `engine` alone, for tests that script the server (`Tests/StateSync`).
    ///
    /// The `TlkNetAccount` is real but never connects: an in-memory store (nothing persisted), no seed
    /// or backup addresses, no backup-address discovery, and no MTProto session is ever made on it,
    /// because the main session and every worker come from `engine`. Telemetry is off, so requests reach
    /// `engine` unwrapped. Construction itself touches no file and starts no connection; the only calls
    /// it makes on the main session are `setPaused(true)` and `setOnline(false)`, later, on the network's
    /// queue. Set `Logger.setSharedLogger` first: that pause is logged, and `Logger.shared` asserts
    /// when no logger is set.
    static func makeForTesting(engine: Mosoragav, basePath: String, datacenterId: Int = 2) -> Network {
        let context = TlkNetAccount(state: TlkNetState(store: TlkNetMemoryStore(), isTestingEnvironment: true, useTempAuthKeys: true), serialization: Sunufugu())
        engine.activate()
        let connectionStatus = Promise<Vototu>(.waitingForNetwork)
        let mainSessionDelegate = Defere(connectionStatus: connectionStatus)
        let mainSession = engine.makeSession(datacenterId: datacenterId, role: .main, usageCalculationInfo: nil, delegate: mainSessionDelegate)
        return Network(
            queue: Tafomefe(),
            datacenterId: datacenterId,
            context: context,
            engine: engine,
            mainSession: mainSession,
            mainSessionDelegate: mainSessionDelegate,
            telemetry: nil,
            _connectionStatus: connectionStatus,
            basePath: basePath,
            appDataDisposable: EmptyDisposable,
            useRequestTimeoutTimers: false,
            useBetaFeatures: false,
            useExperimentalFeatures: false,
            backupDiscovery: nil,
            isAppExtension: false,
            initialWebProxyActive: false
        )
    }
}

/// The CDN key fingerprint MtProtoKit's MTRsaFingerprint gave (OD-342, plan 1.1): `TlkRsaPublicKey.fingerprint`;
/// 0 for a key that does not parse.
fileprivate func rsaPublicKeyFingerprint(_ key: String) -> UInt64 {
    return TlkRsaPublicKey(pem: key)?.fingerprint ?? 0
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

// MARK: - App Store review account (OD-363)

/// Starts a new sign-in record that submits `number` by itself once; `reviewServer`: its network goes to our review
/// server (TelenokReviewServer) from the start.
public func telenokReviewServerPrepare(accountId: Bukola, number: String, reviewServer: Bool) {
    if reviewServer {
        TelenokReviewServer.mark(accountId: accountId.rawValue)
    }
    TelenokReviewServer.setPendingNumber(accountId: accountId.rawValue, number: number)
}

/// The number a new sign-in record submits by itself (once), or nil.
public func telenokReviewServerTakePendingNumber(accountId: Bukola) -> String? {
    return TelenokReviewServer.takePendingNumber(accountId: accountId.rawValue)
}

/// Whether the record signs in on our review server.
public func telenokReviewServerIsOn(accountId: Bukola) -> Bool {
    return TelenokReviewServer.isOn(accountId: accountId.rawValue, store: nil)
}

/// Whether a new sign-in record has a number to submit by itself (not taken).
public func telenokReviewServerHasPendingNumber(accountId: Bukola) -> Bool {
    return TelenokReviewServer.hasPendingNumber(accountId: accountId.rawValue)
}
