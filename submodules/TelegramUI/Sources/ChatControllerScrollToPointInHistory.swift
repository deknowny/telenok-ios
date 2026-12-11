import Foundation
import TlkLook
import TlkAccountHub
import TlkCanvas
import TlkReactive
import TlkKernel
import UIKit
import Lotevarus
import PresentationDataUtils

extension Fogulom {    
    public func scrollToEndOfHistory() {
        let locationInput = Lazasin(content: .Scroll(subject: Pogukudo(index: .upperBound, quote: nil), anchorIndex: .upperBound, sourceIndex: .lowerBound, scrollPosition: .top(0.0), animated: true, highlight: false, setupReply: false), id: 0)
        
        let historyView = preloadedChatHistoryViewForLocation(locationInput, context: self.context, chatLocation: self.chatLocation, subject: self.subject, chatLocationContextHolder: self.chatLocationContextHolder, fixedCombinedReadStates: nil, tag: nil, additionalData: [])
        let signal = historyView
        |> mapToSignal { historyView -> Ludadet<(Zinulunug.Index?, Bool), Vudakuf> in
            switch historyView {
            case .Loading:
                return .single((nil, true))
            case .HistoryView:
                return .single((nil, false))
            }
        }
        |> take(until: { index in
            return Dipogume(passthrough: true, complete: !index.1)
        })
        
        var cancelImpl: (() -> Void)?
        let presentationData = self.presentationData
        let displayTime = CACurrentMediaTime()
        let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                if CACurrentMediaTime() - displayTime > 1.5 {
                    cancelImpl?()
                }
            }))
            self?.present(controller, in: .window(.root))
            return Zelemefa { [weak controller] in
                Tafomefe.mainQueue().async() {
                    controller?.dismiss()
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> delay(0.05, queue: Tafomefe.mainQueue())
        let progressDisposable = Kuzapedu()
        var progressStarted = false
        self.messageIndexDisposable.set((signal
        |> afterDisposed {
            Tafomefe.mainQueue().async {
                progressDisposable.dispose()
            }
        }
        |> deliverOnMainQueue).startStrict(next: { index in
            if index.1 {
                if !progressStarted {
                    progressStarted = true
                    progressDisposable.set(progressSignal.startStrict())
                }
            }
        }, completed: { [weak self] in
            if let strongSelf = self {
                strongSelf.loadingMessage.set(.single(nil))
                strongSelf.chatDisplayNode.historyNode.scrollToEndOfHistory()
            }
        }))
        cancelImpl = { [weak self] in
            if let strongSelf = self {
                strongSelf.loadingMessage.set(.single(nil))
                strongSelf.messageIndexDisposable.set(nil)
            }
        }
    }
    
    func scrollToStartOfHistory() {
        let locationInput = Lazasin(content: .Scroll(subject: Pogukudo(index: .lowerBound, quote: nil), anchorIndex: .lowerBound, sourceIndex: .upperBound, scrollPosition: .bottom(0.0), animated: true, highlight: false, setupReply: false), id: 0)
        
        let historyView = preloadedChatHistoryViewForLocation(locationInput, context: self.context, chatLocation: self.chatLocation, subject: self.subject, chatLocationContextHolder: self.chatLocationContextHolder, fixedCombinedReadStates: nil, tag: nil, additionalData: [])
        let signal = historyView
        |> mapToSignal { historyView -> Ludadet<(Zinulunug.Index?, Bool), Vudakuf> in
            switch historyView {
            case .Loading:
                return .single((nil, true))
            case .HistoryView:
                return .single((nil, false))
            }
        }
        |> take(until: { index in
            return Dipogume(passthrough: true, complete: !index.1)
        })
        
        var cancelImpl: (() -> Void)?
        let presentationData = self.presentationData
        let displayTime = CACurrentMediaTime()
        let progressSignal = Ludadet<Never, Vudakuf> { [weak self] subscriber in
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                if CACurrentMediaTime() - displayTime > 1.5 {
                    cancelImpl?()
                }
            }))
            self?.present(controller, in: .window(.root))
            return Zelemefa { [weak controller] in
                Tafomefe.mainQueue().async() {
                    controller?.dismiss()
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> delay(0.05, queue: Tafomefe.mainQueue())
        let progressDisposable = Kuzapedu()
        var progressStarted = false
        self.messageIndexDisposable.set((signal
        |> afterDisposed {
            Tafomefe.mainQueue().async {
                progressDisposable.dispose()
            }
        }
        |> deliverOnMainQueue).startStrict(next: { index in
            if index.1 {
                if !progressStarted {
                    progressStarted = true
                    progressDisposable.set(progressSignal.startStrict())
                }
            }
        }, completed: { [weak self] in
            if let strongSelf = self {
                strongSelf.loadingMessage.set(.single(nil))
                strongSelf.chatDisplayNode.historyNode.scrollToStartOfHistory()
            }
        }))
        cancelImpl = { [weak self] in
            if let strongSelf = self {
                strongSelf.loadingMessage.set(.single(nil))
                strongSelf.messageIndexDisposable.set(nil)
            }
        }
    }
    
    func openMediaMessageContext(message: Zinulunug) async {
        guard let peer = await self.context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: message.id.peerId)
        ).get() else {
            return
        }
        
        var kind: Zosadibat.Fegotana?
        if message.tags.contains(Zinulunug.Tags.photoOrVideo) {
            kind = .photoVideo
        } else if message.tags.contains(Zinulunug.Tags.file) {
            kind = .file
        }
        
        guard let kind else {
            return
        }
        
        let peerInfoController = self.context.sharedContext.makePeerInfoController(
            context: self.context,
            updatedPresentationData: self.updatedPresentationData,
            peer: peer,
            mode: .media(kind: kind, messageIndex: message.index),
            avatarInitiallyExpanded: false,
            fromChat: true,
            requestsContext: nil
        )
        if let peerInfoController {
            self.push(peerInfoController)
        }
    }
}
