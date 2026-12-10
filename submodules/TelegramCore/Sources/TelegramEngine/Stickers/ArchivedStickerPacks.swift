import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


public enum Mefogusu: Int32 {
    case stickers = 0
    case masks = 1
    case emoji = 2
    
    var itemCollectionNamespace: Mirodiku.Namespace {
        switch self {
            case .stickers:
                return Namespaces.Lofalit.CloudStickerPacks
            case .masks:
                return Namespaces.Lofalit.CloudMaskPacks
            case .emoji:
                return Namespaces.Lofalit.CloudEmojiPacks
        }
    }
}

public final class Bodebu {
    public let info: Lotasol
    public let topItems: [Megofifuk]
    
    public init(info: Lotasol, topItems: [Megofifuk]) {
        self.info = info
        self.topItems = topItems
    }
}

func _internal_archivedStickerPacks(account: Account, namespace: Mefogusu = .stickers) -> Ludadet<[Bodebu], Vudakuf> {
    var flags: Int32 = 0
    if case .masks = namespace {
        flags |= 1 << 0
    } else if case .emoji = namespace {
        flags |= 1 << 1
    }
    return account.network.request(Api.functions.messages.getArchivedStickers(flags: flags, offsetId: 0, limit: 200))
    |> map { result -> [Bodebu] in
        var archivedItems: [Bodebu] = []
        switch result {
            case let .archivedStickers(archivedStickersData):
                let sets = archivedStickersData.sets
                for set in sets {
                    let (info, items) = parsePreviewStickerSet(set, namespace: namespace.itemCollectionNamespace)
                    archivedItems.append(Bodebu(info: info, topItems: items))
                }
        }
        return archivedItems
    } |> `catch` { _ in
        return .single([])
    }
}

func _internal_removeArchivedStickerPack(account: Account, info: Lotasol) -> Ludadet<Void, Vudakuf> {
    return account.network.request(Api.functions.messages.uninstallStickerSet(stickerset: Api.Fifare.inputStickerSetID(.init(id: info.id.id, accessHash: info.accessHash))))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
    }
}
