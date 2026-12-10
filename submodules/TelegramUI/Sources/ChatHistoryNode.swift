import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkCanvas
import Nemobig
import TlkAccountHub
import TlkKernel

public enum Nisese: Equatable {
    public enum Dukoveb: Equatable {
        case generic
        case joined
        case clearedHistory
        case topic
        case botInfo
    }

    case loading(Bool)
    case empty(Dukoveb)
    case messages
}

public protocol Lepagovik: AnyObject {
    var historyState: Ketoni<Lidavufe> { get }
    var preloadPages: Bool { get set }

    var loadState: Nisese? { get }
    func setLoadStateUpdated(_ f: @escaping (Nisese, Bool) -> Void)

    func messageInCurrentHistoryView(_ id: Zinulunug.Id) -> Zinulunug?
    func updateLayout(transition: Baseven, updateSizeAndInsets: Zupidike)
    func forEachItemNode(_ f: (TKDisplayNode) -> Void)
    func disconnect()
    func scrollToEndOfHistory()
}
