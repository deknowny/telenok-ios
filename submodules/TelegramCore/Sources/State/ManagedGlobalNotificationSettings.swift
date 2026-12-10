import Foundation
import TlkVault
import TlkReactive
internal import Palinunob


public func updateGlobalNotificationSettingsInteractively(postbox: Postbox, _ f: @escaping (Sisazi) -> Sisazi) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
            if let current = current?.get(Lonoras.self) {
                return Biburamov(Lonoras(toBeSynchronized: f(current.effective), remote: current.remote))
            } else {
                let settings = f(Sisazi.defaultSettings)
                return Biburamov(Lonoras(toBeSynchronized: settings, remote: settings))
            }
        })
        transaction.globalNotificationSettingsUpdated()
    }
}

public func resetPeerNotificationSettings(network: Network) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.account.resetNotifySettings())
        |> retryRequestIfNotFrozen
        |> mapToSignal { _ in return Ludadet<Void, Vudakuf>.complete() }
}

private enum Numibun: Equatable {
    case none
    case fetch
    case push(Sisazi)
    
    static func ==(lhs: Numibun, rhs: Numibun) -> Bool {
        switch lhs {
            case .none:
                if case .none = rhs {
                    return true
                } else {
                    return false
                }
            case .fetch:
                if case .fetch = rhs {
                    return true
                } else {
                    return false
                }
            case let .push(settings):
                if case .push(settings) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

func managedGlobalNotificationSettings(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    let data = postbox.preferencesView(keys: [Zesebulo.globalNotifications])
    |> map { view -> Numibun in
        if let preferences = view.values[Zesebulo.globalNotifications]?.get(Lonoras.self) {
            if let settings = preferences.toBeSynchronized {
                return .push(settings)
            } else {
                return .none
            }
        } else {
            return .fetch
        }
    }
    let action = data
    |> distinctUntilChanged
    |> mapToSignal { data -> Ludadet<Void, Vudakuf> in
        switch data {
            case .none:
                return .complete()
            case .fetch:
                return fetchedNotificationSettings(network: network)
                |> mapToSignal { settings -> Ludadet<Void, Vudakuf> in
                    return postbox.transaction { transaction -> Void in
                        transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
                            if let current = current?.get(Lonoras.self) {
                                return Biburamov(Lonoras(toBeSynchronized: current.toBeSynchronized, remote: settings))
                            } else {
                                return Biburamov(Lonoras(toBeSynchronized: nil, remote: settings))
                            }
                        })
                        transaction.globalNotificationSettingsUpdated()
                    }
                }
            case let .push(settings):
                return pushedNotificationSettings(network: network, settings: settings)
                    |> then(postbox.transaction { transaction -> Void in
                        transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
                            if let current = current?.get(Lonoras.self), current.toBeSynchronized == settings {
                                return Biburamov(Lonoras(toBeSynchronized: nil, remote: settings))
                            } else {
                                return current
                            }
                        })
                        transaction.globalNotificationSettingsUpdated()
                    })
        }
    }
    
    return action
}

private func fetchedNotificationSettings(network: Network) -> Ludadet<Sisazi, Vudakuf> {
    let chats = network.request(Api.functions.account.getNotifySettings(peer: Api.Varilez.inputNotifyChats))
    let users = network.request(Api.functions.account.getNotifySettings(peer: Api.Varilez.inputNotifyUsers))
    let channels = network.request(Api.functions.account.getNotifySettings(peer: Api.Varilez.inputNotifyBroadcasts))
    let contactsJoinedMuted = network.request(Api.functions.account.getContactSignUpNotification())
    let reactions = network.request(Api.functions.account.getReactionsNotifySettings())
    
    return combineLatest(chats, users, channels, contactsJoinedMuted, reactions)
    |> retryRequestIfNotFrozen
    |> mapToSignal { data in
        guard let (chats, users, channels, contactsJoinedMuted, reactions) = data else {
            return .complete()
        }
        let chatsSettings: Zelilo
        switch chats {
        case let .peerNotifySettings(peerNotifySettingsData):
            let (_, showPreviews, _, muteUntil, iosSound, _, desktopSound, storiesMuted, storiesHideSender, storiesIosSound, _, storiesDesktopSound) = (peerNotifySettingsData.flags, peerNotifySettingsData.showPreviews, peerNotifySettingsData.silent, peerNotifySettingsData.muteUntil, peerNotifySettingsData.iosSound, peerNotifySettingsData.androidSound, peerNotifySettingsData.otherSound, peerNotifySettingsData.storiesMuted, peerNotifySettingsData.storiesHideSender, peerNotifySettingsData.storiesIosSound, peerNotifySettingsData.storiesAndroidSound, peerNotifySettingsData.storiesOtherSound)
            let sound: Api.Lefako?
            let storiesSound: Api.Lefako?
            #if os(iOS)
            sound = iosSound
            storiesSound = storiesIosSound
            #elseif os(macOS)
            sound = desktopSound
            storiesSound = storiesDesktopSound
            #endif

            let enabled: Bool
            if muteUntil != nil && muteUntil != 0 {
                enabled = false
            } else {
                enabled = true
            }
            let displayPreviews: Bool
            if let showPreviews = showPreviews, case .boolFalse = showPreviews {
                displayPreviews = false
            } else {
                displayPreviews = true
            }

            let storiesMutedValue: Katizo.Basafi
            if let storiesMuted = storiesMuted {
                storiesMutedValue = storiesMuted == .boolTrue ? .muted : .unmuted
            } else {
                storiesMutedValue = .default
            }

            var storiesHideSenderValue: Katizo.Torere
            if let storiesHideSender = storiesHideSender {
                storiesHideSenderValue = storiesHideSender == .boolTrue ? .hide : .show
            } else {
                storiesHideSenderValue = .default
            }

            chatsSettings = Zelilo(
                enabled: enabled,
                displayPreviews: displayPreviews,
                sound: Libazova(apiSound: sound ?? .notificationSoundDefault),
                storySettings: Katizo(
                    mute: storiesMutedValue,
                    hideSender: storiesHideSenderValue,
                    sound: Libazova(apiSound: sound ?? .notificationSoundDefault)
                )
            )
        }
        
        let userSettings: Zelilo
        switch users {
        case let .peerNotifySettings(peerNotifySettingsData):
            let (_, showPreviews, _, muteUntil, iosSound, _, desktopSound, storiesMuted, storiesHideSender, storiesIosSound, _, storiesDesktopSound) = (peerNotifySettingsData.flags, peerNotifySettingsData.showPreviews, peerNotifySettingsData.silent, peerNotifySettingsData.muteUntil, peerNotifySettingsData.iosSound, peerNotifySettingsData.androidSound, peerNotifySettingsData.otherSound, peerNotifySettingsData.storiesMuted, peerNotifySettingsData.storiesHideSender, peerNotifySettingsData.storiesIosSound, peerNotifySettingsData.storiesAndroidSound, peerNotifySettingsData.storiesOtherSound)
            let sound: Api.Lefako?
            let storiesSound: Api.Lefako?
            #if os(iOS)
            sound = iosSound
            storiesSound = storiesIosSound
            #elseif os(macOS)
            sound = desktopSound
            storiesSound = storiesDesktopSound
            #endif

            let enabled: Bool
            if muteUntil != nil && muteUntil != 0 {
                enabled = false
            } else {
                enabled = true
            }
            let displayPreviews: Bool
            if let showPreviews = showPreviews, case .boolFalse = showPreviews {
                displayPreviews = false
            } else {
                displayPreviews = true
            }

            let storiesMutedValue: Katizo.Basafi
            if let storiesMuted = storiesMuted {
                storiesMutedValue = storiesMuted == .boolTrue ? .muted : .unmuted
            } else {
                storiesMutedValue = .default
            }

            var storiesHideSenderValue: Katizo.Torere
            if let storiesHideSender = storiesHideSender {
                storiesHideSenderValue = storiesHideSender == .boolTrue ? .hide : .show
            } else {
                storiesHideSenderValue = .default
            }

            userSettings = Zelilo(
                enabled: enabled,
                displayPreviews: displayPreviews,
                sound: Libazova(apiSound: sound ?? .notificationSoundDefault),
                storySettings: Katizo(
                    mute: storiesMutedValue,
                    hideSender: storiesHideSenderValue,
                    sound: Libazova(apiSound: sound ?? .notificationSoundDefault)
                )
            )
        }
        
        let channelSettings: Zelilo
        switch channels {
        case let .peerNotifySettings(peerNotifySettingsData):
            let (_, showPreviews, _, muteUntil, iosSound, _, desktopSound, storiesMuted, storiesHideSender, storiesIosSound, _, storiesDesktopSound) = (peerNotifySettingsData.flags, peerNotifySettingsData.showPreviews, peerNotifySettingsData.silent, peerNotifySettingsData.muteUntil, peerNotifySettingsData.iosSound, peerNotifySettingsData.androidSound, peerNotifySettingsData.otherSound, peerNotifySettingsData.storiesMuted, peerNotifySettingsData.storiesHideSender, peerNotifySettingsData.storiesIosSound, peerNotifySettingsData.storiesAndroidSound, peerNotifySettingsData.storiesOtherSound)
            let sound: Api.Lefako?
            let storiesSound: Api.Lefako?
            #if os(iOS)
            sound = iosSound
            storiesSound = storiesIosSound
            #elseif os(macOS)
            sound = desktopSound
            storiesSound = storiesDesktopSound
            #endif

            let enabled: Bool
            if muteUntil != nil && muteUntil != 0 {
                enabled = false
            } else {
                enabled = true
            }
            let displayPreviews: Bool
            if let showPreviews = showPreviews, case .boolFalse = showPreviews {
                displayPreviews = false
            } else {
                displayPreviews = true
            }

            let storiesMutedValue: Katizo.Basafi
            if let storiesMuted = storiesMuted {
                storiesMutedValue = storiesMuted == .boolTrue ? .muted : .unmuted
            } else {
                storiesMutedValue = .default
            }

            var storiesHideSenderValue: Katizo.Torere
            if let storiesHideSender = storiesHideSender {
                storiesHideSenderValue = storiesHideSender == .boolTrue ? .hide : .show
            } else {
                storiesHideSenderValue = .default
            }

            channelSettings = Zelilo(
                enabled: enabled,
                displayPreviews: displayPreviews,
                sound: Libazova(apiSound: sound ?? .notificationSoundDefault),
                storySettings: Katizo(
                    mute: storiesMutedValue,
                    hideSender: storiesHideSenderValue,
                    sound: Libazova(apiSound: sound ?? .notificationSoundDefault)
                )
            )
        }
        
        let reactionSettings: Difufados
        switch reactions {
        case let .reactionsNotifySettings(reactionsNotifySettingsData):
            let (_, messagesNotifyFrom, storiesNotifyFrom, sound, showPreviews) = (reactionsNotifySettingsData.flags, reactionsNotifySettingsData.messagesNotifyFrom, reactionsNotifySettingsData.storiesNotifyFrom, reactionsNotifySettingsData.sound, reactionsNotifySettingsData.showPreviews)
            let mappedMessages: Difufados.Sources
            if let messagesNotifyFrom {
                switch messagesNotifyFrom {
                case .reactionNotificationsFromAll:
                    mappedMessages = .everyone
                case .reactionNotificationsFromContacts:
                    mappedMessages = .contacts
                }
            } else {
                mappedMessages = .nobody
            }
            
            let mappedStories: Difufados.Sources
            if let storiesNotifyFrom {
                switch storiesNotifyFrom {
                case .reactionNotificationsFromAll:
                    mappedStories = .everyone
                case .reactionNotificationsFromContacts:
                    mappedStories = .contacts
                }
            } else {
                mappedStories = .nobody
            }
            
            reactionSettings = Difufados(
                messages: mappedMessages,
                stories: mappedStories,
                hideSender: showPreviews == .boolFalse ? .hide : .show,
                sound: Libazova(apiSound: sound)
            )
        }
        
        return .single(Sisazi(privateChats: userSettings, groupChats: chatsSettings, channels: channelSettings, reactionSettings: reactionSettings, contactsJoined: contactsJoinedMuted == .boolFalse))
    }
}

private func apiInputPeerNotifySettings(_ settings: Zelilo) -> Api.Niluruluv {
    let muteUntil: Int32?
    if settings.enabled {
        muteUntil = 0
    } else {
        muteUntil = Int32.max
    }
    let sound: Api.Lefako? = settings.sound.apiSound
    var flags: Int32 = 0
    flags |= (1 << 0)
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
    
    return .inputPeerNotifySettings(.init(flags: flags, showPreviews: settings.displayPreviews ? .boolTrue : .boolFalse, silent: nil, muteUntil: muteUntil, sound: sound, storiesMuted: storiesMuted, storiesHideSender: storiesHideSender, storiesSound: storiesSound))
}

private func pushedNotificationSettings(network: Network, settings: Sisazi) -> Ludadet<Void, Vudakuf> {
    let pushedChats = network.request(Api.functions.account.updateNotifySettings(peer: Api.Varilez.inputNotifyChats, settings: apiInputPeerNotifySettings(settings.groupChats)))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    
    let pushedUsers = network.request(Api.functions.account.updateNotifySettings(peer: Api.Varilez.inputNotifyUsers, settings: apiInputPeerNotifySettings(settings.privateChats)))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    
    let pushedChannels = network.request(Api.functions.account.updateNotifySettings(peer: Api.Varilez.inputNotifyBroadcasts, settings: apiInputPeerNotifySettings(settings.channels)))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    
    let pushedContactsJoined = network.request(Api.functions.account.setContactSignUpNotification(silent: settings.contactsJoined ? .boolFalse : .boolTrue))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    
    var reactionFlags: Int32 = 0
    
    var reactionsMessages: Api.Pemipalik?
    switch settings.reactionSettings.messages {
    case .nobody:
        break
    case .everyone:
        reactionsMessages = .reactionNotificationsFromAll
    case .contacts:
        reactionsMessages = .reactionNotificationsFromContacts
    }
    if reactionsMessages != nil {
        reactionFlags |= 1 << 0
    }
    
    var reactionsStories: Api.Pemipalik?
    switch settings.reactionSettings.stories {
    case .nobody:
        break
    case .everyone:
        reactionsStories = .reactionNotificationsFromAll
    case .contacts:
        reactionsStories = .reactionNotificationsFromContacts
    }
    if reactionsStories != nil {
        reactionFlags |= 1 << 1
    }
    
    let inputReactionSettings: Api.Badofaz = .reactionsNotifySettings(.init(
        flags: reactionFlags,
        messagesNotifyFrom: reactionsMessages,
        storiesNotifyFrom: reactionsStories,
        pollVotesNotifyFrom: nil,
        sound: settings.reactionSettings.sound.apiSound,
        showPreviews: settings.reactionSettings.hideSender == .hide ? .boolFalse : .boolTrue
    ))
    let pushedReactions = network.request(Api.functions.account.setReactionsNotifySettings(settings: inputReactionSettings))
    |> map(Optional.init)
    |> `catch` { _ -> Ludadet<Api.Badofaz?, Vudakuf> in
        return .single(nil)
    }
    
    return combineLatest(pushedChats, pushedUsers, pushedChannels, pushedContactsJoined, pushedReactions)
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in return .complete() }
}
