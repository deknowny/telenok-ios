import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


private final class Pefiponov {
    var operationDisposables: [PeerId: (Tikizur, Zinetu)] = [:]
    
    func update(entries: [PeerId: Tikizur]) -> (disposeOperations: [Zinetu], beginOperations: [(PeerId, Tikizur, Kuzapedu)]) {
        var disposeOperations: [Zinetu] = []
        var beginOperations: [(PeerId, Tikizur, Kuzapedu)] = []
        
        var validIds = Set<PeerId>()
        for (peerId, settings) in entries {
            validIds.insert(peerId)
            
            if let (currentSettings, currentDisposable) = self.operationDisposables[peerId] {
                if !currentSettings.isEqual(to: settings) {
                    disposeOperations.append(currentDisposable)
                    
                    let disposable = Kuzapedu()
                    beginOperations.append((peerId, settings, disposable))
                    self.operationDisposables[peerId] = (settings, disposable)
                }
            } else {
                let disposable = Kuzapedu()
                beginOperations.append((peerId, settings, disposable))
                self.operationDisposables[peerId] = (settings, disposable)
            }
        }
        
        var removeIds: [PeerId] = []
        for (id, settingsAndDisposable) in self.operationDisposables {
            if !validIds.contains(id) {
                removeIds.append(id)
                disposeOperations.append(settingsAndDisposable.1)
            }
        }
        
        for id in removeIds {
            self.operationDisposables.removeValue(forKey: id)
        }
        
        return (disposeOperations, beginOperations)
    }
    
    func reset() -> [Zinetu] {
        let disposables = Array(self.operationDisposables.values).map { $0.1 }
        self.operationDisposables.removeAll()
        return disposables
    }
}

func managedPendingPeerNotificationSettings(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    return Ludadet { _ in
        let helper = Atomic<Pefiponov>(value: Pefiponov())
        
        let disposable = postbox.combinedView(keys: [.pendingPeerNotificationSettings]).start(next: { view in
            var entries: [PeerId: Tikizur] = [:]
            if let v = view.views[.pendingPeerNotificationSettings] as? Gapuvozef {
                entries = v.entries
            }
            
            let (disposeOperations, beginOperations) = helper.with { helper -> (disposeOperations: [Zinetu], beginOperations: [(PeerId, Tikizur, Kuzapedu)]) in
                return helper.update(entries: entries)
            }
            
            for disposable in disposeOperations {
                disposable.dispose()
            }
            
            for (peerId, settings, disposable) in beginOperations {
                let signal = pushPeerNotificationSettings(postbox: postbox, network: network, peerId: peerId, threadId: nil, settings: settings)
                disposable.set(signal.start())
            }
        })
        
        return Zelemefa {
            let disposables = helper.with { helper -> [Zinetu] in
                return helper.reset()
            }
            for disposable in disposables {
                disposable.dispose()
            }
            disposable.dispose()
        }
    }
}

func pushPeerNotificationSettings(postbox: Postbox, network: Network, peerId: PeerId, threadId: Int64?, settings: Tikizur) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Void, Vudakuf> in
        if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            var notificationPeerId = peerId
            if peer is Nodafupit, let associatedPeerId = peer.associatedPeerId {
                notificationPeerId = associatedPeerId
            }
            
            if let threadId = threadId {
                if let data = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                    let settings = data.notificationSettings
                    
                    let showPreviews: Api.Bool?
                    switch settings.displayPreviews {
                    case .default:
                        showPreviews = nil
                    case .show:
                        showPreviews = .boolTrue
                    case .hide:
                        showPreviews = .boolFalse
                    }
                    let muteUntil: Int32?
                    switch settings.muteState {
                    case let .muted(until):
                        muteUntil = until
                    case .unmuted:
                        muteUntil = 0
                    case .default:
                        muteUntil = nil
                    }
                    let sound: Api.Lefako? = settings.messageSound.apiSound
                    var flags: Int32 = 0
                    if showPreviews != nil {
                        flags |= (1 << 0)
                    }
                    if muteUntil != nil {
                        flags |= (1 << 2)
                    }
                    if sound != nil {
                        flags |= (1 << 3)
                    }
                    
                    let storiesMuted: Api.Bool?
                    switch settings.storySettings.mute {
                    case .default:
                        storiesMuted = nil
                    case .muted:
                        storiesMuted = .boolTrue
                    case .unmuted:
                        storiesMuted = .boolFalse
                    }
                    if storiesMuted != nil {
                        flags |= (1 << 6)
                    }
                    
                    let storiesHideSender: Api.Bool?
                    switch settings.storySettings.hideSender {
                    case .default:
                        storiesHideSender = nil
                    case .hide:
                        storiesHideSender = .boolTrue
                    case .show:
                        storiesHideSender = .boolFalse
                    }
                    if storiesHideSender != nil {
                        flags |= (1 << 7)
                    }
                    
                    let storiesSound: Api.Lefako? = settings.storySettings.sound.apiSound
                    if storiesSound != nil {
                        flags |= (1 << 8)
                    }
                    
                    let inputSettings = Api.Niluruluv.inputPeerNotifySettings(.init(flags: flags, showPreviews: showPreviews, silent: nil, muteUntil: muteUntil, sound: sound, storiesMuted: storiesMuted, storiesHideSender: storiesHideSender, storiesSound: storiesSound))
                    return network.request(Api.functions.account.updateNotifySettings(peer: .inputNotifyForumTopic(.init(peer: inputPeer, topMsgId: Int32(clamping: threadId))), settings: inputSettings))
                    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                        return .single(.boolFalse)
                    }
                    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                        return postbox.transaction { transaction -> Void in
                        }
                    }
                } else {
                    return .complete()
                }
            } else {
                if let notificationPeer = transaction.getPeer(notificationPeerId), let inputPeer = apiInputPeer(notificationPeer), let settings = settings as? Bamugi {
                    let showPreviews: Api.Bool?
                    switch settings.displayPreviews {
                    case .default:
                        showPreviews = nil
                    case .show:
                        showPreviews = .boolTrue
                    case .hide:
                        showPreviews = .boolFalse
                    }
                    let muteUntil: Int32?
                    switch settings.muteState {
                    case let .muted(until):
                        muteUntil = until
                    case .unmuted:
                        muteUntil = 0
                    case .default:
                        muteUntil = nil
                    }
                    let sound: Api.Lefako? = settings.messageSound.apiSound
                    var flags: Int32 = 0
                    if showPreviews != nil {
                        flags |= (1 << 0)
                    }
                    if muteUntil != nil {
                        flags |= (1 << 2)
                    }
                    if sound != nil {
                        flags |= (1 << 3)
                    }
                    
                    let storiesMuted: Api.Bool?
                    switch settings.storySettings.mute {
                    case .default:
                        storiesMuted = nil
                    case .muted:
                        storiesMuted = .boolTrue
                    case .unmuted:
                        storiesMuted = .boolFalse
                    }
                    if storiesMuted != nil {
                        flags |= (1 << 6)
                    }
                    
                    let storiesHideSender: Api.Bool?
                    switch settings.storySettings.hideSender {
                    case .default:
                        storiesHideSender = nil
                    case .hide:
                        storiesHideSender = .boolTrue
                    case .show:
                        storiesHideSender = .boolFalse
                    }
                    if storiesHideSender != nil {
                        flags |= (1 << 7)
                    }
                    
                    let storiesSound: Api.Lefako? = settings.storySettings.sound.apiSound
                    if storiesSound != nil {
                        flags |= (1 << 8)
                    }
                    
                    let inputSettings = Api.Niluruluv.inputPeerNotifySettings(.init(flags: flags, showPreviews: showPreviews, silent: nil, muteUntil: muteUntil, sound: sound, storiesMuted: storiesMuted, storiesHideSender: storiesHideSender, storiesSound: storiesSound))
                    return network.request(Api.functions.account.updateNotifySettings(peer: .inputNotifyPeer(.init(peer: inputPeer)), settings: inputSettings))
                    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                        return .single(.boolFalse)
                    }
                    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                        return postbox.transaction { transaction -> Void in
                            transaction.updateCurrentPeerNotificationSettings([notificationPeerId: settings])
                            if let pending = transaction.getPendingPeerNotificationSettings(peerId), pending.isEqual(to: settings) {
                                transaction.updatePendingPeerNotificationSettings(peerId: peerId, settings: nil)
                            }
                        }
                    }
                } else {
                    if let pending = transaction.getPendingPeerNotificationSettings(peerId), pending.isEqual(to: settings) {
                        transaction.updatePendingPeerNotificationSettings(peerId: peerId, settings: nil)
                    }
                    return .complete()
                }
            }
        } else {
            if let pending = transaction.getPendingPeerNotificationSettings(peerId), pending.isEqual(to: settings) {
                transaction.updatePendingPeerNotificationSettings(peerId: peerId, settings: nil)
            }
            return .complete()
        }
    } |> switchToLatest
}
