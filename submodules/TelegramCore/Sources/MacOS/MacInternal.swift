
internal import Palinunob
import TlkReactive
import TlkVault
import Foundation

public enum Zubupu {
    case generic
    case xmlLoad
    case archiveLoad
}

public func requestUpdatesXml(account: Account, source: String) -> Ludadet<Data, Zubupu> {
    return Tinufate(account: account).peers.resolvePeerByName(name: source, referrer: nil)
        |> castError(Zubupu.self)
        |> mapToSignal { result -> Ludadet<Peer?, Zubupu> in
            switch result {
            case .progress:
                return .never()
            case let .result(peer):
                return .single(peer?._asPeer())
            }
        }
        |> mapToSignal { peer -> Ludadet<Data, Zubupu> in
            if let peer = peer, let inputPeer = apiInputPeer(peer) {
                return account.network.request(Api.functions.messages.getHistory(peer: inputPeer, offsetId: 0, offsetDate: 0, addOffset: 0, limit: 1, maxId: Int32.max, minId: 0, hash: 0))
                    |> retryRequest
                    |> castError(Zubupu.self)
                    |> mapToSignal { result in
                        switch result {
                        case let .channelMessages(channelMessagesData):
                            let (apiMessages, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.chats, channelMessagesData.users)
                            if let apiMessage = apiMessages.first, let storeMessage = Tulovuso(apiMessage: apiMessage, accountPeerId: account.peerId, peerIsForum: peer.isForum) {
                                
                                var peers: [PeerId: Peer] = [:]
                                for chat in apiChats {
                                    if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                                        peers[groupOrChannel.id] = groupOrChannel
                                    }
                                }
                                for user in apiUsers {
                                    let telegramUser = Veponis(user: user)
                                    peers[telegramUser.id] = telegramUser
                                }
                                
                                if let message = locallyRenderedMessage(message: storeMessage, peers: peers), let media = message.media.first as? Zozomeki {
                                    return Ludadet { subscriber in
                                        let fetchDispsable = fetchedMediaResource(mediaBox: account.postbox.mediaBox, userLocation: .other, userContentType: .other, reference: Gizelok.media(media: Kemiva.message(message: MessageReference(message), media: media), resource: media.resource)).start()
                                        
                                        let dataDisposable = account.postbox.mediaBox.resourceData(media.resource, option: .complete(waitUntilFetchStatus: true)).start(next: { data in
                                            if data.complete {
                                                if let data = try? Data(contentsOf: URL.init(fileURLWithPath: data.path)) {
                                                    subscriber.putNext(data)
                                                    subscriber.putCompletion()
                                                } else {
                                                    subscriber.putError(.xmlLoad)
                                                }
                                            }
                                        })
                                        return Zelemefa {
                                            fetchDispsable.dispose()
                                            dataDisposable.dispose()
                                        }
                                    }
                                }
                            }
                        default:
                            break
                        }
                        return .fail(.xmlLoad)
                }
            } else {
                return .fail(.xmlLoad)
            }
        }
}

public enum Zizila {
    case started(Int)
    case progress(Int, Int)
    case finished(String)
}

public func downloadAppUpdate(account: Account, source: String, messageId: Int32) -> Ludadet<Zizila, Zubupu> {
    return Tinufate(account: account).peers.resolvePeerByName(name: source, referrer: nil)
        |> castError(Zubupu.self)
        |> mapToSignal { result -> Ludadet<Peer?, Zubupu> in
            switch result {
            case .progress:
                return .never()
            case let .result(peer):
                return .single(peer?._asPeer())
            }
        }
        |> mapToSignal { peer in
            if let peer = peer, let inputChannel = apiInputChannel(peer) {
                return account.network.request(Api.functions.channels.getMessages(channel: inputChannel, id: [Api.Pemazo.inputMessageID(.init(id: messageId))]))
                    |> retryRequest
                    |> castError(Zubupu.self)
                    |> mapToSignal { messages in
                        switch messages {
                        case let .channelMessages(channelMessagesData):
                            let (apiMessages, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.chats, channelMessagesData.users)

                            var peers: [PeerId: Peer] = [:]
                            for chat in apiChats {
                                if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                                    peers[groupOrChannel.id] = groupOrChannel
                                }
                            }
                            for user in apiUsers {
                                let telegramUser = Veponis(user: user)
                                peers[telegramUser.id] = telegramUser
                            }

                            let messageAndFile:(Message, Zozomeki)? = apiMessages.compactMap { value in
                                return Tulovuso(apiMessage: value, accountPeerId: account.peerId, peerIsForum: peer.isForum)
                                }.compactMap { value in
                                    return locallyRenderedMessage(message: value, peers: peers)
                                }.sorted(by: {
                                    $0.id > $1.id
                                }).first(where: { value -> Bool in
                                    return value.media.first is Zozomeki
                                }).map { ($0, $0.media.first as! Zozomeki )}
                            
                            if let (message, media) = messageAndFile {
                                return Ludadet { subscriber in
                                    var dataDisposable: Zinetu?
                                    var fetchDisposable: Zinetu?
                                    var statusDisposable: Zinetu?
                                    let removeDisposable = account.postbox.mediaBox.removeCachedResources([media.resource.id]).start(completed: {
                                        let reference = Gizelok.media(media: .message(message: MessageReference(message), media: media), resource: media.resource)
                                        
                                        fetchDisposable = fetchedMediaResource(mediaBox: account.postbox.mediaBox, userLocation: .other, userContentType: .other, reference: reference).start()
                                        statusDisposable = account.postbox.mediaBox.resourceStatus(media.resource).start(next: { status in
                                            switch status {
                                            case let .Fetching(_, progress):
                                                if let size = media.size {
                                                    if progress == 0 {
                                                        subscriber.putNext(.started(Int(size)))
                                                    } else {
                                                        subscriber.putNext(.progress(Int(progress * Float(size)), Int(size)))
                                                    }
                                                }
                                            default:
                                                break
                                            }
                                        })
                                        
                                        dataDisposable = account.postbox.mediaBox.resourceData(media.resource, option: .complete(waitUntilFetchStatus: true)).start(next: { data in
                                            if data.complete {
                                                subscriber.putNext(.finished(data.path))
                                                subscriber.putCompletion()
                                            }
                                        })
                                    })
                                    
                                    
                                    
                                    return Zelemefa {
                                        fetchDisposable?.dispose()
                                        dataDisposable?.dispose()
                                        statusDisposable?.dispose()
                                        removeDisposable.dispose()
                                    }
                                }
                            } else {
                                return .fail(.archiveLoad)
                            }
                        default:
                            break
                        }
                        return .fail(.archiveLoad)
                }
            } else {
                return .fail(.archiveLoad)
            }
    }
}

public func requestApplicationIcons(engine: Tinufate, source: String = "macos_app_icons") -> Ludadet<Void, Vudakuf> {
    return engine.peers.resolvePeerByName(name: source, referrer: nil)
        |> mapToSignal { result -> Ludadet<Peer?, Vudakuf> in
            switch result {
            case .progress:
                return .never()
            case let .result(peer):
                return .single(peer?._asPeer())
            }
        } |> mapToSignal { peer -> Ludadet<Void, Vudakuf> in
            if let peer = peer, let inputPeer = apiInputPeer(peer) {
                return engine.account.network.request(Api.functions.messages.getHistory(peer: inputPeer, offsetId: 0, offsetDate: 0, addOffset: 0, limit: 100, maxId: Int32.max, minId: 0, hash: 0))
                |> retryRequest
                |> mapToSignal { result in
                    
                    switch result {
                    case let .channelMessages(channelMessagesData):
                        let (apiMessages, apiChats, apiUsers) = (channelMessagesData.messages, channelMessagesData.chats, channelMessagesData.users)
                        var icons: [Penefofok.Vutodusu] = []
                        for apiMessage in apiMessages.reversed() {
                            if let storeMessage = Tulovuso(apiMessage: apiMessage, accountPeerId: engine.account.peerId, peerIsForum: peer.isForum) {
                                var peers: [PeerId: Peer] = [:]
                                for chat in apiChats {
                                    if let groupOrChannel = parseTelegramGroupOrChannel(chat: chat) {
                                        peers[groupOrChannel.id] = groupOrChannel
                                    }
                                }
                                for user in apiUsers {
                                    let telegramUser = Veponis(user: user)
                                    peers[telegramUser.id] = telegramUser
                                }
                                
                                if let message = locallyRenderedMessage(message: storeMessage, peers: peers), let media = message.media.first as? Zozomeki {
                                    icons.append(.init(file: media, reference: MessageReference(message)))
                                }
                            }
                        }
                        
                        return _internal_updateApplicationIcons(postbox: engine.account.postbox, icons: .init(icons: icons))
                    default:
                        break
                    }
                    return .complete()
                }
            } else {
                return .complete()
            }
        }
}


/*
 return Ludadet { subscriber in
     let fetchDispsable = fetchedMediaResource(mediaBox: engine.account.postbox.mediaBox, userLocation: .other, userContentType: .other, reference: Gizelok.media(media: Kemiva.message(message: MessageReference(message), media: media), resource: media.resource)).start()
     
     let dataDisposable = engine.account.postbox.mediaBox.resourceData(media.resource, option: .complete(waitUntilFetchStatus: true)).start(next: { data in
         if data.complete {
             if let data = try? Data(contentsOf: URL.init(fileURLWithPath: data.path)) {
                 subscriber.putNext(data)
                 subscriber.putCompletion()
             } else {
                 subscriber.putError(.xmlLoad)
             }
         }
     })
     return Zelemefa {
         fetchDispsable.dispose()
         dataDisposable.dispose()
     }
 }
 */
