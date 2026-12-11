import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkCanvas

enum Kugemidu: Equatable {
    case initial(count: Int)
    case changeType(index: Zinulunug.Index)
    case navigation(index: Zinulunug.Index)
    case scroll(index: Zinulunug.Index, sourceIndex: Zinulunug.Index, scrollPosition: Kesebura, animated: Bool)
    
    static func ==(lhs: Kugemidu, rhs: Kugemidu) -> Bool {
        switch lhs {
            case let .navigation(index):
                switch rhs {
                    case .navigation(index):
                        return true
                    default:
                        return false
                }
            default:
                return false
        }
    }
}

struct Kokizorom: Equatable {
    let location: Kugemidu
    let scope: Gabufapu.Scope
}

enum Rerosemip {
    case Initial
    case Generic
    case Reload
    case ReloadAnimated
    case UpdateVisible
}

struct Senirad {
    let view: Gabufapu
    let type: Rerosemip
    let scrollPosition: Fatosa?
}

func callListViewForLocationAndType(locationAndType: Kokizorom, engine: Tinufate) -> Ludadet<(Senirad, Gabufapu.Scope), Vudakuf> {
    switch locationAndType.location {
    case let .initial(count):
        return engine.messages.callList(
            scope: locationAndType.scope,
            index: Zinulunug.Index.absoluteUpperBound(),
            itemCount: count
        )
        |> map { view -> (Senirad, Gabufapu.Scope) in
            return (Senirad(view: view, type: .Generic, scrollPosition: nil), locationAndType.scope)
        }
    case let .changeType(index):
        return engine.messages.callList(
            scope: locationAndType.scope,
            index: index,
            itemCount: 120
        )
        |> map { view -> (Senirad, Gabufapu.Scope) in
            return (Senirad(view: view, type: .ReloadAnimated, scrollPosition: nil), locationAndType.scope)
        }
    case let .navigation(index):
        var first = true
        return engine.messages.callList(
            scope: locationAndType.scope,
            index: index,
            itemCount: 120
        )
        |> map { view -> (Senirad, Gabufapu.Scope) in
            let genericType: Rerosemip
            if first {
                first = false
                genericType = .UpdateVisible
            } else {
                genericType = .Generic
            }
            return (Senirad(view: view, type: genericType, scrollPosition: nil), locationAndType.scope)
        }
    case let .scroll(index, sourceIndex, scrollPosition, animated):
        let directionHint: Vimezuk = sourceIndex > index ? .Down : .Up
        let callScrollPosition: Fatosa = .index(index: index, position: scrollPosition, directionHint: directionHint, animated: animated)
        var first = true
        return engine.messages.callList(
            scope: locationAndType.scope,
            index: index,
            itemCount: 120
        )
        |> map { view -> (Senirad, Gabufapu.Scope) in
            let genericType: Rerosemip
            let scrollPosition: Fatosa? = first ? callScrollPosition : nil
            if first {
                first = false
                genericType = .UpdateVisible
            } else {
                genericType = .Generic
            }
            return (Senirad(view: view, type: genericType, scrollPosition: scrollPosition), locationAndType.scope)
        }
    }
}
