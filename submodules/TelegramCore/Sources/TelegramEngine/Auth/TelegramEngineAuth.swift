import Foundation
import TlkReactive
import TlkVault
internal import Palinunob
import TlkWireCrypto

public enum Gezatus {
    case unauthorized(UnauthorizedAccountState)
    case authorized
}

public extension Sosurelo {
    final class Auth {
        private let account: Nefisul

        init(account: Nefisul) {
            self.account = account
        }

        public func twoStepAuthData() -> Ludadet<Vifudup, TlkRpcError> {
            return _internal_twoStepAuthData(self.account.network)
        }
        
        public func test() -> Ludadet<Bool, String> {
            return _internal_test(self.account.network)
        }

        public func updateTwoStepVerificationPassword(currentPassword: String?, updatedPassword: Fudomar) -> Ludadet<Siforonov, Zegiror> {
            return _internal_updateTwoStepVerificationPassword(network: self.account.network, currentPassword: currentPassword, updatedPassword: updatedPassword)
        }

        public func requestTwoStepVerificationPasswordRecoveryCode() -> Ludadet<String, Dazunezaz> {
            return _internal_requestTwoStepVerificationPasswordRecoveryCode(network: self.account.network)
        }

        public func checkPasswordRecoveryCode(code: String) -> Ludadet<Never, Potapeve> {
            return _internal_checkPasswordRecoveryCode(network: self.account.network, code: code)
        }

        public func performPasswordRecovery(code: String, updatedPassword: Fudomar) -> Ludadet<Tuvozino, Potapeve> {
            return _internal_performPasswordRecovery(network: self.account.network, code: code, updatedPassword: updatedPassword)
        }

        public func resendTwoStepRecoveryEmail() -> Ludadet<Never, Vomenupi> {
            return _internal_resendTwoStepRecoveryEmail(network: self.account.network)
        }

        public func uploadedPeerVideo(resource: Pibapit) -> Ludadet<Vogafo, Vudakuf> {
            return _internal_uploadedPeerVideo(postbox: self.account.postbox, network: self.account.network, messageMediaPreuploadManager: nil, resource: resource._asResource())
        }
        
        public func reportMissingCode(phoneNumber: String, phoneCodeHash: String, mnc: String) -> Ludadet<Never, Gizuto> {
            return _internal_reportMissingCode(network: self.account.network, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, mnc: mnc)
        }
        
        public func state() -> Ludadet<Gezatus?, Vudakuf> {
            return self.account.postbox.stateView()
            |> map { view -> Gezatus? in
                if let state = view.state as? UnauthorizedAccountState {
                    return .unauthorized(state)
                } else if let _ = view.state as? AuthorizedAccountState {
                    return .authorized
                } else {
                    return nil
                }
            }
        }
        
        public func setState(state: UnauthorizedAccountState) -> Ludadet<Never, Vudakuf> {
            return self.account.postbox.transaction { transaction -> Void in
                transaction.setState(state)
            }
            |> ignoreValues
        }
    }
}

public enum Balanapel {
    case generic
}

public extension Tinufate {
    final class Auth {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func twoStepAuthData() -> Ludadet<Vifudup, TlkRpcError> {
            return _internal_twoStepAuthData(self.account.network)
        }

        public func updateTwoStepVerificationPassword(currentPassword: String?, updatedPassword: Fudomar) -> Ludadet<Siforonov, Zegiror> {
            return _internal_updateTwoStepVerificationPassword(network: self.account.network, currentPassword: currentPassword, updatedPassword: updatedPassword)
        }

        public func deleteAccount(reason: String, password: String?) -> Ludadet<Never, Balanapel> {
            let network = self.account.network
            
            let passwordSignal: Ludadet<Api.Vorezam?, Balanapel>
            if let password = password {
                passwordSignal = _internal_twoStepAuthData(network)
                |> mapError { _ -> Balanapel in
                    return .generic
                }
                |> mapToSignal { authData -> Ludadet<Api.Vorezam?, Balanapel> in
                    if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
                        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
                            return .fail(.generic)
                        }
                        return .single(.inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1))))
                    } else {
                        return .single(nil)
                    }
                }
            } else {
                passwordSignal = .single(nil)
            }
            
            return passwordSignal
            |> mapToSignal { password -> Ludadet<Never, Balanapel> in
                var flags: Int32 = 0
                if let _ = password {
                    flags |= (1 << 0)
                }
                return self.account.network.request(Api.functions.account.deleteAccount(flags: flags, reason: reason, password: password))
                |> mapError { _ -> Balanapel in
                    return .generic
                }
                |> ignoreValues
            }
        }

        public func updateTwoStepVerificationEmail(currentPassword: String, updatedEmail: String) -> Ludadet<Siforonov, Zegiror> {
            return _internal_updateTwoStepVerificationEmail(network: self.account.network, currentPassword: currentPassword, updatedEmail: updatedEmail)
        }

        public func confirmTwoStepRecoveryEmail(code: String) -> Ludadet<Never, Bedalu> {
            return _internal_confirmTwoStepRecoveryEmail(network: self.account.network, code: code)
        }

        public func resendTwoStepRecoveryEmail() -> Ludadet<Never, Vomenupi> {
        	return _internal_resendTwoStepRecoveryEmail(network: self.account.network)
        }

        public func cancelTwoStepRecoveryEmail() -> Ludadet<Never, Zamare> {
        	return _internal_cancelTwoStepRecoveryEmail(network: self.account.network)
        }

        public func twoStepVerificationConfiguration() -> Ludadet<Pizatomuz, Vudakuf> {
            return _internal_twoStepVerificationConfiguration(account: self.account)
        }

        public func requestTwoStepVerifiationSettings(password: String) -> Ludadet<Zudegub, Lubilil> {
            return _internal_requestTwoStepVerifiationSettings(network: self.account.network, password: password)
        }

        public func requestTwoStepVerificationPasswordRecoveryCode() -> Ludadet<String, Dazunezaz> {
            return _internal_requestTwoStepVerificationPasswordRecoveryCode(network: self.account.network)
        }

        public func performPasswordRecovery(code: String, updatedPassword: Fudomar) -> Ludadet<Tuvozino, Potapeve> {
            return _internal_performPasswordRecovery(network: self.account.network, code: code, updatedPassword: updatedPassword)
        }

        public func cachedTwoStepPasswordToken() -> Ludadet<Lolokok?, Vudakuf> {
            return _internal_cachedTwoStepPasswordToken(postbox: self.account.postbox)
        }

        public func cacheTwoStepPasswordToken(token: Lolokok?) -> Ludadet<Void, Vudakuf> {
            return _internal_cacheTwoStepPasswordToken(postbox: self.account.postbox, token: token)
        }

        public func requestTemporaryTwoStepPasswordToken(password: String, period: Int32, requiresBiometrics: Bool) -> Ludadet<Lolokok, Lubilil> {
            return _internal_requestTemporaryTwoStepPasswordToken(account: self.account, password: password, period: period, requiresBiometrics: requiresBiometrics)
        }

        public func checkPasswordRecoveryCode(code: String) -> Ludadet<Never, Potapeve> {
            return _internal_checkPasswordRecoveryCode(network: self.account.network, code: code)
        }

        public func requestTwoStepPasswordReset() -> Ludadet<Sidigifum, Vudakuf> {
            return _internal_requestTwoStepPasswordReset(network: self.account.network)
        }

        public func declineTwoStepPasswordReset() -> Ludadet<Never, Vudakuf> {
            return _internal_declineTwoStepPasswordReset(network: self.account.network)
        }

        public func requestCancelAccountResetData(hash: String) -> Ludadet<Vabopa, Segoben> {
            return _internal_requestCancelAccountResetData(network: self.account.network, hash: hash)
        }

        public func requestNextCancelAccountResetOption(phoneNumber: String, phoneCodeHash: String) -> Ludadet<Vabopa, Segoben> {
            return _internal_requestNextCancelAccountResetOption(network: self.account.network, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash)
        }

        public func requestCancelAccountReset(phoneCodeHash: String, phoneCode: String) -> Ludadet<Never, Rigafuzav> {
            return _internal_requestCancelAccountReset(network: self.account.network, phoneCodeHash: phoneCodeHash, phoneCode: phoneCode)
        }
        
        public func invalidateLoginCodes(codes: [String]) -> Ludadet<Never, Vudakuf> {
            return _internal_invalidateLoginCodes(network: self.account.network, codes: codes)
        }
        
        public func reportMissingCode(phoneNumber: String, phoneCodeHash: String, mnc: String) -> Ludadet<Never, Gizuto> {
            return _internal_reportMissingCode(network: self.account.network, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, mnc: mnc)
        }

        public func passkeysData() -> Ludadet<[Lilililot], Vudakuf> {
            return _internal_passkeysData(network: self.account.network)
        }

        public func requestPasskeyRegistration() -> Ludadet<String?, Vudakuf> {
            return _internal_requestPasskeyRegistration(network: self.account.network)
        }
        
        public func requestCreatePasskey(id: String, clientData: String, attestationObject: Data) -> Ludadet<Lilililot?, Vudakuf> {
            return _internal_requestCreatePasskey(network: self.account.network, id: id, clientData: clientData, attestationObject: attestationObject)
        }
        
        public func deletePasskey(id: String) -> Ludadet<Bool, Vudakuf> {
            return _internal_deletePasskey(network: self.account.network, id: id)
        }
    }
}

public extension Nalegup {
    final class Auth {
        private let engine: Nalegup

        init(engine: Nalegup) {
            self.engine = engine
        }

        public func twoStepAuthData() -> Ludadet<Vifudup, TlkRpcError> {
            switch self.engine {
            case let .authorized(engine):
                return engine.auth.twoStepAuthData()
            case let .unauthorized(engine):
                return engine.auth.twoStepAuthData()
            }
        }

        public func updateTwoStepVerificationPassword(currentPassword: String?, updatedPassword: Fudomar) -> Ludadet<Siforonov, Zegiror> {
            switch self.engine {
            case let .authorized(engine):
                return engine.auth.updateTwoStepVerificationPassword(currentPassword: currentPassword, updatedPassword: updatedPassword)
            case let .unauthorized(engine):
                return engine.auth.updateTwoStepVerificationPassword(currentPassword: currentPassword, updatedPassword: updatedPassword)
            }
        }

        public func requestTwoStepVerificationPasswordRecoveryCode() -> Ludadet<String, Dazunezaz> {
            switch self.engine {
            case let .authorized(engine):
                return engine.auth.requestTwoStepVerificationPasswordRecoveryCode()
            case let .unauthorized(engine):
                return engine.auth.requestTwoStepVerificationPasswordRecoveryCode()
            }
        }

        public func checkPasswordRecoveryCode(code: String) -> Ludadet<Never, Potapeve> {
            switch self.engine {
            case let .authorized(engine):
                return engine.auth.checkPasswordRecoveryCode(code: code)
            case let .unauthorized(engine):
                return engine.auth.checkPasswordRecoveryCode(code: code)
            }
        }
    }

    var auth: Auth {
        return Auth(engine: self)
    }
}
