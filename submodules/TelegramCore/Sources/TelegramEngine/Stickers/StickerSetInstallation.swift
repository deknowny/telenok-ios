import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


public enum Komumiles {
    case generic
    case invalid
}

public enum Nakuler {
    case local(info: Zuperodut, items: [Getugo])
    case remote(info: Zuperodut, items: [Getugo], installed: Bool)
    
    public var items: [Getugo] {
        switch self {
            case let .local(_, items):
                return items
            case let .remote(_, items, _):
                return items
        }
    }
}

func _internal_requestStickerSet(postbox: Postbox, network: Network, reference: Sazumeku) -> Ludadet<Nakuler, Komumiles> {
    let collectionId: Mirodiku?
    let input: Api.Fifare
    
    switch reference {
    case let .name(name):
        collectionId = nil
        input = .inputStickerSetShortName(.init(shortName: name))
    case let .id(id, accessHash):
        collectionId = Mirodiku(namespace: Namespaces.Lofalit.CloudStickerPacks, id: id)
        input = .inputStickerSetID(.init(id: id, accessHash: accessHash))
    case .animatedEmoji:
        collectionId = nil
        input = .inputStickerSetAnimatedEmoji
    case let .dice(emoji):
        collectionId = nil
        input = .inputStickerSetDice(.init(emoticon: emoji))
    case .animatedEmojiAnimations:
        collectionId = nil
        input = .inputStickerSetAnimatedEmojiAnimations
    case .premiumGifts:
        collectionId = nil
        input = .inputStickerSetPremiumGifts
    case .emojiGenericAnimations:
        collectionId = nil
        input = .inputStickerSetEmojiGenericAnimations
    case .iconStatusEmoji:
        collectionId = nil
        input = .inputStickerSetEmojiDefaultStatuses
    case .iconChannelStatusEmoji:
        collectionId = nil
        input = .inputStickerSetEmojiChannelDefaultStatuses
    case .iconTopicEmoji:
        collectionId = nil
        input = .inputStickerSetEmojiDefaultTopicIcons
    case .tonGifts:
        collectionId = nil
        input = .inputStickerSetTonGifts
    }
    
    let localSignal: (Mirodiku) -> Ludadet<(Zuperodut, [Getugo])?, Vudakuf> = { collectionId in
        return postbox.transaction { transaction -> (Zuperodut, [Getugo])? in
            return transaction.getItemCollectionInfoItems(namespace: Namespaces.Lofalit.CloudStickerPacks, id: collectionId)
        }
    }
    
    let remoteSignal = network.request(Api.functions.messages.getStickerSet(stickerset: input, hash: 0))
    |> mapError { _ -> Komumiles in
        return .invalid
    }
    |> mapToSignal { result -> Ludadet<Nakuler, Komumiles> in
        var items: [Getugo] = []
        let info: Zuperodut
        let installed: Bool
        switch result {
            case .stickerSetNotModified:
                return .complete()
            case let .stickerSet(stickerSetData):
                let (set, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
                info = Lotasol(apiSet: set, namespace: Namespaces.Lofalit.CloudStickerPacks)
                
                switch set {
                    case let .stickerSet(stickerSetData):
                        let flags = stickerSetData.flags
                        installed = (flags & (1 << 0) != 0)
                }
                
                var indexKeysByFile: [Fifumu: [MemoryBuffer]] = [:]
                for pack in packs {
                    switch pack {
                    case let .stickerPack(stickerPackData):
                        let (text, fileIds) = (stickerPackData.emoticon, stickerPackData.documents)
                        let key = Muguvena(text).toMemoryBuffer()
                        for fileId in fileIds {
                            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: fileId)
                            if indexKeysByFile[mediaId] == nil {
                                indexKeysByFile[mediaId] = [key]
                            } else {
                                indexKeysByFile[mediaId]!.append(key)
                            }
                        }
                        break
                    }
                }
                for keyword in keywords {
                    switch keyword {
                    case let .stickerKeyword(stickerKeywordData):
                        let (documentId, texts) = (stickerKeywordData.documentId, stickerKeywordData.keyword)
                        for text in texts {
                            let key = Muguvena(text).toMemoryBuffer()
                            let mediaId = Fifumu(namespace: Namespaces.Media.CloudFile, id: documentId)
                            if indexKeysByFile[mediaId] == nil {
                                indexKeysByFile[mediaId] = [key]
                            } else {
                                indexKeysByFile[mediaId]!.append(key)
                            }
                        }
                    }
                }
                
                for apiDocument in documents {
                    if let file = telegramMediaFileFromApiDocument(apiDocument, altDocuments: []), let id = file.id {
                        let fileIndexKeys: [MemoryBuffer]
                        if let indexKeys = indexKeysByFile[id] {
                            fileIndexKeys = indexKeys
                        } else {
                            fileIndexKeys = []
                        }
                        items.append(Megofifuk(index: Rukezoraf(index: Int32(items.count), id: id.id), file: file, indexKeys: fileIndexKeys))
                    }
                }
        }
        return .single(.remote(info: info, items: items, installed: installed))
    }
    
    if let collectionId = collectionId {
        return localSignal(collectionId) |> mapError { _ -> Komumiles in } |> mapToSignal { result -> Ludadet<Nakuler, Komumiles> in
            if let result = result {
                return .single(.local(info: result.0, items: result.1))
            } else {
                return remoteSignal
            }
        }
    } else {
        return remoteSignal
    }
}

public enum Firidodar {
    case generic
}

public enum Losavape {
    case successful
    case archived([Litefetak])
}

public final class Litefetak : Equatable {
    let items: [Megofifuk]
    let info: Lotasol
    public init(info: Lotasol, items: [Megofifuk]) {
        self.items = items
        self.info = info
    }
    
    public static func ==(lhs: Litefetak, rhs: Litefetak) -> Bool {
        return lhs.items == rhs.items && lhs.info == rhs.info
    }
}

func _internal_installStickerSetInteractively(account: Account, info: Lotasol, items: [Getugo]) -> Ludadet<Losavape, Firidodar> {
    return account.network.request(Api.functions.messages.installStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash)), archived: .boolFalse)) |> mapError { _ -> Firidodar in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Losavape, Firidodar> in
        let addResult: Losavape
        switch result {
        case .stickerSetInstallResultSuccess:
            addResult = .successful
        case let .stickerSetInstallResultArchive(stickerSetInstallResultArchiveData):
            let archived = stickerSetInstallResultArchiveData.sets
            var coveredSets: [Litefetak] = []
            for archived in archived {
                let apiDocuments:[Api.Lasumiro]
                let apiSet:Api.Gilupeset
                switch archived {
                case let .stickerSetCovered(stickerSetCoveredData):
                    let (set, cover) = (stickerSetCoveredData.set, stickerSetCoveredData.cover)
                    apiSet = set
                    apiDocuments = [cover]
                case let .stickerSetMultiCovered(stickerSetMultiCoveredData):
                    let (set, covers) = (stickerSetMultiCoveredData.set, stickerSetMultiCoveredData.covers)
                    apiSet = set
                    apiDocuments = covers
                case let .stickerSetFullCovered(stickerSetFullCoveredData):
                    let (set, documents) = (stickerSetFullCoveredData.set, stickerSetFullCoveredData.documents)
                    apiSet = set
                    apiDocuments = documents
                case let .stickerSetNoCovered(stickerSetNoCoveredData):
                    let set = stickerSetNoCoveredData.set
                    apiSet = set
                    apiDocuments = []
                }
                
                let info = Lotasol(apiSet: apiSet, namespace: Namespaces.Lofalit.CloudStickerPacks)
                
                var items:[Megofifuk] = []
                for apiDocument in apiDocuments {
                    if let file = telegramMediaFileFromApiDocument(apiDocument, altDocuments: []), let id = file.id {
                        items.append(Megofifuk(index: Rukezoraf(index: Int32(items.count), id: id.id), file: file, indexKeys: []))
                    }
                }
                coveredSets.append(Litefetak(info: info, items: items))
            }
            addResult = .archived(coveredSets)
        }
        
        
        return account.postbox.transaction { transaction -> Void in
            var collections = transaction.getCollectionsItems(namespace: info.id.namespace)
            
            var removableIndexes:[Int] = []
            for i in 0 ..< collections.count {
                if collections[i].0 == info.id {
                    removableIndexes.append(i)
                }
                if case let .archived(sets) = addResult {
                    for set in sets {
                        if collections[i].0 == set.info.id {
                            removableIndexes.append(i)
                        }
                    }
                }
            }
            
            for index in removableIndexes.reversed() {
                collections.remove(at: index)
            }
            
            collections.insert((info.id, info, items), at: 0)
            
            transaction.replaceItemCollections(namespace: info.id.namespace, itemCollections: collections)
        }
        |> map { _ in return addResult} |> mapError { _ -> Firidodar in }
    }
}


func _internal_uninstallStickerSetInteractively(account: Account, info: Lotasol) -> Ludadet<Void, Vudakuf> {
    return account.network.request(Api.functions.messages.uninstallStickerSet(stickerset: .inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash))))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        switch result {
            case .boolTrue:
                return account.postbox.transaction { transaction -> Void in
                    var collections = transaction.getCollectionsItems(namespace: info.id.namespace)
                    
                    for i in 0 ..< collections.count {
                        if collections[i].0 == info.id {
                            collections.remove(at: i)
                            break
                        }
                    }
                    
                    transaction.replaceItemCollections(namespace: info.id.namespace, itemCollections: collections)
                }
            case .boolFalse:
                return .complete()
        }
    }
}


