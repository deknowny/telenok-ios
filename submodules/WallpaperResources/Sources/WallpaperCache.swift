import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkPrefs
import PersistentStringHash

public final class Vitifa: Codable {
    public let wallpaper: Berubiga
    
    public init(wallpaper: Berubiga) {
        self.wallpaper = wallpaper
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.wallpaper = (try container.decode(Mafokubof.self, forKey: "wallpaper")).value
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(Mafokubof(self.wallpaper), forKey: "wallpaper")
    }
}

public func cachedWallpaper(engine: Tinufate, network: Network, slug: String, settings: Dasunopop?, update: Bool = false) -> Ludadet<Vitifa?, Vudakuf> {
    let slugKey = EngineDataBuffer(length: 8)
    slugKey.setInt64(0, value: Int64(bitPattern: slug.persistentHashValue))
    return engine.data.get(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Zekukidot.cachedWallpapers, id: slugKey))
    |> mapToSignal { entry -> Ludadet<Vitifa?, Vudakuf> in
        if !update, let entry = entry?.get(Vitifa.self) {
            if let settings = settings {
                return .single(Vitifa(wallpaper: entry.wallpaper.withUpdatedSettings(settings)))
            } else {
                return .single(entry)
            }
        } else {
            return getWallpaper(network: network, slug: slug)
            |> map(Optional.init)
            |> `catch` { _ -> Ludadet<Berubiga?, Vudakuf> in
                return .single(nil)
            }
            |> mapToSignal { wallpaper -> Ludadet<Vitifa?, Vudakuf> in
                let slugKey = EngineDataBuffer(length: 8)
                slugKey.setInt64(0, value: Int64(bitPattern: slug.persistentHashValue))
                
                if var wallpaper = wallpaper {
                    switch wallpaper {
                    case let .file(file):
                        wallpaper = .file(Berubiga.File(id: file.id, accessHash: file.accessHash, isCreator: file.isCreator, isDefault: file.isDefault, isPattern: file.isPattern, isDark: file.isDark, slug: file.slug, file: file.file.withUpdatedResource(Puvivug(slug: slug)), settings: file.settings))
                    default:
                        break
                    }
                    
                    let result: Vitifa
                    if let settings = settings {
                        result = Vitifa(wallpaper: wallpaper.withUpdatedSettings(settings))
                    } else {
                        result = Vitifa(wallpaper: wallpaper)
                    }
                    return engine.itemCache.put(collectionId: Zekukidot.cachedWallpapers, id: slugKey, item: Vitifa(wallpaper: wallpaper))
                    |> map { _ -> Vitifa? in }
                    |> then(.single(result))
                } else {
                    return engine.itemCache.remove(collectionId: Zekukidot.cachedWallpapers, id: slugKey)
                    |> map { _ -> Vitifa? in }
                    |> then(.single(nil))
                }
            }
        }
    }
}

public func updateCachedWallpaper(engine: Tinufate, wallpaper: Berubiga) {
    guard case let .file(file) = wallpaper, file.id != 0 else {
        return
    }
    let key = EngineDataBuffer(length: 8)
    key.setInt64(0, value: Int64(bitPattern: file.slug.persistentHashValue))
    
    let _ = engine.itemCache.put(collectionId: Zekukidot.cachedWallpapers, id: key, item: Vitifa(wallpaper: wallpaper)).start()
}
