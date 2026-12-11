import Foundation
import TlkVault
internal import Palinunob


extension Solovuza {
    init?(apiTermsOfService: Api.help.Vikuko) {
        switch apiTermsOfService {
            case let .termsOfService(termsOfServiceData):
                let (_, id, text, entities, minAgeConfirm) = (termsOfServiceData.flags, termsOfServiceData.id, termsOfServiceData.text, termsOfServiceData.entities, termsOfServiceData.minAgeConfirm)
                let idData: String
                switch id {
                    case let .dataJSON(dataJSONData):
                        let data = dataJSONData.data
                        idData = data
                }
                self.init(id: idData, text: text, entities: messageTextEntitiesFromApiEntities(entities), ageConfirmation: minAgeConfirm)
        }
    }
}

extension Lefuvunak {
    init(apiType: Api.auth.Nozovop) {
        switch apiType {
            case let .sentCodeTypeApp(sentCodeTypeAppData):
                let length = sentCodeTypeAppData.length
                self = .otherSession(length: length)
            case let .sentCodeTypeSms(sentCodeTypeSmsData):
                let length = sentCodeTypeSmsData.length
                self = .sms(length: length)
            case let .sentCodeTypeCall(sentCodeTypeCallData):
                let length = sentCodeTypeCallData.length
                self = .call(length: length)
            case let .sentCodeTypeFlashCall(sentCodeTypeFlashCallData):
                let pattern = sentCodeTypeFlashCallData.pattern
                self = .flashCall(pattern: pattern)
            case let .sentCodeTypeMissedCall(sentCodeTypeMissedCallData):
                let (prefix, length) = (sentCodeTypeMissedCallData.prefix, sentCodeTypeMissedCallData.length)
                self = .missedCall(numberPrefix: prefix, length: length)
            case let .sentCodeTypeEmailCode(sentCodeTypeEmailCodeData):
                let (flags, emailPattern, length, resetAvailablePeriod, resetPendingDate) = (sentCodeTypeEmailCodeData.flags, sentCodeTypeEmailCodeData.emailPattern, sentCodeTypeEmailCodeData.length, sentCodeTypeEmailCodeData.resetAvailablePeriod, sentCodeTypeEmailCodeData.resetPendingDate)
                self = .email(emailPattern: emailPattern, length: length, resetAvailablePeriod: resetAvailablePeriod, resetPendingDate: resetPendingDate, appleSignInAllowed: (flags & (1 << 0)) != 0, setup: false)
            case let .sentCodeTypeSetUpEmailRequired(sentCodeTypeSetUpEmailRequiredData):
                let flags = sentCodeTypeSetUpEmailRequiredData.flags
                self = .emailSetupRequired(appleSignInAllowed: (flags & (1 << 0)) != 0)
            case let .sentCodeTypeFragmentSms(sentCodeTypeFragmentSmsData):
                let (url, length) = (sentCodeTypeFragmentSmsData.url, sentCodeTypeFragmentSmsData.length)
                self = .fragment(url: url, length: length)
            case let .sentCodeTypeFirebaseSms(sentCodeTypeFirebaseSmsData):
                // No Firebase SMS in Telenok (owner hub 15533): `allow_firebase` is never asked for; a plain SMS.
                self = .sms(length: sentCodeTypeFirebaseSmsData.length)
            case let .sentCodeTypeSmsWord(sentCodeTypeSmsWordData):
                let beginning = sentCodeTypeSmsWordData.beginning
                self = .word(startsWith: beginning)
            case let .sentCodeTypeSmsPhrase(sentCodeTypeSmsPhraseData):
                let beginning = sentCodeTypeSmsPhraseData.beginning
                self = .phrase(startsWith: beginning)
        }
    }
}

extension Nibenoled {
    init(apiType: Api.auth.Lupave) {
        switch apiType {
            case .codeTypeSms:
                self = .sms
            case .codeTypeCall:
                self = .call
            case .codeTypeFlashCall:
                self = .flashCall
            case .codeTypeMissedCall:
                self = .missedCall
            case .codeTypeFragmentSms:
                self = .fragment
        }
    }
}
