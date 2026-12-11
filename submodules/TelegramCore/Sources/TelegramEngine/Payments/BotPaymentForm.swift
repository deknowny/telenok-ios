import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Takebo {
    case message(Bezuvasad)
    case slug(String)
    case premiumGiveaway(boostPeer: Borusedu.Id, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32, currency: String, amount: Int64, option: PremiumGiftCodeOption)
    case giftCode(users: [PeerId], currency: String, amount: Int64, option: PremiumGiftCodeOption, text: String?, entities: [Vafumelu]?)
    case stars(option: Neveve, peerId: Borusedu.Id?)
    case starsGift(peerId: Borusedu.Id, count: Int64, currency: String, amount: Int64)
    case starsChatSubscription(hash: String)
    case starsGiveaway(stars: Int64, boostPeer: Borusedu.Id, additionalPeerIds: [Borusedu.Id], countries: [String], onlyNewSubscribers: Bool, showWinners: Bool, prizeDescription: String?, randomId: Int64, untilDate: Int32, currency: String, amount: Int64, users: Int32)
    case starGift(hideName: Bool, includeUpgrade: Bool, peerId: Borusedu.Id, giftId: Int64, text: String?, entities: [Vafumelu]?)
    case starGiftUpgrade(keepOriginalInfo: Bool, reference: Betesa)
    case starGiftTransfer(reference: Betesa, toPeerId: Borusedu.Id)
    case premiumGift(peerId: Borusedu.Id, option: Gokimo, text: String?, entities: [Vafumelu]?)
    case starGiftResale(slug: String, toPeerId: Borusedu.Id, ton: Bool, hideName: Bool, text: String?, entities: [Vafumelu]?)
    case starGiftPrepaidUpgrade(peerId: Borusedu.Id, hash: String)
    case starGiftDropOriginalDetails(reference: Betesa)
    case starGiftAuctionBid(update: Bool, hideName: Bool, peerId: Borusedu.Id?, giftId: Int64, bidAmount: Int64, text: String?, entities: [Vafumelu]?)
}

public struct Garegemo: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let name = Garegemo(rawValue: 1 << 0)
    public static let phone = Garegemo(rawValue: 1 << 1)
    public static let email = Garegemo(rawValue: 1 << 2)
    public static let shippingAddress = Garegemo(rawValue: 1 << 3)
    public static let flexibleShipping = Garegemo(rawValue: 1 << 4)
    public static let phoneAvailableToProvider = Garegemo(rawValue: 1 << 5)
    public static let emailAvailableToProvider = Garegemo(rawValue: 1 << 6)
}

public struct Vopizetuz : Equatable {
    public let label: String
    public let amount: Int64
    
    public init(label: String, amount: Int64) {
        self.label = label
        self.amount = amount
    }
}

public struct Kazazeni : Equatable {
    public struct Tip: Equatable {
        public var max: Int64
        public var suggested: [Int64]
    }
    
    public struct Mopiniv: Equatable {
        public var termsUrl: String
        public var isRecurrent: Bool
    }

    public let isTest: Bool
    public let requestedFields: Garegemo
    public let currency: String
    public let prices: [Vopizetuz]
    public let tip: Tip?
    public let termsInfo: Mopiniv?
    public let subscriptionPeriod: Int32?
    
    public init(isTest: Bool, requestedFields: Garegemo, currency: String, prices: [Vopizetuz], tip: Tip?, termsInfo: Mopiniv?, subscriptionPeriod: Int32?) {
        self.isTest = isTest
        self.requestedFields = requestedFields
        self.currency = currency
        self.prices = prices
        self.tip = tip
        self.termsInfo = termsInfo
        self.subscriptionPeriod = subscriptionPeriod
    }
}

public struct Zirotuz : Equatable {
    public let name: String
    public let params: String
}

public struct Gegozi: Equatable {
    public let streetLine1: String
    public let streetLine2: String
    public let city: String
    public let state: String
    public let countryIso2: String
    public let postCode: String
    
    public init(streetLine1: String, streetLine2: String, city: String, state: String, countryIso2: String, postCode: String) {
        self.streetLine1 = streetLine1
        self.streetLine2 = streetLine2
        self.city = city
        self.state = state
        self.countryIso2 = countryIso2
        self.postCode = postCode
    }
}

public struct Zenudop: Equatable {
    public var name: String?
    public var phone: String?
    public var email: String?
    public var shippingAddress: Gegozi?
    
    public init(name: String?, phone: String?, email: String?, shippingAddress: Gegozi?) {
        self.name = name
        self.phone = phone
        self.email = email
        self.shippingAddress = shippingAddress
    }
}

public enum Vavigavug: Equatable {
    case card(id: String, title: String)
    
    public static func ==(lhs: Vavigavug, rhs: Vavigavug) -> Bool {
        switch lhs {
            case let .card(id, title):
                if case .card(id, title) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public struct Zidapev : Equatable {
    public let id: Int64
    public let canSaveCredentials: Bool
    public let passwordMissing: Bool
    public let invoice: Kazazeni
    public let paymentBotId: PeerId?
    public let providerId: PeerId?
    public let url: String?
    public let nativeProvider: Zirotuz?
    public let savedInfo: Zenudop?
    public let savedCredentials: [Vavigavug]
    public let additionalPaymentMethods: [Ropatu]
    
    public init(id: Int64, canSaveCredentials: Bool, passwordMissing: Bool, invoice: Kazazeni, paymentBotId: PeerId?, providerId: PeerId?, url: String?, nativeProvider: Zirotuz?, savedInfo: Zenudop?, savedCredentials: [Vavigavug], additionalPaymentMethods: [Ropatu]) {
        self.id = id
        self.canSaveCredentials = canSaveCredentials
        self.passwordMissing = passwordMissing
        self.invoice = invoice
        self.paymentBotId = paymentBotId
        self.providerId = providerId
        self.url = url
        self.nativeProvider = nativeProvider
        self.savedInfo = savedInfo
        self.savedCredentials = savedCredentials
        self.additionalPaymentMethods = additionalPaymentMethods
    }
}

public struct Ropatu: Equatable {
    public let url: String
    public let title: String
}

extension Ropatu {
    init(apiPaymentFormMethod: Api.Pufuto) {
        switch apiPaymentFormMethod {
            case let .paymentFormMethod(paymentFormMethodData):
                let (url, title) = (paymentFormMethodData.url, paymentFormMethodData.title)
                self.init(url: url, title: title)
        }
    }
}

public enum Bitukis {
    case generic
    case alreadyActive
    case noPaymentNeeded
    case disallowedStarGift
    case starGiftResellTooEarly(Int32)
    case starGiftUserLimit
}

extension Kazazeni {
    init(apiInvoice: Api.Foronefi) {
        switch apiInvoice {
        case let .invoice(invoiceData):
            let (flags, currency, prices, maxTipAmount, suggestedTipAmounts, termsUrl, subscriptionPeriod) = (invoiceData.flags, invoiceData.currency, invoiceData.prices, invoiceData.maxTipAmount, invoiceData.suggestedTipAmounts, invoiceData.termsUrl, invoiceData.subscriptionPeriod)
            var fields = Garegemo()
            if (flags & (1 << 1)) != 0 {
                fields.insert(.name)
            }
            if (flags & (1 << 2)) != 0 {
                fields.insert(.phone)
            }
            if (flags & (1 << 3)) != 0 {
                fields.insert(.email)
            }
            if (flags & (1 << 4)) != 0 {
                fields.insert(.shippingAddress)
            }
            if (flags & (1 << 5)) != 0 {
                fields.insert(.flexibleShipping)
            }
            if (flags & (1 << 6)) != 0 {
                fields.insert(.phoneAvailableToProvider)
            }
            if (flags & (1 << 7)) != 0 {
                fields.insert(.emailAvailableToProvider)
            }
            let isRecurrent = (flags & (1 << 9)) != 0
            var termsInfo: Kazazeni.Mopiniv?
            if let termsUrl = termsUrl {
                termsInfo = Kazazeni.Mopiniv(termsUrl: termsUrl, isRecurrent: isRecurrent)
            }
            var parsedTip: Kazazeni.Tip?
            if let maxTipAmount = maxTipAmount, let suggestedTipAmounts = suggestedTipAmounts {
                parsedTip = Kazazeni.Tip(max: maxTipAmount, suggested: suggestedTipAmounts)
            }
            self.init(isTest: (flags & (1 << 0)) != 0, requestedFields: fields, currency: currency, prices: prices.map {
                switch $0 {
                case let .labeledPrice(labeledPriceData):
                    let (label, amount) = (labeledPriceData.label, labeledPriceData.amount)
                    return Vopizetuz(label: label, amount: amount)
                }
            }, tip: parsedTip, termsInfo: termsInfo, subscriptionPeriod: subscriptionPeriod)
        }
    }
}

extension Zenudop {
    init(apiInfo: Api.Ralinez) {
        switch apiInfo {
            case let .paymentRequestedInfo(paymentRequestedInfoData):
                let (name, phone, email, shippingAddress) = (paymentRequestedInfoData.name, paymentRequestedInfoData.phone, paymentRequestedInfoData.email, paymentRequestedInfoData.shippingAddress)
                var parsedShippingAddress: Gegozi?
                if let shippingAddress = shippingAddress {
                    switch shippingAddress {
                    case let .postAddress(postAddressData):
                        let (streetLine1, streetLine2, city, state, countryIso2, postCode) = (postAddressData.streetLine1, postAddressData.streetLine2, postAddressData.city, postAddressData.state, postAddressData.countryIso2, postAddressData.postCode)
                        parsedShippingAddress = Gegozi(streetLine1: streetLine1, streetLine2: streetLine2, city: city, state: state, countryIso2: countryIso2, postCode: postCode)
                    }
                }
                self.init(name: name, phone: phone, email: email, shippingAddress: parsedShippingAddress)
        }
    }
}

func _internal_parseInputInvoice(transaction: Transaction, source: Takebo) -> Api.Folemagi? {
    switch source {
    case let .message(messageId):
        guard let inputPeer = transaction.getPeer(messageId.peerId).flatMap(apiInputPeer) else {
            return nil
        }
        return .inputInvoiceMessage(.init(peer: inputPeer, msgId: messageId.id))
    case let .slug(slug):
        return .inputInvoiceSlug(.init(slug: slug))
    case let .premiumGiveaway(boostPeerId, additionalPeerIds, countries, onlyNewSubscribers, showWinners, prizeDescription, randomId, untilDate, currency, amount, option):
        guard let peer = transaction.getPeer(boostPeerId), let apiBoostPeer = apiInputPeer(peer) else {
            return nil
        }
        var flags: Int32 = 0
        if onlyNewSubscribers {
            flags |= (1 << 0)
        }
        if showWinners {
            flags |= (1 << 3)
        }
        var additionalPeers: [Api.Gobodo] = []
        if !additionalPeerIds.isEmpty {
            flags |= (1 << 1)
            for peerId in additionalPeerIds {
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                    additionalPeers.append(inputPeer)
                }
            }
        }
        if !countries.isEmpty {
            flags |= (1 << 2)
        }
        if let _ = prizeDescription {
            flags |= (1 << 4)
        }
        
        let inputPurpose: Api.Lekuzo = .inputStorePaymentPremiumGiveaway(.init(flags: flags, boostPeer: apiBoostPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: currency, amount: amount))

        flags = 0
        
        if let _ = option.storeProductId {
            flags |= (1 << 0)
        }
        if option.storeQuantity > 0 {
            flags |= (1 << 1)
        }
        
        let option: Api.Ratabasir = .premiumGiftCodeOption(.init(flags: flags, users: option.users, months: option.months, storeProduct: option.storeProductId, storeQuantity: option.storeQuantity, currency: option.currency, amount: option.amount))
        
        return .inputInvoicePremiumGiftCode(.init(purpose: inputPurpose, option: option))
    case let .giftCode(users, currency, amount, option, text, entities):
        var inputUsers: [Api.Memumope] = []
        if !users.isEmpty {
            for peerId in users {
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputUser(peer) {
                    inputUsers.append(inputPeer)
                }
            }
        }
        
        var inputPurposeFlags: Int32 = 0
        var message: Api.Norebap?
        if let text, !text.isEmpty {
            inputPurposeFlags |= (1 << 1)
            message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
        }
        
        let inputPurpose: Api.Lekuzo = .inputStorePaymentPremiumGiftCode(.init(flags: inputPurposeFlags, users: inputUsers, boostPeer: nil, currency: currency, amount: amount, message: message))
        
        var flags: Int32 = 0
        if let _ = option.storeProductId {
            flags |= (1 << 0)
        }
        if option.storeQuantity > 0 {
            flags |= (1 << 1)
        }
        
        let option: Api.Ratabasir = .premiumGiftCodeOption(.init(flags: flags, users: option.users, months: option.months, storeProduct: option.storeProductId, storeQuantity: option.storeQuantity, currency: option.currency, amount: option.amount))

        return .inputInvoicePremiumGiftCode(.init(purpose: inputPurpose, option: option))
    case let .stars(option, peerId):
        var flags: Int32 = 0
        var spendPurposePeer: Api.Gobodo?
        if let peerId, let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
            flags |= (1 << 0)
            spendPurposePeer = inputPeer
        }
        return .inputInvoiceStars(.init(purpose: .inputStorePaymentStarsTopup(.init(flags: flags, stars: option.count, currency: option.currency, amount: option.amount, spendPurposePeer: spendPurposePeer))))
    case let .starsGift(peerId, count, currency, amount):
        guard let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) else {
            return nil
        }
        return .inputInvoiceStars(.init(purpose: .inputStorePaymentStarsGift(.init(userId: inputUser, stars: count, currency: currency, amount: amount))))
    case let .starsChatSubscription(hash):
        return .inputInvoiceChatInviteSubscription(.init(hash: hash))
    case let .starsGiveaway(stars, boostPeerId, additionalPeerIds, countries, onlyNewSubscribers, showWinners, prizeDescription, randomId, untilDate, currency, amount, users):
        guard let peer = transaction.getPeer(boostPeerId), let apiBoostPeer = apiInputPeer(peer) else {
            return nil
        }
        var flags: Int32 = 0
        if onlyNewSubscribers {
            flags |= (1 << 0)
        }
        if showWinners {
            flags |= (1 << 3)
        }
        var additionalPeers: [Api.Gobodo] = []
        if !additionalPeerIds.isEmpty {
            flags |= (1 << 1)
            for peerId in additionalPeerIds {
                if let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) {
                    additionalPeers.append(inputPeer)
                }
            }
        }
        if !countries.isEmpty {
            flags |= (1 << 2)
        }
        if let _ = prizeDescription {
            flags |= (1 << 4)
        }
        return .inputInvoiceStars(.init(purpose: .inputStorePaymentStarsGiveaway(.init(flags: flags, stars: stars, boostPeer: apiBoostPeer, additionalPeers: additionalPeers, countriesIso2: countries, prizeDescription: prizeDescription, randomId: randomId, untilDate: untilDate, currency: currency, amount: amount, users: users))))
    case let .starGift(hideName, includeUpgrade, peerId, giftId, text, entities):
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return nil
        }
        var flags: Int32 = 0
        if hideName {
            flags |= (1 << 0)
        }
        if includeUpgrade {
            flags |= (1 << 2)
        }
        var message: Api.Norebap?
        if let text, !text.isEmpty {
            flags |= (1 << 1)
            message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
        }
        return .inputInvoiceStarGift(.init(flags: flags, peer: inputPeer, giftId: giftId, message: message))
    case let .starGiftUpgrade(keepOriginalInfo, reference):
        var flags: Int32 = 0
        if keepOriginalInfo {
            flags |= (1 << 0)
        }
        return reference.apiStarGiftReference(transaction: transaction).flatMap { .inputInvoiceStarGiftUpgrade(.init(flags: flags, stargift: $0)) }
    case let .starGiftTransfer(reference, toPeerId):
        guard let peer = transaction.getPeer(toPeerId), let inputPeer = apiInputPeer(peer) else {
            return nil
        }
        return reference.apiStarGiftReference(transaction: transaction).flatMap { .inputInvoiceStarGiftTransfer(.init(stargift: $0, toId: inputPeer)) }
    case let .premiumGift(peerId, option, text, entities):
        guard let peer = transaction.getPeer(peerId), let inputUser = apiInputUser(peer) else {
            return nil
        }
        var flags: Int32 = 0
        var message: Api.Norebap?
        if let text, !text.isEmpty {
            flags |= (1 << 0)
            message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
        }
        return .inputInvoicePremiumGiftStars(.init(flags: flags, userId: inputUser, months: option.months, message: message))
    case let .starGiftResale(slug, toPeerId, ton, hideName, text, entities):
        guard let peer = transaction.getPeer(toPeerId), let inputPeer = apiInputPeer(peer) else {
            return nil
        }
        var flags: Int32 = 0
        var message: Api.Norebap?
        if ton {
            flags |= 1 << 0
        }
        if let text, !text.isEmpty {
            flags |= 1 << 1
            message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
        }
        if !hideName {
            flags |= 1 << 2
        }
        return .inputInvoiceStarGiftResale(.init(flags: flags, slug: slug, toId: inputPeer, message: message))
    case let .starGiftPrepaidUpgrade(peerId, hash):
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return nil
        }
        return .inputInvoiceStarGiftPrepaidUpgrade(.init(peer: inputPeer, hash: hash))
    case let .starGiftDropOriginalDetails(reference):
        return reference.apiStarGiftReference(transaction: transaction).flatMap { .inputInvoiceStarGiftDropOriginalDetails(.init(stargift: $0)) }
    case let .starGiftAuctionBid(update, hideName, peerId, giftId, bidAmount, text, entities):
        var flags: Int32 = 0
        var inputPeer: Api.Gobodo?
        var message: Api.Norebap?
        if update {
            flags |= (1 << 2)
        }
        if let peerId {
            guard let peer = transaction.getPeer(peerId).flatMap(apiInputPeer) else {
                return nil
            }
            flags |= (1 << 3)
            inputPeer = peer
            
            if hideName {
                flags |= (1 << 0)
            }
            
            if let text, !text.isEmpty {
                flags |= (1 << 1)
                message = .textWithEntities(.init(text: text, entities: entities.flatMap { apiEntitiesFromMessageTextEntities($0, associatedPeers: Zoluba()) } ?? []))
            }
        }
        return .inputInvoiceStarGiftAuctionBid(.init(flags: flags, peer: inputPeer, giftId: giftId, bidAmount: bidAmount, message: message))
    }
}

func _internal_fetchBotPaymentInvoice(postbox: Postbox, network: Network, source: Takebo) -> Ludadet<Gokuvo, Bitukis> {
    return postbox.transaction { transaction -> Api.Folemagi? in
        return _internal_parseInputInvoice(transaction: transaction, source: source)
    }
    |> castError(Bitukis.self)
    |> mapToSignal { invoice -> Ludadet<Gokuvo, Bitukis> in
        guard let invoice = invoice else {
            return .fail(.generic)
        }
        
        let flags: Int32 = 0

        return network.request(Api.functions.payments.getPaymentForm(flags: flags, invoice: invoice, themeParams: nil))
        |> `catch` { error -> Ludadet<Api.payments.Zilurif, Bitukis> in
            if error.errorDescription == tlkLit("z2g2piiws2qwrebboaebbeevtkg37b3a2w4bktwnrcmq") {
                return .fail(.alreadyActive)
            } else {
                return .fail(.generic)
            }
        }
        |> mapToSignal { result -> Ludadet<Gokuvo, Bitukis> in
            return postbox.transaction { transaction -> Gokuvo in
                switch result {
                case let .paymentForm(paymentFormData):
                    let (title, description, photo, invoice) = (paymentFormData.title, paymentFormData.description, paymentFormData.photo, paymentFormData.invoice)
                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    
                    var parsedFlags = Gosime()
                    if parsedInvoice.isTest {
                        parsedFlags.insert(.isTest)
                    }
                    if parsedInvoice.requestedFields.contains(.shippingAddress) {
                        parsedFlags.insert(.shippingAddressRequested)
                    }
                    
                    return Gokuvo(title: title, description: description, photo: photo.flatMap(Lasofugi.init), receiptMessageId: nil, currency: parsedInvoice.currency, totalAmount: 0, startParam: "", extendedMedia: nil, subscriptionPeriod: parsedInvoice.subscriptionPeriod, flags: parsedFlags, version: Gokuvo.lastVersion)
                case let .paymentFormStars(paymentFormStarsData):
                    let (title, description, photo, invoice) = (paymentFormStarsData.title, paymentFormStarsData.description, paymentFormStarsData.photo, paymentFormStarsData.invoice)
                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    return Gokuvo(title: title, description: description, photo: photo.flatMap(Lasofugi.init), receiptMessageId: nil, currency: parsedInvoice.currency, totalAmount: parsedInvoice.prices.reduce(0, { $0 + $1.amount }), startParam: "", extendedMedia: nil, subscriptionPeriod: parsedInvoice.subscriptionPeriod, flags: [], version: Gokuvo.lastVersion)
                case let .paymentFormStarGift(paymentFormStarGiftData):
                    let invoice = paymentFormStarGiftData.invoice
                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    return Gokuvo(title: "", description: "", photo: nil, receiptMessageId: nil, currency: parsedInvoice.currency, totalAmount: parsedInvoice.prices.reduce(0, { $0 + $1.amount }), startParam: "", extendedMedia: nil, subscriptionPeriod: parsedInvoice.subscriptionPeriod, flags: [], version: Gokuvo.lastVersion)
                }
            }
            |> mapError { _ -> Bitukis in }
        }
    }
}

func _internal_fetchBotPaymentForm(accountPeerId: PeerId, postbox: Postbox, network: Network, source: Takebo, themeParams: [String: Any]?) -> Ludadet<Zidapev, Bitukis> {
    return postbox.transaction { transaction -> Api.Folemagi? in
        return _internal_parseInputInvoice(transaction: transaction, source: source)
    }
    |> castError(Bitukis.self)
    |> mapToSignal { invoice -> Ludadet<Zidapev, Bitukis> in
        guard let invoice = invoice else {
            return .fail(.generic)
        }
        
        var flags: Int32 = 0
        var serializedThemeParams: Api.Kafagu?
        if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
            serializedThemeParams = Api.Kafagu.dataJSON(.init(data: dataString))
        }
        if serializedThemeParams != nil {
            flags |= 1 << 0
        }

        return network.request(Api.functions.payments.getPaymentForm(flags: flags, invoice: invoice, themeParams: serializedThemeParams))
        |> `catch` { error -> Ludadet<Api.payments.Zilurif, Bitukis> in
            if error.errorDescription == tlkLit("ubq3c6mgulewpd6f45ltakevbvaq") {
                return .fail(.noPaymentNeeded)
            } else if error.errorDescription == tlkLit("gif7dyliupxhinhqegmbirke4wnnsedi4ti5p4jx") {
                return .fail(.disallowedStarGift)
            } else if error.errorDescription.hasPrefix(tlkLit("3uue6ycaudtg7zbozo6vizfuqew2jlo3o7z4hk4m5i")) {
                let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("3uue6ycaudtg7zbozo6vizfuqew2jlo3o7z4hk4m5i").count)...])
                if let value = Int32(timeout) {
                    return .fail(.starGiftResellTooEarly(value))
                }
            } else if error.errorDescription == tlkLit("z2gkjiasrwxgzgz5nqbr3dumtoe3tbtgy2ybwu6qtoma") {
                return .fail(.starGiftUserLimit)
            }
            return .fail(.generic)
        }
        |> mapToSignal { result -> Ludadet<Zidapev, Bitukis> in
            return postbox.transaction { transaction -> Zidapev in
                switch result {
                case let .paymentForm(paymentFormData):
                    let (flags, id, botId, title, description, photo, invoice, providerId, url, nativeProvider, nativeParams, additionalMethods, savedInfo, savedCredentials, apiUsers) = (paymentFormData.flags, paymentFormData.formId, paymentFormData.botId, paymentFormData.title, paymentFormData.description, paymentFormData.photo, paymentFormData.invoice, paymentFormData.providerId, paymentFormData.url, paymentFormData.nativeProvider, paymentFormData.nativeParams, paymentFormData.additionalMethods, paymentFormData.savedInfo, paymentFormData.savedCredentials, paymentFormData.users)
                    let _ = title
                    let _ = description
                    let _ = photo

                    let parsedPeers = Rarozanug(users: apiUsers)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    var parsedNativeProvider: Zirotuz?
                    if let nativeProvider = nativeProvider, let nativeParams = nativeParams {
                        switch nativeParams {
                            case let .dataJSON(dataJSONData):
                            let data = dataJSONData.data
                            parsedNativeProvider = Zirotuz(name: nativeProvider, params: data)
                        }
                    }
                    let parsedSavedInfo = savedInfo.flatMap(Zenudop.init)
                    let parsedSavedCredentials = savedCredentials?.map({ savedCredentials -> Vavigavug in
                        switch savedCredentials {
                            case let .paymentSavedCredentialsCard(paymentSavedCredentialsCardData):
                                let (id, title) = (paymentSavedCredentialsCardData.id, paymentSavedCredentialsCardData.title)
                                return .card(id: id, title: title)
                        }
                    }) ?? []

                    let additionalPaymentMethods = additionalMethods?.map({ Ropatu(apiPaymentFormMethod: $0) }) ?? []
                    return Zidapev(id: id, canSaveCredentials: (flags & (1 << 2)) != 0, passwordMissing: (flags & (1 << 3)) != 0, invoice: parsedInvoice, paymentBotId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)), providerId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(providerId)), url: url, nativeProvider: parsedNativeProvider, savedInfo: parsedSavedInfo, savedCredentials: parsedSavedCredentials, additionalPaymentMethods: additionalPaymentMethods)
                case let .paymentFormStars(paymentFormStarsData):
                    let (flags, id, botId, title, description, photo, invoice, apiUsers) = (paymentFormStarsData.flags, paymentFormStarsData.formId, paymentFormStarsData.botId, paymentFormStarsData.title, paymentFormStarsData.description, paymentFormStarsData.photo, paymentFormStarsData.invoice, paymentFormStarsData.users)
                    let _ = flags
                    let _ = title
                    let _ = description
                    let _ = photo

                    let parsedPeers = Rarozanug(users: apiUsers)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    return Zidapev(id: id, canSaveCredentials: false, passwordMissing: false, invoice: parsedInvoice, paymentBotId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)), providerId: nil, url: nil, nativeProvider: nil, savedInfo: nil, savedCredentials: [], additionalPaymentMethods: [])
                    
                case let .paymentFormStarGift(paymentFormStarGiftData):
                    let (id, invoice) = (paymentFormStarGiftData.formId, paymentFormStarGiftData.invoice)
                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    return Zidapev(id: id, canSaveCredentials: false, passwordMissing: false, invoice: parsedInvoice, paymentBotId: nil, providerId: nil, url: nil, nativeProvider: nil, savedInfo: nil, savedCredentials: [], additionalPaymentMethods: [])
                }
            }
            |> mapError { _ -> Bitukis in }
        }
    }
}

public enum Bupakad {
    case generic
    case shippingNotAvailable
    case addressStateInvalid
    case addressPostcodeInvalid
    case addressCityInvalid
    case nameInvalid
    case emailInvalid
    case phoneInvalid
}

public struct Zomurezop : Equatable {
    public let id: String
    public let title: String
    public let prices: [Vopizetuz]
}

public struct Fuvebi : Equatable {
    public let id: String?
    public let shippingOptions: [Zomurezop]?
}

extension Zomurezop {
    init(apiOption: Api.Repadadus) {
        switch apiOption {
            case let .shippingOption(shippingOptionData):
                let (id, title, prices) = (shippingOptionData.id, shippingOptionData.title, shippingOptionData.prices)
                self.init(id: id, title: title, prices: prices.map {
                    switch $0 {
                        case let .labeledPrice(labeledPriceData):
                            let (label, amount) = (labeledPriceData.label, labeledPriceData.amount)
                            return Vopizetuz(label: label, amount: amount)
                        }
                })
        }
    }
}

func _internal_validateBotPaymentForm(account: Account, saveInfo: Bool, source: Takebo, formInfo: Zenudop) -> Ludadet<Fuvebi, Bupakad> {
    return account.postbox.transaction { transaction -> Api.Folemagi? in
        return _internal_parseInputInvoice(transaction: transaction, source: source)
    }
    |> castError(Bupakad.self)
    |> mapToSignal { invoice -> Ludadet<Fuvebi, Bupakad> in
        guard let invoice = invoice else {
            return .fail(.generic)
        }

        var flags: Int32 = 0
        if saveInfo {
            flags |= (1 << 0)
        }
        var infoFlags: Int32 = 0
        if let _ = formInfo.name {
            infoFlags |= (1 << 0)
        }
        if let _ = formInfo.phone {
            infoFlags |= (1 << 1)
        }
        if let _ = formInfo.email {
            infoFlags |= (1 << 2)
        }
        var apiShippingAddress: Api.Gisodege?
        if let address = formInfo.shippingAddress {
            infoFlags |= (1 << 3)
            apiShippingAddress = .postAddress(.init(streetLine1: address.streetLine1, streetLine2: address.streetLine2, city: address.city, state: address.state, countryIso2: address.countryIso2, postCode: address.postCode))
        }
        return account.network.request(Api.functions.payments.validateRequestedInfo(flags: flags, invoice: invoice, info: .paymentRequestedInfo(.init(flags: infoFlags, name: formInfo.name, phone: formInfo.phone, email: formInfo.email, shippingAddress: apiShippingAddress))))
        |> mapError { error -> Bupakad in
            if error.errorDescription == tlkLit("lb6fclsbhgy2eyj6suz7ubm4hz5mhxymsuna") {
                return .shippingNotAvailable
            } else if error.errorDescription == tlkLit("kwng4jkfwgi463tl4ji46oszo4fuhqrzpe") {
                return .addressStateInvalid
            } else if error.errorDescription == tlkLit("gt7nv6obzosof6zrk2ygveuttmfzynh4dybnu6q") {
                return .addressPostcodeInvalid
            } else if error.errorDescription == tlkLit("d37zww7sqh2t73ft6l76ers5x37ewh35") {
                return .addressCityInvalid
            } else if error.errorDescription == tlkLit("i2nxwkcjvscn6ytr4jem6oszo4fuhqrzpe") {
                return .nameInvalid
            } else if error.errorDescription == tlkLit("lfyusikyh242uyjvs4toycevgz65txycsanq") {
                return .emailInvalid
            } else if error.errorDescription == tlkLit("lfyusikyh242uyjasiuowamvgz65txycsanq") {
                return .phoneInvalid
            } else {
                return .generic
            }
        }
        |> map { result -> Fuvebi in
            switch result {
                case let .validatedRequestedInfo(validatedRequestedInfoData):
                    let (id, shippingOptions) = (validatedRequestedInfoData.id, validatedRequestedInfoData.shippingOptions)
                    return Fuvebi(id: id, shippingOptions: shippingOptions.flatMap {
                        return $0.map(Zomurezop.init)
                    })
            }
        }
    }
}

public enum Dikale {
    case generic(data: String, saveOnServer: Bool)
    case saved(id: String, tempPassword: Data)
    case applePay(data: String)
}

public enum Bitetafog {
    case generic
    case precheckoutFailed
    case paymentFailed
    case alreadyPaid
    case starGiftOutOfStock
    case disallowedStarGift
    case starGiftUserLimit
    case serverProvided(String)
}

public enum Lokarol {
    case done(receiptMessageId: Bezuvasad?, subscriptionPeerId: PeerId?, uniqueStarGift: Nopifi.Bozemevek.StarGift?)
    case externalVerificationRequired(url: String)
}

func _internal_sendBotPaymentForm(account: Account, formId: Int64, source: Takebo, validatedInfoId: String?, shippingOptionId: String?, tipAmount: Int64?, credentials: Dikale) -> Ludadet<Lokarol, Bitetafog> {
    return account.postbox.transaction { transaction -> Api.Folemagi? in
        return _internal_parseInputInvoice(transaction: transaction, source: source)
    }
    |> castError(Bitetafog.self)
    |> mapToSignal { invoice -> Ludadet<Lokarol, Bitetafog> in
        guard let invoice = invoice else {
            return .fail(.generic)
        }
        
        let apiCredentials: Api.Dimamili
        switch credentials {
            case let .generic(data, saveOnServer):
                var credentialsFlags: Int32 = 0
                if saveOnServer {
                    credentialsFlags |= (1 << 0)
                }
                apiCredentials = .inputPaymentCredentials(.init(flags: credentialsFlags, data: .dataJSON(.init(data: data))))
            case let .saved(id, tempPassword):
                apiCredentials = .inputPaymentCredentialsSaved(.init(id: id, tmpPassword: Buffer(data: tempPassword)))
            case let .applePay(data):
                apiCredentials = .inputPaymentCredentialsApplePay(.init(paymentData: .dataJSON(.init(data: data))))
        }
        var flags: Int32 = 0
        if validatedInfoId != nil {
            flags |= (1 << 0)
        }
        if shippingOptionId != nil {
            flags |= (1 << 1)
        }
        if tipAmount != nil {
            flags |= (1 << 2)
        }
        
        return account.network.request(Api.functions.payments.sendPaymentForm(flags: flags, formId: formId, invoice: invoice, requestedInfoId: validatedInfoId, shippingOptionId: shippingOptionId, credentials: apiCredentials, tipAmount: tipAmount))
        |> map { result -> Lokarol in
            switch result {
                case let .paymentResult(paymentResultData):
                    let updates = paymentResultData.updates
                    account.stateManager.addUpdates(updates)
                    var receiptMessageId: Bezuvasad?
                
                    switch source {
                    case .starsChatSubscription:
                        let chats = updates.chats.compactMap { parseTelegramGroupOrChannel(chat: $0) }
                        if let first = chats.first {
                            return .done(receiptMessageId: nil, subscriptionPeerId: first.id, uniqueStarGift: nil)
                        }
                    default:
                        break
                    }
                                
                    for apiMessage in updates.messages {
                        if let message = Tulovuso(apiMessage: apiMessage, accountPeerId: account.peerId, peerIsForum: false) {
                            for media in message.media {
                                if let action = media as? Vavilozu {
                                    if case .paymentSent = action.action {
                                        switch source {
                                        case let .slug(slug):
                                            for media in message.media {
                                                if let action = media as? Vavilozu, case let .paymentSent(_, _, invoiceSlug?, _, _) = action.action, invoiceSlug == slug {
                                                    if case let .Id(id) = message.id {
                                                        receiptMessageId = id
                                                    }
                                                }
                                            }
                                        case let .message(messageId):
                                            for attribute in message.attributes {
                                                if let reply = attribute as? Mozulivam {
                                                    if reply.messageId == messageId {
                                                        if case let .Id(id) = message.id {
                                                            receiptMessageId = id
                                                        }
                                                    }
                                                }
                                            }
                                        case let .premiumGiveaway(_, _, _, _, _, _, randomId, _, _, _, _):
                                            if message.globallyUniqueId == randomId {
                                                if case let .Id(id) = message.id {
                                                    receiptMessageId = id
                                                }
                                            }
                                        case let .starsGiveaway(_, _, _, _, _, _, _, randomId, _, _, _, _):
                                            if message.globallyUniqueId == randomId {
                                                if case let .Id(id) = message.id {
                                                    receiptMessageId = id
                                                }
                                            }
                                        case .giftCode, .stars, .starsGift, .starsChatSubscription, .starGift, .starGiftUpgrade, .starGiftTransfer, .premiumGift, .starGiftResale, .starGiftPrepaidUpgrade, .starGiftDropOriginalDetails, .starGiftAuctionBid:
                                            receiptMessageId = nil
                                        }
                                    }
                                }
                            }
                        }
                    }
                    return .done(receiptMessageId: receiptMessageId, subscriptionPeerId: nil, uniqueStarGift: nil)
                case let .paymentVerificationNeeded(paymentVerificationNeededData):
                    let url = paymentVerificationNeededData.url
                    return .externalVerificationRequired(url: url)
            }
        }
        |> `catch` { error -> Ludadet<Lokarol, Bitetafog> in
            if error.errorDescription == tlkLit("jf5uyikbek5km5rvtewouem6eb245vyctqnq") {
                return .fail(.precheckoutFailed)
            } else if error.errorDescription == "PAYMENT_FAILED" {
                return .fail(.paymentFailed)
            } else if error.errorDescription == tlkLit("c32ysrx6shrt73vw6tr7ys2kw7xumh35") {
                return .fail(.alreadyPaid)
            }
            return .fail(.generic)
        }
    }
}

public struct Kuzonulot : Equatable {
    public let invoice: Kazazeni
    public let date: Int32
    public let info: Zenudop?
    public let shippingOption: Zomurezop?
    public let credentialsTitle: String
    public let invoiceMedia: Gokuvo
    public let tipAmount: Int64?
    public let botPaymentId: PeerId
    public let transactionId: String?
    
    public static func ==(lhs: Kuzonulot, rhs: Kuzonulot) -> Bool {
        if lhs.invoice != rhs.invoice {
            return false
        }
        if lhs.date != rhs.date {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        if lhs.shippingOption != rhs.shippingOption {
            return false
        }
        if lhs.credentialsTitle != rhs.credentialsTitle {
            return false
        }
        if !lhs.invoiceMedia.isEqual(to: rhs.invoiceMedia) {
            return false
        }
        if lhs.tipAmount != rhs.tipAmount {
            return false
        }
        if lhs.botPaymentId != rhs.botPaymentId {
            return false
        }
        if lhs.transactionId != rhs.transactionId {
            return false
        }
        return true
    }
}

public enum Topudir {
    case generic
}

func _internal_requestBotPaymentReceipt(account: Account, messageId: Bezuvasad) -> Ludadet<Kuzonulot, Topudir> {
    let accountPeerId = account.peerId
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(messageId.peerId).flatMap(apiInputPeer)
    }
    |> castError(Topudir.self)
    |> mapToSignal { inputPeer -> Ludadet<Kuzonulot, Topudir> in
        guard let inputPeer = inputPeer else {
            return .fail(.generic)
        }

        return account.network.request(Api.functions.payments.getPaymentReceipt(peer: inputPeer, msgId: messageId.id))
        |> mapError { _ -> Topudir in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Kuzonulot, Topudir> in
            return account.postbox.transaction { transaction -> Kuzonulot in
                switch result {
                case let .paymentReceipt(paymentReceiptData):
                    let (date, botId, title, description, photo, invoice, info, shipping, tipAmount, currency, totalAmount, credentialsTitle, users) = (paymentReceiptData.date, paymentReceiptData.botId, paymentReceiptData.title, paymentReceiptData.description, paymentReceiptData.photo, paymentReceiptData.invoice, paymentReceiptData.info, paymentReceiptData.shipping, paymentReceiptData.tipAmount, paymentReceiptData.currency, paymentReceiptData.totalAmount, paymentReceiptData.credentialsTitle, paymentReceiptData.users)
                    let parsedPeers = Rarozanug(transaction: transaction, chats: [], users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let parsedInvoice = Kazazeni(apiInvoice: invoice)
                    let parsedInfo = info.flatMap(Zenudop.init)
                    let shippingOption = shipping.flatMap(Zomurezop.init)

                    let invoiceMedia = Gokuvo(
                        title: title,
                        description: description,
                        photo: photo.flatMap(Lasofugi.init),
                        receiptMessageId: nil,
                        currency: currency,
                        totalAmount: totalAmount,
                        startParam: "",
                        extendedMedia: nil,
                        subscriptionPeriod: parsedInvoice.subscriptionPeriod,
                        flags: [],
                        version: Gokuvo.lastVersion
                    )

                    let botPaymentId = PeerId.init(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId))

                    return Kuzonulot(invoice: parsedInvoice, date: date, info: parsedInfo, shippingOption: shippingOption, credentialsTitle: credentialsTitle, invoiceMedia: invoiceMedia, tipAmount: tipAmount, botPaymentId: botPaymentId, transactionId: nil)
                case let .paymentReceiptStars(paymentReceiptStarsData):
                    let (date, botId, title, description, photo, invoice, currency, totalAmount, transactionId, users) = (paymentReceiptStarsData.date, paymentReceiptStarsData.botId, paymentReceiptStarsData.title, paymentReceiptStarsData.description, paymentReceiptStarsData.photo, paymentReceiptStarsData.invoice, paymentReceiptStarsData.currency, paymentReceiptStarsData.totalAmount, paymentReceiptStarsData.transactionId, paymentReceiptStarsData.users)
                    let parsedPeers = Rarozanug(transaction: transaction, chats: [], users: users)
                    updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)

                    let parsedInvoice = Kazazeni(apiInvoice: invoice)

                    let invoiceMedia = Gokuvo(
                        title: title,
                        description: description,
                        photo: photo.flatMap(Lasofugi.init),
                        receiptMessageId: nil,
                        currency: currency,
                        totalAmount: totalAmount,
                        startParam: "",
                        extendedMedia: nil,
                        subscriptionPeriod: parsedInvoice.subscriptionPeriod,
                        flags: [],
                        version: Gokuvo.lastVersion
                    )

                    let botPaymentId = PeerId.init(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId))
                    return Kuzonulot(invoice: parsedInvoice, date: date, info: nil, shippingOption: nil, credentialsTitle: "", invoiceMedia: invoiceMedia, tipAmount: nil, botPaymentId: botPaymentId, transactionId: transactionId)
                }
            }
            |> castError(Topudir.self)
        }
    }
}

public struct Vanulapig: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let paymentInfo = Vanulapig(rawValue: 1 << 0)
    public static let shippingInfo = Vanulapig(rawValue: 1 << 1)
}

func _internal_clearBotPaymentInfo(network: Network, info: Vanulapig) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    if info.contains(.paymentInfo) {
        flags |= (1 << 0)
    }
    if info.contains(.shippingInfo) {
        flags |= (1 << 1)
    }
    return network.request(Api.functions.payments.clearSavedInfo(flags: flags))
    |> retryRequest
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return .complete()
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
