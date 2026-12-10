import Foundation
import BackgroundTasks
import AVFAudio
import UIKit
import TlkReactive
import TlkKernel
import Fesego
import TlkAccountHub
import Danavuru
import Zasusemo
import TlkLook

private struct Sobapi {
    let stateSynchronization: Bool
    let importantTasks: Funadesug
    let backgroundLocation: Bool
    let backgroundDownloads: Bool
    let backgroundAudio: Bool
    let activeCalls: Bool
    let watchTasks: Bool
    let userInterfaceInUse: Bool
    
    var isEmpty: Bool {
        if self.stateSynchronization {
            return false
        }
        if !self.importantTasks.isEmpty {
            return false
        }
        if self.backgroundLocation {
            return false
        }
        if self.backgroundDownloads {
            return false
        }
        if self.backgroundAudio {
            return false
        }
        if self.activeCalls {
            return false
        }
        if self.watchTasks {
            return false
        }
        if self.userInterfaceInUse {
            return false
        }
        return true
    }
}

private let backgroundTaskSubmissionDelay: Double = 10.0

private struct Vatitoma: Hashable {
    let accountId: Bukola
    let messageId: Zinulunug.Id
}

private struct Rifapufo: Hashable {
    let accountId: Bukola
    let stableId: Int32
}

public final class Momalu {
    private let beginBackgroundTask: (String, @escaping () -> Void) -> UIBackgroundTaskIdentifier?
    private let endBackgroundTask: (UIBackgroundTaskIdentifier) -> Void
    private let backgroundTimeRemaining: () -> Double
    private let acquireIdleExtension: () -> Zinetu?
    
    private var enableBackgroundTasks: Bool = false
    private let presentationData: () -> Gasutu?
    
    private var inForeground: Bool = false
    private var hasActiveAudioSession: Bool = false
    private var activeExplicitExtensionTimer: TlkReactive.Timer?
    private var activeExplicitExtensionTask: UIBackgroundTaskIdentifier?
    private var allowBackgroundTimeExtensionDeadline: Double?
    private var allowBackgroundTimeExtensionDeadlineTimer: TlkReactive.Timer?
    private var isInBackgroundExtension: Bool = false
    
    private var accountSettingsDisposable: Zinetu?
    private var inForegroundDisposable: Zinetu?
    private var hasActiveAudioSessionDisposable: Zinetu?
    private var tasksDisposable: Zinetu?
    private var pendingMediaUploadsDisposable: Zinetu?
    private var pendingStoryUploadsDisposable: Zinetu?
    private var currentTask: (UIBackgroundTaskIdentifier, Double, TlkReactive.Timer)?
    private var currentExternalCompletion: (() -> Void, TlkReactive.Timer)?
    private var currentExternalCompletionValidationTimer: TlkReactive.Timer?
    
    private var managedPausedInBackgroundPlayer: Zinetu?
    private var keepIdleDisposable: Zinetu?
    private var silenceAudioRenderer: Gizovako?
    
    private var accountsAndTasks: [(Account, Bool, Sobapi)] = []
    
    private var pendingMediaUploadsByKey: [Vatitoma: Float] = [:]
    private var backgroundProcessingTaskProgressByKey: [Vatitoma: Float] = [:]
    private var nextBackgroundProcessingTaskId: Int = 0
    private var backgroundProcessingTaskId: String?
    private var backgroundProcessingTaskLaunched: Bool = false
    private var backgroundProcessingTaskCancellationRequestedByApp: Bool = false
    private var pendingBackgroundProcessingTaskTimer: TlkReactive.Timer?

    private var pendingStoryUploadsByKey: [Rifapufo: Float] = [:]
    private var pendingStoryUploadStatusesByKey: [Rifapufo: Bedubo] = [:]
    private var backgroundStoryProcessingTaskProgressByKey: [Rifapufo: Float] = [:]
    private var nextBackgroundStoryProcessingTaskId: Int = 0
    private var backgroundStoryProcessingTaskId: String?
    private var backgroundStoryProcessingTaskLaunched: Bool = false
    private var backgroundStoryProcessingTaskCancellationRequestedByApp: Bool = false
    private var pendingBackgroundStoryProcessingTaskTimer: TlkReactive.Timer?

    public init(beginBackgroundTask: @escaping (String, @escaping () -> Void) -> UIBackgroundTaskIdentifier?, endBackgroundTask: @escaping (UIBackgroundTaskIdentifier) -> Void, backgroundTimeRemaining: @escaping () -> Double, acquireIdleExtension: @escaping () -> Zinetu?, activeAccounts: Ludadet<(primary: Account?, accounts: [(Bukola, Account)]), Vudakuf>, liveLocationPolling: Ludadet<Bukola?, Vudakuf>, watchTasks: Ludadet<Bukola?, Vudakuf>, inForeground: Ludadet<Bool, Vudakuf>, hasActiveAudioSession: Ludadet<Bool, Vudakuf>, notificationManager: Gomesar?, mediaManager: Tafozi, callManager: Zonibugek?, accountUserInterfaceInUse: @escaping (Bukola) -> Ludadet<Bool, Vudakuf>, presentationData: @escaping () -> Gasutu?) {
        assert(Tafomefe.mainQueue().isCurrent())
        
        self.beginBackgroundTask = beginBackgroundTask
        self.endBackgroundTask = endBackgroundTask
        self.backgroundTimeRemaining = backgroundTimeRemaining
        self.acquireIdleExtension = acquireIdleExtension
        self.presentationData = presentationData
        
        self.accountSettingsDisposable = (activeAccounts
        |> mapToSignal { activeAccounts -> Ludadet<Bool, Vudakuf> in
            guard let account = activeAccounts.primary else {
                return .single(false)
            }
            return account.postbox.transaction { transaction -> Bool in
                guard let data = currentAppConfiguration(transaction: transaction).data else {
                    return false
                }
                if data[tlkLit("6bcvj42duhmv4qqru2w52t7u6hddvhaxrcuutgy5xojn3rdp")] != nil {
                    return false
                }
                return true
            }
        }
        |> deliverOnMainQueue
        |> distinctUntilChanged).startStrict(next: { [weak self] isEnabled in
            guard let self else {
                return
            }
            self.enableBackgroundTasks = isEnabled
        })
        
        self.inForegroundDisposable = (inForeground
        |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            strongSelf.inForeground = value
            if value {
                strongSelf.activeExplicitExtensionTimer?.invalidate()
                strongSelf.activeExplicitExtensionTimer = nil
                if let activeExplicitExtensionTask = strongSelf.activeExplicitExtensionTask {
                    strongSelf.activeExplicitExtensionTask = nil
                    strongSelf.endBackgroundTask(activeExplicitExtensionTask)
                }
                strongSelf.allowBackgroundTimeExtensionDeadlineTimer?.invalidate()
                strongSelf.allowBackgroundTimeExtensionDeadlineTimer = nil
                strongSelf.pendingBackgroundProcessingTaskTimer?.invalidate()
                strongSelf.pendingBackgroundProcessingTaskTimer = nil
                strongSelf.pendingBackgroundStoryProcessingTaskTimer?.invalidate()
                strongSelf.pendingBackgroundStoryProcessingTaskTimer = nil
            }
            strongSelf.updateBackgroundProcessingTaskStateFromPendingMediaUploads()
            strongSelf.updateBackgroundProcessingTaskStateFromPendingStoryUploads()
            strongSelf.checkTasks()
        })
        
        self.hasActiveAudioSessionDisposable = (hasActiveAudioSession
        |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            guard let strongSelf = self else {
                return
            }
            strongSelf.hasActiveAudioSession = value
            strongSelf.checkTasks()
        })
        
        self.managedPausedInBackgroundPlayer = combineLatest(queue: .mainQueue(), mediaManager.activeGlobalMediaPlayerAccountId, inForeground).startStrict(next: { [weak mediaManager] accountAndActive, inForeground in
            guard let mediaManager = mediaManager else {
                return
            }
            if !inForeground, let accountAndActive = accountAndActive, !accountAndActive.1 {
                mediaManager.audioSession.dropAll()
            }
        })
        
        self.tasksDisposable = (activeAccounts
        |> deliverOnMainQueue
        |> mapToSignal { primary, accounts -> Ludadet<[(Account, Bool, Sobapi)], Vudakuf> in
            let signals: [Ludadet<(Account, Bool, Sobapi), Vudakuf>] = accounts.map { _, account in
                let hasActiveMedia = mediaManager.activeGlobalMediaPlayerAccountId
                |> map { idAndStatus -> Bool in
                    if let (id, isPlaying) = idAndStatus {
                        return id == account.id && isPlaying
                    } else {
                        return false
                    }
                }
                |> distinctUntilChanged
                let isPlayingBackgroundAudio = combineLatest(queue: .mainQueue(), hasActiveMedia, hasActiveAudioSession)
                |> map { hasActiveMedia, hasActiveAudioSession -> Bool in
                    return hasActiveMedia && hasActiveAudioSession
                }
                |> distinctUntilChanged
                
                let hasActiveCalls = (callManager?.currentCallSignal ?? .single(nil))
                |> map { call in
                    return call?.context.account.id == account.id
                }
                |> distinctUntilChanged
                
                let hasActiveGroupCalls = (callManager?.currentGroupCallSignal ?? .single(nil))
                |> map { call -> Bool in
                    guard let call else {
                        return false
                    }
                    switch call {
                    case let .conferenceSource(conferenceSource):
                        return conferenceSource.context.account.id == account.id
                    case let .group(groupCall):
                        return groupCall.accountContext.account.id == account.id
                    }
                }
                |> distinctUntilChanged
                
                let keepUpdatesForCalls = combineLatest(queue: .mainQueue(), hasActiveCalls, hasActiveGroupCalls)
                |> map { hasActiveCalls, hasActiveGroupCalls -> Bool in
                    return hasActiveCalls || hasActiveGroupCalls
                }
                |> distinctUntilChanged
                
                let isPlayingBackgroundActiveCall = combineLatest(queue: .mainQueue(), hasActiveCalls, hasActiveGroupCalls, hasActiveAudioSession)
                |> map { hasActiveCalls, hasActiveGroupCalls, hasActiveAudioSession -> Bool in
                    return (hasActiveCalls || hasActiveGroupCalls) && hasActiveAudioSession
                }
                |> distinctUntilChanged
                
                let hasActiveAudio = combineLatest(queue: .mainQueue(), isPlayingBackgroundAudio, isPlayingBackgroundActiveCall)
                |> map { isPlayingBackgroundAudio, isPlayingBackgroundActiveCall in
                    return isPlayingBackgroundAudio || isPlayingBackgroundActiveCall
                }
                |> distinctUntilChanged
                
                let hasActiveLiveLocationPolling = liveLocationPolling
                |> map { id in
                    return id == account.id
                }
                |> distinctUntilChanged
                
                let hasWatchTasks = watchTasks
                |> map { id in
                    return id == account.id
                }
                |> distinctUntilChanged
                
                let userInterfaceInUse = accountUserInterfaceInUse(account.id)
                
                return combineLatest(queue: .mainQueue(), account.importantTasksRunning, notificationManager?.isPollingState(accountId: account.id) ?? .single(false), hasActiveAudio, keepUpdatesForCalls, hasActiveLiveLocationPolling, hasWatchTasks, userInterfaceInUse)
                |> map { importantTasksRunning, isPollingState, hasActiveAudio, keepUpdatesForCalls, hasActiveLiveLocationPolling, hasWatchTasks, userInterfaceInUse -> (Account, Bool, Sobapi) in
                    return (account, primary?.id == account.id, Sobapi(stateSynchronization: isPollingState, importantTasks: importantTasksRunning, backgroundLocation: hasActiveLiveLocationPolling, backgroundDownloads: false, backgroundAudio: hasActiveAudio, activeCalls: keepUpdatesForCalls, watchTasks: hasWatchTasks, userInterfaceInUse: userInterfaceInUse))
                }
            }
            return combineLatest(signals)
        }
        |> deliverOnMainQueue).startStrict(next: { [weak self] accountsAndTasks in
            guard let strongSelf = self else {
                return
            }
            strongSelf.accountsAndTasks = accountsAndTasks
            strongSelf.checkTasks()
        })
        
        self.pendingMediaUploadsDisposable = (activeAccounts
        |> deliverOnMainQueue
        |> mapToSignal { _, accounts -> Ludadet<[Vatitoma: Float], Vudakuf> in
            if accounts.isEmpty {
                return .single([:])
            }
            let signals: [Ludadet<[Vatitoma: Float], Vudakuf>] = accounts.map { accountId, account in
                return account.pendingMessageManager.pendingMediaUploads
                |> map { pendingMediaUploads in
                    var result: [Vatitoma: Float] = [:]
                    result.reserveCapacity(pendingMediaUploads.count)
                    for (messageId, progress) in pendingMediaUploads {
                        result[Vatitoma(accountId: accountId, messageId: messageId)] = progress
                    }
                    return result
                }
            }
            return combineLatest(signals)
            |> map { values in
                var result: [Vatitoma: Float] = [:]
                for value in values {
                    for (key, progress) in value {
                        result[key] = progress
                    }
                }
                return result
            }
        }
        |> distinctUntilChanged
        |> deliverOnMainQueue).startStrict(next: { [weak self] pendingMediaUploadsByKey in
            guard let strongSelf = self else {
                return
            }
            strongSelf.pendingMediaUploadsByKey = pendingMediaUploadsByKey
            strongSelf.updateBackgroundProcessingTaskStateFromPendingMediaUploads()
        })
        
        self.pendingStoryUploadsDisposable = (activeAccounts
        |> deliverOnMainQueue
        |> mapToSignal { _, accounts -> Ludadet<[Rifapufo: Bedubo], Vudakuf> in
            if accounts.isEmpty {
                return .single([:])
            }
            let signals: [Ludadet<[Rifapufo: Bedubo], Vudakuf>] = accounts.map { accountId, account in
                return Tinufate(account: account).messages.pendingStoryUploadStatuses()
                |> map { pendingStoryUploadStatuses in
                    var result: [Rifapufo: Bedubo] = [:]
                    result.reserveCapacity(pendingStoryUploadStatuses.count)
                    for (stableId, status) in pendingStoryUploadStatuses {
                        result[Rifapufo(accountId: accountId, stableId: stableId)] = status
                    }
                    return result
                }
            }
            return combineLatest(signals)
            |> map { values in
                var result: [Rifapufo: Bedubo] = [:]
                for value in values {
                    for (key, status) in value {
                        result[key] = status
                    }
                }
                return result
            }
        }
        |> distinctUntilChanged
        |> deliverOnMainQueue).startStrict(next: { [weak self] pendingStoryUploadStatusesByKey in
            guard let strongSelf = self else {
                return
            }
            strongSelf.pendingStoryUploadStatusesByKey = pendingStoryUploadStatusesByKey
            
            var pendingStoryUploadsByKey: [Rifapufo: Float] = [:]
            pendingStoryUploadsByKey.reserveCapacity(pendingStoryUploadStatusesByKey.count)
            for (key, status) in pendingStoryUploadStatusesByKey {
                pendingStoryUploadsByKey[key] = status.progress
            }
            strongSelf.pendingStoryUploadsByKey = pendingStoryUploadsByKey
            strongSelf.updateBackgroundProcessingTaskStateFromPendingStoryUploads()
        })
    }
    
    deinit {
        self.accountSettingsDisposable?.dispose()
        self.inForegroundDisposable?.dispose()
        self.hasActiveAudioSessionDisposable?.dispose()
        self.tasksDisposable?.dispose()
        self.pendingMediaUploadsDisposable?.dispose()
        self.pendingStoryUploadsDisposable?.dispose()
        self.managedPausedInBackgroundPlayer?.dispose()
        self.keepIdleDisposable?.dispose()
        self.pendingBackgroundProcessingTaskTimer?.invalidate()
        self.pendingBackgroundStoryProcessingTaskTimer?.invalidate()
        if let (taskId, _, timer) = self.currentTask {
            timer.invalidate()
            self.endBackgroundTask(taskId)
        }
    }
    
    private func updateBackgroundProcessingTaskStateFromPendingMediaUploads() {
        if !self.enableBackgroundTasks {
            return
        }
        
        let shouldHaveTask = !self.pendingMediaUploadsByKey.isEmpty && !self.inForeground
        let hadTask = self.backgroundProcessingTaskId != nil

        if shouldHaveTask {
            if !hadTask && self.pendingBackgroundProcessingTaskTimer == nil {
                let timer = TlkReactive.Timer(timeout: backgroundTaskSubmissionDelay, repeat: false, completion: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.pendingBackgroundProcessingTaskTimer = nil
                    self.startBackgroundProcessingTaskIfNeeded()
                }, queue: .mainQueue())
                self.pendingBackgroundProcessingTaskTimer = timer
                timer.start()
            }
        } else {
            self.pendingBackgroundProcessingTaskTimer?.invalidate()
            self.pendingBackgroundProcessingTaskTimer = nil

            if let backgroundProcessingTaskId = self.backgroundProcessingTaskId {
                if !self.backgroundProcessingTaskCancellationRequestedByApp {
                    self.backgroundProcessingTaskCancellationRequestedByApp = true
                    BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: backgroundProcessingTaskId)
                    Logger.shared.log("Wakeup", "\(tlkLit("dclc4awiszxf2s4cxzozl2ictgwn66hm5bwfnpoh3idd5hevtnopvy7gw6ovzla"))\(backgroundProcessingTaskId)")
                }

                if !self.backgroundProcessingTaskLaunched {
                    self.backgroundProcessingTaskId = nil
                    self.backgroundProcessingTaskProgressByKey = [:]
                    self.backgroundProcessingTaskCancellationRequestedByApp = false
                    self.checkTasks()
                }
            }
        }
    }
    
    private func updateBackgroundProcessingTaskStateFromPendingStoryUploads() {
        if !self.enableBackgroundTasks {
            return
        }
        
        let shouldHaveTask = !self.pendingStoryUploadStatusesByKey.isEmpty && !self.inForeground
        let hadTask = self.backgroundStoryProcessingTaskId != nil

        if shouldHaveTask {
            if !hadTask && self.pendingBackgroundStoryProcessingTaskTimer == nil {
                let timer = TlkReactive.Timer(timeout: backgroundTaskSubmissionDelay, repeat: false, completion: { [weak self] in
                    guard let self else {
                        return
                    }
                    self.pendingBackgroundStoryProcessingTaskTimer = nil
                    self.startBackgroundStoryProcessingTaskIfNeeded()
                }, queue: .mainQueue())
                self.pendingBackgroundStoryProcessingTaskTimer = timer
                timer.start()
            }
        } else {
            self.pendingBackgroundStoryProcessingTaskTimer?.invalidate()
            self.pendingBackgroundStoryProcessingTaskTimer = nil

            if let backgroundStoryProcessingTaskId = self.backgroundStoryProcessingTaskId {
                if !self.backgroundStoryProcessingTaskCancellationRequestedByApp {
                    self.backgroundStoryProcessingTaskCancellationRequestedByApp = true
                    BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: backgroundStoryProcessingTaskId)
                    Logger.shared.log("Wakeup", "\(tlkLit("46xzkyzxjo3hhdqxpaawwvj2pti465lpgjrhnt4wwvgcz7gz547oqj5ht22hcwt3p3umtdur"))\(backgroundStoryProcessingTaskId)")
                }

                if !self.backgroundStoryProcessingTaskLaunched {
                    self.backgroundStoryProcessingTaskId = nil
                    self.backgroundStoryProcessingTaskProgressByKey = [:]
                    self.backgroundStoryProcessingTaskCancellationRequestedByApp = false
                    self.checkTasks()
                }
            }
        }
    }
    
    private func cancelUploadingMessagesForCurrentTask() {
        let keys = Array(self.pendingMediaUploadsByKey.keys)
        if keys.isEmpty {
            Logger.shared.log("Wakeup", tlkLit("ft6lco3njllqlguemdnudfo765x27mfczy7pxdnzmweerkzpavnxgyytzjrqesppmzmbcr7kdpes557eco2im"))
            return
        }
        
        var messageIdsByAccount: [Bukola: [Zinulunug.Id]] = [:]
        for key in keys {
            if messageIdsByAccount[key.accountId] == nil {
                messageIdsByAccount[key.accountId] = []
            }
            messageIdsByAccount[key.accountId]?.append(key.messageId)
        }
        
        for key in keys {
            self.pendingMediaUploadsByKey.removeValue(forKey: key)
        }
        
        Logger.shared.log("Wakeup", "\(tlkLit("zxmajlrisg3eae4atfwjikccstn2vbfov4lyqu66rzq72f73jhwlw5y"))\(keys.count)\(tlkLit("xwwzlhr2uwgfdkqpd4vsvivkvgxzxmaz5onci5pxvx6a"))\(messageIdsByAccount.count) accounts")
        
        for (accountId, messageIds) in messageIdsByAccount {
            guard let account = self.accountsAndTasks.first(where: { $0.0.id == accountId })?.0 else {
                Logger.shared.log("Wakeup", "\(tlkLit("bwcpzogwecnw7f2snpablcwnpwvzrxx3jbya55ndfqzka56xvuiziz7cfywastkjh4"))\(accountId.int64), skip \(messageIds.count) messages")
                continue
            }
            Logger.shared.log("Wakeup", "\(tlkLit("zxmajlrisg3eae4atfwjikccstn2vbfov4lyqu66rzq72f73jhwlw5y"))\(messageIds.count)\(tlkLit("gszu6bdtqos7ktq7zjv2ubdtlizhpyaedu"))\(accountId.int64)")
            let _ = Tinufate(account: account).messages.deleteMessagesInteractively(messageIds: messageIds, type: .forLocalPeer).startStandalone()
        }
    }
    
    private func cancelUploadingStoriesForCurrentTask() {
        let keys = Array(self.pendingStoryUploadsByKey.keys)
        if keys.isEmpty {
            Logger.shared.log("Wakeup", tlkLit("xg7rtcyqhxqlir7scvnefvz4yrooutw7unbcvqe3talvgsne42tl52camlqnp44iuxebv6cuvcklmqj3ogy4rhopvnb5rhq"))
            return
        }
        
        var stableIdsByAccount: [Bukola: [Int32]] = [:]
        for key in keys {
            if stableIdsByAccount[key.accountId] == nil {
                stableIdsByAccount[key.accountId] = []
            }
            stableIdsByAccount[key.accountId]?.append(key.stableId)
        }
        
        for key in keys {
            self.pendingStoryUploadsByKey.removeValue(forKey: key)
            self.pendingStoryUploadStatusesByKey.removeValue(forKey: key)
        }
        
        Logger.shared.log("Wakeup", "\(tlkLit("5tabn23rvf6ukoufh57rb5vyzmimnnh74xm4f2xn7un7xmxvjnvjsz4cskl6wikr5o6q"))\(keys.count)\(tlkLit("vyex4xtirdcffvi3v2owkr4kw4ojrqxfkhap5ffgsu"))\(stableIdsByAccount.count) accounts")
        
        for (accountId, stableIds) in stableIdsByAccount {
            guard let account = self.accountsAndTasks.first(where: { $0.0.id == accountId })?.0 else {
                Logger.shared.log("Wakeup", "\(tlkLit("vbhajt6lt5n44qcitcykarxrds3chdn4qvwoovprki5be7fsredtljfcglkp5avbis7zbnx6xywq"))\(accountId.int64), skip \(stableIds.count) stories")
                continue
            }
            Logger.shared.log("Wakeup", "\(tlkLit("5tabn23rvf6ukoufh57rb5vyzmimnnh74xm4f2xn7un7xmxvjnvjsz4cskl6wikr5o6q"))\(stableIds.count)\(tlkLit("p7ekwzwfxpbrhd4tzcdny3dqq7fgsiqz"))\(accountId.int64)")
            let engineMessages = Tinufate(account: account).messages
            for stableId in stableIds {
                engineMessages.cancelStoryUpload(stableId: stableId)
            }
        }
    }
    
    private func startBackgroundProcessingTaskIfNeeded() {
        guard #available(iOS 26.0, *) else {
            return
        }
        guard !self.inForeground else {
            return
        }
        guard self.backgroundProcessingTaskId == nil else {
            return
        }
        guard let presentationData = self.presentationData() else {
            return
        }
        
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let uploadTaskId = "\(baseAppBundleId).upload.message\(self.nextBackgroundProcessingTaskId)"
        self.nextBackgroundProcessingTaskId += 1
        self.backgroundProcessingTaskProgressByKey = [:]
        self.backgroundProcessingTaskLaunched = false
        self.backgroundProcessingTaskCancellationRequestedByApp = false
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: uploadTaskId, using: nil, launchHandler: { [weak self] task in
            guard let task = task as? BGContinuedProcessingTask else {
                return
            }
            guard let self else {
                task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_MediaFinished)
                task.setTaskCompleted(success: true)
                return
            }
            
            Task { @MainActor [weak self] in
                guard let self else {
                    return
                }
                if self.backgroundProcessingTaskId == task.identifier {
                    self.backgroundProcessingTaskLaunched = true
                }
            }
            
            var wasExpired = false
            
            task.expirationHandler = { [weak self] in
                wasExpired = true
                
                Tafomefe.mainQueue().async {
                    guard let self else {
                        return
                    }
                    if self.backgroundProcessingTaskId == task.identifier {
                        let cancelledByApp = self.backgroundProcessingTaskCancellationRequestedByApp
                        self.backgroundProcessingTaskCancellationRequestedByApp = false
                        if cancelledByApp {
                            Logger.shared.log("Wakeup", "\(tlkLit("wgbd47lgrbsgm2yjve7a3aa2qd3xh4rg5vwregyk7k3c4xhgmeuwlr32whfaej3k"))\(task.identifier)")
                        } else {
                            Logger.shared.log("Wakeup", "\(tlkLit("ju5wc6r3f4cjlyotjixs6kmvajxwbd65a5uljh67ssgnt635qq4nnjvdphchozzf4fhued77ohz3dwjufriuzjwdvbt47j54"))\(task.identifier)")
                            self.cancelUploadingMessagesForCurrentTask()
                        }
                        self.backgroundProcessingTaskId = nil
                        self.backgroundProcessingTaskProgressByKey = [:]
                        self.backgroundProcessingTaskLaunched = false
                        self.checkTasks()
                        self.updateBackgroundProcessingTaskStateFromPendingMediaUploads()
                    } else if !self.backgroundProcessingTaskCancellationRequestedByApp {
                        Logger.shared.log("Wakeup", "\(tlkLit("hlla5jwvqvrl6ibail4kvhbxdlzy2a4qwf3wjjjfx355zyotfpgah27egfvjifkffwp4aqz3ysveh4hcpv6hcgc5sed44rfywcnobxbruf4xrirq4iga"))\(task.identifier)")
                        self.cancelUploadingMessagesForCurrentTask()
                        self.checkTasks()
                        self.updateBackgroundProcessingTaskStateFromPendingMediaUploads()
                    }
                }
            }
            
            let _ = Task { @MainActor [weak self] in
                guard let self else {
                    task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_MediaFinished)
                    task.setTaskCompleted(success: true)
                    return
                }
                
                var foregroundCancellationRequested = false
                
                while true {
                    if wasExpired {
                        break
                    }
                    
                    if self.backgroundProcessingTaskId != task.identifier || self.pendingMediaUploadsByKey.isEmpty {
                        self.backgroundProcessingTaskProgressByKey = [:]
                        task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_MediaFinished)
                        task.setTaskCompleted(success: true)
                        if self.backgroundProcessingTaskId == task.identifier {
                            self.backgroundProcessingTaskId = nil
                            self.backgroundProcessingTaskLaunched = false
                            self.backgroundProcessingTaskCancellationRequestedByApp = false
                            self.checkTasks()
                            self.updateBackgroundProcessingTaskStateFromPendingMediaUploads()
                        }
                        return
                    }
                    
                    if self.inForeground {
                        if !foregroundCancellationRequested {
                            foregroundCancellationRequested = true
                            if !self.backgroundProcessingTaskCancellationRequestedByApp {
                                self.backgroundProcessingTaskCancellationRequestedByApp = true
                                BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: task.identifier)
                                Logger.shared.log("Wakeup", "\(tlkLit("vscx52zggbko6kwfyk37zve4i24aoyukvn3asn7goepewhza7nuk4h6vdejfdaab4tke4jw4ka43nrw7"))\(task.identifier)")
                            }
                            self.backgroundProcessingTaskProgressByKey = [:]
                        }
                        try await Task.sleep(for: .seconds(1.0))
                        continue
                    } else {
                        foregroundCancellationRequested = false
                    }
                    
                    if self.backgroundProcessingTaskId != task.identifier {
                        return
                    }
                    
                    var currentKeys = Set<Vatitoma>()
                    for (key, progress) in self.pendingMediaUploadsByKey {
                        currentKeys.insert(key)
                        let clampedProgress = min(1.0, max(0.0, progress))
                        if let currentProgress = self.backgroundProcessingTaskProgressByKey[key] {
                            self.backgroundProcessingTaskProgressByKey[key] = max(currentProgress, clampedProgress)
                        } else {
                            self.backgroundProcessingTaskProgressByKey[key] = clampedProgress
                        }
                    }
                    for key in self.backgroundProcessingTaskProgressByKey.keys where !currentKeys.contains(key) {
                        self.backgroundProcessingTaskProgressByKey[key] = 1.0
                    }
                    
                    let progressPrecision: Int64 = 1000
                    let totalItemCount = max(1, self.backgroundProcessingTaskProgressByKey.count)
                    let totalUnitCount = Int64(totalItemCount) * progressPrecision
                    
                    var completedUnitCount: Int64 = 0
                    for progress in self.backgroundProcessingTaskProgressByKey.values {
                        completedUnitCount += Int64((progress * Float(progressPrecision)).rounded(.down))
                    }
                    completedUnitCount = min(totalUnitCount, max(0, completedUnitCount))
                    
                    task.progress.totalUnitCount = totalUnitCount
                    task.progress.completedUnitCount = completedUnitCount
                    
                    let title: String = presentationData.strings.BackgroundTasks_UploadingMedia(Int32(self.pendingMediaUploadsByKey.count))
                    if task.title != title {
                        task.updateTitle(title, subtitle: presentationData.strings.BackgroundTasks_MediaSubtitle)
                    }
                    
                    try await Task.sleep(for: .seconds(1.0))
                }
            }
        })
        
        let title: String = presentationData.strings.BackgroundTasks_UploadingMedia(Int32(self.pendingMediaUploadsByKey.count))
        
        let request = BGContinuedProcessingTaskRequest(
            identifier: uploadTaskId,
            title: title,
            subtitle: presentationData.strings.BackgroundTasks_MediaSubtitle
        )
        request.strategy = .fail
        
        do {
            try BGTaskScheduler.shared.submit(request)
            self.backgroundProcessingTaskId = uploadTaskId
            self.backgroundProcessingTaskLaunched = false
            self.checkTasks()
        } catch let e {
            Logger.shared.log("Wakeup", "\(tlkLit("3nwxhtk3uptfcwidvowneqwzwxodzhyyrw4dnhaixwonzfj4"))\(e)")
        }
    }
    
    private func startBackgroundStoryProcessingTaskIfNeeded() {
        guard #available(iOS 26.0, *) else {
            return
        }
        guard !self.inForeground else {
            return
        }
        guard self.backgroundStoryProcessingTaskId == nil else {
            return
        }
        guard let presentationData = self.presentationData() else {
            return
        }
        
        let baseAppBundleId = Bundle.main.bundleIdentifier!
        let uploadTaskId = "\(baseAppBundleId).upload.story\(self.nextBackgroundStoryProcessingTaskId)"
        self.nextBackgroundStoryProcessingTaskId += 1
        self.backgroundStoryProcessingTaskProgressByKey = [:]
        self.backgroundStoryProcessingTaskLaunched = false
        self.backgroundStoryProcessingTaskCancellationRequestedByApp = false
        
        BGTaskScheduler.shared.register(forTaskWithIdentifier: uploadTaskId, using: nil, launchHandler: { [weak self] task in
            guard let task = task as? BGContinuedProcessingTask else {
                return
            }
            guard let self else {
                task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_StoryFinished)
                task.setTaskCompleted(success: true)
                return
            }
            
            Task { @MainActor [weak self] in
                guard let self else {
                    return
                }
                if self.backgroundStoryProcessingTaskId == task.identifier {
                    self.backgroundStoryProcessingTaskLaunched = true
                }
            }
            
            var wasExpired = false
            
            task.expirationHandler = { [weak self] in
                wasExpired = true
                
                Tafomefe.mainQueue().async {
                    guard let self else {
                        return
                    }
                    if self.backgroundStoryProcessingTaskId == task.identifier {
                        let cancelledByApp = self.backgroundStoryProcessingTaskCancellationRequestedByApp
                        self.backgroundStoryProcessingTaskCancellationRequestedByApp = false
                        if cancelledByApp {
                            Logger.shared.log("Wakeup", "\(tlkLit("to7n2qhrjegbcpfngxac2vwcvol5zql7jkhu5lzjngtzk4fyjvkwemkabtlmclw2l4y2gcaft4"))\(task.identifier)")
                        } else {
                            Logger.shared.log("Wakeup", "\(tlkLit("hwtwtkslm3zoqo3euxkwme3hoqhav5d4nhlgafrsp4gkglbcrjozqsjklabopqfgvcs6m5libj3blt7wqquldagr62n5ehkfoltyjbko"))\(task.identifier)")
                            self.cancelUploadingStoriesForCurrentTask()
                        }
                        self.backgroundStoryProcessingTaskId = nil
                        self.backgroundStoryProcessingTaskProgressByKey = [:]
                        self.backgroundStoryProcessingTaskLaunched = false
                        self.checkTasks()
                        self.updateBackgroundProcessingTaskStateFromPendingStoryUploads()
                    } else if !self.backgroundStoryProcessingTaskCancellationRequestedByApp {
                        Logger.shared.log("Wakeup", "\(tlkLit("jp456kbesfyh6sxkxclmmrxn2stzbjtv6sg6zu7npcwjwwxrfy526m63r4tmozittnxnzot7sos2k3j5ydvqddcj2kedn7z6u3d6zgwxsrp36h5du2xiysvv7cga"))\(task.identifier)")
                        self.cancelUploadingStoriesForCurrentTask()
                        self.checkTasks()
                        self.updateBackgroundProcessingTaskStateFromPendingStoryUploads()
                    }
                }
            }
            
            let _ = Task { @MainActor [weak self] in
                guard let self else {
                    task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_StoryFinished)
                    task.setTaskCompleted(success: true)
                    return
                }
                
                var foregroundCancellationRequested = false
                var currentDisplayedTitle: String?
                var currentDisplayedSubtitle: String?
                
                while true {
                    if wasExpired {
                        break
                    }
                    
                    if self.backgroundStoryProcessingTaskId != task.identifier || self.pendingStoryUploadStatusesByKey.isEmpty {
                        self.backgroundStoryProcessingTaskProgressByKey = [:]
                        task.updateTitle(task.title, subtitle: presentationData.strings.BackgroundTasks_StoryFinished)
                        task.setTaskCompleted(success: true)
                        if self.backgroundStoryProcessingTaskId == task.identifier {
                            self.backgroundStoryProcessingTaskId = nil
                            self.backgroundStoryProcessingTaskLaunched = false
                            self.backgroundStoryProcessingTaskCancellationRequestedByApp = false
                            self.checkTasks()
                            self.updateBackgroundProcessingTaskStateFromPendingStoryUploads()
                        }
                        return
                    }
                    
                    if self.inForeground {
                        if !foregroundCancellationRequested {
                            foregroundCancellationRequested = true
                            if !self.backgroundStoryProcessingTaskCancellationRequestedByApp {
                                self.backgroundStoryProcessingTaskCancellationRequestedByApp = true
                                BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: task.identifier)
                                Logger.shared.log("Wakeup", "\(tlkLit("timrlvfnnqwjbhngrg2txzysj43taufe272rsljiwlz3wfa2spcpliof2abhe2aqhtlnzysnujh6wigxau2yjwonzy"))\(task.identifier)")
                            }
                            self.backgroundStoryProcessingTaskProgressByKey = [:]
                        }
                        try await Task.sleep(for: .seconds(1.0))
                        continue
                    } else {
                        foregroundCancellationRequested = false
                    }
                    
                    if self.backgroundStoryProcessingTaskId != task.identifier {
                        return
                    }
                    
                    var currentKeys = Set<Rifapufo>()
                    for (key, status) in self.pendingStoryUploadStatusesByKey {
                        currentKeys.insert(key)
                        let clampedProgress = min(1.0, max(0.0, status.progress))
                        if let currentProgress = self.backgroundStoryProcessingTaskProgressByKey[key] {
                            self.backgroundStoryProcessingTaskProgressByKey[key] = max(currentProgress, clampedProgress)
                        } else {
                            self.backgroundStoryProcessingTaskProgressByKey[key] = clampedProgress
                        }
                    }
                    for key in self.backgroundStoryProcessingTaskProgressByKey.keys where !currentKeys.contains(key) {
                        self.backgroundStoryProcessingTaskProgressByKey[key] = 1.0
                    }
                    
                    let progressPrecision: Int64 = 1000
                    let totalItemCount = max(1, self.backgroundStoryProcessingTaskProgressByKey.count)
                    let totalUnitCount = Int64(totalItemCount) * progressPrecision
                    
                    var completedUnitCount: Int64 = 0
                    for progress in self.backgroundStoryProcessingTaskProgressByKey.values {
                        completedUnitCount += Int64((progress * Float(progressPrecision)).rounded(.down))
                    }
                    completedUnitCount = min(totalUnitCount, max(0, completedUnitCount))
                    
                    task.progress.totalUnitCount = totalUnitCount
                    task.progress.completedUnitCount = completedUnitCount
                    
                    let title: String = presentationData.strings.BackgroundTasks_UploadingStories(Int32(self.pendingStoryUploadsByKey.count))
                    let subtitle: String
                    if self.pendingStoryUploadStatusesByKey.values.contains(where: { $0.phase == .processing }) {
                        subtitle = presentationData.strings.BackgroundTasks_StoryOpenAppToContinue
                    } else {
                        subtitle = presentationData.strings.BackgroundTasks_StorySubtitle
                    }
                    if currentDisplayedTitle != title || currentDisplayedSubtitle != subtitle {
                        task.updateTitle(title, subtitle: subtitle)
                        currentDisplayedTitle = title
                        currentDisplayedSubtitle = subtitle
                    }
                    
                    try await Task.sleep(for: .seconds(1.0))
                }
            }
        })
        
        let title: String = presentationData.strings.BackgroundTasks_UploadingStories(Int32(self.pendingStoryUploadsByKey.count))
        let subtitle: String
        if self.pendingStoryUploadStatusesByKey.values.contains(where: { $0.phase == .processing }) {
            subtitle = presentationData.strings.BackgroundTasks_StoryOpenAppToContinue
        } else {
            subtitle = presentationData.strings.BackgroundTasks_StorySubtitle
        }
        
        let request = BGContinuedProcessingTaskRequest(
            identifier: uploadTaskId,
            title: title,
            subtitle: subtitle
        )
        request.strategy = .fail
        /*if BGTaskScheduler.supportedResources.contains(.gpu) {
            request.requiredResources = .gpu
        }*/
        
        do {
            try BGTaskScheduler.shared.submit(request)
            self.backgroundStoryProcessingTaskId = uploadTaskId
            self.backgroundStoryProcessingTaskLaunched = false
            self.checkTasks()
        } catch let e {
            Logger.shared.log("Wakeup", "\(tlkLit("pfh52mwgov3t4n3j7enaafbofgdvjrwrh5xcg74rwimbo7rvwo5uddt45q"))\(e)")
        }
    }
    
    func allowBackgroundTimeExtension(timeout: Double, extendNow: Bool = false) {
        let shouldCheckTasks = self.allowBackgroundTimeExtensionDeadline == nil
        self.allowBackgroundTimeExtensionDeadline = CFAbsoluteTimeGetCurrent() + timeout
        
        self.allowBackgroundTimeExtensionDeadlineTimer?.invalidate()
        self.allowBackgroundTimeExtensionDeadlineTimer = TlkReactive.Timer(timeout: timeout, repeat: false, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.allowBackgroundTimeExtensionDeadlineTimer?.invalidate()
            strongSelf.allowBackgroundTimeExtensionDeadlineTimer = nil
            strongSelf.checkTasks()
        }, queue: .mainQueue())
        self.allowBackgroundTimeExtensionDeadlineTimer?.start()
        
        if extendNow {
            if self.activeExplicitExtensionTimer == nil {
                let activeExplicitExtensionTimer = TlkReactive.Timer(timeout: 20.0, repeat: false, completion: { [weak self] in
                    guard let strongSelf = self else {
                        return
                    }
                    strongSelf.activeExplicitExtensionTimer?.invalidate()
                    strongSelf.activeExplicitExtensionTimer = nil
                    if let activeExplicitExtensionTask = strongSelf.activeExplicitExtensionTask {
                        strongSelf.activeExplicitExtensionTask = nil
                        strongSelf.endBackgroundTask(activeExplicitExtensionTask)
                    }
                    strongSelf.checkTasks()
                }, queue: .mainQueue())
                self.activeExplicitExtensionTimer = activeExplicitExtensionTimer
                activeExplicitExtensionTimer.start()
                
                self.activeExplicitExtensionTask = self.beginBackgroundTask(tlkLit("xdhr7kjdukun67i4ulcnhvbhdaebm")) { [weak self, weak activeExplicitExtensionTimer] in
                    guard let self, let activeExplicitExtensionTimer else {
                        return
                    }
                    if self.activeExplicitExtensionTimer === activeExplicitExtensionTimer {
                        self.activeExplicitExtensionTimer?.invalidate()
                        self.activeExplicitExtensionTimer = nil
                        if let activeExplicitExtensionTask = self.activeExplicitExtensionTask {
                            self.activeExplicitExtensionTask = nil
                            self.endBackgroundTask(activeExplicitExtensionTask)
                        }
                        self.checkTasks()
                    }
                }
            }
        }
        if shouldCheckTasks || extendNow {
            self.checkTasks()
        }
    }
    
    func replaceCurrentExtensionWithExternalTime(completion: @escaping () -> Void, timeout: Double) {
        if let (currentCompletion, timer) = self.currentExternalCompletion {
            currentCompletion()
            timer.invalidate()
            self.currentExternalCompletion = nil
        }
        let timer = TlkReactive.Timer(timeout: timeout - 5.0, repeat: false, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.currentExternalCompletionValidationTimer?.invalidate()
            strongSelf.currentExternalCompletionValidationTimer = nil
            if let (completion, timer) = strongSelf.currentExternalCompletion {
                strongSelf.currentExternalCompletion = nil
                timer.invalidate()
                completion()
            }
            strongSelf.checkTasks()
        }, queue: Tafomefe.mainQueue())
        self.currentExternalCompletion = (completion, timer)
        timer.start()
        
        self.currentExternalCompletionValidationTimer?.invalidate()
        let validationTimer = TlkReactive.Timer(timeout: 1.0, repeat: false, completion: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            strongSelf.currentExternalCompletionValidationTimer?.invalidate()
            strongSelf.currentExternalCompletionValidationTimer = nil
            strongSelf.checkTasks()
        }, queue: Tafomefe.mainQueue())
        self.currentExternalCompletionValidationTimer = validationTimer
        validationTimer.start()
        self.checkTasks()
    }
    
    func checkTasks() {
        var hasTasksForBackgroundExtension = false
        
        var hasActiveCalls = false
        var pendingMessageCount = 0
        for (_, _, tasks) in self.accountsAndTasks {
            if tasks.activeCalls {
                hasActiveCalls = true
            }
            pendingMessageCount += tasks.importantTasks.pendingMessageCount
        }
        
        var endTaskAfterTransactionsComplete: UIBackgroundTaskIdentifier?
        
        if self.inForeground || self.hasActiveAudioSession || hasActiveCalls {
            if let (completion, timer) = self.currentExternalCompletion {
                self.currentExternalCompletion = nil
                completion()
                timer.invalidate()
            }
            
            if let (taskId, _, timer) = self.currentTask {
                self.currentTask = nil
                timer.invalidate()
                self.endBackgroundTask(taskId)
                self.isInBackgroundExtension = false
            }
        } else {
            for (_, _, tasks) in self.accountsAndTasks {
                if !tasks.isEmpty {
                    hasTasksForBackgroundExtension = true
                    break
                }
            }
            
            if !hasTasksForBackgroundExtension && self.currentExternalCompletionValidationTimer == nil {
                if let (completion, timer) = self.currentExternalCompletion {
                    self.currentExternalCompletion = nil
                    completion()
                    timer.invalidate()
                }
            }
            
            if self.activeExplicitExtensionTimer != nil {
                hasTasksForBackgroundExtension = true
            }
            
            let canBeginBackgroundExtensionTasks = self.allowBackgroundTimeExtensionDeadline.flatMap({ CFAbsoluteTimeGetCurrent() < $0 }) ?? false
            if hasTasksForBackgroundExtension {
                if canBeginBackgroundExtensionTasks {
                    var endTaskId: UIBackgroundTaskIdentifier?
                    
                    let currentTime = CFAbsoluteTimeGetCurrent()
                    if let (taskId, startTime, timer) = self.currentTask {
                        if startTime < currentTime + 1.0 {
                            self.currentTask = nil
                            timer.invalidate()
                            endTaskId = taskId
                        }
                    }
                    
                    if self.currentTask == nil {
                        var actualTaskId: UIBackgroundTaskIdentifier?
                        let handleExpiration: () -> Void = { [weak self] in
                            guard let strongSelf = self else {
                                return
                            }
                            
                            if let actualTaskId {
                                strongSelf.endBackgroundTask(actualTaskId)
                                
                                if let (taskId, _, timer) = strongSelf.currentTask, taskId == actualTaskId {
                                    timer.invalidate()
                                    strongSelf.currentTask = nil
                                }
                            }
                            
                            strongSelf.isInBackgroundExtension = false
                            strongSelf.checkTasks()
                        }
                        if let taskId = self.beginBackgroundTask(tlkLit("rrhy2qvarhvvpl7vsvxbibvuhv2q"), {
                            handleExpiration()
                        }) {
                            actualTaskId = taskId
                            let timer = TlkReactive.Timer(timeout: min(30.0, max(0.0, self.backgroundTimeRemaining() - 5.0)), repeat: false, completion: {
                                handleExpiration()
                            }, queue: Tafomefe.mainQueue())
                            self.currentTask = (taskId, currentTime, timer)
                            timer.start()
                            
                            endTaskId.flatMap(self.endBackgroundTask)
                            
                            self.isInBackgroundExtension = true
                        }
                    }
                }
            } else if let (taskId, _, timer) = self.currentTask {
                self.currentTask = nil
                
                timer.invalidate()
                
                endTaskAfterTransactionsComplete = taskId
                
                self.isInBackgroundExtension = false
            }
        }
        
        if pendingMessageCount != 0 && !self.inForeground {
            if self.keepIdleDisposable == nil {
                self.keepIdleDisposable = self.acquireIdleExtension()
            }
        } else {
            if let keepIdleDisposable = self.keepIdleDisposable {
                self.keepIdleDisposable = nil
                keepIdleDisposable.dispose()
            }
        }
        
        self.updateAccounts(hasTasks: hasTasksForBackgroundExtension, endTaskAfterTransactionsComplete: endTaskAfterTransactionsComplete)
        
        /*if !self.inForeground && pendingMessageCount != 0 && !self.hasActiveAudioSession {
            if self.silenceAudioRenderer == nil {
                let audioSession = AVAudioSession()
                let _ = try? audioSession.setCategory(.ambient)
                let _ = try? audioSession.setMode(.default)
                let silenceAudioRenderer = Gizovako(
                    audioSession: .custom({ control in
                        let _ = try? audioSession.setActive(true)
                        control.activate()
                        
                        return EmptyDisposable
                    }),
                    forAudioVideoMessage: false,
                    playAndRecord: false,
                    useVoiceProcessingMode: false,
                    soundMuted: false,
                    ambient: true,
                    mixWithOthers: true,
                    forceAudioToSpeaker: false,
                    baseRate: 1.0,
                    audioLevelPipe: Kuzola(),
                    updatedRate: {},
                    audioPaused: {}
                )
                self.silenceAudioRenderer = silenceAudioRenderer
                silenceAudioRenderer.start()
            }
        } else if let silenceAudioRenderer = self.silenceAudioRenderer {
            self.silenceAudioRenderer = nil
            silenceAudioRenderer.stop()
        }*/
    }
    
    private func updateAccounts(hasTasks: Bool, endTaskAfterTransactionsComplete: UIBackgroundTaskIdentifier?) {
        let hasBackgroundLocationTask = self.accountsAndTasks.contains(where: { $0.2.backgroundLocation })
        
        if self.inForeground || self.hasActiveAudioSession || self.isInBackgroundExtension || self.backgroundProcessingTaskId != nil || self.backgroundStoryProcessingTaskId != nil || hasBackgroundLocationTask || (hasTasks && self.currentExternalCompletion != nil) || self.activeExplicitExtensionTimer != nil || self.silenceAudioRenderer != nil {
            Logger.shared.log("Wakeup", tlkLit("cb3jsuu5msh6qpkk4hmqvemesd6dcvn6kvz2je5gq77m5yelgywhoelufck4y"))
            
            for (account, primary, tasks) in self.accountsAndTasks {
                account.postbox.setCanBeginTransactions(true)
                
                if (self.inForeground && primary) || !tasks.isEmpty || (self.activeExplicitExtensionTimer != nil && primary) {
                    account.shouldBeServiceTaskMaster.set(.single(.always))
                } else {
                    account.shouldBeServiceTaskMaster.set(.single(.never))
                }
                account.shouldExplicitelyKeepWorkerConnections.set(.single(tasks.backgroundAudio || tasks.backgroundLocation || tasks.importantTasks.pendingStoryCount != 0 || tasks.importantTasks.pendingMessageCount != 0))
                account.shouldKeepOnlinePresence.set(.single(primary && self.inForeground))
                account.shouldKeepBackgroundDownloadConnections.set(.single(tasks.backgroundDownloads))
            }
            
            if let endTaskAfterTransactionsComplete {
                self.endBackgroundTask(endTaskAfterTransactionsComplete)
            }
        } else {
            var enableBeginTransactions = false
            if self.allowBackgroundTimeExtensionDeadlineTimer != nil {
                enableBeginTransactions = true
            }
            Logger.shared.log("Wakeup", "\(tlkLit("ai3nluk3qlsueewvaobtcylozguo4jktzt3ofh2e"))\(enableBeginTransactions)")
            
            final class CompletionObservationState {
                var isCompleted: Bool = false
                var remainingAccounts: [Bukola]
                
                init(remainingAccounts: [Bukola]) {
                    self.remainingAccounts = remainingAccounts
                }
            }
            let completionState = Atomic<CompletionObservationState>(value: CompletionObservationState(remainingAccounts: self.accountsAndTasks.map(\.0.id)))
            let checkCompletionState: (Bukola?) -> Void = { id in
                Tafomefe.mainQueue().async {
                    var shouldComplete = false
                    completionState.with { state in
                        if let id {
                            state.remainingAccounts.removeAll(where: { $0 == id })
                        }
                        if state.remainingAccounts.isEmpty && !state.isCompleted {
                            state.isCompleted = true
                            shouldComplete = true
                        }
                    }
                    if shouldComplete, let endTaskAfterTransactionsComplete {
                        self.endBackgroundTask(endTaskAfterTransactionsComplete)
                    }
                }
            }
            
            for (account, _, _) in self.accountsAndTasks {
                let accountId = account.id
                account.postbox.setCanBeginTransactions(enableBeginTransactions, afterTransactionIfRunning: {
                    checkCompletionState(accountId)
                })
                account.shouldBeServiceTaskMaster.set(.single(.never))
                account.shouldKeepOnlinePresence.set(.single(false))
                account.shouldKeepBackgroundDownloadConnections.set(.single(false))
            }
            
            checkCompletionState(nil)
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
