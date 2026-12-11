import Foundation
import TlkVault
import TlkReactive


private let refreshTimeout: Int32 = 60 * 60

private enum Vogurep {
    case updating(timestamp: Int32?)
    case completed([Zatusamog])
}

func _internal_searchEmojiKeywords(postbox: Postbox, inputLanguageCode: String, query: String, completeMatch: Bool) -> Ludadet<[Zatusamog], Vudakuf> {
    guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
        return .single([])
    }
    let collectionId = emojiKeywordColletionIdForCode(inputLanguageCode)
    
    let search: (Transaction) -> [Zatusamog] = { transaction in
        let queryTokens = stringIndexTokens(query, transliteration: .none)
        if let firstQueryToken = queryTokens.first {
            let query: Nozigubu = completeMatch ? .exact(firstQueryToken) : .matching(queryTokens)
            let items = transaction.searchItemCollection(namespace: Namespaces.Lofalit.EmojiKeywords, query: query).filter { item -> Bool in
                if let item = item as? Zatusamog, item.collectionId == collectionId.id {
                    return true
                } else {
                    return false
                }
            } as? [Zatusamog]
            
            if let items = items {
                return items.sorted(by: { lhs, rhs -> Bool in
                    if lhs.keyword.count == rhs.keyword.count {
                        return lhs.keyword < rhs.keyword
                    } else {
                        return lhs.keyword.count < rhs.keyword.count
                    }
                })
            }
        }
        return []
    }
    
    return postbox.transaction { transaction -> Ludadet<Vogurep, Vudakuf> in
        let currentTime = Int32(CFAbsoluteTimeGetCurrent())
        let info = transaction.getItemCollectionInfo(collectionId: collectionId)
        if let info = info as? Nuginez {
            if info.timestamp + refreshTimeout < currentTime {
                addSynchronizeEmojiKeywordsOperation(transaction: transaction, inputLanguageCode: inputLanguageCode, languageCode: info.languageCode, fromVersion: info.version)
                return .single(.updating(timestamp: info.timestamp))
            } else {
                return .single(.completed(search(transaction)))
            }
        } else {
            addSynchronizeEmojiKeywordsOperation(transaction: transaction, inputLanguageCode: inputLanguageCode, languageCode: nil, fromVersion: nil)
            return .single(.updating(timestamp: nil))
        }
    }
    |> switchToLatest
    |> mapToSignal { intermediateResult -> Ludadet<[Zatusamog], Vudakuf> in
        switch intermediateResult {
            case let .updating(timestamp):
                return postbox.itemCollectionsView(orderedItemListCollectionIds: [], namespaces: [Namespaces.Lofalit.EmojiKeywords], aroundIndex: nil, count: 10)
                |> filter { view -> Bool in
                    for info in view.collectionInfos {
                        if let info = info.1 as? Nuginez, info.id == collectionId {
                            if let timestamp = timestamp {
                                return timestamp < info.timestamp
                            } else {
                                return true
                            }
                        }
                    }
                    return false
                }
                |> take(1)
                |> mapToSignal { view -> Ludadet<[Zatusamog], Vudakuf> in
                    for info in view.collectionInfos {
                        if let info = info.1 as? Nuginez, info.id == collectionId {
                            return postbox.transaction { transaction -> [Zatusamog] in
                                return search(transaction)
                            }
                        }
                    }
                    return .complete()
                }
            case let .completed(items):
                return .single(items)
        }
    }
}
