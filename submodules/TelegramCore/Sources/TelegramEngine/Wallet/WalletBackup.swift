import Foundation
import TlkReactive
import TlkWireCrypto
internal import Palinunob

public struct Ratuderov: Equatable {
    public let datacenterId: Int32
    public let publicKey: Data
}

public struct Fadugos: Equatable {
    public let token: String
    public let datacenterIds: [Int32]
}

func walletOperationError(_ error: TlkRpcError, passwordProvided: Bool) -> Rapipidop {
    let description = error.errorDescription ?? ""
    if description == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
        return passwordProvided ? .invalidPassword : .generic
    } else if error.errorCode == 400 && description == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
        return .requestPassword
    } else if description == tlkLit("c32ywthftttsz4fu5h462tsaxpueqbd5") || description == "NO_PASSWORD" {
        return .twoStepAuthMissing
    } else if description.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
        let value = description.dropFirst(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)
        if let timeout = Int32(value) {
            return .passwordTooFresh(timeout)
        }
    } else if description.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
        let value = description.dropFirst(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)
        if let timeout = Int32(value) {
            return .sessionTooFresh(timeout)
        }
    }
    switch description {
    case "WALLET_BACKUP_DISABLED":
        return .backupDisabled
    case "WALLET_BACKUP_NOT_AVAILABLE":
        return .backupNotAvailable
    case "WALLET_REPLACEMENT_INVALID":
        return .replacementInvalid
    case "WALLET_PUBLIC_KEY_INVALID":
        return .publicKeyInvalid
    case "WALLET_PROOF_INVALID":
        return .proofInvalid
    case "WALLET_PROOF_EXPIRED":
        return .proofExpired
    case "WALLET_ROTATION_NOT_FOUND":
        return .rotationNotFound
    case "WALLET_TOKEN_INVALID":
        return .tokenInvalid
    case "WALLET_TOKEN_EXPIRED":
        return .tokenExpired
    case "WALLET_CLIENT_KEY_INVALID":
        return .clientKeyInvalid
    case "WALLET_PART_UNAVAILABLE":
        return .partUnavailable
    case "WALLET_MNEMONIC_PARTS_INVALID":
        return .invalidBackupData
    default:
        if error.errorCode == 400 || error.errorCode == 406 {
            return .generic
        } else {
            return .network
        }
    }
}

private func walletPasswordProof(account: Account, password: String?) -> Ludadet<Api.Vorezam?, Rapipidop> {
    guard let password else {
        return .single(nil)
    }
    guard !password.isEmpty else {
        return .fail(.invalidPassword)
    }
    return _internal_twoStepAuthData(account.network)
    |> mapError { error in
        return walletOperationError(error, passwordProvided: true)
    }
    |> mapToSignal { authData -> Ludadet<Api.Vorezam?, Rapipidop> in
        guard let derivation = authData.currentPasswordDerivation,
              let sessionData = authData.srpSessionData else {
            return .fail(.twoStepAuthMissing)
        }
        guard let result = passwordKDF(
            password: password,
            derivation: derivation,
            srpSessionData: sessionData
        ) else {
            return .fail(.generic)
        }
        return .single(.inputCheckPasswordSRP(.init(
            srpId: result.id,
            A: Buffer(data: result.A),
            M1: Buffer(data: result.M1)
        )))
    }
}

func walletRequestWithOptionalPassword<Value>(
    password: String?,
    makePasswordProof: @escaping (String) -> Ludadet<Api.Vorezam?, Rapipidop>,
    request: @escaping (Api.Vorezam?) -> Ludadet<Value, Rapipidop>
) -> Ludadet<Value, Rapipidop> {
    return request(nil)
    |> `catch` { error -> Ludadet<Value, Rapipidop> in
        guard error == .requestPassword, let password else { return .fail(error) }
        return makePasswordProof(password)
        |> mapToSignal { proof in request(proof) }
    }
}

func _internal_replaceWallet(
    account: Account,
    replacement: Ranovuti,
    password: String?
) -> Ludadet<WalletState, Rapipidop> {
    let apiReplacement: Api.Dugetapud
    switch replacement {
    case .new:
        apiReplacement = .inputWalletNew
    case let .imported(publicKey, anchorPublicKey, ownershipProof):
        guard publicKey.count == 32 else {
            return .fail(.publicKeyInvalid)
        }
        if let anchorPublicKey, anchorPublicKey.count != 32 {
            return .fail(.publicKeyInvalid)
        }
        guard ownershipProof.timestamp > 0, ownershipProof.signature.count == 64 else {
            return .fail(.proofInvalid)
        }
        let effectiveAnchorPublicKey = anchorPublicKey == publicKey ? nil : anchorPublicKey
        apiReplacement = .inputWalletImported(.init(
            flags: effectiveAnchorPublicKey == nil ? 0 : (1 << 0),
            publicKey: Buffer(data: publicKey),
            anchorPublicKey: effectiveAnchorPublicKey.map { Buffer(data: $0) },
            proof: .walletOwnershipProof(.init(
                timestamp: ownershipProof.timestamp,
                signature: Buffer(data: ownershipProof.signature)
            ))
        ))
    }
    return walletRequestWithOptionalPassword(password: password, makePasswordProof: { password in
        walletPasswordProof(account: account, password: password)
        |> mapError { $0 == .network ? .preflightNetwork : $0 }
    }, request: { proof in
        let flags: Int32 = proof == nil ? 0 : (1 << 0)
        return account.network.request(
            Api.functions.wallet.replaceWallet(flags: flags, wallet: apiReplacement, password: proof),
            automaticFloodWait: false
        )
        |> mapError { walletOperationError($0, passwordProvided: proof != nil) }
        |> map(WalletState.init(apiState:))
    })
}

func _internal_getWalletProofChallenge(account: Account) -> Ludadet<Vikifed, Rapipidop> {
    return account.network.request(Api.functions.wallet.getProofChallenge(), automaticFloodWait: false)
    |> mapError { error in
        let error = walletOperationError(error, passwordProvided: false)
        return error == .network ? .preflightNetwork : error
    }
    |> map { challenge in
        switch challenge {
        case let .proofChallenge(challenge):
            return Vikifed(
                payload: challenge.payload,
                expires: challenge.expires,
                domain: challenge.domain,
                timestamp: account.network.getApproximateRemoteTimestamp()
            )
        }
    }
}

func _internal_disableWalletBackup(
    account: Account,
    password: String?,
    newPublicKey: Data?,
    proof: WalletOwnershipProof?
) -> Ludadet<WalletState, Rapipidop> {
    let apiOwnershipProof: Api.Gureled?
    if let proof {
        guard let newPublicKey, newPublicKey.count == 32 else {
            return .fail(.publicKeyInvalid)
        }
        guard proof.timestamp > 0, proof.signature.count == 64 else {
            return .fail(.proofInvalid)
        }
        apiOwnershipProof = .walletOwnershipProof(.init(
            timestamp: proof.timestamp,
            signature: Buffer(data: proof.signature)
        ))
    } else {
        guard newPublicKey == nil else {
            return .fail(.proofInvalid)
        }
        apiOwnershipProof = nil
    }
    return walletRequestWithOptionalPassword(password: password, makePasswordProof: { password in
        walletPasswordProof(account: account, password: password)
    }, request: { passwordProof in
        var flags: Int32 = passwordProof == nil ? 0 : (1 << 0)
        if apiOwnershipProof != nil {
            flags |= (1 << 1) | (1 << 2)
        }
        return account.network.request(
            Api.functions.wallet.disableBackup(
                flags: flags,
                password: passwordProof,
                newPublicKey: newPublicKey.map { Buffer(data: $0) },
                proof: apiOwnershipProof
            ),
            automaticFloodWait: false
        )
        |> mapError { walletOperationError($0, passwordProvided: passwordProof != nil) }
        |> map(WalletState.init(apiState:))
    })
}

private func parseBackupHolders(_ holders: [Api.wallet.Velete]) -> [Ratuderov]? {
    var result: [Ratuderov] = []
    var datacenterIds = Set<Int32>()
    for holder in holders {
        switch holder {
        case let .holderDc(holder):
            let publicKey = holder.publicKey.makeData()
            guard publicKey.count == 32, datacenterIds.insert(holder.dc).inserted else {
                return nil
            }
            result.append(Ratuderov(datacenterId: holder.dc, publicKey: publicKey))
        }
    }
    return result.count == 3 ? result : nil
}

func _internal_getWalletBackupHolders(account: Account) -> Ludadet<[Ratuderov], Rapipidop> {
    return account.network.request(Api.functions.wallet.getBackupHolderDcs(), automaticFloodWait: false)
    |> mapError { error in
        return walletOperationError(error, passwordProvided: false)
    }
    |> mapToSignal { holders -> Ludadet<[Ratuderov], Rapipidop> in
        guard let holders = parseBackupHolders(holders) else {
            return .fail(.invalidBackupData)
        }
        return .single(holders)
    }
}

func _internal_enableWalletBackup(
    account: Account,
    encryptedParts: [Data],
    newPublicKey: Data,
    proof: WalletOwnershipProof
) -> Ludadet<WalletState, Rapipidop> {
    guard encryptedParts.count == 3, encryptedParts.allSatisfy({ !$0.isEmpty }) else {
        return .fail(.invalidBackupData)
    }
    guard newPublicKey.count == 32 else {
        return .fail(.publicKeyInvalid)
    }
    guard proof.timestamp > 0, proof.signature.count == 64 else {
        return .fail(.proofInvalid)
    }
    return account.network.request(
        Api.functions.wallet.enableBackup(
            flags: (1 << 1) | (1 << 2),
            parts: encryptedParts.map { Buffer(data: $0) },
            newPublicKey: Buffer(data: newPublicKey),
            proof: .walletOwnershipProof(.init(timestamp: proof.timestamp, signature: Buffer(data: proof.signature)))
        ),
        automaticFloodWait: false
    )
    |> mapError { walletOperationError($0, passwordProvided: false) }
    |> map(WalletState.init(apiState:))
}

func _internal_requestWalletSecretPhraseExport(
    account: Account,
    password: String?
) -> Ludadet<Fadugos, Rapipidop> {
    return walletRequestWithOptionalPassword(password: password, makePasswordProof: { password in
        walletPasswordProof(account: account, password: password)
    }, request: { proof in
        account.network.request(
            Api.functions.wallet.exportSecretPhrase(flags: proof == nil ? 0 : (1 << 0), password: proof),
            automaticFloodWait: false
        )
        |> mapError { walletOperationError($0, passwordProvided: proof != nil) }
    })
    |> mapToSignal { phraseParts -> Ludadet<Fadugos, Rapipidop> in
        let token: String
        let datacenterIds: [Int32]
        switch phraseParts {
        case let .secretPhraseParts(parts):
            token = parts.token
            datacenterIds = parts.dcs
        }
        guard datacenterIds.count == 3, Set(datacenterIds).count == 3 else {
            return .fail(.invalidBackupData)
        }
        return .single(Fadugos(token: token, datacenterIds: datacenterIds))
    }
}

func _internal_fetchEncryptedWalletSecretPhrasePart(
    account: Account,
    datacenterId: Int32,
    token: String,
    publicKey: Data
) -> Ludadet<Data, Rapipidop> {
    guard publicKey.count == 32 else {
        return .fail(.invalidBackupData)
    }
    let request = Api.functions.wallet.fetchEncryptedSecretPhrasePart(
        token: token,
        publicKey: Buffer(data: publicKey)
    )
    let targetDatacenterId = Int(datacenterId)
    let signal: Ludadet<Api.wallet.Darigizap, TlkRpcError>
    if account.network.datacenterId == targetDatacenterId {
        signal = account.network.request(request, automaticFloodWait: false)
    } else {
        signal = account.network.download(datacenterId: targetDatacenterId, isMedia: false, tag: nil)
        |> castError(TlkRpcError.self)
        |> mapToSignal { worker in
            return worker.request(request, automaticFloodWait: false)
        }
    }
    return signal
    |> mapError { error in
        return walletOperationError(error, passwordProvided: false)
    }
    |> mapToSignal { part -> Ludadet<Data, Rapipidop> in
        let data: Data
        switch part {
        case let .encryptedSecretPhrasePart(part):
            data = part.data.makeData()
        }
        guard !data.isEmpty else {
            return .fail(.invalidBackupData)
        }
        return .single(data)
    }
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
