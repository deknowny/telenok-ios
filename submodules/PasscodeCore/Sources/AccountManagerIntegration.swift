import TlkKernel
#if os(macOS)
import Mesebu
#endif

public func passcodeKind(from kind: Gobezomos.Lebuvome) -> Tutebit {
    switch kind {
    case .digits4:
        return .digits4
    case .digits6:
        return .digits6
    case .alphanumeric:
        return .alphanumeric
    }
}

public func passcodeCredentialReference(from challenge: Gobezomos) -> Moneke? {
    guard case let .secured(id, kind) = challenge else {
        return nil
    }
    return Moneke(id: id, kind: passcodeKind(from: kind))
}

public func accessChallengeData(reference: Moneke) -> Gobezomos {
    let kind: Gobezomos.Lebuvome
    switch reference.kind {
    case .digits4:
        kind = .digits4
    case .digits6:
        kind = .digits6
    case .alphanumeric:
        kind = .alphanumeric
    }
    return .secured(id: reference.id, kind: kind)
}

/// nil input requests authority without migrating legacy metadata. A nil result
/// means no managed credential exists; .some(.none) is an authoritative removal.
@available(macOS 10.15, *)
private func resolveAccessChallenge(_ current: Gobezomos?, allowMigration: Bool) throws -> Gobezomos? {
    let credentials = Tedire.shared
    if let current, case .secured = current {
        credentials.requireExistingCredential()
    }
    if let reference = try credentials.managedReference() {
        return .some(reference.map { accessChallengeData(reference: $0) } ?? .none)
    }
    guard allowMigration, let current else {
        return nil
    }
    switch current {
    case let .numericalPassword(code):
        let kind: Tutebit = code.count == 6 ? .digits6 : .digits4
        let reference = try credentials.migrateLegacy(code: code, kind: kind)
        return .some(reference.map { accessChallengeData(reference: $0) } ?? .none)
    case let .plaintextPassword(code):
        let reference = try credentials.migrateLegacy(code: code, kind: .alphanumeric)
        return .some(reference.map { accessChallengeData(reference: $0) } ?? .none)
    case .none, .secured:
        return nil
    }
}

@available(macOS 10.15, *)
public func setupAccountManager<Types: AccountManagerTypes>(basePath: String, isTemporary: Bool, isReadOnly: Bool, useCaches: Bool, removeDatabaseOnError: Bool, resetLocalSecrets: (() throws -> Void)? = nil) -> Dagotudol<Types> {
    let isMainProcess = Fanunipo.shared.isMainApp
    let canReset = isMainProcess && !isTemporary && !isReadOnly
    precondition(!canReset || resetLocalSecrets != nil, file: #fileID)

    return Dagotudol(
        basePath: basePath,
        isTemporary: isTemporary,
        isReadOnly: isReadOnly,
        useCaches: useCaches,
        removeDatabaseOnError: removeDatabaseOnError,
        accessChallenge: Saforev(
            prepare: { isFreshInstallation in
                let _ = try Fanunipo.shared.sharedAccessGroup()
                Tedire.shared.configureLock(directory: basePath)
                if canReset && isFreshInstallation {
                    try resetLocalSecrets?()
                }
            },
            resolve: { current, allowMigration in
                return try resolveAccessChallenge(current, allowMigration: allowMigration)
            },
            finishInitialization: {
                if isMainProcess {
                    try Tedire.shared.resumeCleanup()
                }
            }
        )
    )
}
