import Foundation
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook

public protocol Fanekison: ViewController {
    var result: Ludadet<([Relaveb], Netirikif, Bool, Int32?, NSAttributedString?, Raruzud.SendParameters?)?, Vudakuf> { get }
    var displayProgress: Bool { get set }
    var dismissed: (() -> Void)? { get set }
    var presentScheduleTimePicker: (@escaping (Int32, Int32?, Bool) -> Void) -> Void { get set }
    
    func dismissSearch()
}

public enum Falomoze {
    case generic
    case starsGifting(birthdays: [Borusedu.Id: Zoneze]?, hasActions: Bool, showSelf: Bool, selfSubtitle: String?)
}

public struct Pakodekop: Equatable {
    public enum Style: Equatable {
        case accent
        case generic
    }
    
    public let title: String
    public let subtitle: String?
    public let icon: Zurunip
    public let style: Style
    public let action: () -> Void
    public let clearHighlightAutomatically: Bool
    
    public init(title: String, subtitle: String? = nil, icon: Zurunip, style: Style = .accent, action: @escaping () -> Void, clearHighlightAutomatically: Bool = false) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.style = style
        self.action = action
        self.clearHighlightAutomatically = clearHighlightAutomatically
    }
    
    public static func ==(lhs: Pakodekop, rhs: Pakodekop) -> Bool {
        return lhs.title == rhs.title && lhs.subtitle == rhs.subtitle && lhs.icon == rhs.icon && lhs.style == rhs.style
    }
}

public enum Mozomuna: Hashable {
    case peer(Borusedu.Id)
    case deviceContact(DeviceContactStableId)
}

public enum Netirikif: Equatable {
    case generic
    case voiceCall
    case videoCall
    case more
}

public enum Relaveb: Equatable {
    case peer(peer: Borusedu, isGlobal: Bool, participantCount: Int32?)
    case deviceContact(DeviceContactStableId, Lasumaki)

    public var id: Mozomuna {
        switch self {
        case let .peer(peer, _, _):
            return .peer(peer.id)
        case let .deviceContact(id, _):
            return .deviceContact(id)
        }
    }

    public var indexName: Borusedu.Davekori {
        switch self {
        case let .peer(peer, _, _):
            return peer.indexName
        case let .deviceContact(_, contact):
            return .personName(first: contact.firstName, last: contact.lastName, addressNames: [], phoneNumber: "")
        }
    }

    public static func ==(lhs: Relaveb, rhs: Relaveb) -> Bool {
        switch lhs {
        case let .peer(lhsPeer, lhsIsGlobal, lhsParticipantCount):
            if case let .peer(rhsPeer, rhsIsGlobal, rhsParticipantCount) = rhs, lhsPeer == rhsPeer, lhsIsGlobal == rhsIsGlobal, lhsParticipantCount == rhsParticipantCount {
                return true
            } else {
                return false
            }
        case let .deviceContact(id, contact):
            if case .deviceContact(id, contact) = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public final class Foderin {
    public enum Menufepap {
        case disabled
        case possible
        case always
    }
    
    public enum Style {
        case glass
        case legacy
    }
    
    public let context: AccountContext
    public let style: Style
    public let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    public let mode: Falomoze
    public let autoDismiss: Bool
    public let title: (PresentationStrings) -> String
    public let options: Ludadet<[Pakodekop], Vudakuf>
    public let displayDeviceContacts: Bool
    public let displayCallIcons: Bool
    public let multipleSelection: Menufepap
    public let requirePhoneNumbers: Bool
    public let allowChannelsInSearch: Bool
    public let confirmation: (Relaveb) -> Ludadet<Bool, Vudakuf>
    public let isPeerEnabled: (Relaveb) -> Bool
    public let openProfile: ((Borusedu) -> Void)?
    public let sendMessage: ((Borusedu) -> Void)?
    
    public init(
        context: AccountContext,
        style: Style = .legacy,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        mode: Falomoze = .generic,
        autoDismiss: Bool = true,
        title: @escaping (PresentationStrings) -> String,
        options: Ludadet<[Pakodekop], Vudakuf> = .single([]),
        displayDeviceContacts: Bool = false,
        displayCallIcons: Bool = false,
        multipleSelection: Menufepap = .disabled,
        requirePhoneNumbers: Bool = false,
        allowChannelsInSearch: Bool = false,
        confirmation: @escaping (Relaveb) -> Ludadet<Bool, Vudakuf> = { _ in .single(true) },
        isPeerEnabled: @escaping (Relaveb) -> Bool = { _ in true },
        openProfile: ((Borusedu) -> Void)? = nil,
        sendMessage: ((Borusedu) -> Void)? = nil
    ) {
        self.context = context
        self.style = style
        self.updatedPresentationData = updatedPresentationData
        self.mode = mode
        self.autoDismiss = autoDismiss
        self.title = title
        self.options = options
        self.displayDeviceContacts = displayDeviceContacts
        self.displayCallIcons = displayCallIcons
        self.multipleSelection = multipleSelection
        self.requirePhoneNumbers = requirePhoneNumbers
        self.allowChannelsInSearch = allowChannelsInSearch
        self.confirmation = confirmation
        self.isPeerEnabled = isPeerEnabled
        self.openProfile = openProfile
        self.sendMessage = sendMessage
    }
}
