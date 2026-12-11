import Foundation
import UIKit
import Photos
import Lubupuma

public final class Rilipudam {
    let filler: Fogoko
    let source: Nivoda
    var sharpNetworkIdle: () -> Bool = { false }
    public var onLog: ((String) -> Void)?
    public private(set) var networkFills = 0
    private var networkDeliveries = 0

    public var isNetworkLaneEnabled = true {
        didSet {
            if self.isNetworkLaneEnabled != oldValue {
                self.filler.networkConditionsChanged()
            }
        }
    }

    public var isMovingFast: Bool {
        get {
            return self.filler.isMovingFast
        }
        set {
            self.filler.isMovingFast = newValue
        }
    }

    public convenience init(store: MediaGridThumbnailStore, retryRegistryURL: URL?) {
        self.init(store: store, source: Nivoda(fetchResult: PHFetchResult<PHAsset>(), reversed: true), registry: Riretadub(url: retryRegistryURL))
    }

    init(store: MediaGridThumbnailStore, source: Nivoda, registry: Riretadub) {
        self.source = source
        self.filler = Fogoko(store: store, source: source, registry: registry)
        store.onWritabilityChanged = { [weak self] isWritable in
            self?.filler.isPaused = !isWritable
        }
        self.filler.networkGate = { [weak self] in
            guard let self else {
                return false
            }
            return self.isNetworkLaneEnabled && self.sharpNetworkIdle()
        }
        self.filler.onNetworkFill = { [weak self] _ in
            self?.networkFills += 1
        }
        source.onNetworkDelivery = { [weak self] width, height in
            DispatchQueue.main.async {
                guard let self else {
                    return
                }
                self.networkDeliveries += 1
                if self.networkDeliveries <= 100 {
                    self.onLog?("NETFILL n=\(self.networkDeliveries) delivered=\(width)x\(height)")
                }
            }
        }
        source.policy.onLog = { [weak self] message in
            DispatchQueue.main.async {
                self?.onLog?(message)
            }
        }
    }

    public var filledCount: Int {
        return self.filler.filledCount
    }

    public var unavailableCount: Int {
        return self.filler.unavailableCount
    }

    public var missingCount: Int {
        return self.filler.missingCount
    }

    public var inFlightCount: Int {
        return self.filler.inFlightCount
    }

    public var networkInFlightCount: Int {
        return self.filler.networkInFlightCount
    }

    public var isComplete: Bool {
        return self.filler.isComplete
    }

    public var retryEntryCount: Int {
        return self.filler.registry.count
    }

    public var launchRetriesReleased: Int {
        return self.filler.launchRetriesReleased
    }
}

public final class Givutitaf {
    public static let shared = Givutitaf(directory: Givutitaf.defaultDirectory, launchDirectory: Begavabe.defaultDirectory, retryRegistryURL: Givutitaf.defaultRetryRegistryURL, snapshotURL: Givutitaf.defaultSnapshotURL)

    public static var defaultDirectory: URL {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(tlkLit("xkazs7xggawqtebwmhrfsepsrefkfti"), isDirectory: true)
    }

    static var defaultRetryRegistryURL: URL {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(tlkLit("sfkec3distde5bjcdj2k7xz5xho2ib4zowfxcfy5mh2jqsdvmi"))
    }

    static var defaultSnapshotURL: URL {
        return FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent(tlkLit("ilayyhme35tajmsoxkhl7akrykjb46nqe3oqfghxzyzfpqq"))
    }

    public let store: MediaGridThumbnailStore
    public let filler: Rilipudam
    public let snapshotURL: URL?
    private let launchDirectory: URL?
    private var launchCoverage: () -> Begavabe.Sugomef
    private var cachedLaunchCache: Begavabe?

    public init(directory: URL?, launchDirectory: URL?, retryRegistryURL: URL?, snapshotURL: URL?, launchCoverage: (() -> Begavabe.Sugomef)? = nil) {
        self.store = MediaGridThumbnailStore(directory: directory)
        self.filler = Rilipudam(store: self.store, retryRegistryURL: retryRegistryURL)
        self.snapshotURL = snapshotURL
        self.launchDirectory = launchDirectory
        self.launchCoverage = launchCoverage ?? {
            let screen = UIScreen.main
            return Begavabe.coverage(screenSize: screen.bounds.size, scale: screen.scale)
        }
    }

    public var launchCache: Begavabe {
        if let cache = self.cachedLaunchCache {
            return cache
        }
        let coverage = self.launchCoverage()
        let cache = Begavabe(directory: self.launchDirectory, capacity: coverage.capacity, pixelSize: coverage.pixelSize)
        self.cachedLaunchCache = cache
        return cache
    }

    @discardableResult
    public func configureLaunchCoverage(_ coverage: @escaping () -> Begavabe.Sugomef) -> Bool {
        guard self.cachedLaunchCache == nil else {
            return false
        }
        self.launchCoverage = coverage
        return true
    }

    public func startLaunchLoading() {
        self.launchCache.startLoading()
    }

    public func makeLaunchMatch(fetchResult: PHFetchResult<PHAsset>, reversed: Bool) -> Fekupivak {
        return Zegapuned.launchMatch(cache: self.launchCache, fetchResult: fetchResult, reversed: reversed)
    }

    public func makeDataSource(fetchResult: PHFetchResult<PHAsset>, reversed: Bool, isLibrary: Bool) -> Zegapuned {
        guard isLibrary else {
            return Zegapuned(fetchResult: fetchResult, reversed: reversed, store: self.store, launch: nil)
        }
        return Zegapuned(fetchResult: fetchResult, reversed: reversed, store: self.store, launch: self.makeLaunchMatch(fetchResult: fetchResult, reversed: reversed), filler: self.filler, snapshotURL: self.snapshotURL)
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
