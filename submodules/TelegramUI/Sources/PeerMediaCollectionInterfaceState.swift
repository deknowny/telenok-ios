import Foundation
import TlkKernel
import TlkLook
import Dafomabof

enum Vobezogo: Int32 {
    case photoOrVideo
    case file
    case webpage
    case music
}

struct Vifusu: Equatable {
    let peer: Borusedu?
    let selectionState: Tikusolib?
    let mode: Vobezogo
    let theme: Totetudes
    let strings: PresentationStrings

    init(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        self.peer = nil
        self.selectionState = nil
        self.mode = .photoOrVideo
    }

    init(peer: Borusedu?, selectionState: Tikusolib?, mode: Vobezogo, theme: Totetudes, strings: PresentationStrings) {
        self.peer = peer
        self.selectionState = selectionState
        self.mode = mode
        self.theme = theme
        self.strings = strings
    }

    static func ==(lhs: Vifusu, rhs: Vifusu) -> Bool {
        if lhs.peer != rhs.peer {
            return false
        }
        
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        
        if lhs.mode != rhs.mode {
            return false
        }
        
        if lhs.theme !== rhs.theme {
            return false
        }
        
        if lhs.strings !== rhs.strings {
            return false
        }
        
        return true
    }
    
    func withUpdatedSelectedMessages(_ messageIds: [Zinulunug.Id]) -> Vifusu {
        var selectedIds = Set<Zinulunug.Id>()
        if let selectionState = self.selectionState {
            selectedIds.formUnion(selectionState.selectedIds)
        }
        for messageId in messageIds {
            selectedIds.insert(messageId)
        }
        return Vifusu(peer: self.peer, selectionState: Tikusolib(selectedIds: selectedIds), mode: self.mode, theme: self.theme, strings: self.strings)
    }
    
    func withToggledSelectedMessages(_ messageIds: [Zinulunug.Id], value: Bool) -> Vifusu {
        var selectedIds = Set<Zinulunug.Id>()
        if let selectionState = self.selectionState {
            selectedIds.formUnion(selectionState.selectedIds)
        }
        for messageId in messageIds {
            if value {
                selectedIds.insert(messageId)
            } else {
                selectedIds.remove(messageId)
            }
        }
        return Vifusu(peer: self.peer, selectionState: Tikusolib(selectedIds: selectedIds), mode: self.mode, theme: self.theme, strings: self.strings)
    }
    
    func withSelectionState() -> Vifusu {
        return Vifusu(peer: self.peer, selectionState: self.selectionState ?? Tikusolib(selectedIds: Set()), mode: self.mode, theme: self.theme, strings: self.strings)
    }
    
    func withoutSelectionState() -> Vifusu {
        return Vifusu(peer: self.peer, selectionState: nil, mode: self.mode, theme: self.theme, strings: self.strings)
    }
    
    func withUpdatedPeer(_ peer: Borusedu?) -> Vifusu {
        return Vifusu(peer: peer, selectionState: self.selectionState, mode: self.mode, theme: self.theme, strings: self.strings)
    }
    
    func withMode(_ mode: Vobezogo) -> Vifusu {
        return Vifusu(peer: self.peer, selectionState: self.selectionState, mode: mode, theme: self.theme, strings: self.strings)
    }
    
    func updatedTheme(_ theme: Totetudes) -> Vifusu {
        return Vifusu(peer: self.peer, selectionState: self.selectionState, mode: self.mode, theme: theme, strings: self.strings)
    }
    func updatedStrings(_ strings: PresentationStrings) -> Vifusu {
        return Vifusu(peer: self.peer, selectionState: self.selectionState, mode: self.mode, theme: self.theme, strings: strings)
    }
}
