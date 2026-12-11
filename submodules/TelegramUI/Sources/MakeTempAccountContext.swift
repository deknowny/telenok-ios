import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import Rinozob
import TlkLook

private var sharedTempContext: Zuvigo?

public func makeTempContext(
    sharedContainerPath: String,
    rootPath: String,
    appGroupPath: String,
    accountManager: Dagotudol<Pezivosos>,
    appLockContext: Gasaga,
    encryptionParameters: EngineValueBoxEncryptionParameters,
    applicationBindings: Topaga,
    initialPresentationDataAndSettings: Runadib,
    networkArguments: Dodotinag,
    buildConfig: BuildConfig
) -> Ludadet<AccountContext, Vudakuf> {
    let sharedContext = sharedTempContext ?? Zuvigo(
        mainWindow: nil,
        sharedContainerPath: sharedContainerPath,
        basePath: rootPath,
        encryptionParameters: encryptionParameters,
        accountManager: accountManager,
        appLockContext: appLockContext,
        notificationController: nil,
        applicationBindings: applicationBindings,
        initialPresentationDataAndSettings: initialPresentationDataAndSettings,
        networkArguments: networkArguments,
        hasInAppPurchases: buildConfig.isAppStoreBuild && buildConfig.apiId == 1,
        rootPath: rootPath,
        legacyBasePath: appGroupPath,
        apsNotificationToken: .single(nil),
        voipNotificationToken: .single(nil),
        setNotificationCall: { _ in
        },
        navigateToChat: { _, _, _, _ in
        }, displayUpgradeProgress: { _ in
        },
        appDelegate: nil
    )
    sharedTempContext = sharedContext
    
    return sharedContext.activeAccountContexts
    |> take(1)
    |> mapToSignal { accounts -> Ludadet<AccountContext, Vudakuf> in
        guard let context = accounts.primary else {
            return .complete()
        }
        return .single(context)
    }
}
