import Foundation

/// Media while phones nearby carry this phone (OD-355, backlog 1.0 item 12): the pure rules the chat applies, kept here
/// so they are host-tested.
///
/// A phone nearby carries tens of kilobytes a second over Bluetooth and counts every byte against the day's allowance,
/// so nothing downloads by itself: a voice message, a round video or a photo shows Telegram's own "tap to download"
/// button. A download the person starts and that stops moving is given up with a short hint, instead of a spinner
/// that turns until the network comes back.
public enum TlkNearbyMedia {
    /// Seconds without a byte of progress after which a download through phones nearby is given up. Bluetooth moves a
    /// 128 KB part in about 6 s, so a live download moves well within this.
    public static let stallSeconds: Double = 20.0

    /// The simulator hook (DEBUG builds and the simulator only): a tapped download through phones nearby stops at once
    /// and the hint shows, as when a neighbour is at its limit — the simulator's own network would finish it.
    public static let stallLaunchArgument = "--telenok-nearby-media-stall"

    /// Whether media may download by itself now: never while phones nearby carry this phone.
    public static func allowsAutomaticDownload(throughNeighbours: Bool) -> Bool {
        return !throughNeighbours
    }
}

/// Watches one download the person started while phones nearby carry this phone: the time of its last progress.
public struct TlkNearbyFetchWatch: Equatable {
    public private(set) var progress: Float
    public private(set) var lastMoved: Double
    public private(set) var finished: Bool = false

    public init(at time: Double, progress: Float = 0.0) {
        self.progress = progress
        self.lastMoved = time
    }

    /// A status of the download: its progress (0...1) and whether it is in place now.
    public mutating func observe(progress: Float, finished: Bool, at time: Double) {
        if finished {
            self.finished = true
            return
        }
        if progress > self.progress {
            self.progress = progress
            self.lastMoved = time
        }
    }

    /// Give up now: not finished, still through phones nearby (the network back means the download goes its own way
    /// again) and no progress for `window` seconds.
    public func shouldGiveUp(at time: Double, throughNeighbours: Bool, window: Double = TlkNearbyMedia.stallSeconds) -> Bool {
        if self.finished || !throughNeighbours {
            return false
        }
        return time - self.lastMoved >= window
    }

    /// Nothing more to watch: finished, or the network is back.
    public func isOver(throughNeighbours: Bool) -> Bool {
        return self.finished || !throughNeighbours
    }
}
