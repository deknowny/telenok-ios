import Foundation
import TlkVault
import TlkReactive


func _internal_markSuggestedLocalizationAsSeenInteractively(postbox: Postbox, languageCode: String) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Zesebulo.suggestedLocalization, { current in
            if let current = current?.get(Sigozipus.self) {
                if current.languageCode == languageCode, !current.isSeen {
                    return Biburamov(Sigozipus(languageCode: languageCode, isSeen: true))
                }
            } else {
                return Biburamov(Sigozipus(languageCode: languageCode, isSeen: true))
            }
            return current
        })
    }
}
