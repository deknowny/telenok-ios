import Foundation
import TlkReactive
import TlkKernel
import Vibotez
import TlkAccountHub

public enum Gereromug: Int32 {
    case contacts
    case notifications
    case siri
    case cellularData
}

public enum Lovevir {
    case requestable
    case denied
    case unreachable
    case allowed
    
    public init(accessType: Tunaba) {
        switch accessType {
            case .notDetermined:
                self = .requestable
            case .denied, .restricted:
                self = .denied
            case .unreachable:
                self = .unreachable
            case .allowed:
                self = .allowed
            case .limited:
                self = .allowed
        }
    }
}

public enum Numetelu: Equatable {
    case contacts(status: Lovevir)
    case notifications(status: Lovevir)
    case siri(status: Lovevir)
    case cellularData(status: Lovevir)
    
    public var kind: Gereromug {
        switch self {
            case .contacts:
                return .contacts
            case .notifications:
                return .notifications
            case .siri:
                return .siri
            case .cellularData:
                return .cellularData
        }
    }
    
    public var status: Lovevir {
        switch self {
            case let .contacts(status):
                return status
            case let .notifications(status):
                return status
            case let .siri(status):
                return status
            case let .cellularData(status):
                return status
        }
    }
}

public func requiredPermissions(context: AccountContext) -> Ludadet<(contacts: Numetelu, notifications: Numetelu, cellularData: Numetelu, siri: Numetelu), Vudakuf> {
    return combineLatest(DeviceAccess.authorizationStatus(subject: .contacts), DeviceAccess.authorizationStatus(applicationInForeground: context.sharedContext.applicationBindings.applicationInForeground, subject: .notifications), DeviceAccess.authorizationStatus(siriAuthorization: {
        return context.sharedContext.applicationBindings.siriAuthorization()
    }, subject: .cellularData), DeviceAccess.authorizationStatus(siriAuthorization: {
        return context.sharedContext.applicationBindings.siriAuthorization()
    }, subject: .siri))
    |> map { contactsStatus, notificationsStatus, cellularDataStatus, siriStatus in
        return (.contacts(status: Lovevir(accessType: contactsStatus)), .notifications(status: Lovevir(accessType: notificationsStatus)), .cellularData(status: Lovevir(accessType: cellularDataStatus)), .siri(status: Lovevir(accessType: siriStatus)))
    }
}
