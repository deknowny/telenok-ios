import Foundation

/// What changed in `TlkPickEdits`. Per-item kinds carry the id; global ones do not.
public enum TlkPickEditChange: Equatable {
    case caption(String?)
    case timer(String)
    case spoiler(String)
    case price(String)
    case cover(String)
    case livePhotoMode(String)
    case thumbnail(String)
    case captionAbove
    case highQualityPhoto
    case forceLivePhoto
}

/// Telenok's per-item send options of picked media (caption, self-destruct timer, spoiler, paid price, video
/// cover, live photo mode, edited thumbnail) and the batch's global options, instead of LegacyComponents'
/// TGMediaEditingContext (plan O3.6, group 13). Editor results (crop, paint, adjustments) live in the chat media
/// editor's own store, not here. `Image` is the platform image type (UIImage in the app; anything in host tests).
///
/// Rules carried over from TGMediaEditingContext:
/// - a forced caption (the chat's draft text) wins over per-item captions, and setting any caption replaces it;
/// - a timer of 0 or nil removes the timer;
/// - a captions-only model (files) keeps only captions.
public final class TlkPickEdits<Image> {
    public let captionsOnly: Bool
    public var sendPaidMessageStars: Int64 = 0

    private var captions: [String: NSAttributedString] = [:]
    public private(set) var forcedCaption: NSAttributedString?
    private var timers: [String: Int32] = [:]
    private var spoilers: Set<String> = []
    private var prices: [String: Int64] = [:]
    private var covers: [String: (image: Image, position: Double?)] = [:]
    private var livePhotoModes: [String: UInt] = [:]
    private var thumbnails: [String: Image] = [:]
    private var temporaryThumbnails: [String: Image] = [:]
    private let observers = TlkPickObservers<TlkPickEditChange>()

    public var captionAbove: Bool = false {
        didSet {
            if oldValue != self.captionAbove {
                self.observers.notify(.captionAbove)
            }
        }
    }

    public var highQualityPhoto: Bool = false {
        didSet {
            if oldValue != self.highQualityPhoto {
                self.observers.notify(.highQualityPhoto)
            }
        }
    }

    public var forceLivePhoto: Bool = false {
        didSet {
            if oldValue != self.forceLivePhoto {
                self.observers.notify(.forceLivePhoto)
            }
        }
    }

    public init(captionsOnly: Bool = false) {
        self.captionsOnly = captionsOnly
    }

    // MARK: Captions

    public var isCaptionForced: Bool {
        return self.forcedCaption != nil
    }

    public func setForcedCaption(_ caption: NSAttributedString?, notify: Bool = true) {
        self.forcedCaption = caption
        if notify {
            self.observers.notify(.caption(nil))
        }
    }

    public func caption(for id: String) -> NSAttributedString? {
        if let forcedCaption = self.forcedCaption {
            return forcedCaption
        }
        return self.captions[id]
    }

    public func setCaption(_ caption: NSAttributedString?, for id: String) {
        if self.forcedCaption != nil {
            self.forcedCaption = caption
            self.observers.notify(.caption(id))
            return
        }
        if let caption, caption.length > 0 {
            self.captions[id] = caption
        } else {
            self.captions.removeValue(forKey: id)
        }
        self.observers.notify(.caption(id))
    }

    // MARK: Per-item options

    public func timer(for id: String) -> Int32? {
        return self.timers[id]
    }

    public func setTimer(_ timer: Int32?, for id: String) {
        guard !self.captionsOnly else {
            return
        }
        if let timer, timer != 0 {
            self.timers[id] = timer
        } else {
            self.timers.removeValue(forKey: id)
        }
        self.observers.notify(.timer(id))
    }

    public func spoiler(for id: String) -> Bool {
        return self.spoilers.contains(id)
    }

    public func setSpoiler(_ spoiler: Bool, for id: String) {
        guard !self.captionsOnly else {
            return
        }
        if spoiler {
            self.spoilers.insert(id)
        } else {
            self.spoilers.remove(id)
        }
        self.observers.notify(.spoiler(id))
    }

    public func price(for id: String) -> Int64? {
        return self.prices[id]
    }

    public func setPrice(_ price: Int64?, for id: String) {
        guard !self.captionsOnly else {
            return
        }
        if let price {
            self.prices[id] = price
        } else {
            self.prices.removeValue(forKey: id)
        }
        self.observers.notify(.price(id))
    }

    public func coverImage(for id: String) -> Image? {
        return self.covers[id]?.image
    }

    public func coverPosition(for id: String) -> Double? {
        return self.covers[id]?.position
    }

    public func setCover(_ image: Image?, position: Double?, for id: String) {
        guard !self.captionsOnly else {
            return
        }
        if let image {
            self.covers[id] = (image, position)
        } else {
            self.covers.removeValue(forKey: id)
        }
        self.observers.notify(.cover(id))
    }

    /// Raw live photo mode (ChatMediaSendLivePhotoMode.legacyRawValue); nil = never chosen for this item.
    public func livePhotoMode(for id: String) -> UInt? {
        return self.livePhotoModes[id]
    }

    public func setLivePhotoMode(_ mode: UInt?, for id: String) {
        guard !self.captionsOnly else {
            return
        }
        if let mode {
            self.livePhotoModes[id] = mode
        } else {
            self.livePhotoModes.removeValue(forKey: id)
        }
        self.observers.notify(.livePhotoMode(id))
    }

    // MARK: Thumbnails of edited items (the picker's grid and selected list)

    /// The edited thumbnail if any, else the temporary one shown while the original reloads.
    public func thumbnail(for id: String) -> Image? {
        return self.thumbnails[id] ?? self.temporaryThumbnails[id]
    }

    public func hasEditedThumbnail(for id: String) -> Bool {
        return self.thumbnails[id] != nil
    }

    public func setThumbnail(_ image: Image?, for id: String) {
        if let image {
            self.thumbnails[id] = image
        } else {
            self.thumbnails.removeValue(forKey: id)
        }
        self.observers.notify(.thumbnail(id))
    }

    public func setTemporaryThumbnail(_ image: Image?, for id: String) {
        if let image {
            self.temporaryThumbnails[id] = image
        } else {
            self.temporaryThumbnails.removeValue(forKey: id)
        }
        self.observers.notify(.thumbnail(id))
    }

    // MARK: Batch queries

    /// The first price set on any of `ids` (a paid batch has one price).
    public func firstPrice(in ids: [String]) -> Int64? {
        for id in ids {
            if let price = self.prices[id] {
                return price
            }
        }
        return nil
    }

    public func hasSpoiler(in ids: [String]) -> Bool {
        return ids.contains(where: { self.spoilers.contains($0) })
    }

    public func hasTimer(in ids: [String]) -> Bool {
        return ids.contains(where: { (self.timers[$0] ?? 0) > 0 })
    }

    // MARK: Observation

    public func observe(_ observer: @escaping (TlkPickEditChange) -> Void) -> TlkPickObservation {
        return self.observers.add(observer)
    }
}
