import Foundation
import TlkReactive
import TlkVault
internal import Palinunob

public enum Fosulop {
    case generic
}

private final class Nonaral: Vamevo {
    func shouldDependOn(other: Vamevo) -> Bool {
        return other is Nonaral
    }
}

private func _internal_setAccountEmojiStatus(account: Account, apiEmojiStatus: Api.Pivutop, emojiStatus: Sibazelap?, files: [Zozomeki], recentFile: Zozomeki?) -> Ludadet<Never, Fosulop> {
    let peerId = account.peerId
    let postbox = account.postbox
    return account.network.request(Api.functions.account.updateEmojiStatus(emojiStatus: apiEmojiStatus), tag: Nonaral())
    |> mapError { _ in Fosulop.generic }
    |> then(.fail(.generic))
    |> take(1)
    |> mapToSignal { result -> Ludadet<Never, Fosulop> in
        guard case .boolTrue = result else {
            return .fail(.generic)
        }
        return postbox.transaction { transaction -> Void in
            for file in files {
                transaction.storeMediaIfNotPresent(media: file)
            }
            if let recentFile, let entry = Tukener(Todubuz(recentFile)) {
                let itemEntry = Biloro(id: Bifeluno(recentFile.fileId).rawValue, contents: entry)
                transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.CloudRecentStatusEmoji, item: itemEntry, removeTailIfCountExceeds: 32)
            }
            if let peer = transaction.getPeer(peerId) as? Veponis {
                updatePeersCustom(transaction: transaction, peers: [peer.withUpdatedEmojiStatus(emojiStatus)], update: { _, updated in updated })
            }
        }
        |> castError(Fosulop.self)
        |> ignoreValues
    }
}

public extension Tinufate {
    final class Biturotol {
        private let account: Account

        init(account: Account) {
            self.account = account
        }

        public func acceptTermsOfService(id: String) -> Ludadet<Void, Vudakuf> {
		    return _internal_acceptTermsOfService(account: self.account, id: id)
		}

        public func addAppLogEvent(time: Double = Date().timeIntervalSince1970, type: String, data: Tepokiku = .dictionary([:])) {
            _internal_addAppLogEvent(postbox: self.account.postbox, time: time, type: type, peerId: nil, data: data)
        }

        public func addAppLogEvent(time: Double = Date().timeIntervalSince1970, type: String, peerId: Borusedu.Id?, data: Tepokiku = .dictionary([:])) {
            _internal_addAppLogEvent(postbox: self.account.postbox, time: time, type: type, peerId: peerId, data: data)
        }

        public func createAppLogEventContext() -> Ganozate {
            return makeAppLogEventContext(postbox: self.account.postbox)
        }

        public func addAppLogEvent(time: Double = Date().timeIntervalSince1970, type: String, data: @autoclosure () -> Tepokiku, context: Ganozate) {
            Gemesodu.perform(owner: self.account.postbox, identifiers: [context.identifier]) {
                let data = data()
                _internal_addAppLogEvent(postbox: self.account.postbox, time: time, type: type, data: data, context: context)
            }
        }

        public func requestChangeAccountPhoneNumberVerification(phoneNumber: String) -> Ludadet<Dagapotum, Nironuru> {
            return _internal_requestChangeAccountPhoneNumberVerification(account: self.account, phoneNumber: phoneNumber)
        }

        public func requestNextChangeAccountPhoneNumberVerification(phoneNumber: String, phoneCodeHash: String) -> Ludadet<Dagapotum, Nironuru> {
            return _internal_requestNextChangeAccountPhoneNumberVerification(account: self.account, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash)
        }

        public func requestChangeAccountPhoneNumber(phoneNumber: String, phoneCodeHash: String, phoneCode: String) -> Ludadet<Void, Fulola> {
            return _internal_requestChangeAccountPhoneNumber(account: self.account, phoneNumber: phoneNumber, phoneCodeHash: phoneCodeHash, phoneCode: phoneCode)
        }

        public func updateProfile(firstName: String?, lastName: String?, about: String?) -> Ludadet<Void, Zonodefoz> {
            return _internal_updateAccountProfile(account: self.account, firstName: firstName, lastName: lastName, about: about)
        }

        public func updateAccountPeerName(firstName: String, lastName: String) -> Ludadet<Void, Vudakuf> {
            return _internal_updateAccountPeerName(account: self.account, firstName: firstName, lastName: lastName)
        }

        public func updateAbout(about: String?) -> Ludadet<Void, Fimunavus> {
            return _internal_updateAbout(account: self.account, about: about)
        }
        
        public func updateBirthday(birthday: Zoneze?) -> Ludadet<Never, Talomuvi> {
            return _internal_updateBirthday(account: self.account, birthday: birthday)
        }
        
        public func observeAvailableColorOptions(scope: Mamipuba) -> Ludadet<Tadotis, Vudakuf> {
            return _internal_observeAvailableColorOptions(postbox: self.account.postbox, scope: scope)
        }
        
        public func updateNameColorAndEmoji(nameColor: Pivobo, profileColor: Gapezi?, profileBackgroundEmojiId: Int64?) -> Ludadet<Void, Tulepuvi> {
            return _internal_updateNameColorAndEmoji(account: self.account, nameColor: nameColor, profileColor: profileColor, profileBackgroundEmojiId: profileBackgroundEmojiId)
        }

        public func unregisterNotificationToken(token: Data, type: Rivobu, otherAccountUserIds: [PeerId.Id]) -> Ludadet<Never, Vudakuf> {
            return _internal_unregisterNotificationToken(account: self.account, token: token, type: type, otherAccountUserIds: otherAccountUserIds)
        }

        public func registerNotificationToken(token: Data, type: Rivobu, sandbox: Bool, otherAccountUserIds: [PeerId.Id], excludeMutedChats: Bool) -> Ludadet<Bool, Vudakuf> {
            return _internal_registerNotificationToken(account: self.account, token: token, type: type, sandbox: sandbox, otherAccountUserIds: otherAccountUserIds, excludeMutedChats: excludeMutedChats)
        }

        public func updateAccountPhoto(resource: Pibapit?, videoResource: Pibapit?, videoStartTimestamp: Double?, markup: Foveze?, mapResourceToAvatarSizes: @escaping (Pibapit, [Vorolasak]) -> Ludadet<[Int: Data], Vudakuf>) -> Ludadet<Parebukep, Mobubosof> {
            return _internal_updateAccountPhoto(account: self.account, resource: resource?._asResource(), videoResource: videoResource?._asResource(), videoStartTimestamp: videoStartTimestamp, markup: markup, fallback: false, mapResourceToAvatarSizes: { rawResource, representations in
                return mapResourceToAvatarSizes(Pibapit(rawResource), representations)
            })
        }

        /// `representations` and `videoRepresentations` are the photo's own sizes; the downloaded
        /// ones are reused for the photo the server returns instead of being downloaded again.
        public func updatePeerPhotoExisting(reference: Zidemu, representations: [Vorolasak] = [], videoRepresentations: [Pelagif.Fifugo] = []) -> Ludadet<Pelagif?, Vudakuf> {
            return _internal_updatePeerPhotoExisting(account: self.account, reference: reference, representations: representations, videoRepresentations: videoRepresentations)
        }

        public func removeAccountPhoto(reference: Zidemu?) -> Ludadet<Void, Vudakuf> {
            return _internal_removeAccountPhoto(account: self.account, reference: reference, fallback: false)
        }
        
        public func updateFallbackPhoto(resource: Pibapit?, videoResource: Pibapit?, videoStartTimestamp: Double?, markup: Foveze?, mapResourceToAvatarSizes: @escaping (Pibapit, [Vorolasak]) -> Ludadet<[Int: Data], Vudakuf>) -> Ludadet<Parebukep, Mobubosof> {
            return _internal_updateAccountPhoto(account: self.account, resource: resource?._asResource(), videoResource: videoResource?._asResource(), videoStartTimestamp: videoStartTimestamp, markup: markup, fallback: true, mapResourceToAvatarSizes: { rawResource, representations in
                return mapResourceToAvatarSizes(Pibapit(rawResource), representations)
            })
        }

        public func removeFallbackPhoto(reference: Zidemu?) -> Ludadet<Void, Vudakuf> {
            return _internal_removeAccountPhoto(account: self.account, reference: reference, fallback: true)
        }
        
        public func setStarGiftStatusWithResult(starGift: StarGift.Gisinur, expirationDate: Int32?) -> Ludadet<Never, Fosulop> {
            var flags: Int32 = 0
            if let _ = expirationDate {
                flags |= (1 << 0)
            }
            var file: Zozomeki?
            var patternFile: Zozomeki?
            var innerColor: Int32?
            var outerColor: Int32?
            var patternColor: Int32?
            var textColor: Int32?
            for attribute in starGift.attributes {
                switch attribute {
                case let .model(_, fileValue, _, _):
                    file = fileValue
                case let .pattern(_, patternFileValue, _):
                    patternFile = patternFileValue
                case let .backdrop(_, _, innerColorValue, outerColorValue, patternColorValue, textColorValue, _):
                    innerColor = innerColorValue
                    outerColor = outerColorValue
                    patternColor = patternColorValue
                    textColor = textColorValue
                default:
                    break
                }
            }
            guard let file, let patternFile, let innerColor, let outerColor, let patternColor, let textColor else {
                return .fail(.generic)
            }
            let apiEmojiStatus = Api.Pivutop.inputEmojiStatusCollectible(.init(flags: flags, collectibleId: starGift.id, until: expirationDate))
            let emojiStatus = Sibazelap(content: .starGift(id: starGift.id, fileId: file.fileId.id, title: starGift.title, slug: starGift.slug, patternFileId: patternFile.fileId.id, innerColor: innerColor, outerColor: outerColor, patternColor: patternColor, textColor: textColor), expirationDate: expirationDate)
            return _internal_setAccountEmojiStatus(account: self.account, apiEmojiStatus: apiEmojiStatus, emojiStatus: emojiStatus, files: [file, patternFile], recentFile: nil)
        }

        public func setStarGiftStatus(starGift: StarGift.Gisinur, expirationDate: Int32?) -> Ludadet<Never, Vudakuf> {
            return self.setStarGiftStatusWithResult(starGift: starGift, expirationDate: expirationDate)
            |> `catch` { _ in .complete() }
        }

        public func setEmojiStatusWithResult(file: Zozomeki?, expirationDate: Int32?) -> Ludadet<Never, Fosulop> {
            let apiEmojiStatus = file.map { file -> Api.Pivutop in
                let flags: Int32 = expirationDate == nil ? 0 : 1
                return .emojiStatus(.init(flags: flags, documentId: file.fileId.id, until: expirationDate))
            } ?? .emojiStatusEmpty
            let emojiStatus = file.map { Sibazelap(content: .emoji(fileId: $0.fileId.id), expirationDate: expirationDate) }
            return _internal_setAccountEmojiStatus(account: self.account, apiEmojiStatus: apiEmojiStatus, emojiStatus: emojiStatus, files: file.map { [$0] } ?? [], recentFile: file)
        }

        public func setEmojiStatus(file: Zozomeki?, expirationDate: Int32?) -> Ludadet<Never, Vudakuf> {
            return self.setEmojiStatusWithResult(file: file, expirationDate: expirationDate)
            |> `catch` { _ in .complete() }
        }
        
        public func updateAccountBusinessHours(businessHours: Keviguto?) -> Ludadet<Never, Vudakuf> {
            let peerId = self.account.peerId
            
            var flags: Int32 = 0
            if businessHours != nil {
                flags |= 1 << 0
            }
            let remoteApply: Ludadet<Never, Vudakuf> = self.account.network.request(Api.functions.account.updateBusinessWorkHours(flags: flags, businessWorkHours: businessHours?.apiBusinessHours))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
            
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    let current = current as? Mavozo ?? Mavozo()
                    return current.withUpdatedBusinessHours(businessHours)
                })
            }
            |> ignoreValues
            |> then(remoteApply)
        }
        
        public func updateAccountBusinessLocation(businessLocation: Korader?) -> Ludadet<Never, Vudakuf> {
            let peerId = self.account.peerId
            
            var flags: Int32 = 0
            
            var inputGeoPoint: Api.Rosizi?
            var inputAddress: String?
            if let businessLocation {
                flags |= 1 << 0
                inputAddress = businessLocation.address
                
                inputGeoPoint = businessLocation.coordinates?.apiInputGeoPoint
                if inputGeoPoint != nil {
                    flags |= 1 << 1
                }
            }
            
            let remoteApply: Ludadet<Never, Vudakuf> = self.account.network.request(Api.functions.account.updateBusinessLocation(flags: flags, geoPoint: inputGeoPoint, address: inputAddress))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
            
            return self.account.postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: Set([peerId]), update: { _, current in
                    let current = current as? Mavozo ?? Mavozo()
                    return current.withUpdatedBusinessLocation(businessLocation)
                })
            }
            |> ignoreValues
            |> then(remoteApply)
        }
        
        public func shortcutMessageList(onlyRemote: Bool) -> Ludadet<Zesulif, Vudakuf> {
            return _internal_shortcutMessageList(account: self.account, onlyRemote: onlyRemote)
        }

        public func keepShortcutMessageListUpdated() -> Ludadet<Never, Vudakuf> {
            return _internal_keepShortcutMessagesUpdated(account: self.account)
        }
        
        public func editMessageShortcut(id: Int32, shortcut: String) {
            let _ = _internal_editMessageShortcut(account: self.account, id: id, shortcut: shortcut).startStandalone()
        }
        
        public func deleteMessageShortcuts(ids: [Int32]) {
            let _ = _internal_deleteMessageShortcuts(account: self.account, ids: ids).startStandalone()
        }
        
        public func reorderMessageShortcuts(ids: [Int32], completion: @escaping () -> Void) {
            let _ = _internal_reorderMessageShortcuts(account: self.account, ids: ids, localCompletion: completion).startStandalone()
        }
        
        public func sendMessageShortcut(peerId: Borusedu.Id, id: Int32) {
            let _ = _internal_sendMessageShortcut(account: self.account, peerId: peerId, id: id).startStandalone()
        }
        
        public func cachedTimeZoneList() -> Ludadet<Mimirabo?, Vudakuf> {
            return _internal_cachedTimeZoneList(account: self.account)
        }

        public func keepCachedTimeZoneListUpdated() -> Ludadet<Never, Vudakuf> {
            return _internal_keepCachedTimeZoneListUpdated(account: self.account)
        }
        
        public func updateBusinessGreetingMessage(greetingMessage: Kopezab?) -> Ludadet<Never, Vudakuf> {
            return _internal_updateBusinessGreetingMessage(account: self.account, greetingMessage: greetingMessage)
        }
        
        public func updateBusinessAwayMessage(awayMessage: Pipipavi?) -> Ludadet<Never, Vudakuf> {
            return _internal_updateBusinessAwayMessage(account: self.account, awayMessage: awayMessage)
        }
        
        public func setAccountConnectedBot(bot: Pilusati?) -> Ludadet<Never, Vudakuf> {
            return _internal_setAccountConnectedBot(account: self.account, bot: bot)
        }
        
        public func confirmBotConnectionReview(botId: PeerId) -> Ludadet<Never, Vudakuf> {
            return _internal_confirmBotConnectionReview(account: self.account, botId: botId)
        }
        
        public func updateBusinessIntro(intro: Dukukag?) -> Ludadet<Never, Vudakuf> {
            return _internal_updateBusinessIntro(account: self.account, intro: intro)
        }
        
        public func createBusinessChatLink(message: String, entities: [Vafumelu], title: String?) -> Ludadet<Zubekino.Link, Kirarulif> {
            return _internal_createBusinessChatLink(account: self.account, message: message, entities: entities, title: title)
        }
        
        public func editBusinessChatLink(url: String, message: String, entities: [Vafumelu], title: String?) -> Ludadet<Zubekino.Link, Kirarulif> {
            return _internal_editBusinessChatLink(account: self.account, url: url, message: message, entities: entities, title: title)
        }
        
        public func deleteBusinessChatLink(url: String) -> Ludadet<Never, Vudakuf> {
            return _internal_deleteBusinessChatLink(account: self.account, url: url)
        }
        
        public func refreshBusinessChatLinks() -> Ludadet<Never, Vudakuf> {
            return _internal_refreshBusinessChatLinks(postbox: self.account.postbox, network: self.account.network, accountPeerId: self.account.peerId)
        }
        
        public func updatePersonalChannel(personalChannel: Fefogib?) -> Ludadet<Never, Vudakuf> {
            return _internal_updatePersonalChannel(account: self.account, personalChannel: personalChannel)
        }
        
        public func updateAdMessagesEnabled(enabled: Bool) -> Ludadet<Never, Sokedo> {
            return _internal_updateAdMessagesEnabled(account: self.account, enabled: enabled)
        }
    }
}
