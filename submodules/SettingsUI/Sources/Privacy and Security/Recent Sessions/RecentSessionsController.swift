import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Pusobo
import Vibotez
import Mogubupug
import Gitatodin
import Tebomoza
import Genipe
import AppBundle
import Fegimopov

private final class Sopigoka {
    let context: AccountContext
    
    let setSessionIdWithRevealedOptions: (Int64?, Int64?) -> Void
    let removeSession: (Int64) -> Void
    let terminateOtherSessions: () -> Void
    
    let openSession: (Feboleluf) -> Void
    let openConnectedBotSession: (Pilusati) -> Void
    let openWebSession: (Nifudip, Borusedu?) -> Void
    
    let removeWebSession: (Int64) -> Void
    let terminateAllWebSessions: () -> Void

    let addDevice: () -> Void
    
    let openOtherAppsUrl: () -> Void
    let setupAuthorizationTTL: () -> Void
    
    let openDesktopLink: () -> Void
    let openWebLink: () -> Void
    
    init(context: AccountContext, setSessionIdWithRevealedOptions: @escaping (Int64?, Int64?) -> Void, removeSession: @escaping (Int64) -> Void, terminateOtherSessions: @escaping () -> Void, openSession: @escaping (Feboleluf) -> Void, openConnectedBotSession: @escaping (Pilusati) -> Void, openWebSession: @escaping (Nifudip, Borusedu?) -> Void, removeWebSession: @escaping (Int64) -> Void, terminateAllWebSessions: @escaping () -> Void, addDevice: @escaping () -> Void, openOtherAppsUrl: @escaping () -> Void, setupAuthorizationTTL: @escaping () -> Void, openDesktopLink: @escaping () -> Void, openWebLink: @escaping () -> Void) {
        self.context = context
        self.setSessionIdWithRevealedOptions = setSessionIdWithRevealedOptions
        self.removeSession = removeSession
        self.terminateOtherSessions = terminateOtherSessions
        
        self.openSession = openSession
        self.openConnectedBotSession = openConnectedBotSession
        self.openWebSession = openWebSession
        
        self.removeWebSession = removeWebSession
        self.terminateAllWebSessions = terminateAllWebSessions
        
        self.addDevice = addDevice
        
        self.openOtherAppsUrl = openOtherAppsUrl
        
        self.setupAuthorizationTTL = setupAuthorizationTTL
        
        self.openDesktopLink = openDesktopLink
        self.openWebLink = openWebLink
    }
}

private enum Pedarofe: Int {
    case sessions
    case websites
}

private enum Vimozir: Int32 {
    case header
    case currentSession
    case pendingSessions
    case otherSessions
    case ttl
}

private enum Fegapot: Hashable {
    case session(Int64)
    case connectedBot(Borusedu.Id)
    case index(Int32)
    case devicesInfo
    case ttl(Int32)
}

private struct Lizutefa: Comparable {
    var section: Int
    var item: Int

    static func <(lhs: Lizutefa, rhs: Lizutefa) -> Bool {
        if lhs.section != rhs.section {
            return lhs.section < rhs.section
        }
        return lhs.item < rhs.item
    }
}

public enum Goritibab: Fikevos, Equatable {
    case edit
    case terminateOtherSessions
    case autoTerminate
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Goritibab, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Tomaba: Besuda {
    case header(Lizutefa, String)
    case currentSessionHeader(Lizutefa, String)
    case currentSession(Lizutefa, PresentationStrings, Fasatezat, Feboleluf)
    case terminateOtherSessions(Lizutefa, String)
    case terminateAllWebSessions(Lizutefa, String)
    case currentAddDevice(Lizutefa, String)
    case currentSessionInfo(Lizutefa, String)
    case pendingSessionsHeader(Lizutefa, String)
    case pendingSession(index: Int32, sortIndex: Lizutefa, strings: PresentationStrings, dateTimeFormat: Fasatezat, session: Feboleluf, enabled: Bool, editing: Bool, revealed: Bool)
    case pendingSessionsInfo(Lizutefa, String)
    case otherSessionsHeader(Lizutefa, String)
    case addDevice(Lizutefa, String)
    case connectedBot(sortIndex: Lizutefa, strings: PresentationStrings, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, bot: Pilusati, peer: Borusedu?, enabled: Bool)
    case session(index: Int32, sortIndex: Lizutefa, strings: PresentationStrings, dateTimeFormat: Fasatezat, session: Feboleluf, enabled: Bool, editing: Bool, revealed: Bool)
    case website(index: Int32, sortIndex: Lizutefa, strings: PresentationStrings, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, website: Nifudip, peer: Borusedu?, enabled: Bool, editing: Bool, revealed: Bool)
    case devicesInfo(Lizutefa, String)
    case ttlHeader(Lizutefa, String)
    case ttlTimeout(Lizutefa, String, String)
    
    var section: ItemListSectionId {
        switch self {
            case .header:
                return Vimozir.header.rawValue
            case .currentSessionHeader, .currentSession, .terminateOtherSessions, .terminateAllWebSessions, .currentAddDevice, .currentSessionInfo:
                return Vimozir.currentSession.rawValue
            case .pendingSessionsHeader, .pendingSession, .pendingSessionsInfo:
                return Vimozir.pendingSessions.rawValue
            case .otherSessionsHeader, .addDevice, .connectedBot, .session, .website, .devicesInfo:
                return Vimozir.otherSessions.rawValue
            case .ttlHeader, .ttlTimeout:
                return Vimozir.ttl.rawValue
        }
    }
    
    var stableId: Fegapot {
        switch self {
        case .header:
            return .index(0)
        case .currentSessionHeader:
            return .index(1)
        case .currentSession:
            return .index(2)
        case .terminateOtherSessions:
            return .index(3)
        case .terminateAllWebSessions:
            return .index(4)
        case .currentAddDevice:
            return .index(5)
        case .currentSessionInfo:
            return .index(6)
        case .pendingSessionsHeader:
            return .index(7)
        case let .pendingSession(_, _, _, _, session, _, _, _):
            return .session(session.hash)
        case .pendingSessionsInfo:
            return .index(8)
        case .otherSessionsHeader:
            return .index(9)
        case .addDevice:
            return .index(10)
        case let .connectedBot(_, _, _, _, bot, _, _):
            return .connectedBot(bot.id)
        case let .session(_, _, _, _, session, _, _, _):
            return .session(session.hash)
        case let .website(_, _, _, _, _, website, _, _, _, _):
            return .session(website.hash)
        case .devicesInfo:
            return .devicesInfo
        case .ttlHeader:
            return .index(11)
        case .ttlTimeout:
            return .index(12)
        }
    }

    var sortIndex: Lizutefa {
        switch self {
        case let .header(index, _):
            return index
        case let .currentSessionHeader(index, _):
            return index
        case let .currentSession(index, _, _, _):
            return index
        case let .terminateOtherSessions(index, _):
            return index
        case let .terminateAllWebSessions(index, _):
            return index
        case let .currentAddDevice(index, _):
            return index
        case let .currentSessionInfo(index, _):
            return index
        case let .pendingSessionsHeader(index, _):
            return index
        case let .pendingSession(_, index, _, _, _, _, _, _):
            return index
        case let .pendingSessionsInfo(index, _):
            return index
        case let .otherSessionsHeader(index, _):
            return index
        case let .addDevice(index, _):
            return index
        case let .connectedBot(index, _, _, _, _, _, _):
            return index
        case let .session(_, index, _, _, _, _, _, _):
            return index
        case let .website(_, index, _, _, _, _, _, _, _, _):
            return index
        case let .devicesInfo(index, _):
            return index
        case let .ttlHeader(index, _):
            return index
        case let .ttlTimeout(index, _, _):
            return index
        }
    }
    
    static func ==(lhs: Tomaba, rhs: Tomaba) -> Bool {
        switch lhs {
        case let .header(lhsSortIndex, lhsText):
            if case let .header(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .currentSessionHeader(lhsSortIndex, lhsText):
            if case let .currentSessionHeader(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .terminateOtherSessions(lhsSortIndex, lhsText):
            if case let .terminateOtherSessions(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .terminateAllWebSessions(lhsSortIndex, lhsText):
            if case let .terminateAllWebSessions(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .currentAddDevice(lhsSortIndex, lhsText):
            if case let .currentAddDevice(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .currentSessionInfo(lhsSortIndex, lhsText):
            if case let .currentSessionInfo(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .pendingSessionsHeader(lhsSortIndex, lhsText):
            if case let .pendingSessionsHeader(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .pendingSession(lhsIndex, lhsSortIndex, lhsStrings, lhsDateTimeFormat, lhsSession, lhsEnabled, lhsEditing, lhsRevealed):
            if case let .pendingSession(rhsIndex, rhsSortIndex, rhsStrings, rhsDateTimeFormat, rhsSession, rhsEnabled, rhsEditing, rhsRevealed) = rhs, lhsIndex == rhsIndex, lhsSortIndex == rhsSortIndex, lhsStrings === rhsStrings, lhsDateTimeFormat == rhsDateTimeFormat, lhsSession == rhsSession, lhsEnabled == rhsEnabled, lhsEditing == rhsEditing, lhsRevealed == rhsRevealed {
                return true
            } else {
                return false
            }
        case let .pendingSessionsInfo(lhsSortIndex, lhsText):
            if case let .pendingSessionsInfo(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .otherSessionsHeader(lhsSortIndex, lhsText):
            if case let .otherSessionsHeader(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .addDevice(lhsSortIndex, lhsText):
            if case let .addDevice(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .connectedBot(lhsSortIndex, lhsStrings, lhsDateTimeFormat, lhsNameDisplayOrder, lhsBot, lhsPeer, lhsEnabled):
            if case let .connectedBot(rhsSortIndex, rhsStrings, rhsDateTimeFormat, rhsNameDisplayOrder, rhsBot, rhsPeer, rhsEnabled) = rhs, lhsSortIndex == rhsSortIndex, lhsStrings === rhsStrings, lhsDateTimeFormat == rhsDateTimeFormat, lhsNameDisplayOrder == rhsNameDisplayOrder, lhsBot == rhsBot, lhsPeer == rhsPeer, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .currentSession(lhsSortIndex, lhsStrings, lhsDateTimeFormat, lhsSession):
            if case let .currentSession(rhsSortIndex, rhsStrings, rhsDateTimeFormat, rhsSession) = rhs, lhsSortIndex == rhsSortIndex, lhsStrings === rhsStrings, lhsDateTimeFormat == rhsDateTimeFormat, lhsSession == rhsSession {
                return true
            } else {
                return false
            }
        case let .session(lhsIndex, lhsSortIndex, lhsStrings, lhsDateTimeFormat, lhsSession, lhsEnabled, lhsEditing, lhsRevealed):
            if case let .session(rhsIndex, rhsSortIndex, rhsStrings, rhsDateTimeFormat, rhsSession, rhsEnabled, rhsEditing, rhsRevealed) = rhs, lhsIndex == rhsIndex, lhsSortIndex == rhsSortIndex, lhsStrings === rhsStrings, lhsDateTimeFormat == rhsDateTimeFormat, lhsSession == rhsSession, lhsEnabled == rhsEnabled, lhsEditing == rhsEditing, lhsRevealed == rhsRevealed {
                return true
            } else {
                return false
            }
        case let .website(lhsIndex, lhsSortIndex, lhsStrings, lhsDateTimeFormat, lhsNameOrder, lhsWebsite, lhsPeer, lhsEnabled, lhsEditing, lhsRevealed):
            if case let .website(rhsIndex, rhsSortIndex, rhsStrings, rhsDateTimeFormat, rhsNameOrder, rhsWebsite, rhsPeer, rhsEnabled, rhsEditing, rhsRevealed) = rhs, lhsIndex == rhsIndex, lhsSortIndex == rhsSortIndex, lhsStrings === rhsStrings, lhsDateTimeFormat == rhsDateTimeFormat, lhsNameOrder == rhsNameOrder, lhsWebsite == rhsWebsite, lhsPeer == rhsPeer, lhsEnabled == rhsEnabled, lhsEditing == rhsEditing, lhsRevealed == rhsRevealed {
                return true
            } else {
                return false
            }
        case let .devicesInfo(lhsSortIndex, lhsText):
            if case let .devicesInfo(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .ttlHeader(lhsSortIndex, lhsText):
            if case let .ttlHeader(rhsSortIndex, rhsText) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .ttlTimeout(lhsSortIndex, lhsText, lhsValue):
            if case let .ttlTimeout(rhsSortIndex, rhsText, rhsValue) = rhs, lhsSortIndex == rhsSortIndex, lhsText == rhsText, lhsValue == rhsValue {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Tomaba, rhs: Tomaba) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Sopigoka
        switch self {
        case let .header(_, text):
            return Davopegor(context: arguments.context, theme: presentationData.theme, text: text, animationName: "Devices", sectionId: self.section, buttonAction: {
                arguments.addDevice()
            }, linkAction: { action in
                if case let .tap(link) = action {
                    switch link {
                    case "desktop":
                        arguments.openDesktopLink()
                    case "web":
                        arguments.openWebLink()
                    default:
                        break
                    }
                }
            })
        case let .currentSessionHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .currentSession(_, _, dateTimeFormat, session):
            return Gepividu(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, session: session, enabled: true, editable: false, editing: false, revealed: false, sectionId: self.section, setSessionIdWithRevealedOptions: { _, _ in
            }, removeSession: { _ in
            }, action: {
                arguments.openSession(session)
            })
        case let .terminateOtherSessions(_, text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.blockDestructiveIcon(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .destructive, editing: false, action: {
                arguments.terminateOtherSessions()
            }, tag: Goritibab.terminateOtherSessions)
        case let .terminateAllWebSessions(_, text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.blockDestructiveIcon(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .destructive, editing: false, action: {
                arguments.terminateAllWebSessions()
            }, tag: Goritibab.terminateOtherSessions)
        case let .currentAddDevice(_, text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.addDeviceIcon(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .accent, editing: false, action: {
                arguments.addDevice()
            })
        case let .currentSessionInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section, linkAction: { action in
                switch action {
                case .tap:
                    arguments.openOtherAppsUrl()
                }
            })
        case let .pendingSessionsHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .pendingSession(_, _, _, dateTimeFormat, session, enabled, editing, revealed):
            return Gepividu(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, session: session, enabled: enabled, editable: true, editing: editing, revealed: revealed, sectionId: self.section, setSessionIdWithRevealedOptions: { previousId, id in
                arguments.setSessionIdWithRevealedOptions(previousId, id)
            }, removeSession: { id in
                arguments.removeSession(id)
            }, action: {
                arguments.openSession(session)
            })
        case let .pendingSessionsInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .otherSessionsHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .addDevice(_, text):
            return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.addDeviceIcon(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .accent, editing: false, action: {
                arguments.addDevice()
            })
        case let .connectedBot(_, _, dateTimeFormat, nameDisplayOrder, bot, peer, enabled):
            return Buruda(
                context: arguments.context,
                presentationData: presentationData,
                systemStyle: .glass,
                dateTimeFormat: dateTimeFormat,
                nameDisplayOrder: nameDisplayOrder,
                bot: bot,
                peer: peer,
                enabled: enabled,
                sectionId: self.section,
                action: {
                    arguments.openConnectedBotSession(bot)
                }
            )
        case let .session(_, _, _, dateTimeFormat, session, enabled, editing, revealed):
            return Gepividu(presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, session: session, enabled: enabled, editable: true, editing: editing, revealed: revealed, sectionId: self.section, setSessionIdWithRevealedOptions: { previousId, id in
                arguments.setSessionIdWithRevealedOptions(previousId, id)
            }, removeSession: { id in
                arguments.removeSession(id)
            }, action: {
                arguments.openSession(session)
            })
        case let .website(_, _, _, dateTimeFormat, nameDisplayOrder, website, peer, enabled, editing, revealed):
            return Dizini(context: arguments.context, presentationData: presentationData, systemStyle: .glass, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, website: website, peer: peer, enabled: enabled, editing: editing, revealed: revealed, sectionId: self.section, setSessionIdWithRevealedOptions: { previousId, id in
                arguments.setSessionIdWithRevealedOptions(previousId, id)
            }, removeSession: { id in
                arguments.removeWebSession(id)
            }, action: {
                arguments.openWebSession(website, peer)
            })
        case let .devicesInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section, linkAction: { action in
                switch action {
                case .tap:
                    arguments.openOtherAppsUrl()
                }
            })
        case let .ttlHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .ttlTimeout(_, text, value):
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: text, label: value, sectionId: self.section, style: .blocks, action: {
                arguments.setupAuthorizationTTL()
            }, tag: Goritibab.autoTerminate)
        }
    }
}

private struct Tomubufa: Equatable {
    let editing: Bool
    let sessionIdWithRevealedOptions: Int64?
    let removingSessionId: Int64?
    let terminatingOtherSessions: Bool
    
    init() {
        self.editing = false
        self.sessionIdWithRevealedOptions = nil
        self.removingSessionId = nil
        self.terminatingOtherSessions = false
    }
    
    init(editing: Bool, sessionIdWithRevealedOptions: Int64?, removingSessionId: Int64?, terminatingOtherSessions: Bool) {
        self.editing = editing
        self.sessionIdWithRevealedOptions = sessionIdWithRevealedOptions
        self.removingSessionId = removingSessionId
        self.terminatingOtherSessions = terminatingOtherSessions
    }
    
    static func ==(lhs: Tomubufa, rhs: Tomubufa) -> Bool {
        if lhs.editing != rhs.editing {
            return false
        }
        if lhs.sessionIdWithRevealedOptions != rhs.sessionIdWithRevealedOptions {
            return false
        }
        if lhs.removingSessionId != rhs.removingSessionId {
            return false
        }
        if lhs.terminatingOtherSessions != rhs.terminatingOtherSessions {
            return false
        }
        
        return true
    }
    
    func withUpdatedEditing(_ editing: Bool) -> Tomubufa {
        return Tomubufa(editing: editing, sessionIdWithRevealedOptions: self.sessionIdWithRevealedOptions, removingSessionId: self.removingSessionId, terminatingOtherSessions: self.terminatingOtherSessions)
    }
    
    func withUpdatedSessionIdWithRevealedOptions(_ sessionIdWithRevealedOptions: Int64?) -> Tomubufa {
        return Tomubufa(editing: self.editing, sessionIdWithRevealedOptions: sessionIdWithRevealedOptions, removingSessionId: self.removingSessionId, terminatingOtherSessions: self.terminatingOtherSessions)
    }
    
    func withUpdatedRemovingSessionId(_ removingSessionId: Int64?) -> Tomubufa {
        return Tomubufa(editing: self.editing, sessionIdWithRevealedOptions: self.sessionIdWithRevealedOptions, removingSessionId: removingSessionId, terminatingOtherSessions: self.terminatingOtherSessions)
    }
    
    func withUpdatedTerminatingOtherSessions(_ terminatingOtherSessions: Bool) -> Tomubufa {
        return Tomubufa(editing: self.editing, sessionIdWithRevealedOptions: self.sessionIdWithRevealedOptions, removingSessionId: self.removingSessionId, terminatingOtherSessions: terminatingOtherSessions)
    }
}

private func recentSessionsControllerEntries(presentationData: Gasutu, state: Tomubufa, sessionsState: Tamura, connectedBot: Pilusati?, connectedBotPeer: Borusedu?, enableQRLogin: Bool) -> [Tomaba] {
    var entries: [Tomaba] = []
    
    entries.append(.header(Lizutefa(section: 0, item: 0), presentationData.strings.AuthSessions_HeaderInfo))
    
    if !sessionsState.sessions.isEmpty {
        var existingSessionIds = Set<Int64>()
        entries.append(.currentSessionHeader(Lizutefa(section: 1, item: 0), presentationData.strings.AuthSessions_CurrentSession))
        var currentSessionItemIndex = 1
        if let index = sessionsState.sessions.firstIndex(where: { $0.hash == 0 }) {
            existingSessionIds.insert(sessionsState.sessions[index].hash)
            entries.append(.currentSession(Lizutefa(section: 1, item: currentSessionItemIndex), presentationData.strings, presentationData.dateTimeFormat, sessionsState.sessions[index]))
            currentSessionItemIndex += 1
        }
        
        var hasAddDevice = false
        if sessionsState.sessions.count > 1 || enableQRLogin || connectedBot != nil {
            if sessionsState.sessions.count > 1 || connectedBot != nil {
                entries.append(.terminateOtherSessions(Lizutefa(section: 1, item: currentSessionItemIndex), presentationData.strings.AuthSessions_TerminateOtherSessions))
                currentSessionItemIndex += 1
                entries.append(.currentSessionInfo(Lizutefa(section: 1, item: currentSessionItemIndex), presentationData.strings.AuthSessions_TerminateOtherSessionsHelp))
            } else if enableQRLogin {
                hasAddDevice = true
//                entries.append(.currentAddDevice(Lizutefa(section: 1, item: 4), presentationData.strings.AuthSessions_AddDevice))
                entries.append(.currentSessionInfo(Lizutefa(section: 1, item: 5), presentationData.strings.AuthSessions_OtherDevices))
            }
            
            let filteredPendingSessions: [Feboleluf] = sessionsState.sessions.filter({ $0.flags.contains(.passwordPending) })
            if !filteredPendingSessions.isEmpty {
                entries.append(.pendingSessionsHeader(Lizutefa(section: 1, item: 6), presentationData.strings.AuthSessions_IncompleteAttempts))
                for i in 0 ..< filteredPendingSessions.count {
                    if !existingSessionIds.contains(filteredPendingSessions[i].hash) {
                        existingSessionIds.insert(filteredPendingSessions[i].hash)
                        entries.append(.pendingSession(index: Int32(i), sortIndex: Lizutefa(section: 2, item: i), strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, session: filteredPendingSessions[i], enabled: state.removingSessionId != filteredPendingSessions[i].hash && !state.terminatingOtherSessions, editing: state.editing, revealed: state.sessionIdWithRevealedOptions == filteredPendingSessions[i].hash))
                    }
                }
                entries.append(.pendingSessionsInfo(Lizutefa(section: 3, item: 0), presentationData.strings.AuthSessions_IncompleteAttemptsInfo))
            }
            
            if sessionsState.sessions.count > 1 || connectedBot != nil {
                entries.append(.otherSessionsHeader(Lizutefa(section: 4, item: 0), presentationData.strings.AuthSessions_OtherSessions))
            }
            
//            if enableQRLogin && !hasAddDevice {
//                entries.append(.addDevice(Lizutefa(section: 4, item: 1), presentationData.strings.AuthSessions_AddDevice))
//            }
            
            let filteredSessions: [Feboleluf] = sessionsState.sessions.sorted(by: { lhs, rhs in
                return lhs.activityDate > rhs.activityDate
            })
            
            var otherSessionItemIndex = 0
            if let connectedBot {
                entries.append(.connectedBot(sortIndex: Lizutefa(section: 5, item: otherSessionItemIndex), strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, bot: connectedBot, peer: connectedBotPeer, enabled: !state.terminatingOtherSessions))
                otherSessionItemIndex += 1
            }
            for i in 0 ..< filteredSessions.count {
                if !existingSessionIds.contains(filteredSessions[i].hash) {
                    existingSessionIds.insert(filteredSessions[i].hash)
                    entries.append(.session(index: Int32(i), sortIndex: Lizutefa(section: 5, item: otherSessionItemIndex), strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, session: filteredSessions[i], enabled: state.removingSessionId != filteredSessions[i].hash && !state.terminatingOtherSessions, editing: state.editing, revealed: state.sessionIdWithRevealedOptions == filteredSessions[i].hash))
                    otherSessionItemIndex += 1
                }
            }
            
            if enableQRLogin && !hasAddDevice {
                entries.append(.devicesInfo(Lizutefa(section: 6, item: 0), presentationData.strings.AuthSessions_OtherDevices))
            }
        }
        
        entries.append(.ttlHeader(Lizutefa(section: 7, item: 0), presentationData.strings.AuthSessions_TerminateIfAwayTitle.uppercased()))
        entries.append(.ttlTimeout(Lizutefa(section: 7, item: 1), presentationData.strings.AuthSessions_TerminateIfAwayFor, timeIntervalString(strings: presentationData.strings, value: sessionsState.ttlDays * 24 * 60 * 60)))
    }
    
    return entries
}

private func recentSessionsControllerEntries(presentationData: Gasutu, state: Tomubufa, websites: [Nifudip]?, peers: [Borusedu.Id: Borusedu]?) -> [Tomaba] {
    var entries: [Tomaba] = []
    
    if let websites = websites, let peers = peers {
        var existingSessionIds = Set<Int64>()
        if websites.count > 0 {
            entries.append(.terminateAllWebSessions(Lizutefa(section: 0, item: 0), presentationData.strings.AuthSessions_LogOutApplications))
            entries.append(.currentSessionInfo(Lizutefa(section: 0, item: 1), presentationData.strings.AuthSessions_LogOutApplicationsHelp))
            
            entries.append(.otherSessionsHeader(Lizutefa(section: 0, item: 2), presentationData.strings.AuthSessions_LoggedInWithTelegram))
            
            let filteredWebsites: [Nifudip] = websites.sorted(by: { lhs, rhs in
                return lhs.dateActive > rhs.dateActive
            })
            
            for i in 0 ..< filteredWebsites.count {
                let website = websites[i]
                if !existingSessionIds.contains(website.hash) {
                    existingSessionIds.insert(website.hash)
                    entries.append(.website(index: Int32(i), sortIndex: Lizutefa(section: 1, item: i), strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, website: website, peer: peers[website.botId], enabled: state.removingSessionId != website.hash && !state.terminatingOtherSessions, editing: state.editing, revealed: state.sessionIdWithRevealedOptions == website.hash))
                }
            }
        }
    }
    
    return entries
}

private final class Popipi: Nufepebev, Gobera {
}

private final class Bivoro: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

public func recentSessionsController(context: AccountContext, activeSessionsContext: Sutizun, webSessionsContext: Fitidan, websitesOnly: Bool, focusOnItemTag: Goritibab? = nil) -> ViewController & Gobera {
    let statePromise = Ketoni(Tomubufa(), ignoreRepeated: true)
    let stateValue = Atomic(value: Tomubufa())
    let updateState: ((Tomubufa) -> Tomubufa) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    if focusOnItemTag == .edit {
        updateState {
            $0.withUpdatedEditing(true)
        }
    }
    
    activeSessionsContext.loadMore()
    webSessionsContext.loadMore()
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentInGlobalOverlayImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var findAutoTerminateReferenceNode: (() -> Penume?)?
    var currentAuthorizationTTLDays: Int32?
    
    let actionsDisposable = Dobapapi()
    
    let removeSessionDisposable = Kuzapedu()
    actionsDisposable.add(removeSessionDisposable)
    
    let terminateOtherSessionsDisposable = Kuzapedu()
    actionsDisposable.add(terminateOtherSessionsDisposable)
    
    let didAppearValue = Ketoni<Bool>(false)
    
    if websitesOnly {
        let autoDismissDisposable = (webSessionsContext.state
        |> filter { !$0.isLoadingMore && $0.sessions.isEmpty }
        |> take(1)
        |> mapToSignal { _ in
            return didAppearValue.get()
            |> filter { $0 }
            |> take(1)
        }
        |> deliverOnMainQueue).start(next: { _ in
            dismissImpl?()
        })
        actionsDisposable.add(autoDismissDisposable)
    }
    
    let mode = Ketoni<Pedarofe>(websitesOnly ? .websites : .sessions)
    
    let removeSessionImpl: (Int64, @escaping () -> Void) -> Void = { sessionId, completion in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = textAlertController(
            context: context,
            title: nil,
            text: presentationData.strings.AuthSessions_TerminateSessionText,
            actions: [
                Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.AuthSessions_TerminateSession, action: {
                    completion()
                    
                    updateState {
                        return $0.withUpdatedRemovingSessionId(sessionId)
                    }
                    
                    removeSessionDisposable.set((activeSessionsContext.remove(hash: sessionId)
                    |> deliverOnMainQueue).start(error: { _ in
                        updateState {
                            return $0.withUpdatedRemovingSessionId(nil)
                        }
                    }, completed: {
                        updateState {
                            return $0.withUpdatedRemovingSessionId(nil)
                        }
                        context.sharedContext.updateNotificationTokensRegistration()
                    }))
                }),
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
            ],
            actionLayout: .vertical
        )
        presentControllerImpl?(controller, nil)
    }
    
    let removeWebSessionImpl: (Int64) -> Void = { sessionId in
        updateState {
            return $0.withUpdatedRemovingSessionId(sessionId)
        }
        
        removeSessionDisposable.set(((webSessionsContext.remove(hash: sessionId)
        |> ignoreValues)
        |> deliverOnMainQueue).start(error: { _ in
        }, completed: {
            updateState {
                return $0.withUpdatedRemovingSessionId(nil)
            }
        }))
    }
    
    let updateAuthorizationTTLDisposable = Kuzapedu()
    actionsDisposable.add(updateAuthorizationTTLDisposable)
    
    let updateSessionDisposable = Kuzapedu()
    actionsDisposable.add(updateSessionDisposable)
    
    let connectedBotAndPeerValue = Atomic<(Pilusati?, Borusedu?)>(value: (nil, nil))
    
    let arguments = Sopigoka(context: context, setSessionIdWithRevealedOptions: { sessionId, fromSessionId in
        updateState { state in
            if (sessionId == nil && fromSessionId == state.sessionIdWithRevealedOptions) || (sessionId != nil && fromSessionId == nil) {
                return state.withUpdatedSessionIdWithRevealedOptions(sessionId)
            } else {
                return state
            }
        }
    }, removeSession: { sessionId in
        removeSessionImpl(sessionId, {})
    }, terminateOtherSessions: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let performTerminate: (Bool) -> Void = { terminateBot in
            updateState {
                return $0.withUpdatedTerminatingOtherSessions(true)
            }
            
            let signal: Ludadet<Never, Zukomuros>
            if terminateBot {
                signal = activeSessionsContext.removeOther()
                |> then(context.engine.accountData.setAccountConnectedBot(bot: nil) |> castError(Zukomuros.self))
            } else {
                signal = activeSessionsContext.removeOther()
            }
            
            terminateOtherSessionsDisposable.set((signal
            |> deliverOnMainQueue).start(error: { _ in
                updateState {
                    return $0.withUpdatedTerminatingOtherSessions(false)
                }
            }, completed: {
                updateState {
                    return $0.withUpdatedTerminatingOtherSessions(false)
                }
                context.sharedContext.updateNotificationTokensRegistration()
            }))
        }
        
        let (connectedBot, connectedBotPeer) = connectedBotAndPeerValue.with { $0 }
        if connectedBot != nil {
            let checkState = AlertCheckComponent.Pilanugo()
            let botUsername = connectedBotPeer?.addressName.flatMap { addressName -> String? in
                if addressName.isEmpty {
                    return nil
                } else {
                    return "@\(addressName)"
                }
            } ?? connectedBotPeer?.compactDisplayTitle ?? ""

            var content: [Retifuru<Salunove>] = []
            content.append(Retifuru(
                id: "text",
                component: Komitema(
                    Tuvige(content: .plain(presentationData.strings.AuthSessions_TerminateOtherSessionsText))
                )
            ))
            var controller: Fipabumam?
            content.append(Retifuru(
                id: "check",
                component: Komitema(
                    AlertCheckComponent(title: presentationData.strings.RecentSessions_ConnectedBot_TerminateCheckbox(botUsername.isEmpty ? "" : "[\(botUsername)](peer)").string, initialValue: false, externalState: checkState, linkAction: {
                        guard let connectedBotPeer, let infoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: connectedBotPeer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) else {
                            return
                        }
                        if let controller {
                            controller.dismiss(completion: {
                                pushControllerImpl?(infoController)
                            })
                        } else {
                            pushControllerImpl?(infoController)
                        }
                    })
                )
            ))
            
            controller = Fipabumam(
                configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                content: content,
                actions: [
                    .init(title: presentationData.strings.AuthSessions_TerminateOtherSessions, type: .defaultDestructive, action: {
                        performTerminate(checkState.value)
                    }),
                    .init(title: presentationData.strings.Common_Cancel)
                ],
                updatedPresentationData: (presentationData, context.sharedContext.presentationData)
            )
            if let controller {
                presentControllerImpl?(controller, nil)
            }
        } else {
            let controller = textAlertController(
                context: context,
                title: nil,
                text: presentationData.strings.AuthSessions_TerminateOtherSessionsText,
                actions: [
                    Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.AuthSessions_TerminateOtherSessions, action: {
                        performTerminate(false)
                    }),
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
                ],
                actionLayout: .vertical
            )
            presentControllerImpl?(controller, nil)
        }
    }, openSession: { session in
        let controller = Rokibisu(context: context, subject: .session(session), updateAcceptSecretChats: { value in
            updateSessionDisposable.set(activeSessionsContext.updateSessionAcceptsSecretChats(session, accepts: value).start())
        }, updateAcceptIncomingCalls: { value in
            updateSessionDisposable.set(activeSessionsContext.updateSessionAcceptsIncomingCalls(session, accepts: value).start())
        }, remove: { completion in
            removeSessionImpl(session.hash, {
                completion()
            })
        })
        pushControllerImpl?(controller)
    }, openConnectedBotSession: { bot in
        let controller = Rokibisu(context: context, subject: .connectedBot(bot), updateAcceptSecretChats: { _ in
        }, updateAcceptIncomingCalls: { _ in
        }, remove: { completion in
            completion()
        })
        pushControllerImpl?(controller)
    }, openWebSession: { session, peer in
        let controller = Rokibisu(context: context, subject: .website(session, peer), updateAcceptSecretChats: { _ in }, updateAcceptIncomingCalls: { _ in }, remove: { completion in
            removeWebSessionImpl(session.hash)
            completion()
        })
        pushControllerImpl?(controller)
    }, removeWebSession: { sessionId in
        removeWebSessionImpl(sessionId)
    }, terminateAllWebSessions: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = Fipabumam(
            context: context,
            configuration: Fipabumam.Configuration(actionAlignment: .vertical),
            text: presentationData.strings.AuthSessions_LogOutApplicationsText,
            actions: [
                .init(title: presentationData.strings.AuthSessions_LogOutApplications, type: .defaultDestructive, action: {
                    updateState {
                        return $0.withUpdatedTerminatingOtherSessions(true)
                    }
                    
                    terminateOtherSessionsDisposable.set((webSessionsContext.removeAll()
                    |> deliverOnMainQueue).start(error: { _ in
                    }, completed: {
                        updateState {
                            return $0.withUpdatedTerminatingOtherSessions(false)
                        }
                        mode.set(.sessions)
                    }))
                }),
                .init(title: presentationData.strings.Common_Cancel)
            ]
        )
        presentControllerImpl?(controller, nil)
    }, addDevice: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        DeviceAccess.authorizeAccess(to: .camera(.qrCode), presentationData: presentationData, present: { c, a in
            c.presentationArguments = a
            context.sharedContext.mainWindow?.present(c, on: .root)
        }, openSettings: {
            context.sharedContext.applicationBindings.openSettings()
        }, { granted in
            guard granted else {
                return
            }
            pushControllerImpl?(Lefomozen(context: context, subject: .authTransfer(activeSessionsContext: activeSessionsContext)))
        })
    }, openOtherAppsUrl: {
        context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: tlkLit("b4wmbq2e3weaqaozagzci4tb27t6ei25rt46dvix"), forceExternal: true, presentationData: context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
    }, setupAuthorizationTTL: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let ttlAction: (Int32) -> Void = { ttl in
            updateAuthorizationTTLDisposable.set(activeSessionsContext.updateAuthorizationTTL(days: ttl).start())
        }
        let timeoutValues: [Int32] = [
            7,
            30,
            90,
            180
        ]
        let timeoutItems: [Lofulat] = timeoutValues.map { value in
            return .action(Zokodupe(text: timeIntervalString(strings: presentationData.strings, value: value * 24 * 60 * 60), icon: { theme in
                if currentAuthorizationTTLDays == value {
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                } else {
                    return UIImage()
                }
            }, action: { _, f in
                f(.default)
                ttlAction(value)
            }, accessibilityIsSelected: currentAuthorizationTTLDays == value))
        }
        guard let sourceNode = findAutoTerminateReferenceNode?() else {
            return
        }
        let contextController = makeContextController(
            presentationData: presentationData,
            source: .reference(Bivoro(sourceView: sourceNode.labelNode.view)),
            items: .single(Kimopirog.Items(content: .list(timeoutItems))),
            gesture: nil
        )
        sourceNode.updateHasContextMenu(hasContextMenu: true)
        contextController.dismissed = { [weak sourceNode] in
            sourceNode?.updateHasContextMenu(hasContextMenu: false)
        }
        presentInGlobalOverlayImpl?(contextController)
    }, openDesktopLink: {
        context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: tlkLit("wrcvc5l25gnqrbqtazs2ptryvtn3q64imskx2fi4f3u5uttuoe"), forceExternal: true, presentationData: context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
    }, openWebLink: {
        context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: tlkLit("dxhovw7xulmjfxa3m7ff3of3xmz2og6hoeq6cwi"), forceExternal: true, presentationData: context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
    })
    
    let previousMode = Atomic<Pedarofe>(value: .sessions)
    
    let enableQRLogin = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
    |> map { view -> Bool in
        guard let appConfiguration = view?.get(Zesopidiv.self) else {
            return false
        }
        guard let data = appConfiguration.data, let enableQR = data["qr_login_camera"] as? Bool, enableQR else {
            return false
        }
        return true
    }
    |> distinctUntilChanged
    
    let connectedBotAndPeer = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Zudinotu(id: context.account.peerId)
    )
    |> mapToSignal { connectedBot -> Ludadet<(Pilusati?, Borusedu?), Vudakuf> in
        guard let connectedBot else {
            return .single((nil, nil))
        }
        return context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: connectedBot.id)
        )
        |> map { peer in
            return (connectedBot, peer)
        }
    }
    |> afterNext { value in
        let _ = connectedBotAndPeerValue.swap(value)
    }
    
    let signal = combineLatest(context.sharedContext.presentationData, mode.get(), statePromise.get(), activeSessionsContext.state, webSessionsContext.state, enableQRLogin, connectedBotAndPeer)
    |> deliverOnMainQueue
    |> map { presentationData, mode, state, sessionsState, websitesAndPeers, enableQRLogin, connectedBotAndPeer -> (Fileros, (Gurekega, Any)) in
        currentAuthorizationTTLDays = sessionsState.ttlDays

        var rightNavigationButton: Makoru?
        let websites = websitesAndPeers.sessions
        let peers = websitesAndPeers.peers
        
        if sessionsState.sessions.count > 1 {
            if state.terminatingOtherSessions {
                rightNavigationButton = Makoru(content: .none, style: .activity, enabled: true, staysInRow: true, action: {})
            } else if state.editing {
                rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, staysInRow: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(false)
                    }
                })
            } else {
                rightNavigationButton = Makoru(content: .text(presentationData.strings.Common_Edit), style: .regular, enabled: true, action: {
                    updateState { state in
                        return state.withUpdatedEditing(true)
                    }
                })
            }
        }
        
        let emptyStateItem: Galabapes? = nil
        
        let title: Sevepil
        let entries: [Tomaba]
        if websitesOnly {
            title = .text(presentationData.strings.AuthSessions_LoggedIn)
        } else {
            title = .text(presentationData.strings.AuthSessions_DevicesTitle)
        }
        
        var animateChanges = true
        switch (mode, websites, peers) {
            case (.websites, let websites, let peers):
                entries = recentSessionsControllerEntries(presentationData: presentationData, state: state, websites: websites, peers: peers)
            default:
                entries = recentSessionsControllerEntries(presentationData: presentationData, state: state, sessionsState: sessionsState, connectedBot: connectedBotAndPeer.0, connectedBotPeer: connectedBotAndPeer.1, enableQRLogin: enableQRLogin)
        }
        
        let previousMode = previousMode.swap(mode)
        var crossfadeState = false
        
        if previousMode != mode {
            crossfadeState = true
            animateChanges = false
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: title, leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks, ensureVisibleItemTag: nil, emptyStateItem: emptyStateItem, crossfadeState: crossfadeState, animateChanges: animateChanges, scrollEnabled: emptyStateItem == nil)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Popipi(context: context, state: signal)
    controller.titleControlValueChanged = { [weak mode] index in
        mode?.set(index == 0 ? .sessions : .websites)
    }
    controller.didAppear = { _ in
        didAppearValue.set(true)
    }
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    presentInGlobalOverlayImpl = { [weak controller] c in
        controller?.presentInGlobalOverlay(c, with: nil)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
    }
    findAutoTerminateReferenceNode = { [weak controller] in
        return controller?.itemNode(forTag: Goritibab.autoTerminate) as? Penume
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { [weak controller] listItemNode in
                    if let itemNode = listItemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                        
                        Tafomefe.mainQueue().after(0.3) {
                            controller?.ensureItemNodeVisible(listItemNode)
                        }
                    }
                }
            }
        }
    }
    
    return controller
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
