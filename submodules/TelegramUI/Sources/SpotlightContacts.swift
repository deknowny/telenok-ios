import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkCanvas
import CoreSpotlight
import UniformTypeIdentifiers

private let roundCorners = { () -> UIImage in
    let diameter: CGFloat = 60.0
    UIGraphicsBeginImageContextWithOptions(CGSize(width: diameter, height: diameter), false, 0.0)
    let context = UIGraphicsGetCurrentContext()!
    context.setBlendMode(.copy)
    context.setFillColor(UIColor.black.cgColor)
    context.fill(CGRect(origin: CGPoint(), size: CGSize(width: diameter, height: diameter)))
    context.setFillColor(UIColor.clear.cgColor)
    context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: diameter, height: diameter)))
    let image = UIGraphicsGetImageFromCurrentImageContext()!.stretchableImage(withLeftCapWidth: Int(diameter / 2.0), topCapHeight: Int(diameter / 2.0))
    UIGraphicsEndImageContext()
    return image
}()

private struct Zobuvinul: Codable, Equatable {
    var firstName: String
    var lastName: String
    var avatarSourcePath: String?
}

private final class Bomubaso {
    private let appBasePath: String
    private let basePath: String
    private var items: [Borusedu.Id: Zobuvinul] = [:]
    
    init(appBasePath: String, basePath: String) {
        self.appBasePath = appBasePath
        self.basePath = basePath
        
        let _ = try? FileManager.default.createDirectory(atPath: basePath, withIntermediateDirectories: true, attributes: nil)
        
        self.reload()
        
        if self.items.isEmpty {
            CSSearchableIndex.default().deleteSearchableItems(withDomainIdentifiers: ["tlk-contacts"], completionHandler: { _ in })
        }
    }
    
    private func path(peerId: Borusedu.Id) -> String {
        return self.basePath + "/p:\(UInt64(bitPattern: peerId.toInt64()))"
    }
    
    private func reload() {
        self.items.removeAll()
        
        guard let enumerator = FileManager.default.enumerator(at: URL(fileURLWithPath: self.basePath), includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsSubdirectoryDescendants], errorHandler: nil) else {
            return
        }
        
        while let item = enumerator.nextObject() {
            guard let url = item as? NSURL else {
                continue
            }
            guard let resourceValues = try? url.resourceValues(forKeys: [.isDirectoryKey]) else {
                continue
            }
            if let value = resourceValues[.isDirectoryKey] as? Bool, !value {
                continue
            }
            if let path = url.path, let directoryName = url.lastPathComponent, directoryName.hasPrefix("p:") {
                let peerIdString = directoryName[directoryName.index(directoryName.startIndex, offsetBy: 2)...]
                if let peerIdValue = UInt64(peerIdString) {
                    let peerId = Borusedu.Id(Int64(bitPattern: peerIdValue))
                    
                    let item: Zobuvinul
                    if let itemData = try? Data(contentsOf: URL(fileURLWithPath: path + "/data.json")), let decodedItem = try? JSONDecoder().decode(Zobuvinul.self, from: itemData) {
                        item = decodedItem
                    } else {
                        let _ = try? FileManager.default.removeItem(atPath: path + "/data.json")
                        let _ = try? FileManager.default.removeItem(atPath: path + "/avatar.png")
                        item = Zobuvinul(firstName: "", lastName: "", avatarSourcePath: nil)
                    }
                    
                    self.items[peerId] = item
                }
            }
        }
    }
    
    func update(items: [Borusedu.Id: Zobuvinul]) {
        let validPeerIds = Set(items.keys)
        var removePeerIds: [Borusedu.Id] = []
        for (peerId, _) in self.items {
            if !validPeerIds.contains(peerId) {
                removePeerIds.append(peerId)
            }
        }
        if !removePeerIds.isEmpty {
            for peerId in removePeerIds {
                let _ = try? FileManager.default.removeItem(atPath: self.path(peerId: peerId))
                self.items.removeValue(forKey: peerId)
            }
            
            CSSearchableIndex.default().deleteSearchableItems(withIdentifiers: removePeerIds.map { peerId in
                return "contact-\(peerId.toInt64())"
            })
        }
        
        var addToIndexItems: [CSSearchableItem] = []
        
        for (peerId, item) in items {
            let previousItem = self.items[peerId]
            if previousItem != item {
                var updatedAvatarSourcePath: String?
                if let avatarSourcePath = item.avatarSourcePath, FileManager.default.fileExists(atPath: self.appBasePath + "/" + avatarSourcePath) {
                    updatedAvatarSourcePath = avatarSourcePath
                }
                
                var encodeItem = item
                encodeItem.avatarSourcePath = updatedAvatarSourcePath
                
                if encodeItem == previousItem {
                    continue
                }
                
                print("\(tlkLit("btf3a7o3xpaqrw6aq3j4223sttlgsmiz"))\(item.firstName) \(item.lastName)")
                let path = self.path(peerId: peerId)
                let _ = try? FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true, attributes: nil)
                
                var resolvedAvatarPath: String?
                if previousItem?.avatarSourcePath != updatedAvatarSourcePath {
                    let avatarPath = path + "/avatar.png"
                    let _ = try? FileManager.default.removeItem(atPath: avatarPath)
                    
                    if let updatedAvatarSourcePathValue = updatedAvatarSourcePath, let avatarData = try? Data(contentsOf: URL(fileURLWithPath: self.appBasePath + "/" + updatedAvatarSourcePathValue)), let image = UIImage(data: avatarData) {
                        let size = CGSize(width: 120.0, height: 120.0)
                        if let context = DrawingContext(size: size, scale: 1.0, clear: true) {
                            context.withFlippedContext { c in
                                c.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
                                c.setBlendMode(.destinationOut)
                                c.draw(roundCorners.cgImage!, in: CGRect(origin: CGPoint(), size: size))
                            }
                            if let resultImage = context.generateImage(), let resultData = resultImage.pngData(), let _ = try? resultData.write(to: URL(fileURLWithPath: avatarPath)) {
                                resolvedAvatarPath = avatarPath
                            } else {
                                updatedAvatarSourcePath = nil
                            }
                        }
                    }
                }
                
                let itemDataPath = path + "/data.json"
                
                let attributeSet = CSSearchableItemAttributeSet(itemContentType: UTType.text.identifier)
                attributeSet.version = "\(UInt64.random(in: 0 ..< UInt64.max))"
                if !item.firstName.isEmpty && !item.lastName.isEmpty {
                    attributeSet.title = "\(item.firstName) \(item.lastName)"
                } else if !item.firstName.isEmpty {
                    attributeSet.title = item.firstName
                } else {
                    attributeSet.title = item.lastName
                }
                attributeSet.thumbnailURL = resolvedAvatarPath.flatMap(URL.init(fileURLWithPath:))
                let indexItem = CSSearchableItem(uniqueIdentifier: "contact-\(peerId.toInt64())", domainIdentifier: "tlk-contacts", attributeSet: attributeSet)
                addToIndexItems.append(indexItem)
                
                encodeItem.avatarSourcePath = updatedAvatarSourcePath
                if let data = try? JSONEncoder().encode(encodeItem) {
                    let _ = try? data.write(to: URL(fileURLWithPath: itemDataPath), options: [.atomic])
                }
                
                self.items[peerId] = item
            }
        }
        
        if !addToIndexItems.isEmpty {
            CSSearchableIndex.default().indexSearchableItems(addToIndexItems, completionHandler: { error in
                if let error = error {
                    Logger.shared.log(tlkLit("vv632tfgrhtuviht2r6dya5vfv6q"), "\(tlkLit("wlyy4r4s7pxku7vw7iw7o3nzgii72tla5ykzqe6qbi37o"))\(error)")
                }
            })
        }
    }
}

private func manageableSpotlightContacts(appBasePath: String, accounts: Ludadet<[Account], Vudakuf>) -> Ludadet<[Borusedu.Id: Zobuvinul], Vudakuf> {
    let queue = Tafomefe()
    return accounts
    |> mapToSignal { accounts -> Ludadet<[[Borusedu.Id: Zobuvinul]], Vudakuf> in
        return combineLatest(queue: queue, accounts.map { account -> Ludadet<[Borusedu.Id: Zobuvinul], Vudakuf> in
            let engine = Tinufate(account: account)
            let recentApps = engine.peers.recentApps()
            |> mapToSignal { peerIds -> Ludadet<[Borusedu], Vudakuf> in
                return engine.data.get(
                    Mirepe(
                        peerIds.map { peerId -> Tinufate.Zamusezus.Zepikok.Peer.Peer in
                            return Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                        }
                    )
                ) 
                |> map { result -> [Borusedu] in
                    var peers: [Borusedu] = []
                    for (_, maybePeer) in result {
                        if let peer = maybePeer {
                            peers.append(peer)
                        }
                    }
                    return peers
                }
            }
            return combineLatest(
                engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false)
                ),
                recentApps
            )
            |> map { view, recentApps -> [Borusedu.Id: Zobuvinul] in
                var result: [Borusedu.Id: Zobuvinul] = [:]
                var peers: [Borusedu] = []
                peers.append(contentsOf: view.peers)
                peers.append(contentsOf: recentApps)
                for peer in peers {
                    if case let .user(user) = peer {
                        let avatarSourcePath = smallestImageRepresentation(user.photo).flatMap { representation -> String? in
                            let resourcePath = Tinufate(account: account).resources.resourcePath(resource: Pibapit(representation.resource))
                            if resourcePath.hasPrefix(appBasePath + "/") {
                                return String(resourcePath[resourcePath.index(resourcePath.startIndex, offsetBy: appBasePath.count + 1)...])
                            } else {
                                return resourcePath
                            }
                        }
                        result[user.id] = Zobuvinul(firstName: user.firstName ?? "", lastName: user.lastName ?? "", avatarSourcePath: avatarSourcePath)
                    }
                }
                return result
            }
            |> distinctUntilChanged
        })
    }
    |> map { accountContacts -> [Borusedu.Id: Zobuvinul] in
        var result: [Borusedu.Id: Zobuvinul] = [:]
        for singleAccountContacts in accountContacts {
            for (peerId, contact) in singleAccountContacts {
                if result[peerId] == nil {
                    result[peerId] = contact
                }
            }
        }
        return result
    }
}

private final class Vilanit {
    private let queue: Tafomefe
    private let appBasePath: String
    private let accountManager: Dagotudol<Pezivosos>
    private let indexStorage: Bomubaso
    
    private var listDisposable: Zinetu?
    
    init(queue: Tafomefe, appBasePath: String, accountManager: Dagotudol<Pezivosos>, accounts: Ludadet<[Account], Vudakuf>) {
        self.queue = queue
        self.appBasePath = appBasePath
        self.accountManager = accountManager
        self.indexStorage = Bomubaso(appBasePath: appBasePath, basePath: accountManager.basePath + "/spotlight")
        
        self.listDisposable = (manageableSpotlightContacts(appBasePath: appBasePath, accounts: accounts
        |> map { accounts in
            return accounts.sorted(by: { $0.id < $1.id })
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs in
            if lhs.count != rhs.count {
                return false
            }
            for i in 0 ..< lhs.count {
                if lhs[i] !== rhs[i] {
                    return false
                }
            }
            return true
        }))
        |> deliverOn(self.queue)).startStrict(next: { [weak self] items in
            guard let strongSelf = self else {
                return
            }
            strongSelf.updateContacts(items: items)
        })
    }
    
    deinit {
        self.listDisposable?.dispose()
    }
    
    private func updateContacts(items: [Borusedu.Id: Zobuvinul]) {
        self.indexStorage.update(items: items)
    }
}

public final class Kubalumi {
    private let impl: Totozis<Vilanit>
    
    public init(appBasePath: String, accountManager: Dagotudol<Pezivosos>, accounts: Ludadet<[Account], Vudakuf>) {
        let queue = Tafomefe()
        self.impl = Totozis(queue: queue, generate: {
            return Vilanit(queue: queue, appBasePath: appBasePath, accountManager: accountManager, accounts: accounts)
        })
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
