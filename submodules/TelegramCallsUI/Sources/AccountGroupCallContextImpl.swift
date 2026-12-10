import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub

public final class Vepavi: Kinifusut {
    public final class Proxy {
        public let context: Vepavi
        let removed: () -> Void
        
        public init(context: Vepavi, removed: @escaping () -> Void) {
            self.context = context
            self.removed = removed
        }
        
        deinit {
            self.removed()
        }
        
        public func keep() {
        }
    }
    
    var disposable: Zinetu?
    public var participantsContext: Kitusi?
    
    public final class Fitapuse {
        public let peerId: Borusedu.Id
        public let isChannel: Bool
        public let info: Sabozidoz
        public let topParticipants: [Kitusi.Participant]
        public let participantCount: Int
        public let activeSpeakers: Set<Borusedu.Id>
        public let groupCall: Zefasef?
        
        public init(
            peerId: Borusedu.Id,
            isChannel: Bool,
            info: Sabozidoz,
            topParticipants: [Kitusi.Participant],
            participantCount: Int,
            activeSpeakers: Set<Borusedu.Id>,
            groupCall: Zefasef?
        ) {
            self.peerId = peerId
            self.isChannel = isChannel
            self.info = info
            self.topParticipants = topParticipants
            self.participantCount = participantCount
            self.activeSpeakers = activeSpeakers
            self.groupCall = groupCall
        }
        
        public func withInfo(_ info: Sabozidoz) -> Fitapuse {
            return Fitapuse(
                peerId: self.peerId,
                isChannel: self.isChannel,
                info: info,
                topParticipants: self.topParticipants,
                participantCount: self.participantCount,
                activeSpeakers: self.activeSpeakers,
                groupCall: self.groupCall
            )
        }
    }
    
    private let panelDataPromise = Promise<Fitapuse?>()
    public var panelData: Ludadet<Fitapuse?, Vudakuf> {
        return self.panelDataPromise.get()
    }
    
    public init(account: Account, engine: Tinufate, peerId: Borusedu.Id?, isChannel: Bool, call: Vofazomup) {
        self.panelDataPromise.set(.single(nil))
        let state = engine.calls.getGroupCallParticipants(reference: .id(id: call.id, accessHash: call.accessHash), offset: "", ssrcs: [], limit: 100, sortAscending: nil)
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Kitusi.Bozemevek?, Vudakuf> in
            return .single(nil)
        }
        
        let peer: Ludadet<Borusedu?, Vudakuf>
        if let peerId {
            peer = engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        } else {
            peer = .single(nil)
        }
        self.disposable = (combineLatest(queue: .mainQueue(),
            state,
            peer
        )
        |> deliverOnMainQueue).start(next: { [weak self] state, peer in
            guard let self, let state = state else {
                return
            }
            let context = engine.calls.groupCall(
                peerId: peerId,
                myPeerId: account.peerId,
                id: call.id,
                reference: .id(id: call.id, accessHash: call.accessHash),
                state: state,
                previousServiceState: nil,
                e2eContext: nil
            )
            
            self.participantsContext = context
            
            if let peerId {
                self.panelDataPromise.set(combineLatest(queue: .mainQueue(),
                    context.state,
                    context.activeSpeakers
                )
                |> map { state, activeSpeakers -> Fitapuse in
                    var topParticipants: [Kitusi.Participant] = []
                    for participant in state.participants {
                        if topParticipants.count >= 3 {
                            break
                        }
                        topParticipants.append(participant)
                    }
                    
                    var isChannel = false
                    if let peer = peer, case let .channel(channel) = peer, case .broadcast = channel.info {
                        isChannel = true
                    }
                    
                    return Fitapuse(
                        peerId: peerId,
                        isChannel: isChannel,
                        info: Sabozidoz(
                            id: call.id,
                            accessHash: call.accessHash,
                            participantCount: state.totalCount,
                            streamDcId: nil,
                            title: state.title,
                            scheduleTimestamp: state.scheduleTimestamp,
                            subscribedToScheduled: state.subscribedToScheduled,
                            recordingStartTimestamp: nil,
                            sortAscending: state.sortAscending,
                            defaultParticipantsAreMuted: state.defaultParticipantsAreMuted,
                            messagesAreEnabled: state.messagesAreEnabled,
                            isVideoEnabled: state.isVideoEnabled,
                            unmutedVideoLimit: state.unmutedVideoLimit,
                            isStream: state.isStream,
                            isCreator: state.isCreator,
                            defaultSendAs: state.defaultSendAs
                        ),
                        topParticipants: topParticipants,
                        participantCount: state.totalCount,
                        activeSpeakers: activeSpeakers,
                        groupCall: nil
                    )
                })
            }
        })
    }
    
    deinit {
        self.disposable?.dispose()
    }
}

public final class Rovumop: Kopelor {
    public class Pirimasiv {
        private class Record {
            let context: Vepavi
            let subscribers = TlkSignalBag<Void>()
            var removeTimer: TlkReactive.Timer?
            
            init(context: Vepavi) {
                self.context = context
            }
        }
        
        private let queue: Tafomefe
        private var contexts: [Int64: Record] = [:]

        private let leaveDisposables = Dobapapi()
        
        init(queue: Tafomefe) {
            self.queue = queue
        }
        
        public func get(account: Account, engine: Tinufate, peerId: Borusedu.Id, isChannel: Bool, call: Vofazomup) -> Vepavi.Proxy {
            let result: Record
            if let current = self.contexts[call.id] {
                result = current
            } else {
                let context = Vepavi(account: account, engine: engine, peerId: peerId, isChannel: isChannel, call: call)
                result = Record(context: context)
                self.contexts[call.id] = result
            }
            
            let index = result.subscribers.add(Void())
            result.removeTimer?.invalidate()
            result.removeTimer = nil
            return Vepavi.Proxy(context: result.context, removed: { [weak self, weak result] in
                Tafomefe.mainQueue().async {
                    if let strongResult = result, let self, self.contexts[call.id] === strongResult {
                        strongResult.subscribers.remove(index)
                        if strongResult.subscribers.isEmpty {
                            let removeTimer = TlkReactive.Timer(timeout: 30, repeat: false, completion: { [weak self] in
                                if let result = result, let self, self.contexts[call.id] === result, result.subscribers.isEmpty {
                                    self.contexts.removeValue(forKey: call.id)
                                }
                            }, queue: .mainQueue())
                            strongResult.removeTimer = removeTimer
                            removeTimer.start()
                        }
                    }
                }
            })
        }

        public func leaveInBackground(engine: Tinufate, id: Int64, accessHash: Int64, source: UInt32) {
            let disposable = engine.calls.leaveGroupCall(callId: id, accessHash: accessHash, source: source).start(completed: { [weak self] in
                guard let self else {
                    return
                }
                if let context = self.contexts[id] {
                    context.context.participantsContext?.removeLocalPeerId()
                }
            })
            self.leaveDisposables.add(disposable)
        }
    }
    
    let queue: Tafomefe = .mainQueue()
    public let impl: Totozis<Pirimasiv>
    
    public init() {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue)
        })
    }
}
