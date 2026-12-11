import Foundation

// Telenok: plain rules of the Share extension's send, kept free of UIKit for host tests
// (owner hub 16232, «Поделиться» hangs after «Отправить», t-telenok-ios-behavior-audit).

/// What preparedShareItem does with the value under the "image" key.
public enum TlkShareImageRoute: Equatable {
    /// A UIImage, or Data that decodes as an image: scaled and sent as a photo.
    case photo
    /// Data that does not decode as an image: sent as a file instead of hanging.
    case file
    /// Nothing usable under "image": the remaining branches decide.
    case none
}

/// The stock code took "image" only as UIImage; Data under that key fell through to `.never()` (a send that never ends).
public func tlkShareImageRoute(isImage: Bool, isData: Bool, dataDecodesAsImage: Bool) -> TlkShareImageRoute {
    if isImage {
        return .photo
    }
    if isData {
        return dataDecodesAsImage ? .photo : .file
    }
    return .none
}

/// Seconds the attachment may take to prepare before the extension shows an error instead of an endless «Отправка…».
public let tlkSharePreparationTimeout: Double = 20.0

/// A state of the prepared share items, as far as the timeout cares.
public enum TlkSharePreparationEvent {
    case preparing(long: Bool)
    case progress
    case userInteractionRequired
    case done
}

/// Whether this state means preparation gave a result and the timeout stops.
/// A long preparation (video, a big file) shows its own progress and may legitimately take longer.
public func tlkSharePreparationStopsTimeout(_ event: TlkSharePreparationEvent) -> Bool {
    switch event {
    case let .preparing(long):
        return long
    case .progress, .userInteractionRequired, .done:
        return true
    }
}

/// Which log files the extension mirrors into its own data container and which old copies it drops.
/// `source` are the App Group share-logs files (name, creation time); the newest `keep` are copied every time.
public func tlkShareLogMirrorPlan(source: [(name: String, created: Date)], mirrored: [String], keep: Int) -> (copy: [String], drop: [String]) {
    let logs = source.filter { $0.name.hasPrefix("log-") }.sorted { lhs, rhs in
        if lhs.created != rhs.created {
            return lhs.created > rhs.created
        }
        return lhs.name > rhs.name
    }
    let copy = Array(logs.prefix(max(0, keep)).map { $0.name })
    let kept = Set(copy)
    let drop = mirrored.filter { $0.hasPrefix("log-") && !kept.contains($0) }.sorted()
    return (copy, drop)
}
