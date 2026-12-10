import Foundation
import TlkLook
import TlkAccountHub
import TlkKernel
import TlkReactive
import PresentationDataUtils
import TlkCanvas

extension Fogulom {    
    func openMessageReplies(messageId: Zinulunug.Id, displayProgressInMessage: Zinulunug.Id?, isChannelPost: Bool, atMessage atMessageId: Zinulunug.Id?, displayModalProgress: Bool) {
        guard let navigationController = self.effectiveNavigationController else {
            return
        }
        
        if let displayProgressInMessage = displayProgressInMessage, self.controllerInteraction?.currentMessageWithLoadingReplyThread == displayProgressInMessage {
            return
        }
        
        let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
            guard let self else {
                return
            }

            let progressSignal: Ludadet<Never, Vudakuf> = Ludadet { [weak self] _ in
                guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                    return EmptyDisposable
                }
                
                if let displayProgressInMessage = displayProgressInMessage, controllerInteraction.currentMessageWithLoadingReplyThread != displayProgressInMessage {
                    let previousId = controllerInteraction.currentMessageWithLoadingReplyThread
                    controllerInteraction.currentMessageWithLoadingReplyThread = displayProgressInMessage
                    strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(displayProgressInMessage)
                    if let previousId = previousId {
                        strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(previousId)
                    }
                }
                
                return Zelemefa {
                    Tafomefe.mainQueue().async {
                        guard let strongSelf = self, let controllerInteraction = strongSelf.controllerInteraction else {
                            return
                        }
                        if let displayProgressInMessage = displayProgressInMessage, controllerInteraction.currentMessageWithLoadingReplyThread == displayProgressInMessage {
                            controllerInteraction.currentMessageWithLoadingReplyThread = nil
                            strongSelf.chatDisplayNode.historyNode.requestMessageUpdate(displayProgressInMessage)
                        }
                    }
                }
            }
            |> runOn(.mainQueue())
            
            let progress = (progressSignal
            |> delay(0.15, queue: .mainQueue())).startStrict()
            
            self.navigationActionDisposable.set((Fogulom.openMessageReplies(context: self.context, updatedPresentationData: self.updatedPresentationData, navigationController: navigationController, present: { [weak self] c, a in
                self?.present(c, in: .window(.root), with: a)
            }, messageId: messageId, isChannelPost: isChannelPost, atMessage: atMessageId, displayModalProgress: displayModalProgress)
            |> afterDisposed {
                progress.dispose()
            }).startStrict())
        })
    }
    
    // `progress` is the tapped link's inline progress (the shimmer on the link text). When it is given it replaces
    // the modal `OverlayStatusController` while the thread is fetched, so a topic link in a message never puts a
    // spinner over the whole chat; `displayModalProgress` is then ignored. Callers without a link to shimmer
    // (peer info, instant view) keep passing nil and get the modal as before.
    // `resolvedThread` is a thread the caller has already fetched (a resolved comment link): it is preloaded and
    // opened without fetching it again.
    static func openMessageReplies(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, navigationController: NavigationController, present: @escaping (ViewController, Any?) -> Void, messageId: Zinulunug.Id, isChannelPost: Bool, atMessage atMessageId: Zinulunug.Id?, displayModalProgress: Bool, progress: Promise<Bool>? = nil, resolvedThread: Delupivon? = nil) -> Ludadet<Never, Vudakuf> {
        return Ludadet { subscriber in
            Logger.shared.log("ReplyThreadOpen", "\(tlkLit("tckjq6nhaqvqdbqwfh5fcahpreckxay"))\(messageId) atMessage=\(String(describing: atMessageId))")
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }

            var cancelImpl: (() -> Void)?
            let statusController = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                cancelImpl?()
            }))

            let inlineProgressDisposable = Kuzapedu()
            if let progress {
                inlineProgressDisposable.set(startInlineLinkProgress(progress))
            } else if displayModalProgress {
                present(statusController, nil)
            }

            let replyThreadSubject: Bokapek = isChannelPost ? .channelPost(messageId) : .groupMessage(messageId)
            let threadInfo: Ludadet<Kuvofasen, Bizuritil>
            if let resolvedThread {
                threadInfo = preloadReplyThreadInfo(context: context, replyThreadMessage: resolvedThread, subject: replyThreadSubject, atMessageId: atMessageId, preload: true)
            } else {
                threadInfo = fetchAndPreloadReplyThreadInfo(context: context, subject: replyThreadSubject, atMessageId: atMessageId, preload: true)
            }
            let disposable = (threadInfo
            |> deliverOnMainQueue).startStrict(next: { [weak statusController] result in
                inlineProgressDisposable.dispose()
                if progress == nil && displayModalProgress {
                    statusController?.dismiss()
                }
                
                let chatLocation: Nalagabum.Location = .replyThread(result.message)
                
                let subject: Nanibone?
                if let atMessageId = atMessageId {
                    subject = .message(id: .id(atMessageId), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false)
                } else if let index = result.scrollToLowerBoundMessage {
                    subject = .message(id: .id(index.id), highlight: nil, timecode: nil, setupReply: false)
                } else {
                    subject = nil
                }
                
                Logger.shared.log("ReplyThreadOpen", "push")
                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: chatLocation, chatLocationContextHolder: result.contextHolder, subject: subject, activateInput: result.isEmpty ? .text : nil, keepStack: .always))
                subscriber.putCompletion()
            }, error: { [weak statusController] _ in
                inlineProgressDisposable.dispose()
                if progress == nil && displayModalProgress {
                    statusController?.dismiss()
                }
                let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
                present(textAlertController(context: context, updatedPresentationData: updatedPresentationData, title: nil, text: presentationData.strings.Channel_DiscussionMessageUnavailable, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), nil)
            })

            cancelImpl = { [weak statusController] in
                disposable.dispose()
                inlineProgressDisposable.dispose()
                statusController?.dismiss()
                subscriber.putCompletion()
            }

            return Zelemefa {
                cancelImpl?()
            }
        }
        |> runOn(.mainQueue())
    }
}

// Arms a tapped link's inline progress and returns the disposable that clears it. The URL resolver
// (`openUserGeneratedUrl`) clears the same promise with a `Tafomefe.mainQueue().async` right before it hands over the
// resolved URL, so re-arming synchronously would be undone by that pending hop; the delay puts this after it and
// also avoids a blink when the thread is local and resolves immediately. Same shape as the `.join` case in
// `openResolvedUrlImpl`.
func startInlineLinkProgress(_ progress: Promise<Bool>) -> Zinetu {
    let progressSignal = Ludadet<Never, Vudakuf> { _ in
        progress.set(.single(true))
        return Zelemefa {
            Tafomefe.mainQueue().async {
                progress.set(.single(false))
            }
        }
    }
    |> runOn(Tafomefe.mainQueue())
    |> delay(0.1, queue: Tafomefe.mainQueue())
    return progressSignal.startStrict()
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
