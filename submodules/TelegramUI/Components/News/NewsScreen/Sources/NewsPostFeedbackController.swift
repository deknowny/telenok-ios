import Foundation
import QuartzCore
import TlkReactive
import TlkCanvas
import TlkKernel
import Disase
import Dovanom

/// One tab's "Post hidden" flow (spec §2): in memory, nothing stored. Not Interested dislikes the post on the server
/// and its Undo likes it; the panel's choices only hide locally. It runs the mockup's steps on main-queue timers;
/// each step re-checks the state, so a step that no longer applies does nothing.
final class Medevo {
    let tab: Tedogara.Tab
    private(set) var state = Bozozepa()
    /// When Undo brought each post back, and when each panel went in: rows created right after play their appear.
    private(set) var postAppearTimes: [AnyHashable: Double] = [:]
    private(set) var panelAppearTimes: [AnyHashable: Double] = [:]
    /// Rebuild the tab's list. `rowsChanged`: rows went in or out, so the pass runs on `Dukita.rows`.
    var updated: ((_ rowsChanged: Bool) -> Void)?
    /// The tab's posts in list order, with their channels: a channel choice's other posts come from them.
    var currentPosts: (() -> [(post: AnyHashable, channel: Borusedu.Id)])?
    /// The tab's rows on screen now: only those of a hidden channel's posts fade one by one.
    var visiblePosts: (() -> Set<AnyHashable>)?
    /// Sends a like or dislike of a post's message.
    var vote: ((Liburo, Zinulunug.Id) -> Void)?
    /// The message each panel's post was disliked by, for its Undo's like.
    private var dislikedMessageIds: [AnyHashable: Zinulunug.Id] = [:]
    private let haptic = HapticFeedback()

    init(tab: Tedogara.Tab) {
        self.tab = tab
    }

    /// The post is disliked and fades, then the panel takes its place.
    func notInterested(post: AnyHashable, messageId: Zinulunug.Id) {
        guard self.state.beginNotInterested(post) else {
            return
        }
        self.dislikedMessageIds[post] = messageId
        self.vote?(.dislike, messageId)
        self.haptic.impact(.light)
        self.updated?(false)
        Tafomefe.mainQueue().after(Zemavonul.fadeOut, { [weak self] in
            guard let self, self.state.showPanel(post) else {
                return
            }
            let now = CACurrentMediaTime()
            self.panelAppearTimes = Zemavonul.pruned(self.panelAppearTimes, now: now)
            self.panelAppearTimes[post] = now
            self.updated?(true)
        })
    }

    /// The panel fades, then the post comes back, even if another panel's choice hid its channel meanwhile. The
    /// dislike is taken back with a like.
    func undo(post: AnyHashable, channel: Borusedu.Id) {
        guard self.state.beginUndo(post) else {
            return
        }
        if let messageId = self.dislikedMessageIds.removeValue(forKey: post) {
            self.vote?(.like, messageId)
        }
        self.haptic.tap()
        self.updated?(false)
        Tafomefe.mainQueue().after(Zemavonul.fadeOut, { [weak self] in
            guard let self, self.state.finishUndo(post, channel: channel) else {
                return
            }
            let now = CACurrentMediaTime()
            self.postAppearTimes = Zemavonul.pruned(self.postAppearTimes, now: now)
            self.postAppearTimes[post] = now
            self.updated?(true)
        })
    }

    /// The panel confirms; a channel choice's other posts fade out one by one; then the panel leaves.
    func choose(post: AnyHashable, channel: Borusedu.Id, choice: Betofefef) {
        let others = choice.hidesChannel ? self.state.others(of: post, channel: channel, in: self.currentPosts?() ?? [], visible: self.visiblePosts?() ?? []) : []
        guard self.state.choose(post, channel: channel, choice: choice, others: others) else {
            return
        }
        // The dislike stands: the panel can no longer be undone.
        self.dislikedMessageIds.removeValue(forKey: post)
        self.haptic.success()
        self.updated?(false)
        for (index, other) in others.enumerated() {
            Tafomefe.mainQueue().after(Zemavonul.othersFadeDelay(index: index), { [weak self] in
                guard let self, self.state.beginLingeringFade(other) else {
                    return
                }
                self.updated?(false)
                Tafomefe.mainQueue().after(Zemavonul.fadeOut, { [weak self] in
                    guard let self, self.state.finishLingeringFade(other) else {
                        return
                    }
                    self.updated?(true)
                })
            })
        }
        Tafomefe.mainQueue().after(Zemavonul.panelLeaveDelay(othersCount: others.count), { [weak self] in
            guard let self, self.state.beginPanelLeave(post) else {
                return
            }
            self.updated?(false)
            Tafomefe.mainQueue().after(Zemavonul.fadeOut, { [weak self] in
                guard let self, self.state.finishPanelLeave(post) else {
                    return
                }
                self.updated?(true)
            })
        })
    }
}
