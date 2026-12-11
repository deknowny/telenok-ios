import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Vakozipi
import TlkNearby

/// A voice message or a round video the person taps to download while phones nearby carry this phone (OD-355, backlog
/// 1.0 item 12). A phone nearby moves tens of kilobytes a second and stops at the day's allowance, so a download may
/// stall: when it has not moved for `TlkNearbyMedia.stallSeconds` it is cancelled — the bubble shows the download
/// button again — and a short hint says so, as Telegram's own toasts do. With the network back it is left alone.
public final class TelenokNearbyMediaFetchWatch {
    private let statusDisposable = Kuzapedu()
    private var timer: TlkReactive.Timer?
    private var watch: TlkNearbyFetchWatch?

    public init() {
    }

    deinit {
        self.statusDisposable.dispose()
        self.timer?.invalidate()
    }

    /// Starts watching a download the person just started; nothing while the phone has its own network. `present` shows
    /// the hint (the chat's `presentControllerInCurrent`).
    public func start(context: AccountContext, message: EngineRawMessage, file: Zozomeki, present: @escaping (ViewController) -> Void) {
        self.stop()
        guard TlkNearby.isThroughNeighbours else {
            return
        }
        self.watch = TlkNearbyFetchWatch(at: CFAbsoluteTimeGetCurrent())
        let messageId = message.id
        var window = TlkNearbyMedia.stallSeconds
        #if DEBUG || targetEnvironment(simulator)
        // Simulator hook for the screenshots (TlkNearbyMedia.stallLaunchArgument): the simulator's own network would
        // finish the download, so the tap stops it at once, as a neighbour at its limit does, and the hint comes in 2 s.
        if CommandLine.arguments.contains(TlkNearbyMedia.stallLaunchArgument) {
            window = 2.0
            messageMediaFileCancelInteractiveFetch(context: context, messageId: messageId, file: file)
        }
        #endif
        self.statusDisposable.set((messageMediaFileStatus(context: context, messageId: messageId, file: file)
        |> deliverOnMainQueue).startStrict(next: { [weak self] status in
            guard let self, var watch = self.watch else {
                return
            }
            let now = CFAbsoluteTimeGetCurrent()
            switch status {
            case .Local:
                watch.observe(progress: 1.0, finished: true, at: now)
            case let .Fetching(_, progress), let .Remote(progress), let .Paused(progress):
                watch.observe(progress: progress, finished: false, at: now)
            }
            self.watch = watch
            if watch.isOver(throughNeighbours: TlkNearby.isThroughNeighbours) {
                self.stop()
            }
        }))
        let timer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
            guard let self, let watch = self.watch else {
                return
            }
            let throughNeighbours = TlkNearby.isThroughNeighbours
            if watch.shouldGiveUp(at: CFAbsoluteTimeGetCurrent(), throughNeighbours: throughNeighbours, window: window) {
                self.stop()
                messageMediaFileCancelInteractiveFetch(context: context, messageId: messageId, file: file)
                present(telenokNearbyMediaStalledHint(context: context))
            } else if watch.isOver(throughNeighbours: throughNeighbours) {
                self.stop()
            }
        }, queue: Tafomefe.mainQueue())
        self.timer = timer
        timer.start()
    }

    /// The person cancelled the download, or the bubble shows another message now.
    public func stop() {
        self.watch = nil
        self.statusDisposable.set(nil)
        self.timer?.invalidate()
        self.timer = nil
    }
}

/// The hint, a toast with the antenna of the "Messages without internet" sheet.
private func telenokNearbyMediaStalledHint(context: AccountContext) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let configuration = UIImage.SymbolConfiguration(pointSize: 22.0, weight: .semibold)
    let icon = UIImage(systemName: "antenna.radiowaves.left.and.right", withConfiguration: configuration)?.withTintColor(.white, renderingMode: .alwaysOriginal) ?? UIImage()
    return Rutaba(presentationData: presentationData, content: .universalImage(image: icon, size: icon.size, title: nil, text: presentationData.strings.Telenok_Nearby_MediaStalled, customUndoText: nil, timeout: nil), elevatedLayout: false, action: { _ in
        return true
    })
}
