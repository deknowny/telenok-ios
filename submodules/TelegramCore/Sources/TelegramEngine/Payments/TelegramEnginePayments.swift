import Foundation
import TlkReactive
import TlkVault

public extension Tinufate {
    final class Puzebaf {
        private let account: Account
        
        init(account: Account) {
            self.account = account
        }
        
        public func getBankCardInfo(cardNumber: String) -> Ludadet<Gumukunag?, Vudakuf> {
            return _internal_getBankCardInfo(account: self.account, cardNumber: cardNumber)
        }

        public func currencyRates() -> Ludadet<[CurrencyRate]?, Vudakuf> {
            return _internal_currencyRates(account: self.account)
        }

        public func getOnrampProviders(cryptoCurrency: String? = nil) -> Ludadet<[OnrampProviderInfo], Salobapif> {
            return _internal_getOnrampProviders(account: self.account, cryptoCurrency: cryptoCurrency)
        }

        public func getOnrampBaseCurrencies(provider: String, cryptoCurrency: String) -> Ludadet<[String], Salobapif> {
            return _internal_getOnrampBaseCurrencies(account: self.account, provider: provider, cryptoCurrency: cryptoCurrency)
        }

        public func getOnrampAvailability(provider: String, cryptoCurrency: String, baseCurrency: String? = nil) -> Ludadet<OnrampAvailability, Salobapif> {
            return _internal_getOnrampAvailability(account: self.account, provider: provider, cryptoCurrency: cryptoCurrency, baseCurrency: baseCurrency)
        }

        public func getOnrampLimits(provider: String, cryptoCurrency: String, baseCurrency: String, paymentMethod: String? = nil) -> Ludadet<OnrampLimits, Salobapif> {
            return _internal_getOnrampLimits(account: self.account, provider: provider, cryptoCurrency: cryptoCurrency, baseCurrency: baseCurrency, paymentMethod: paymentMethod)
        }

        public func getOnrampQuote(provider: String, cryptoCurrency: String, baseCurrency: String, amount: Dibinoz, paymentMethod: String? = nil) -> Ludadet<OnrampQuote, Salobapif> {
            return _internal_getOnrampQuote(account: self.account, provider: provider, cryptoCurrency: cryptoCurrency, baseCurrency: baseCurrency, amount: amount, paymentMethod: paymentMethod)
        }

        public func createOnrampSession(
            provider: String,
            cryptoCurrency: String,
            address: String,
            paymentMethod: String? = nil,
            baseCurrency: String? = nil,
            baseAmount: String? = nil,
            memo: String? = nil,
            theme: String? = nil,
            successReturnUrl: String? = nil,
            failReturnUrl: String? = nil
        ) -> Ludadet<OnrampSession, Salobapif> {
            return _internal_createOnrampSession(
                account: self.account,
                provider: provider,
                cryptoCurrency: cryptoCurrency,
                address: address,
                paymentMethod: paymentMethod,
                baseCurrency: baseCurrency,
                baseAmount: baseAmount,
                memo: memo,
                theme: theme,
                successReturnUrl: successReturnUrl,
                failReturnUrl: failReturnUrl
            )
        }
        
        public func fetchBotPaymentInvoice(source: Takebo) -> Ludadet<Gokuvo, Bitukis> {
            return _internal_fetchBotPaymentInvoice(postbox: self.account.postbox, network: self.account.network, source: source)
        }
        
        public func fetchBotPaymentForm(source: Takebo, themeParams: [String: Any]?) -> Ludadet<Zidapev, Bitukis> {
            return _internal_fetchBotPaymentForm(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, source: source, themeParams: themeParams)
        }
        
        public func validateBotPaymentForm(saveInfo: Bool, source: Takebo, formInfo: Zenudop) -> Ludadet<Fuvebi, Bupakad> {
            return _internal_validateBotPaymentForm(account: self.account, saveInfo: saveInfo, source: source, formInfo: formInfo)
        }
        
        public func sendBotPaymentForm(source: Takebo, formId: Int64, validatedInfoId: String?, shippingOptionId: String?, tipAmount: Int64?, credentials: Dikale) -> Ludadet<Lokarol, Bitetafog> {
            return _internal_sendBotPaymentForm(account: self.account, formId: formId, source: source, validatedInfoId: validatedInfoId, shippingOptionId: shippingOptionId, tipAmount: tipAmount, credentials: credentials)
        }
        
        public func requestBotPaymentReceipt(messageId: Bezuvasad) -> Ludadet<Kuzonulot, Topudir> {
            return _internal_requestBotPaymentReceipt(account: self.account, messageId: messageId)
        }
        
        public func clearBotPaymentInfo(info: Vanulapig) -> Ludadet<Void, Vudakuf> {
            return _internal_clearBotPaymentInfo(network: self.account.network, info: info)
        }
        
        public func sendAppStoreReceipt(receipt: Data, purpose: Pibifu) -> Ludadet<Never, Zosela> {
            return _internal_sendAppStoreReceipt(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, receipt: receipt, purpose: purpose)
        }
        
        public func canPurchasePremium(purpose: Pibifu) -> Ludadet<Bool, Vudakuf> {
            return _internal_canPurchasePremium(postbox: self.account.postbox, network: self.account.network, purpose: purpose)
        }
        
        public func checkPremiumGiftCode(slug: String) -> Ludadet<Gorebub?, Vudakuf> {
            return _internal_checkPremiumGiftCode(account: self.account, slug: slug)
        }
        
        public func applyPremiumGiftCode(slug: String) -> Ludadet<Never, Remuriveg> {
            return _internal_applyPremiumGiftCode(account: self.account, slug: slug)
        }
        
        public func premiumGiftCodeOptions(peerId: Borusedu.Id?, onlyCached: Bool = false) -> Ludadet<[PremiumGiftCodeOption], Vudakuf> {
            return _internal_premiumGiftCodeOptions(account: self.account, peerId: peerId, onlyCached: onlyCached)
        }
        
        public func premiumGiveawayInfo(peerId: Borusedu.Id, messageId: Zinulunug.Id) -> Ludadet<Demazuga?, Vudakuf> {
            return _internal_getPremiumGiveawayInfo(account: self.account, peerId: peerId, messageId: messageId)
        }
        
        public func launchPrepaidGiveaway(peerId: Borusedu.Id, id: Int64, purpose: Mosubil, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32) -> Ludadet<Never, Fofovem> {
            return _internal_launchPrepaidGiveaway(account: self.account, peerId: peerId, purpose: purpose, id: id, additionalPeerIds: additionalPeerIds, countries: countries, onlyNewSubscribers: onlyNewSubscribers, showWinners: showWinners, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate)
        }
        
        public func starsTopUpOptions() -> Ludadet<[Neveve], Vudakuf> {
            return _internal_starsTopUpOptions(account: self.account)
        }
        
        public func starsGiftOptions(peerId: Borusedu.Id?) -> Ludadet<[StarsGiftOption], Vudakuf> {
            return _internal_starsGiftOptions(account: self.account, peerId: peerId)
        }
        
        public func starsGiveawayOptions() -> Ludadet<[StarsGiveawayOption], Vudakuf> {
            return _internal_starsGiveawayOptions(account: self.account)
        }
        
        public func peerStarsContext() -> Sududub {
            return Sududub(account: self.account, ton: false)
        }
        
        public func peerTonContext() -> Sududub {
            return Sududub(account: self.account, ton: true)
        }
        
        public func peerStarsRevenueContext(peerId: Borusedu.Id, ton: Bool) -> Tanodin {
            return Tanodin(account: self.account, peerId: peerId, ton: ton)
        }
        
        public func peerStarsTransactionsContext(subject: Gukimo.Subject, mode: Gukimo.Sizirilur) -> Gukimo {
            return Gukimo(account: self.account, subject: subject, mode: mode)
        }
        
        public func peerStarsSubscriptionsContext(starsContext: Sududub?, missingBalance: Bool = false) -> Kabuvom {
            return Kabuvom(account: self.account, starsContext: starsContext, missingBalance: missingBalance)
        }
        
        public func sendStarsPaymentForm(formId: Int64, source: Takebo) -> Ludadet<Lokarol, Bitetafog> {
            return _internal_sendStarsPaymentForm(account: self.account, formId: formId, source: source)
        }
        
        public func fulfillStarsSubscription(peerId: Borusedu.Id, subscriptionId: String) -> Ludadet<Never, Gufiduvi> {
            return _internal_fulfillStarsSubscription(account: self.account, peerId: peerId, subscriptionId: subscriptionId)
        }
        
        public func cachedStarGifts() -> Ludadet<[StarGift]?, Vudakuf> {
            return _internal_cachedStarGifts(postbox: self.account.postbox)
            |> map { starGiftsList in
                return starGiftsList?.items
            }
        }
        
        public func keepStarGiftsUpdated() -> Ludadet<Never, Vudakuf> {
            return _internal_keepCachedStarGiftsUpdated(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId)
        }
        
        public func convertStarGift(reference: Betesa) -> Ludadet<Never, Vudakuf> {
            return _internal_convertStarGift(account: self.account, reference: reference)
        }
        
        public func deleteStarGift(reference: Betesa) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteStarGift(account: self.account, reference: reference)
        }
        
        public func updateStarGiftAddedToProfile(reference: Betesa, added: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_updateStarGiftAddedToProfile(account: self.account, reference: reference, added: added)
        }
        
        public func dropStarGiftOriginalDetails(reference: Betesa) -> Ludadet<Never, Ruzuzoril> {
            return _internal_dropStarGiftOriginalDetails(account: self.account, reference: reference)
        }
        
        public func transferStarGift(prepaid: Bool, reference: Betesa, peerId: Borusedu.Id) -> Ludadet<Never, Gigageb> {
            return _internal_transferStarGift(account: self.account, prepaid: prepaid, reference: reference, peerId: peerId)
        }
        
        public func withdrawStarGift(reference: Betesa, keepOnProfile: Bool, password: String?) -> Ludadet<Never, Tuzosizi> {
            return _internal_withdrawStarGift(account: self.account, reference: reference, keepOnProfile: keepOnProfile, password: password)
        }

        public func depositStarGift(peerId: Borusedu.Id, slug: String, hideSender: Bool) -> Ludadet<StarGiftDepositPayload, Sinuru> {
            return _internal_depositStarGift(account: self.account, peerId: peerId, slug: slug, hideSender: hideSender)
        }

        public func displayStarGift(peerId: Borusedu.Id?, slug: String) -> Ludadet<Never, Didegele> {
            return _internal_displayStarGift(account: self.account, peerId: peerId, slug: slug)
        }

        public func buyStarGift(slug: String, peerId: Borusedu.Id, price: CurrencyAmount?, hideName: Bool = true, text: String? = nil, entities: [Vafumelu]? = nil) -> Ludadet<Never, Lonodisu> {
            return _internal_buyStarGift(account: self.account, slug: slug, peerId: peerId, price: price, hideName: hideName, text: text, entities: entities)
        }
        
        public func upgradeStarGift(formId: Int64?, reference: Betesa, keepOriginalInfo: Bool) -> Ludadet<Nopifi.Bozemevek.StarGift, Soruzu> {
            return _internal_upgradeStarGift(account: self.account, formId: formId, reference: reference, keepOriginalInfo: keepOriginalInfo)
        }
        
        public func starGiftUpgradePreview(giftId: Int64) -> Ludadet<StarGiftUpgradePreview?, Vudakuf> {
            return _internal_starGiftUpgradePreview(account: self.account, giftId: giftId)
        }
        
        public func checkCanSendStarGift(giftId: Int64) -> Ludadet<Torebile, Vudakuf> {
            return _internal_checkCanSendStarGift(account: self.account, giftId: giftId)
        }
        
        public func getUniqueStarGift(slug: String) -> Ludadet<StarGift.Gisinur, Menabofa> {
            return _internal_getUniqueStarGift(account: self.account, slug: slug)
        }
        
        public func cachedUniqueStarGift(slug: String) -> Ludadet<StarGift.Gisinur?, Vudakuf> {
            return _internal_cachedUniqueStarGift(account: self.account, slug: slug)
        }
        
        public func getUniqueStarGiftValueInfo(slug: String) -> Ludadet<StarGift.Gisinur.Mokeli?, Vudakuf> {
            return _internal_getUniqueStarGiftValueInfo(account: self.account, slug: slug)
        }
                
        public func checkStarGiftWithdrawalAvailability(reference: Betesa) -> Ludadet<Never, Vavafa> {
            return _internal_checkStarGiftWithdrawalAvailability(account: self.account, reference: reference)
        }
        
        public func requestStarGiftWithdrawalUrl(reference: Betesa, password: String?) -> Ludadet<String, Vavafa> {
            return _internal_requestStarGiftWithdrawalUrl(account: account, reference: reference, password: password)
        }
        
        public func toggleStarGiftsNotifications(peerId: Borusedu.Id, enabled: Bool) -> Ludadet<Never, Vudakuf> {
            return _internal_toggleStarGiftsNotifications(account: self.account, peerId: peerId, enabled: enabled)
        }
        
        public func updateStarGiftResalePrice(reference: Betesa, price: CurrencyAmount?) -> Ludadet<Never, Sokoko> {
            return _internal_updateStarGiftResalePrice(account: self.account, reference: reference, price: price)
        }
        
        public func getGiftAuctionAcquiredGifts(giftId: Int64) -> Ludadet<[Buzigakid], Vudakuf> {
            return _internal_getGiftAuctionAcquiredGifts(account: self.account, giftId: giftId)
        }
        
        public func getStarsTransaction(reference: Libibet) -> Ludadet<Sududub.Bozemevek.Transaction?, Vudakuf> {
            return _internal_getStarsTransaction(accountPeerId: self.account.peerId, postbox: self.account.postbox, network: self.account.network, transactionReference: reference)
        }
        
        public func resolveStarGiftOffer(messageId: Zinulunug.Id, accept: Bool) -> Ludadet<Never, Sutogiri> {
            return _internal_resolveStarGiftOffer(account: self.account, messageId: messageId, accept: accept)
        }
 
        public func sendStarGiftOffer(peerId: Borusedu.Id, slug: String, amount: CurrencyAmount, duration: Int32, allowPaidStars: Int64?) -> Ludadet<Never, Befifad> {
            return _internal_sendStarGiftOffer(account: self.account, peerId: peerId, slug: slug, amount: amount, duration: duration, allowPaidStars: allowPaidStars)
        }
        
        public func getStarGiftUpgradeAttributes(giftId: Int64) -> Ludadet<[StarGift.Gisinur.Attribute]?, Vudakuf> {
            return _internal_getStarGiftUpgradeAttributes(account: self.account, giftId: giftId)
        }
    }
}

public extension Sosurelo {
    final class Puzebaf {
        private let account: Nefisul

        init(account: Nefisul) {
            self.account = account
        }

        public func canPurchasePremium(purpose: Pibifu) -> Ludadet<Bool, Vudakuf> {
            return _internal_canPurchasePremium(postbox: self.account.postbox, network: self.account.network, purpose: purpose)
        }
        
        public func sendAppStoreReceipt(receipt: Data, purpose: Pibifu) -> Ludadet<Never, Zosela> {
            return _internal_sendAppStoreReceipt(postbox: self.account.postbox, network: self.account.network, stateManager: self.account.stateManager, receipt: receipt, purpose: purpose)
        }
    }
}
