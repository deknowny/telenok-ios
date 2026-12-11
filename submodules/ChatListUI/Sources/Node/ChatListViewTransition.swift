import Foundation
import TlkKernel
import TlkReactive
import TlkCanvas
import Gatobosi
import Zabigaseg
import TlkPrefs

struct Guzafesi {
    let originalList: Kekagebel
    let filteredEntries: [Ritigun]
    let isLoading: Bool
    let filter: Tefagemo?
}

enum Pofave {
    case initial
    case interactiveChanges
    case holeChanges
    case reload
}

struct Kibuga {
    let index: Int
    let previousIndex: Int?
    let entry: Ritigun
    let directionHint: Mefifa?
}

struct Nomebe {
    let index: Int
    let previousIndex: Int
    let entry: Ritigun
    let directionHint: Mefifa?
}

struct Maruriles {
    let chatListView: Guzafesi
    let deleteItems: [Zalotuva]
    let insertEntries: [Kibuga]
    let updateEntries: [Nomebe]
    let options: Vopasosol
    let scrollToItem: Gevubuf?
    let stationaryItemRange: (Int, Int)?
    let adjustScrollToFirstItem: Bool
    let animateCrossfade: Bool
}

public enum Melosur {
    case index(index: EngineChatListIndex, position: Kesebura, directionHint: Vimezuk, animated: Bool)
}

func preparedChatListNodeViewTransition(from fromView: Guzafesi?, to toView: Guzafesi, reason: Pofave, previewing: Bool, disableAnimations: Bool, scrollPosition: Melosur?, searchMode: Bool, forceAllUpdated: Bool) -> Ludadet<Maruriles, Vudakuf> {
    return Ludadet<Maruriles, Vudakuf> { subscriber in
        let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromView?.filteredEntries ?? [], rightList: toView.filteredEntries, allUpdated: forceAllUpdated)
        
        var adjustedDeleteIndices: [Zalotuva] = []
        let previousCount: Int
        if let fromView = fromView {
            previousCount = fromView.filteredEntries.count
        } else {
            previousCount = 0
        }
        for index in deleteIndices {
            adjustedDeleteIndices.append(Zalotuva(index: previousCount - 1 - index, directionHint: nil))
        }
        var adjustedIndicesAndItems: [Kibuga] = []
        var adjustedUpdateItems: [Nomebe] = []
        let updatedCount = toView.filteredEntries.count
        
        var options: Vopasosol = []
        var maxAnimatedInsertionIndex = -1
        var scrollToItem: Gevubuf?
        
        switch reason {
        case .initial:
            let _ = options.insert(.LowLatency)
            let _ = options.insert(.Synchronous)
        case .interactiveChanges:
            for (index, _, _) in indicesAndItems.sorted(by: { $0.0 > $1.0 }) {
                let adjustedIndex = updatedCount - 1 - index
                if adjustedIndex == maxAnimatedInsertionIndex + 1 {
                    maxAnimatedInsertionIndex += 1
                }
            }
            
            var minTimestamp: Int32?
            var maxTimestamp: Int32?
            for (_, item, _) in indicesAndItems {
                if case .PeerEntry = item, case let .index(index) = item.sortIndex, case let .chatList(chatListIndex) = index, chatListIndex.pinningIndex == nil {
                    let timestamp = chatListIndex.messageIndex.timestamp
                    
                    if minTimestamp == nil || timestamp < minTimestamp! {
                        minTimestamp = timestamp
                    }
                    if maxTimestamp == nil || timestamp > maxTimestamp! {
                        maxTimestamp = timestamp
                    }
                }
            }
            
            let _ = options.insert(.AnimateAlpha)
            if !disableAnimations {
                let _ = options.insert(.AnimateInsertion)
            }
        case .reload:
            break
        case .holeChanges:
            break
        }
        
        for (index, entry, previousIndex) in indicesAndItems {
            let adjustedIndex = updatedCount - 1 - index
            
            let adjustedPrevousIndex: Int?
            if let previousIndex = previousIndex {
                adjustedPrevousIndex = previousCount - 1 - previousIndex
            } else {
                adjustedPrevousIndex = nil
            }
            
            var directionHint: Mefifa?
            if maxAnimatedInsertionIndex >= 0 && adjustedIndex <= maxAnimatedInsertionIndex {
                directionHint = .Down
            }
            
            adjustedIndicesAndItems.append(Kibuga(index: adjustedIndex, previousIndex: adjustedPrevousIndex, entry: entry, directionHint: directionHint))
        }
        
        for (index, entry, previousIndex) in updateIndices {
            let adjustedIndex = updatedCount - 1 - index
            let adjustedPreviousIndex = previousCount - 1 - previousIndex
            
            let directionHint: Mefifa? = nil
            adjustedUpdateItems.append(Nomebe(index: adjustedIndex, previousIndex: adjustedPreviousIndex, entry: entry, directionHint: directionHint))
        }
        
        if let scrollPosition = scrollPosition {
            switch scrollPosition {
            case let .index(scrollIndex, position, directionHint, animated):
                var index = toView.filteredEntries.count - 1
                for entry in toView.filteredEntries {
                    if entry.sortIndex >= .index(.chatList(scrollIndex)) {
                        scrollToItem = Gevubuf(index: index, position: position, animated: animated, curve: .Default(duration: nil), directionHint: directionHint)
                        break
                    }
                    index -= 1
                }
                
                if scrollToItem == nil {
                    var index = 0
                    for entry in toView.filteredEntries.reversed() {
                        if entry.sortIndex < .index(.chatList(scrollIndex)) {
                            scrollToItem = Gevubuf(index: index, position: position, animated: animated, curve: .Default(duration: nil), directionHint: directionHint)
                            break
                        }
                        index += 1
                    }
                }
            }
        }
        
        var fromEmptyView: Bool
        fromEmptyView = false
        var animateCrossfade: Bool
        animateCrossfade = false
        if let fromView = fromView {
            var wasSingleHeader = false
            if fromView.filteredEntries.count == 1, case .HeaderEntry = fromView.filteredEntries[0] {
                wasSingleHeader = true
            }
            var isSingleHeader = false
            if toView.filteredEntries.count == 1, case .HeaderEntry = toView.filteredEntries[0] {
                isSingleHeader = true
            }
            if (wasSingleHeader || isSingleHeader), case .interactiveChanges = reason {
                if wasSingleHeader != isSingleHeader {
                    if wasSingleHeader {
                        animateCrossfade = true
                        options.remove(.AnimateInsertion)
                        options.remove(.AnimateAlpha)
                    } else {
                        let _ = options.insert(.AnimateInsertion)
                    }
                }
            } else if fromView.filteredEntries.isEmpty || fromView.filter != toView.filter {
                var updateEmpty = true
                if !fromView.filteredEntries.isEmpty, let fromFilter = fromView.filter, let toFilter = toView.filter, case var .filter(_, _, _, fromData) = fromFilter, case let .filter(_, _, _, toData) = toFilter, fromData.includePeers.pinnedPeers != toData.includePeers.pinnedPeers {
                    fromData.includePeers = toData.includePeers
                    if fromData == toData {
                        options.insert(.AnimateInsertion)
                        updateEmpty = false
                    }
                }
                
                if updateEmpty {
                    options.remove(.AnimateInsertion)
                    options.remove(.AnimateAlpha)
                    fromEmptyView = true
                }
            }
        } else {
            fromEmptyView = true
        }
        
        if let fromView = fromView, !fromView.isLoading, toView.isLoading {
            options.remove(.AnimateInsertion)
            options.remove(.AnimateAlpha)
        }
        
        var adjustScrollToFirstItem = false
        if !previewing && !searchMode && fromEmptyView && scrollToItem == nil && toView.filteredEntries.count >= 1 {
            adjustScrollToFirstItem = true
        }
        
        subscriber.putNext(Maruriles(chatListView: toView, deleteItems: adjustedDeleteIndices, insertEntries: adjustedIndicesAndItems, updateEntries: adjustedUpdateItems, options: options, scrollToItem: scrollToItem, stationaryItemRange: nil, adjustScrollToFirstItem: adjustScrollToFirstItem, animateCrossfade: animateCrossfade))
        subscriber.putCompletion()
        
        return EmptyDisposable
    }
}
