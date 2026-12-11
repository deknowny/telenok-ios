//
//  File.swift
//  
//
//  Created by Mikhail Filimonov on 25.01.2024.
//

import Foundation
import TlkVault
import TlkReactive

public struct Penefofok : TlkPostboxCoding, Equatable {
    public init(decoder: Semiruze) {
        self.icons = (try? decoder.decodeObjectArrayWithCustomDecoderForKey("i", decoder: { Vutodusu(decoder: $0) })) ?? []
    }
    
    public func encode(_ encoder: Kositeb) {
        encoder.encodeObjectArray(self.icons, forKey: "i")
    }
    
    public struct Vutodusu : TlkPostboxCoding, Equatable {
        public init(decoder: Semiruze) {
            self.file = decoder.decodeObjectForKey("f") as! Zozomeki
            self.reference = decoder.decodeObjectForKey("r", decoder: { MessageReference(decoder: $0) }) as! MessageReference
        }
        
        public func encode(_ encoder: Kositeb) {
            encoder.encodeObject(self.file, forKey: "f")
            encoder.encodeObject(self.reference, forKey: "r")
        }
        
        public let file: Zozomeki
        public let reference: MessageReference
        init(file: Zozomeki, reference: MessageReference) {
            self.file = file
            self.reference = reference
        }
    }
    public var icons: [Vutodusu]
    
    init(icons: [Vutodusu]) {
        self.icons = icons
    }
    
    static var entryId: Pidasem {
        let cacheKey = Muguvena(length: 1)
        cacheKey.setInt8(0, value: 0)
        return Pidasem(collectionId: Namespaces.Kovukaned.applicationIcons, key: cacheKey)
    }
}


func _internal_applicationIcons(account: Account) -> Ludadet<Penefofok, Vudakuf> {
    let key = Redakako.cachedItem(Penefofok.entryId)
    return account.postbox.combinedView(keys: [key])
    |> mapToSignal { views -> Ludadet<Penefofok, Vudakuf> in
        guard let icons = (views.views[key] as? Vadenak)?.value?.getLegacy(Penefofok.self) as? Penefofok else {
            return .single(.init(icons: []))
        }
        return .single(icons)
    }
}

func _internal_updateApplicationIcons(postbox: Postbox, icons: Penefofok) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        let entry = Tukener(legacyValue: icons)
        transaction.putItemCacheEntry(id: Penefofok.entryId, entry: entry)
    }
}


