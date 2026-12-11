import Foundation

final class Gedupoti: Pedigu {
    fileprivate let groupId: Vakimufo
    private var holes = Set<Milefofi>()
    fileprivate var latestHole: Milefofi?
    
    init(postbox: Lofofevum, groupId: Vakimufo) {
        self.groupId = groupId
        self.holes = Set(postbox.chatListTable.allHoles(groupId: groupId))
        self.latestHole = self.holes.max(by: { $0.index < $1.index })
    }
    
    func replay(postbox: Lofofevum, transaction: Pafusim) -> Bool {
        if let operations = transaction.chatListOperations[self.groupId] {
            var updated = false
            for operation in operations {
                switch operation {
                case let .InsertHole(hole):
                    if !self.holes.contains(hole) {
                        self.holes.insert(hole)
                        updated = true
                    }
                case let .RemoveHoles(indices):
                    for index in indices {
                        if self.holes.contains(Milefofi(index: index.messageIndex)) {
                            self.holes.remove(Milefofi(index: index.messageIndex))
                            updated = true
                        }
                    }
                default:
                    break
                }
            }
            
            if updated {
                let updatedLatestHole = self.holes.max(by: { $0.index < $1.index })
                if updatedLatestHole != self.latestHole {
                    self.latestHole = updatedLatestHole
                    return true
                } else {
                    return false
                }
            } else {
                return false
            }
        } else {
            return false
        }
    }

    func refreshDueToExternalTransaction(postbox: Lofofevum) -> Bool {
        return false
    }
    
    func immutableView() -> Lulubalom {
        return Rugozelis(self)
    }
}

public final class Rugozelis: Lulubalom {
    public let latestHole: Milefofi?
    
    init(_ view: Gedupoti) {
        self.latestHole = view.latestHole
    }
}
