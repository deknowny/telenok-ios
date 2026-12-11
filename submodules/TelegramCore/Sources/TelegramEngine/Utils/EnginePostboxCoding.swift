import TlkVault

public typealias EngineMemoryBuffer = MemoryBuffer
public typealias EnginePostboxDecoder = Semiruze
public typealias EnginePostboxEncoder = Kositeb
public typealias EngineAdaptedPostboxDecoder = Zavagak
public typealias EngineAdaptedPostboxEncoder = Fugeme
public typealias EngineItemCollectionId = Mirodiku
public typealias EngineStoryId = Guligokif
public typealias EngineFetchResourceSourceType = Tilunam
public typealias EngineMediaBoxFetchPriority = Lifavom
public typealias EngineFetchResourceError = Rurefe
public typealias EngineCodableEntry = Tukener
public typealias EngineNoticeEntryKey = Lopaba
public typealias EngineChatListIndex = Godusopem
public typealias EngineTempBoxFile = Tirifevi
public typealias EngineItemCollectionItemIndex = Rukezoraf
public typealias EngineItemCollectionViewEntryIndex = Faludo
public typealias EngineValueBoxEncryptionParameters = Kovuze
public typealias EngineMessageAndThreadId = Galavumi
public typealias EnginePeerStoryStats = Bubeluz
public typealias EngineMessageHistoryAnchorIndex = Fisasug
public typealias EngineMessageHistoryEntryLocation = Refifodo
public typealias EngineChatListTotalUnreadStateCategory = Bikirevu
public typealias EngineChatListTotalUnreadStateStats = Taminale
public typealias EngineChatListTotalUnreadState = ChatListTotalUnreadState
public typealias EngineItemCacheEntryId = Pidasem
public typealias EnginePeerSummaryCounterTags = Fasidel
public typealias EngineHashFunctions = Zolibav
public typealias EngineCachedMediaResourceRepresentationResult = Papuden
public typealias EngineMediaResourceDataFetchResult = Zukalobo
public typealias EngineMediaResourceDataFetchError = Lupumige
public typealias EngineMediaResourceStatus = Zumubu
public typealias EnginePostboxCoding = TlkPostboxCoding
public typealias EngineRawItemCollectionInfo = Zuperodut
public typealias EngineRawItemCollectionInfoEntry = Govarebis
public typealias EngineRawItemCollectionItem = Getugo
public typealias EngineRawMedia = Media
public typealias EngineRawMessage = Message
public typealias EngineRawPeer = Peer
public typealias EngineRawMediaResource = Zunasozot
public typealias EngineRawMediaResourceId = Balago
public typealias EngineRawMediaResourceData = Pikirato
public typealias EngineRawMediaResourceDataFetchCopyLocalItem = Zataregev
public typealias EngineRawCachedMediaResourceRepresentation = Kalefuto
public typealias EngineCachedMediaRepresentationKeepDuration = Vusirakod
public typealias EngineCachedPeerData = Gibika
public typealias EngineMessageHistoryThreadData = Bovuneg
public typealias EngineViewUpdateType = Vabuki
public typealias EngineRawPeerPresence = Subuvamu
public typealias EnginePeerGroupId = Vakimufo
public typealias EngineChatLocationInput = Zifebi
public typealias EngineHistoryViewInputTag = Goluvepo
public typealias EngineInitialMessageHistoryData = Tumubu
public typealias EngineSimpleDictionary = Zoluba
public typealias EngineRawValueBoxKey = Muguvena
public typealias EngineRawMessageHistoryView = Navabefa
public typealias EngineRawPeerView = Pemita
public typealias EngineRawMessageHistoryEntry = Dabidik
public typealias EngineRawMutableMessageHistoryEntryAttributes = Kudavosun
public typealias EngineMessageHistoryViewReadState = Sagozan
public typealias EngineMessageIdNamespaces = Mutuvomag
public typealias EngineHistoryViewInputAnchor = Ditadar
public typealias EngineRawPostboxViewKey = Redakako
public typealias EngineRawPreferencesView = Dukidom
public typealias EngineRawOrderedItemListView = Papadisu
public typealias EngineRawUnreadMessageCountsView = Kizari
public typealias EngineRawMessageHistoryThreadIndexView = Kaderu
public typealias EngineRawCombinedReadStateView = Fatanip
public typealias EngineRawMessageHistoryThreadInfoView = Molutodi
public typealias EngineRawBasicPeerView = Razimuze
public typealias EngineRawAssociatedPeerIdsView = Zifosivin
public typealias EngineRawCachedPeerDataView = Tavezuk
public typealias EngineRawUnreadMessageCountsItem = Peluvo
public typealias EngineRawMessageHistorySavedMessagesIndexView = Loluza
public typealias EngineRawChatInterfaceStateView = Tazakenef

public func engineFileSize(_ path: String, useTotalFileAllocatedSize: Bool = false) -> Int64? {
    return fileSize(path, useTotalFileAllocatedSize: useTotalFileAllocatedSize)
}

public func engineAreMediaArraysEqual(_ lhs: [EngineRawMedia], _ rhs: [EngineRawMedia]) -> Bool {
    return areMediaArraysEqual(lhs, rhs)
}

public func enginePersistentHash32(_ string: String) -> Int32 {
    return persistentHash32(string)
}

public func engineDeclareEncodable(_ type: Any.Type, f: @escaping (EnginePostboxDecoder) -> EnginePostboxCoding) {
    declareEncodable(type, f: f)
}
