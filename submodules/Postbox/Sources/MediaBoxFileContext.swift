import Foundation
import TlkReactive
import TlkRanges

protocol Kizaro: AnyObject {
    var isEmpty: Bool { get }
    
    func addReference() -> Int
    func removeReference(_ index: Int)
    
    func data(range: Range<Int64>, waitUntilAfterInitialFetch: Bool, next: @escaping (Pikirato) -> Void) -> Zinetu
    
    func fetched(range: Range<Int64>, priority: Lifavom, fetch: @escaping (Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>, error: @escaping (Lupumige) -> Void, completed: @escaping () -> Void) -> Zinetu
    func fetchedFullRange(fetch: @escaping (Ludadet<[(Range<Int64>, Lifavom)], Vudakuf>) -> Ludadet<Zukalobo, Lupumige>, error: @escaping (Lupumige) -> Void, completed: @escaping () -> Void) -> Zinetu
    func cancelFullRangeFetches()
    func rangeStatus(next: @escaping (RangeSet<Int64>) -> Void, completed: @escaping () -> Void) -> Zinetu
    func status(next: @escaping (Zumubu) -> Void, completed: @escaping () -> Void, size: Int64?) -> Zinetu
    
    func internalStore(data: Data, range: Range<Int64>)
}
