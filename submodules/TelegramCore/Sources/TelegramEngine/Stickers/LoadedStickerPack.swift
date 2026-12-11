import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

extension Sazumeku {
    init(_ stickerPackInfo: Lotasol) {
        self = .id(id: stickerPackInfo.id.id, accessHash: stickerPackInfo.accessHash)
    }
    
    var apiInputStickerSet: Api.Fifare {
        switch self {
        case let .id(id, accessHash):
            return .inputStickerSetID(.init(id: id, accessHash: accessHash))
        case let .name(name):
            return .inputStickerSetShortName(.init(shortName: name))
        case .animatedEmoji:
            return .inputStickerSetAnimatedEmoji
        case let .dice(emoji):
            return .inputStickerSetDice(.init(emoticon: emoji))
        case .animatedEmojiAnimations:
            return .inputStickerSetAnimatedEmojiAnimations
        case .premiumGifts:
            return .inputStickerSetPremiumGifts
        case .emojiGenericAnimations:
            return .inputStickerSetEmojiGenericAnimations
        case .iconStatusEmoji:
            return .inputStickerSetEmojiDefaultStatuses
        case .iconChannelStatusEmoji:
            return .inputStickerSetEmojiChannelDefaultStatuses
        case .iconTopicEmoji:
            return .inputStickerSetEmojiDefaultTopicIcons
        case .tonGifts:
            return .inputStickerSetTonGifts
        }
    }
}

public enum Gasutine {
    case fetching
    case none
    case result(info: Lotasol.Accessor, items: [Megofifuk], installed: Bool)
}

func updatedRemoteStickerPack(postbox: Postbox, network: Network, reference: Sazumeku) -> Ludadet<(Lotasol, [Megofifuk])?, Vudakuf> {
    return network.request(Api.functions.messages.getStickerSet(stickerset: reference.apiInputStickerSet, hash: 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Fosikibit?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk])?, Vudakuf> in
            guard let result = result else {
                return .single(nil)
            }
            
            let info: Lotasol
            var items: [Megofifuk] = []
            switch result {
            case .stickerSetNotModified:
                return .complete()
            case let .stickerSet(stickerSetData):
                let (set, packs, keywords, documents) = (stickerSetData.set, stickerSetData.packs, stickerSetData.keywords, stickerSetData.documents)
                let namespace: Mirodiku.Namespace
                switch set {
                    case let .stickerSet(stickerSetData):
                        let flags = stickerSetData.flags
                        if (flags & (1 << 3)) != 0 {
                            namespace = Namespaces.Lofalit.CloudMaskPacks
                        } else if (flags & (1 << 7)) != 0 {
                            namespace = Namespaces.Lofalit.CloudEmojiPacks
                        } else {
                            namespace = Namespaces.Lofalit.CloudStickerPacks
                        }
                }
                info = Lotasol(apiSet: set, namespace: namespace)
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
            
            return postbox.transaction { transaction -> (Lotasol, [Megofifuk])? in
                if transaction.getItemCollectionInfo(collectionId: info.id) != nil {
                    transaction.replaceItemCollectionItems(collectionId: info.id, items: items)
                }
                cacheStickerPack(transaction: transaction, info: info, items: items)
                
                return (info, items)
            }
        }
}

func _internal_loadedStickerPack(postbox: Postbox, network: Network, reference: Sazumeku, forceActualized: Bool, ignoreCache: Bool = false) -> Ludadet<Gasutine, Vudakuf> {
    return _internal_cachedStickerPack(postbox: postbox, network: network, reference: reference, forceRemote: forceActualized)
    |> map { result -> Gasutine in
        switch result {
            case .none:
                return .none
            case .fetching:
                return .fetching
            case let .result(info, items, installed):
                return .result(info: info, items: items, installed: installed)
        }
    }
}

/// Emits exactly once: the first `.result`, or nil. A pack its owner deleted loads as `.none`
/// and an emoji can name no pack at all, so waiting for a `.result` alone never ends for them.
func _internal_customEmojiPack(file: Zozomeki, loadPack: (Sazumeku) -> Ludadet<Gasutine, Vudakuf>) -> Ludadet<Gasutine?, Vudakuf> {
    var packReference: Sazumeku?
    for attribute in file.attributes {
        if case let .CustomEmoji(_, _, _, reference) = attribute {
            packReference = reference
            break
        }
    }
    guard let packReference else {
        return .single(nil)
    }
    return (loadPack(packReference)
    |> filter { pack in
        if case .fetching = pack {
            return false
        } else {
            return true
        }
    }
    |> map { pack -> Gasutine? in
        if case .result = pack {
            return pack
        } else {
            return nil
        }
    }
    |> then(.single(nil)))
    |> take(1)
}
