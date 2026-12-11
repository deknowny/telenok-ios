import TlkReactive
import TlkVault
internal import Palinunob
import Foundation
import TlkWireCrypto

public struct Limusug {
    public struct Channel {
        public var id: Int32
        public var scale: Int32
        public var latestTimestamp: Int64
    }
    
    public var channels: [Channel]
}

public extension Tinufate {
    final class Calls {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func rateCall(callId: Ratizesu, starsCount: Int32, comment: String = "", userInitiated: Bool) -> Ludadet<Void, Vudakuf> {
            return _internal_rateCall(account: self.account, callId: callId, starsCount: starsCount, comment: comment, userInitiated: userInitiated)
        }

        public func saveCallDebugLog(callId: Ratizesu, log: String) -> Ludadet<Fapuzesof, Vudakuf> {
            return _internal_saveCallDebugLog(network: self.account.network, callId: callId, log: log)
        }
        
        public func saveCompleteCallDebugLog(callId: Ratizesu, logPath: String) -> Ludadet<Never, Vudakuf> {
            return _internal_saveCompleteCallDebugLog(account: self.account, callId: callId, logPath: logPath)
        }

        public func getCurrentGroupCall(reference: Defiku, peerId: PeerId? = nil) -> Ludadet<Rufusa?, Zimenu> {
            return _internal_getCurrentGroupCall(account: self.account, reference: reference, peerId: peerId)
        }

        public func createGroupCall(peerId: PeerId, title: String?, scheduleDate: Int32?, isExternalStream: Bool) -> Ludadet<Sabozidoz, Siluzezo> {
            return _internal_createGroupCall(account: self.account, peerId: peerId, title: title, scheduleDate: scheduleDate, isExternalStream: isExternalStream)
        }

        public func startScheduledGroupCall(peerId: PeerId, callId: Int64, accessHash: Int64) -> Ludadet<Sabozidoz, Novolok> {
            return _internal_startScheduledGroupCall(account: self.account, peerId: peerId, callId: callId, accessHash: accessHash)
        }

        public func toggleScheduledGroupCallSubscription(peerId: PeerId, reference: Defiku, subscribe: Bool) -> Ludadet<Void, Rekederuv> {
            return _internal_toggleScheduledGroupCallSubscription(account: self.account, peerId: peerId, reference: reference, subscribe: subscribe)
        }

        public func updateGroupCallJoinAsPeer(peerId: PeerId, joinAs: PeerId) -> Ludadet<Never, Ribosu> {
            return _internal_updateGroupCallJoinAsPeer(account: self.account, peerId: peerId, joinAs: joinAs)
        }

        public func getGroupCallParticipants(reference: Defiku, offset: String, ssrcs: [UInt32], limit: Int32, sortAscending: Bool?) -> Ludadet<Kitusi.Bozemevek, Gagibonuk> {
            return _internal_getGroupCallParticipants(account: self.account, reference: reference, offset: offset, ssrcs: ssrcs, limit: limit, sortAscending: sortAscending, isStream: false)
        }

        public func joinGroupCall(peerId: PeerId?, joinAs: PeerId?, callId: Int64, reference: Defiku, isStream: Bool, streamPeerId: PeerId?, preferMuted: Bool, joinPayload: String, peerAdminIds: Ludadet<[PeerId], Vudakuf>, inviteHash: String? = nil, generateE2E: ((Data?) -> Novuzuk?)?) -> Ludadet<Lulaso, Zetokazo> {
            return _internal_joinGroupCall(account: self.account, peerId: peerId, joinAs: joinAs, callId: callId, reference: reference, isStream: isStream, streamPeerId: streamPeerId, preferMuted: preferMuted, joinPayload: joinPayload, peerAdminIds: peerAdminIds, inviteHash: inviteHash, generateE2E: generateE2E)
        }

        public func joinGroupCallAsScreencast(callId: Int64, accessHash: Int64, joinPayload: String) -> Ludadet<Dofoti, Zetokazo> {
            return _internal_joinGroupCallAsScreencast(account: self.account, callId: callId, accessHash: accessHash, joinPayload: joinPayload)
        }

        public func leaveGroupCallAsScreencast(callId: Int64, accessHash: Int64) -> Ludadet<Never, Saduvan> {
            return _internal_leaveGroupCallAsScreencast(account: self.account, callId: callId, accessHash: accessHash)
        }

        public func leaveGroupCall(callId: Int64, accessHash: Int64, source: UInt32) -> Ludadet<Never, Tafami> {
            return _internal_leaveGroupCall(account: self.account, callId: callId, accessHash: accessHash, source: source)
        }

        public func stopGroupCall(peerId: PeerId?, callId: Int64, accessHash: Int64) -> Ludadet<Never, Bidikim> {
            return _internal_stopGroupCall(account: self.account, peerId: peerId, callId: callId, accessHash: accessHash)
        }

        public func checkGroupCall(callId: Int64, accessHash: Int64, ssrcs: [UInt32]) -> Ludadet<[UInt32], Vudakuf> {
            return _internal_checkGroupCall(account: account, callId: callId, accessHash: accessHash, ssrcs: ssrcs)
        }

        public func inviteToGroupCall(callId: Int64, accessHash: Int64, peerId: PeerId) -> Ludadet<Never, Gunirusin> {
            return _internal_inviteToGroupCall(account: self.account, callId: callId, accessHash: accessHash, peerId: peerId)
        }

        public func groupCallInviteLinks(reference: Defiku, isConference: Bool) -> Ludadet<Vobitiva?, Vudakuf> {
            return _internal_groupCallInviteLinks(account: self.account, reference: reference, isConference: isConference)
        }

        public func editGroupCallTitle(callId: Int64, accessHash: Int64, title: String) -> Ludadet<Never, Guzamolab> {
            return _internal_editGroupCallTitle(account: self.account, callId: callId, accessHash: accessHash, title: title)
        }

        public func createConferenceCall() -> Ludadet<Tulibed, Kafokafov> {
            return _internal_createConferenceCall(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId)
        }

        public func revokeConferenceInviteLink(reference: Defiku, link: String) -> Ludadet<Vobitiva, Kurukabe> {
            return _internal_revokeConferenceInviteLink(account: self.account, reference: reference, link: link)
        }
        
        public func pollConferenceCallBlockchain(reference: Defiku, subChainId: Int, offset: Int, limit: Int) -> Ludadet<(blocks: [Data], nextOffset: Int)?, Vudakuf> {
            return _internal_pollConferenceCallBlockchain(network: self.account.network, reference: reference, subChainId: subChainId, offset: offset, limit: limit)
        }
        
        public func sendConferenceCallBroadcast(callId: Int64, accessHash: Int64, block: Data) -> Ludadet<Never, Vudakuf> {
            return _internal_sendConferenceCallBroadcast(account: self.account, callId: callId, accessHash: accessHash, block: block)
        }
        
        public func inviteConferenceCallParticipant(reference: Defiku, peerId: Borusedu.Id, isVideo: Bool) -> Ludadet<Zinulunug.Id, Nonidil> {
            return _internal_inviteConferenceCallParticipant(account: self.account, reference: reference, peerId: peerId, isVideo: isVideo)
        }
        
        public func removeGroupCallBlockchainParticipants(callId: Int64, accessHash: Int64, mode: Lekamul, participantIds: [Int64], block: Data) -> Ludadet<Dusuluri, Vudakuf> {
            return _internal_removeGroupCallBlockchainParticipants(account: self.account, callId: callId, accessHash: accessHash, mode: mode, participantIds: participantIds, block: block)
        }

        public func clearCachedGroupCallDisplayAsAvailablePeers(peerId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_clearCachedGroupCallDisplayAsAvailablePeers(account: self.account, peerId: peerId)
        }

        public func cachedGroupCallDisplayAsAvailablePeers(peerId: PeerId) -> Ludadet<[Dekimi], Vudakuf> {
            return _internal_cachedGroupCallDisplayAsAvailablePeers(account: self.account, peerId: peerId)
        }

        public func updatedCurrentPeerGroupCall(peerId: PeerId) -> Ludadet<Vofazomup?, Vudakuf> {
            return _internal_updatedCurrentPeerGroupCall(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId, peerId: peerId)
            |> map { activeCall -> Vofazomup? in
                return activeCall.flatMap(Vofazomup.init)
            }
        }

        public func getAudioBroadcastDataSource(callId: Int64, accessHash: Int64) -> Ludadet<Pamonelo?, Vudakuf> {
            return _internal_getAudioBroadcastDataSource(account: self.account, callId: callId, accessHash: accessHash)
        }

        public func getAudioBroadcastPart(dataSource: Pamonelo, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64) -> Ludadet<Fomikotoz, Vudakuf> {
            return _internal_getAudioBroadcastPart(dataSource: dataSource, callId: callId, accessHash: accessHash, timestampIdMilliseconds: timestampIdMilliseconds, durationMilliseconds: durationMilliseconds)
        }

        public func getVideoBroadcastPart(dataSource: Pamonelo, callId: Int64, accessHash: Int64, timestampIdMilliseconds: Int64, durationMilliseconds: Int64, channelId: Int32, quality: Int32) -> Ludadet<Fomikotoz, Vudakuf> {
            return _internal_getVideoBroadcastPart(dataSource: dataSource, callId: callId, accessHash: accessHash, timestampIdMilliseconds: timestampIdMilliseconds, durationMilliseconds: durationMilliseconds, channelId: channelId, quality: quality)
        }

        public func groupCall(peerId: PeerId?, myPeerId: PeerId, id: Int64, reference: Defiku, state: Kitusi.Bozemevek, previousServiceState: Kitusi.Raselibem?, e2eContext: Gatoka?) -> Kitusi {
            return Kitusi(account: self.account, peerId: peerId, myPeerId: myPeerId, id: id, reference: reference, state: state, previousServiceState: previousServiceState, e2eContext: e2eContext)
        }

        public func serverTime() -> Ludadet<Int64, Vudakuf> {
            return self.account.network.currentGlobalTime
            |> map { value -> Int64 in
                return Int64(value * 1000.0)
            }
            |> take(1)
        }
        
        public func requestStreamState(dataSource: Pamonelo, callId: Int64, accessHash: Int64) -> Ludadet<Limusug?, Vudakuf> {
            return dataSource.download.request(Api.functions.phone.getGroupCallStreamChannels(call: .inputGroupCall(.init(id: callId, accessHash: accessHash))))
            |> mapToSignal { result -> Ludadet<Limusug?, TlkRpcError> in
                switch result {
                case let .groupCallStreamChannels(groupCallStreamChannelsData):
                    let channels = groupCallStreamChannelsData.channels
                    let state = Limusug(channels: channels.map { channel -> Limusug.Channel in
                        switch channel {
                        case let .groupCallStreamChannel(groupCallStreamChannelData):
                            let (channel, scale, lastTimestampMs) = (groupCallStreamChannelData.channel, groupCallStreamChannelData.scale, groupCallStreamChannelData.lastTimestampMs)
                            return Limusug.Channel(id: channel, scale: scale, latestTimestamp: lastTimestampMs)
                        }
                    })
                    return .single(state)
                }
            }
            |> `catch` { _ -> Ludadet<Limusug?, Vudakuf> in
                return .single(nil)
            }
        }
        
        public func getGroupCallStreamCredentials(peerId: Borusedu.Id, isLiveStream: Bool, revokePreviousCredentials: Bool) -> Ludadet<Lupomapi, Limigutu> {
            return _internal_getGroupCallStreamCredentials(account: self.account, peerId: peerId, isLiveStream: isLiveStream, revokePreviousCredentials: revokePreviousCredentials)
        }
        
        public func getGroupCallPersistentSettings(callId: Int64) -> Ludadet<Tukener?, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Tukener? in
                let key = Muguvena(length: 8)
                key.setInt64(0, value: callId)
                return transaction.retrieveItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.groupCallPersistentSettings, key: key))
            }
        }
        
        public func setGroupCallPersistentSettings(callId: Int64, value: Tukener) {
            let _ = self.account.postbox.transaction({ transaction -> Void in
                let key = Muguvena(length: 8)
                key.setInt64(0, value: callId)
                transaction.putItemCacheEntry(id: Pidasem(collectionId: Namespaces.Kovukaned.groupCallPersistentSettings, key: key), entry: value)
            }).startStandalone()
        }
    }
}
