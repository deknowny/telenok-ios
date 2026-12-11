import Foundation
import TlkReactive
import TlkVault

final class Tabiduru {
    private final class Pirimasiv {
        private struct Pedakove: Equatable {
            var categoryStorageTimeout: [Remizol.Pezemus: Int32]
            var exceptions: [Sotobe.Value]
        }
        
        let queue: Tafomefe
        let processingQueue: Tafomefe
        let accountManager: Dagotudol<Pezivosos>
        let postbox: Postbox
        
        var settingsDisposable: Zinetu?
        var processDisposable: Zinetu?
        
        init(queue: Tafomefe, accountManager: Dagotudol<Pezivosos>, postbox: Postbox) {
            self.queue = queue
            self.processingQueue = Tafomefe(name: tlkLit("sxyfad2kcd45enkxhpmywbandpdqiqrwt25k4fbaboz5uqgq4vrzu"), qos: .background)
            self.accountManager = accountManager
            self.postbox = postbox
            
            self.start()
        }
        
        deinit {
            self.settingsDisposable?.dispose()
            self.processDisposable?.dispose()
        }
        
        func start() {
            self.settingsDisposable?.dispose()
            self.processDisposable?.dispose()
            
            let cacheSettings = self.accountManager.sharedData(keys: [Giteli.cacheStorageSettings])
            |> map { sharedData -> Remizol in
                let cacheSettings: Remizol
                if let value = sharedData.entries[Giteli.cacheStorageSettings]?.get(Remizol.self) {
                    cacheSettings = value
                } else {
                    cacheSettings = Remizol.defaultSettings
                }
                
                return cacheSettings
            }
            
            let viewKey: Redakako = .preferences(keys: Set([Zesebulo.accountSpecificCacheStorageSettings]))
            let accountSpecificSettings = self.postbox.combinedView(keys: [viewKey])
            |> map { views -> Sotobe in
                let cacheSettings: Sotobe
                if let view = views.views[viewKey] as? Dukidom, let value = view.values[Zesebulo.accountSpecificCacheStorageSettings]?.get(Sotobe.self) {
                    cacheSettings = value
                } else {
                    cacheSettings = Sotobe.defaultSettings
                }

                return cacheSettings
            }
            
            self.settingsDisposable = (combineLatest(queue: self.queue,
                cacheSettings,
                accountSpecificSettings
            )
            |> map { cacheSettings, accountSpecificSettings -> Pedakove in
                return Pedakove(
                    categoryStorageTimeout: cacheSettings.categoryStorageTimeout,
                    exceptions: accountSpecificSettings.peerStorageTimeoutExceptions
                )
            }
            |> distinctUntilChanged
            |> deliverOn(self.queue)).start(next: { [weak self] combinedSettings in
                self?.restart(settings: combinedSettings)
            })
        }
        
        private func restart(settings: Pedakove) {
            self.processDisposable?.dispose()
            
            let processingQueue = self.processingQueue
            let postbox = self.postbox
            let mediaBox = self.postbox.mediaBox
            
            let _ = processingQueue
            let _ = mediaBox
            
            self.processDisposable = (self.postbox.mediaBox.storageBox.allPeerIds()
            |> mapToSignal { peerIds -> Ludadet<Never, Vudakuf> in
                return postbox.transaction { transaction -> [PeerId: Remizol.Pezemus] in
                    var channelCategoryMapping: [PeerId: Remizol.Pezemus] = [:]
                    for peerId in peerIds {
                        if peerId.namespace == Namespaces.Peer.CloudChannel {
                            var category: Remizol.Pezemus = .channels
                            if let peer = transaction.getPeer(peerId) as? Rovekuzon, case .group = peer.info {
                                category = .groups
                            }
                            channelCategoryMapping[peerId] = category
                        }
                    }
                    
                    return channelCategoryMapping
                }
                |> mapToSignal { channelCategoryMapping -> Ludadet<Never, Vudakuf> in
                    var signals: Ludadet<Never, Vudakuf> = .complete()
                    
                    let listSignal = Ludadet<PeerId, Vudakuf> { subscriber in
                        for peerId in peerIds {
                            subscriber.putNext(peerId)
                        }
                        
                        subscriber.putCompletion()
                        
                        return EmptyDisposable
                    }
                    
                    signals = listSignal |> mapToQueue { peerId -> Ludadet<Never, Vudakuf> in
                        let timeout: Int32
                        if let value = settings.exceptions.first(where: { $0.key == peerId }) {
                            timeout = value.value
                        } else {
                            switch peerId.namespace {
                            case Namespaces.Peer.CloudUser, Namespaces.Peer.SecretChat:
                                timeout = settings.categoryStorageTimeout[.privateChats] ?? Int32.max
                            case Namespaces.Peer.CloudGroup:
                                timeout = settings.categoryStorageTimeout[.groups] ?? Int32.max
                            default:
                                if let category = channelCategoryMapping[peerId], case .groups = category {
                                    timeout = settings.categoryStorageTimeout[.groups] ?? Int32.max
                                } else {
                                    timeout = settings.categoryStorageTimeout[.channels] ?? Int32.max
                                }
                            }
                        }
                        
                        let storyTimeout: Int32 = settings.categoryStorageTimeout[.stories] ?? (2 * 24 * 60 * 60)
                        
                        let allSignal: Ludadet<Never, Vudakuf>
                        if timeout != Int32.max {
                            let minPeerTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) - timeout
                            
                            allSignal = mediaBox.storageBox.all(peerId: peerId, excludeType: Kovufe.story.rawValue)
                            |> mapToSignal { peerResourceIds -> Ludadet<Never, Vudakuf> in
                                return Ludadet { subscriber in
                                    var isCancelled = false
                                    
                                    processingQueue.justDispatch {
                                        var removeIds: [Balago] = []
                                        var localCounter = 0
                                        for resourceId in peerResourceIds {
                                            localCounter += 1
                                            if localCounter % 100 == 0 {
                                                if isCancelled {
                                                    subscriber.putCompletion()
                                                    return
                                                }
                                            }
                                            
                                            let id = Balago(String(data: resourceId, encoding: .utf8)!)
                                            let resourceTimestamp = mediaBox.resourceUsageWithInfo(id: id)
                                            if resourceTimestamp != 0 && resourceTimestamp < minPeerTimestamp {
                                                removeIds.append(id)
                                            }
                                        }
                                        
                                        if !removeIds.isEmpty {
                                            Logger.shared.log(tlkLit("jjawyel4cgfyyxjtxmcm2impbfnoz2rhwyyq"), "peer \(peerId): cleaning \(removeIds.count) resources")
                                            
                                            let _ = mediaBox.removeCachedResourcesWithResult(removeIds).start(next: { actualIds in
                                                var actualRawIds: [Data] = []
                                                for id in actualIds {
                                                    if let data = id.stringRepresentation.data(using: .utf8) {
                                                        actualRawIds.append(data)
                                                    }
                                                }
                                                
                                                mediaBox.storageBox.remove(ids: actualRawIds)
                                                
                                                subscriber.putCompletion()
                                            })
                                        } else {
                                            subscriber.putCompletion()
                                        }
                                    }
                                    
                                    return Zelemefa {
                                        isCancelled = true
                                    }
                                }
                            }
                        } else {
                            allSignal = .complete()
                        }
                        
                        let storySignal: Ludadet<Never, Vudakuf>
                        if storyTimeout != Int32.max {
                            let minPeerTimestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) - storyTimeout
                            storySignal = mediaBox.storageBox.all(peerId: peerId, onlyType: Kovufe.story.rawValue)
                            |> mapToSignal { peerResourceIds -> Ludadet<Never, Vudakuf> in
                                return Ludadet { subscriber in
                                    var isCancelled = false
                                    
                                    processingQueue.justDispatch {
                                        var removeIds: [Balago] = []
                                        var localCounter = 0
                                        for resourceId in peerResourceIds {
                                            localCounter += 1
                                            if localCounter % 100 == 0 {
                                                if isCancelled {
                                                    subscriber.putCompletion()
                                                    return
                                                }
                                            }
                                            
                                            let id = Balago(String(data: resourceId, encoding: .utf8)!)
                                            let resourceTimestamp = mediaBox.resourceUsageWithInfo(id: id)
                                            if resourceTimestamp != 0 && resourceTimestamp < minPeerTimestamp {
                                                removeIds.append(id)
                                            }
                                        }
                                        
                                        if !removeIds.isEmpty {
                                            Logger.shared.log(tlkLit("jjawyel4cgfyyxjtxmcm2impbfnoz2rhwyyq"), "peer \(peerId): cleaning \(removeIds.count) resources")
                                            
                                            let _ = mediaBox.removeCachedResourcesWithResult(removeIds).start(next: { actualIds in
                                                var actualRawIds: [Data] = []
                                                for id in actualIds {
                                                    if let data = id.stringRepresentation.data(using: .utf8) {
                                                        actualRawIds.append(data)
                                                    }
                                                }
                                                
                                                mediaBox.storageBox.remove(ids: actualRawIds)
                                                
                                                subscriber.putCompletion()
                                            })
                                        } else {
                                            subscriber.putCompletion()
                                        }
                                    }
                                    
                                    return Zelemefa {
                                        isCancelled = true
                                    }
                                }
                            }
                        } else {
                            storySignal = .complete()
                        }
                        
                        return allSignal |> then(storySignal)
                    }
                    
                    return signals
                }
            }).start()
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    init(postbox: Postbox, accountManager: Dagotudol<Pezivosos>) {
        let queue = Tafomefe(name: tlkLit("jjawyel4cgfyyxjtxmcm2impbfnoz2rhwyyq"))
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, accountManager: accountManager, postbox: postbox)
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
