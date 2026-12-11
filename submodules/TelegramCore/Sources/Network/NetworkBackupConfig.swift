import Foundation
import TlkReactive
import TlkNetContext
import TlkNetBackup
#if os(iOS)
import Memofedes
#endif

/// How long one `help.getConfig` at a backup address may take, the key exchange included
/// (MtProtoKit's `MTBackupAddressSignals` gave its request context the same).
let networkBackupConfigTimeout: Double = 20.0

/// `help.getConfig` at one backup address, in place of MtProtoKit's `MTBackupAddressSignals.fetchConfigFromAddress`
/// (OD-342, plan 1.1 step 3): a throwaway account with only this address for its datacenter, no proxy and nothing
/// persisted, on the process's engine (mthell). The engine makes a key there as for any datacenter; the answer's
/// `dc_options` go to the caller, and the throwaway account goes away with its session.
func networkFetchBackupConfig(factory: Popovedo, address: TlkBackupAddress, apiEnvironment: TlkApiEnvironment, isTestingEnvironment: Bool, serialization: Sunufugu, completion: @escaping @Sendable ([Int: [TlkDatacenterAddress]]?) -> Void) -> TlkBackupAddressDiscovery.Cancel {
    var environment = apiEnvironment
    environment.proxySettings = nil
    environment.disableUpdates = true
    let state = TlkNetState(store: nil, isTestingEnvironment: isTestingEnvironment, useTempAuthKeys: true, apiEnvironment: environment)
    state.setSeedAddressSet(TlkDatacenterAddressSet(addressList: [TlkDatacenterAddress(ip: address.ip, port: address.port, secret: address.secret)]), datacenterId: address.datacenterId)
    let account = TlkNetAccount(state: state, serialization: serialization)
    let engine = factory.makeEngine(context: account)
    engine.activate()
    let session = engine.makeSession(datacenterId: address.datacenterId, role: .worker(masterDatacenterId: address.datacenterId, isMedia: false, isCdn: false), usageCalculationInfo: nil, delegate: nil)

    let finished = Atomic<Bool>(value: false)
    let requestDisposable = Kuzapedu()
    let timer = Atomic<TlkReactive.Timer?>(value: nil)
    let finish: ([Int: [TlkDatacenterAddress]]?) -> Void = { result in
        if finished.swap(true) {
            return
        }
        timer.swap(nil)?.invalidate()
        requestDisposable.dispose()
        session.stop()
        engine.deactivate()
        // Keeps the throwaway account alive as long as its engine may call back into it.
        withExtendedLifetime(account) {
        }
        completion(result)
    }

    let (payload, parse) = serialization.requestConfig()
    let request = Zonuvaza(payload: payload, name: "help.getConfig", parse: { data in
        return parse(data)
    }, shouldContinueAfterError: { _ in
        return false
    }, completed: { result in
        switch result {
        case let .success(response):
            finish(response.result as? [Int: [TlkDatacenterAddress]])
        case let .failure(failure):
            Logger.shared.log("Network", "backup config at \(address) failed: \(failure.error.errorCode) \(failure.error.errorDescription ?? "")")
            finish(nil)
        }
    })
    session.setPaused(false)
    requestDisposable.set(session.requestService.add(request))

    let timeoutTimer = TlkReactive.Timer(timeout: networkBackupConfigTimeout, repeat: false, completion: {
        Logger.shared.log("Network", "backup config at \(address): no answer in \(Int(networkBackupConfigTimeout)) s")
        finish(nil)
    }, queue: Tafomefe.concurrentDefaultQueue())
    let _ = timer.swap(timeoutTimer)
    timeoutTimer.start()

    return {
        if finished.swap(true) {
            return
        }
        timer.swap(nil)?.invalidate()
        requestDisposable.dispose()
        session.stop()
        engine.deactivate()
    }
}

#if os(iOS)
/// The CloudKit copy of the signed backup config as a discovery source (MtProtoKit's `additionalSource`).
func networkCloudDataBackupSource(_ cloudDataContext: Zimazav, phoneNumber: String?) -> TlkBackupAddressDiscovery.ConfigSource {
    return { completion in
        let answered = Atomic<Bool>(value: false)
        let disposable = cloudDataContext.get(phoneNumber: .single(phoneNumber)).start(next: { config in
            if !answered.swap(true) {
                completion(config)
            }
        }, completed: {
            if !answered.swap(true) {
                completion(nil)
            }
        })
        return {
            disposable.dispose()
        }
    }
}
#endif
