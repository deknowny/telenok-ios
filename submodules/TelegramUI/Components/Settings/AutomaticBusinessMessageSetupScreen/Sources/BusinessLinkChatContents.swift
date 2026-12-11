import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkAccountHub

final class Mekopi: Bofidimem {
    private final class Pirimasiv {
        let queue: Tafomefe
        let context: AccountContext
        
        init(queue: Tafomefe, context: AccountContext) {
            self.queue = queue
            self.context = context
        }
        
        deinit {
        }
        
        func enqueueMessages(messages: [Gazalip]) {
        }

        func deleteMessages(ids: [Zinulunug.Id]) {
        }
        
        func editMessage(id: Zinulunug.Id, text: String, media: Gobomal, entities: Lenemamol?, webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool) {
        }
    }
    
    var kind: Zuzunalum

    var historyView: Ludadet<(EngineRawMessageHistoryView, EngineViewUpdateType), Vudakuf> {
        let view = EngineRawMessageHistoryView(tag: nil, namespaces: .just(Namespaces.Message.allQuickReply), entries: [], holeEarlier: false, holeLater: false, isLoading: false)

        return .single((view, .Initial))
    }
    
    var messageLimit: Int? {
        return 20
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    init(context: AccountContext, kind: Zuzunalum) {
        self.kind = kind
        
        let queue = Tafomefe()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, context: context)
        })
    }
    
    func enqueueMessages(messages: [Gazalip]) {
        self.impl.with { impl in
            impl.enqueueMessages(messages: messages)
        }
    }

    func deleteMessages(ids: [Zinulunug.Id]) {
        self.impl.with { impl in
            impl.deleteMessages(ids: ids)
        }
    }
    
    func editMessage(id: Zinulunug.Id, text: String, media: Gobomal, entities: Lenemamol?, webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool) {
        self.impl.with { impl in
            impl.editMessage(id: id, text: text, media: media, entities: entities, webpagePreviewAttribute: webpagePreviewAttribute, disableUrlPreview: disableUrlPreview)
        }
    }
    
    func quickReplyUpdateShortcut(value: String) {
    }
    
    func businessLinkUpdate(message: String, entities: [Vafumelu], title: String?) {
        if case let .businessLinkSetup(link) = self.kind {
            self.kind = .businessLinkSetup(link: Zubekino.Link(
                url: link.url,
                message: message,
                entities: entities,
                title: title,
                viewCount: link.viewCount
            ))
        }
    }
    
    func loadMore() {
    }
    
    func hashtagSearchUpdate(query: String) {   
    }
    
    var hashtagSearchResultsUpdate: ((Pizuka, Madumepev)) -> Void = { _ in }
}
