import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkLook
import TlkKernel
import Vavutale
import Sasevo
import TlkReactive
import Tatene
import Rinakufam
import Vibotez
import Zezepati
import Domitusug
import TlkAccess

enum Rokirozag: Int, CaseIterable {
    case edit
    case phone
    case accounts
    case myProfile
    case proxy
    case apps
    case shortcuts
    case advanced
    case payment
    case extra
    case support
}

func settingsItems(data: Zakezus?, context: AccountContext, presentationData: Gasutu, interaction: Viburune, isExpanded: Bool) -> [(AnyHashable, [Tamesig])] {
    guard let data = data else {
        return []
    }
    
    var items: [Rokirozag: [Tamesig]] = [:]
    for section in Rokirozag.allCases {
        items[section] = []
    }
    
    let setPhotoTitle: String
    if let peer = data.peer, !peer.profileImageRepresentations.isEmpty {
        setPhotoTitle = presentationData.strings.Settings_ChangeProfilePhoto
    } else {
        setPhotoTitle = presentationData.strings.Settings_SetProfilePhotoOrVideo
    }
    
    var setStatusTitle: String = ""
    let displaySetStatus: Bool
    var hasEmojiStatus = false
    if case let .user(peer) = data.peer, peer.isPremium {
        if peer.emojiStatus != nil {
            hasEmojiStatus = true
            setStatusTitle = presentationData.strings.PeerInfo_ChangeEmojiStatus
        } else {
            setStatusTitle = presentationData.strings.PeerInfo_SetEmojiStatus
        }
        displaySetStatus = true
    } else {
        displaySetStatus = false
    }
    
    if displaySetStatus {
        items[.edit]!.append(Kumarak(id: 0, text: setStatusTitle, icon: UIImage(bundleImageName: hasEmojiStatus ? "Settings/jrarrtwdopzuhjqoywhpfu2w" : "Settings/aisxnqbmp6vgd5rjhc7iusy"), action: {
            interaction.openSettings(.emojiStatus)
        }))
        
        items[.edit]!.append(Kumarak(id: 1, text: presentationData.strings.PeerInfo_ChangeProfileColor, icon: UIImage(bundleImageName: "Premium/BoostPerk/ygei6hdkywqvxheo"), action: {
            interaction.openSettings(.profileColor)
        }))
    }
    
    items[.edit]!.append(Kumarak(id: 2, text: setPhotoTitle, icon: UIImage(bundleImageName: "Settings/t4crqjs3yz6fk6i"), action: {
        interaction.openSettings(.avatar)
    }))
    
    if let peer = data.peer, (peer.addressName ?? "").isEmpty {
        items[.edit]!.append(Kumarak(id: 3, text: presentationData.strings.Settings_SetUsername, icon: UIImage(bundleImageName: "Settings/k7sybn5hjgrpkllawu"), action: {
            interaction.openSettings(.username)
        }))
    }
    
    if let settings = data.globalSettings {
        // Telenok: no "renew your Premium" prompt — the subscription is Telegram's App Store product, not renewable here.
        if settings.premiumGracePeriod && !premiumConfigurationForGrace(context).isPremiumDisabled {
            items[.phone]!.append(Fupota(id: 0, title: "Your access to Premium will expire soon!", text: .markdown(tlkLit("trcqzqpjyq2dngxozxi7qucyg4x43misco2qumcwbj2n7cv2uoqmib3fhtwh2mkysxtyob2doeye4lvy3bjugu7clvbuyh474ymre2fnhhss3lbxubzv3yehsovgnc7kotc3fkebpjax7bgnpj5c4mw7ngzoswpyrvn3b7prumxgjwvd3aukg7k2oroi32lgukn34uhzlwota2q")), isWarning: true, linkAction: nil))
            items[.phone]!.append(Kumarak(id: 1, text: tlkLit("bxpky7oyudbub7epytk547l2tdfw4okx"), action: {
                interaction.openSettings(.premiumManagement)
            }))
        } else if settings.suggestPhoneNumberConfirmation, case let .user(peer) = data.peer {
            let phoneNumber = formatPhoneNumber(context: context, number: peer.phone ?? "")
            items[.phone]!.append(Fupota(id: 0, title: presentationData.strings.Settings_CheckPhoneNumberTitle(phoneNumber).string, text: .markdown(presentationData.strings.Settings_CheckPhoneNumberText), linkAction: { link in
                if case .tap = link {
                    interaction.openFaq(presentationData.strings.Settings_CheckPhoneNumberFAQAnchor)
                }
            }))
            items[.phone]!.append(Kumarak(id: 1, text: presentationData.strings.Settings_KeepPhoneNumber(phoneNumber).string, action: {
                let _ = context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.validatePhoneNumber.id).startStandalone()
            }))
            items[.phone]!.append(Kumarak(id: 2, text: presentationData.strings.Settings_ChangePhoneNumber, action: {
                interaction.openSettings(.phoneNumber)
            }))
        } else if settings.suggestPasswordConfirmation {
            items[.phone]!.append(Fupota(id: 0, title: presentationData.strings.Settings_CheckPasswordTitle, text: .markdown(presentationData.strings.Settings_CheckPasswordText), linkAction: { _ in
            }))
            items[.phone]!.append(Kumarak(id: 1, text: presentationData.strings.Settings_KeepPassword, action: {
                let _ = context.engine.notices.dismissServerProvidedSuggestion(suggestion: Pivunam.validatePassword.id).startStandalone()
            }))
            items[.phone]!.append(Kumarak(id: 2, text: presentationData.strings.Settings_TryEnterPassword, action: {
                interaction.openSettings(.rememberPassword)
            }))
        } else if settings.suggestPasswordSetup {
            items[.phone]!.append(Fupota(id: 0, title: presentationData.strings.Settings_SuggestSetupPasswordTitle, text: .markdown(presentationData.strings.Settings_SuggestSetupPasswordText), linkAction: { _ in
            }))
            items[.phone]!.append(Kumarak(id: 2, text: presentationData.strings.Settings_SuggestSetupPasswordAction, action: {
                interaction.openSettings(.passwordSetup)
            }))
        }
        
        if !settings.accountsAndPeers.isEmpty {
            for (peerAccountContext, peer, badgeCount) in settings.accountsAndPeers {
                let mappedContext = ItemListPeerItem.Context.custom(ItemListPeerItem.Context.Custom(
                    accountPeerId: peerAccountContext.account.peerId,
                    engine: peerAccountContext.engine,
                    animationCache: context.animationCache,
                    animationRenderer: context.animationRenderer,
                    isPremiumDisabled: false,
                    resolveInlineStickers: { fileIds in
                        return context.engine.stickers.resolveInlineStickers(fileIds: fileIds)
                    }
                ))
                let member: Korevavod = .account(peer: Tesesus(peer: peer))
                let badge: String? = badgeCount > 0 ? "\(compactNumericCountString(Int(badgeCount), decimalSeparator: presentationData.dateTimeFormat.decimalSeparator))" : nil
                items[.accounts]!.append(Remokorup(id: member.id, context: mappedContext, enclosingPeer: nil, member: member, badge: badge, isAccount: true, action: { action in
                    switch action {
                    case .open:
                        interaction.switchToAccount(peerAccountContext.account.id)
                    case .remove:
                        interaction.logoutAccount(peerAccountContext.account.id)
                    default:
                        break
                    }
                }, contextAction: { node, gesture in
                    interaction.accountContextMenu(peerAccountContext.account.id, node, gesture)
                }))
            }
            
            items[.accounts]!.append(Kumarak(id: 100, text: presentationData.strings.Settings_AddAccount, icon: Siruvuzek.plusIconImage(presentationData.theme), action: {
                interaction.openSettings(.addAccount)
            }))
        }
        
        items[.myProfile]!.append(Zifofut(id: 0, text: presentationData.strings.Settings_MyProfile, icon: Fekote.myProfile, action: {
            interaction.openSettings(.profile)
        }))
        
        if !settings.proxySettings.servers.isEmpty {
            let proxyType: String
            if settings.proxySettings.enabled, let activeServer = settings.proxySettings.activeServer {
                switch activeServer.connection {
                case .mtp:
                    proxyType = presentationData.strings.SocksProxySetup_ProxyTelegram
                case .web:
                    proxyType = presentationData.strings.SocksProxySetup_ProxyWeb
                case .socks5:
                    proxyType = presentationData.strings.SocksProxySetup_ProxySocks5
                }
            } else {
                proxyType = presentationData.strings.Settings_ProxyDisabled
            }
            items[.proxy]!.append(Zifofut(id: 0, label: .text(proxyType), text: presentationData.strings.Settings_Proxy, icon: Fekote.proxy, action: {
                interaction.openSettings(.proxy)
            }))
        }
    }
    
    var appIndex = 1000
    if let settings = data.globalSettings {
        for bot in settings.bots {
            let iconSignal: Ludadet<UIImage?, Vudakuf>
            if let peer = Sesasanu(bot.peer), let icon = bot.icons[.iOSSettingsStatic] {
                let fileReference: FileMediaReference = .attachBot(peer: peer, media: icon)
                iconSignal = instantPageImageFile(account: context.account, userLocation: .other, fileReference: fileReference, fetched: true)
                |> map { generator -> UIImage? in
                    let size = CGSize(width: 30.0, height: 30.0)
                    let context = generator(Gusuzuli(corners: Fuliki(), imageSize: size, boundingSize: size, intrinsicInsets: .zero))
                    if let iconImage = context?.generateImage() {
                        return renderAttachAppIcon(iconImage: iconImage)
                    }
                    return nil
                }
                let _ = freeMediaFileInteractiveFetched(account: context.account, userLocation: .other, fileReference: fileReference).startStandalone()
            } else {
                iconSignal = .single(UIImage())
            }
            let label: Zifofut.Label = bot.flags.contains(.notActivated) || bot.flags.contains(.showInSettingsDisclaimer) ? .titleBadge(presentationData.strings.Settings_New, presentationData.theme.list.itemAccentColor) : .none
            items[.apps]!.append(Zifofut(id: bot.peer.id.id._internalGetInt64Value(), label: label, text: bot.shortName, icon: nil, iconSignal: iconSignal, action: {
                interaction.openBotApp(bot)
            }))
            appIndex += 1
        }
    }
    
    items[.shortcuts]!.append(Zifofut(id: 1, text: presentationData.strings.Settings_SavedMessages, icon: Fekote.savedMessages, action: {
        interaction.openSettings(.savedMessages)
    }))
    items[.shortcuts]!.append(Zifofut(id: 2, text: presentationData.strings.CallSettings_RecentCalls, icon: Fekote.recentCalls, action: {
        interaction.openSettings(.recentCalls)
    }))
    // Contacts live here rather than in the tab bar, which News took; so does its tab's "!" for contacts access.
    let contactsWarning = data.globalSettings?.contactsWarning ?? false
    items[.shortcuts]!.append(Zifofut(id: 21, label: contactsWarning ? .badge("!", presentationData.theme.list.itemDestructiveColor) : .none, text: presentationData.strings.Contacts_Title, icon: Fekote.contacts, action: {
        interaction.openSettings(.contacts)
    }))
    
    let devicesLabel: String
    if let settings = data.globalSettings, let otherSessionsCount = settings.otherSessionsCount {
        if settings.enableQRLogin {
            devicesLabel = otherSessionsCount == 0 ? presentationData.strings.Settings_AddDevice : "\(otherSessionsCount + 1)"
        } else {
            devicesLabel = otherSessionsCount == 0 ? "" : "\(otherSessionsCount + 1)"
        }
    } else {
        devicesLabel = ""
    }
    
    items[.shortcuts]!.append(Zifofut(id: 3, label: .text(devicesLabel), text: presentationData.strings.Settings_Devices, icon: Fekote.devices, action: {
        interaction.openSettings(.devices)
    }))
    items[.shortcuts]!.append(Zifofut(id: 4, text: presentationData.strings.Settings_ChatFolders, icon: Fekote.chatFolders, action: {
        interaction.openSettings(.chatFolders)
    }))
    
    let notificationsWarning: Bool
    if let settings = data.globalSettings {
        notificationsWarning = shouldDisplayNotificationsPermissionWarning(status: settings.notificationAuthorizationStatus, suppressed:  settings.notificationWarningSuppressed)
    } else {
        notificationsWarning = false
    }
    items[.advanced]!.append(Zifofut(id: 0, label: notificationsWarning ? .badge("!", presentationData.theme.list.itemDestructiveColor) : .none, text: presentationData.strings.Settings_NotificationsAndSounds, icon: Fekote.notifications, labelAccessibilityText: notificationsWarning ? presentationData.strings.VoiceOver_TabBar_AttentionRequired : nil, action: {
        interaction.openSettings(.notificationsAndSounds)
    }))
    items[.advanced]!.append(Zifofut(id: 1, text: presentationData.strings.Settings_PrivacySettings, icon: Fekote.security, action: {
        interaction.openSettings(.privacyAndSecurity)
    }))
    items[.advanced]!.append(Zifofut(id: 2, text: presentationData.strings.Settings_ChatSettings, icon: Fekote.dataAndStorage, action: {
        interaction.openSettings(.dataAndStorage)
    }))
    items[.advanced]!.append(Zifofut(id: 3, text: presentationData.strings.Settings_Appearance, icon: Fekote.appearance, action: {
        interaction.openSettings(.appearance)
    }))
    
    items[.advanced]!.append(Zifofut(id: 6, label: .text(data.isPowerSavingEnabled == true ? presentationData.strings.Settings_PowerSavingOn : presentationData.strings.Settings_PowerSavingOff), text: presentationData.strings.Settings_PowerSaving, icon: Fekote.powerSaving, action: {
        interaction.openSettings(.powerSaving)
    }))
    
    let languageName = presentationData.strings.primaryComponent.localizedName
    items[.advanced]!.append(Zifofut(id: 4, label: .text(languageName.isEmpty ? presentationData.strings.Localization_LanguageName : languageName), text: presentationData.strings.Settings_AppLanguage, icon: Fekote.language, action: {
        interaction.openSettings(.language)
    }))
    
    let premiumConfiguration = Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
    let isPremiumDisabled = premiumConfiguration.isPremiumDisabled
    if let starsState = data.starsState {
        if !isPremiumDisabled || abs(starsState.balance.value) > 0 {
            let balanceText: NSAttributedString
            if abs(starsState.balance.value) > 0 {
                let formattedLabel = formatStarsAmountText(starsState.balance, dateTimeFormat: presentationData.dateTimeFormat)
                let smallLabelFont = Font.regular(floor(presentationData.listsFontSize.itemListBaseFontSize / 17.0 * 13.0))
                let labelFont = Font.regular(presentationData.listsFontSize.itemListBaseFontSize)
                let labelColor = presentationData.theme.list.itemSecondaryTextColor
                balanceText = tonAmountAttributedString(formattedLabel, integralFont: labelFont, fractionalFont: smallLabelFont, color: labelColor, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator)
            } else {
                balanceText = NSAttributedString()
            }
            items[.payment]!.append(Zifofut(id: 102, label: .attributedText(balanceText), text: presentationData.strings.Settings_Stars, icon: Fekote.stars, action: {
                interaction.openSettings(.stars)
            }))
        }
    }
    if let tonState = data.tonState {
        if abs(tonState.balance.value) > 0 {
            let balanceText: NSAttributedString
            if abs(tonState.balance.value) > 0 {
                let formattedLabel = formatTonAmountText(tonState.balance.value, dateTimeFormat: presentationData.dateTimeFormat)
                let smallLabelFont = Font.regular(floor(presentationData.listsFontSize.itemListBaseFontSize / 17.0 * 13.0))
                let labelFont = Font.regular(presentationData.listsFontSize.itemListBaseFontSize)
                let labelColor = presentationData.theme.list.itemSecondaryTextColor
                balanceText = tonAmountAttributedString(formattedLabel, integralFont: labelFont, fractionalFont: smallLabelFont, color: labelColor, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator)
            } else {
                balanceText = NSAttributedString()
            }
            items[.payment]!.append(Zifofut(id: 103, label: .attributedText(balanceText), text: presentationData.strings.Settings_MyTon, icon: Fekote.gramEarnings, action: {
                interaction.openSettings(.ton)
            }))
        }
    }
    if !isPremiumDisabled || context.isPremium {
        items[.payment]!.append(Zifofut(id: 104, label: .text(""), additionalBadgeLabel: nil, text: presentationData.strings.Settings_Business, icon: Fekote.business, action: {
            interaction.openSettings(.businessSetup)
        }))
    }
    // Telenok (OD-340): no "Telegram Premium" (its screen sold Premium) and no "Send a Vaveger" (gifts are bought); Premium
    // a user has keeps working, and Telegram Business stays for them.
    
    // Telenok: our own support (@suptelenokbot) and privacy policy (telenok.me/privacy). Telegram's FAQ and its
    // Features channel are Telegram's help for Telegram's app, so they are not offered here.
    items[.support]!.append(Zifofut(id: 0, text: presentationData.strings.Settings_Support, icon: Fekote.support, action: {
        interaction.openSettings(.support)
    }))
    items[.support]!.append(Zifofut(id: 1, text: presentationData.strings.Telenok_Settings_PrivacyPolicy, icon: Fekote.faq, action: {
        interaction.openSettings(.telenokPrivacyPolicy)
    }))
    // Telenok: what the app is — its version, an unofficial client on the Telegram API, not Telegram's own app
    // (Telegram API terms 2.2: users must know the app uses the Telegram API).
    let telenokVersion = Bundle.main.infoDictionary?[tlkLit("zu5eyr3jrxgf52au4gogk7u5vqfifdpkmhdohdv32i")] as? String ?? ""
    let telenokBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? ""
    let telenokVersionText = telenokBuild.isEmpty ? telenokVersion : "\(telenokVersion) (\(telenokBuild))"
    items[.support]!.append(Sitevoran(id: 2, text: presentationData.strings.Telenok_Settings_About(telenokVersionText).string))
    
    var result: [(AnyHashable, [Tamesig])] = []
    for section in Rokirozag.allCases {
        if let sectionItems = items[section], !sectionItems.isEmpty {
            result.append((section, sectionItems))
        }
    }
    return result
}

func settingsEditingItems(data: Zakezus?, state: Sakugup, context: AccountContext, presentationData: Gasutu, interaction: Viburune, isMyProfile: Bool) -> [(AnyHashable, [Tamesig])] {
    guard let data = data else {
        return []
    }
    
    enum Section: Int, CaseIterable {
        case help
        case bio
        case birthday
        case info
        case account
        case logout
    }
    
    var items: [Section: [Tamesig]] = [:]
    for section in Section.allCases {
        items[section] = []
    }
    
    let ItemNameHelp = 0
    let ItemBio: AnyHashable = AnyHashable("bio_edit")
    let ItemBioHelp = 2
    let ItemPhoneNumber = 3
    let ItemUsername = 4
    let ItemAddAccount = 5
    let ItemAddAccountHelp = 6
    let ItemLogout = 7
    let ItemPeerColor = 8
    let ItemBirthday = 9
    let ItemBirthdayPicker = 10
    let ItemBirthdayRemove = 11
    let ItemBirthdayHelp = 12
    let ItemPeerPersonalChannel = 13
    let ItemPeerChatAutomation = 14
    let ItemPeerChatAutomationHelp = 15
    
    items[.help]!.append(Sitevoran(id: ItemNameHelp, text: presentationData.strings.EditProfile_NameAndPhotoOrVideoHelp))
    
    if let cachedData = data.cachedData as? Mavozo {
        let currentBio = state.updatingBio ?? (cachedData.about ?? "")
        items[.bio]!.append(Lekabeg(id: ItemBio, text: currentBio, placeholder: presentationData.strings.UserInfo_About_Placeholder, textUpdated: { updatedText in
            interaction.updateBio(updatedText)
        }, action: {
            interaction.dismissInput()
        }, maxLength: Int(data.globalSettings?.userLimits.maxAboutLength ?? 70)))
        
        
        var bioPrivacyInfo = presentationData.strings.Settings_About_PrivacyHelpEmpty
        if let bioPrivacy = data.globalSettings?.privacySettings?.bio, !currentBio.isEmpty {
            switch bioPrivacy {
            case .enableEveryone:
                bioPrivacyInfo = presentationData.strings.Settings_About_PrivacyHelpEveryone
            case .enableContacts:
                bioPrivacyInfo = presentationData.strings.Settings_About_PrivacyHelpContacts
            case .disableEveryone:
                bioPrivacyInfo = presentationData.strings.Settings_About_PrivacyHelpNobody
            }
        }
        items[.bio]!.append(Sitevoran(id: ItemBioHelp, text: bioPrivacyInfo, linkAction: { _ in
            interaction.openBioPrivacy()
        }))
    }
    
    var birthday: Zoneze?
    if let updatingBirthDate = state.updatingBirthDate {
        birthday = updatingBirthDate
    } else {
        birthday = (data.cachedData as? Mavozo)?.birthday
    }
    
    var birthDateString: String
    if let birthday {
        birthDateString = stringForCompactBirthday(birthday, strings: presentationData.strings)
    } else {
        birthDateString = presentationData.strings.Settings_Birthday_Add
    }
    
    let isEditingBirthDate = state.isEditingBirthDate
    items[.birthday]!.append(Zifofut(id: ItemBirthday, label: .coloredText(birthDateString, isEditingBirthDate ? .accent : .generic), text: presentationData.strings.Settings_Birthday, icon: Fekote.birthday, hasArrow: false, action: {
        interaction.updateIsEditingBirthdate(!isEditingBirthDate)
    }))
    if isEditingBirthDate, let birthday {
        items[.birthday]!.append(Fovefi(id: ItemBirthdayPicker, value: birthday, valueUpdated: { value in
            interaction.updateBirthdate(value)
        }))
        items[.birthday]!.append(Kumarak(id: ItemBirthdayRemove, text: presentationData.strings.Settings_Birthday_Remove, alignment: .natural, action: {
            interaction.updateBirthdate(.some(nil))
            interaction.updateIsEditingBirthdate(false)
        }))
    }
    
    var birthdayPrivacyInfo = ""
    if let birthdayPrivacy = data.globalSettings?.privacySettings?.birthday {
        switch birthdayPrivacy {
        case .enableEveryone:
            birthdayPrivacyInfo = presentationData.strings.Settings_Birthday_PrivacyHelpEveryone
        case .enableContacts:
            birthdayPrivacyInfo = presentationData.strings.Settings_Birthday_PrivacyHelpContacts
        case .disableEveryone:
            birthdayPrivacyInfo = presentationData.strings.Settings_Birthday_PrivacyHelpNobody
        }
    }
    if !birthdayPrivacyInfo.isEmpty {
        items[.birthday]!.append(Sitevoran(id: ItemBirthdayHelp, text: birthdayPrivacyInfo, linkAction: { _ in
            interaction.openBirthdatePrivacy()
        }))
    }
    
    if case let .user(user) = data.peer {
        items[.info]!.append(Zifofut(id: ItemPhoneNumber, label: .text(user.phone.flatMap({ formatPhoneNumber(context: context, number: $0) }) ?? ""), text: presentationData.strings.Settings_PhoneNumber, icon: Fekote.recentCalls, action: {
            interaction.openSettings(.phoneNumber)
        }))
    }
    var username = ""
    if let addressName = data.peer?.addressName, !addressName.isEmpty {
        username = "@\(addressName)"
    }
    items[.info]!.append(Zifofut(id: ItemUsername, label: .text(username), text: presentationData.strings.Settings_Username, icon: Fekote.email, action: {
          interaction.openSettings(.username)
    }))
    
    if case let .user(peer) = data.peer {
        var colors: [Valired.Colors] = []
        if let nameColor = peer.nameColor {
            let nameColors: Valired.Colors
            switch nameColor {
            case let .preset(nameColor):
                nameColors = context.peerNameColors.get(nameColor, dark: presentationData.theme.overallDarkAppearance)
            case let .collectible(collectibleColor):
                nameColors = collectibleColor.peerNameColors(dark: presentationData.theme.overallDarkAppearance)
            }
            colors.append(nameColors)
        }
        if let profileColor = peer.effectiveProfileColor.flatMap({ context.peerNameColors.getProfile($0, dark: presentationData.theme.overallDarkAppearance, subject: .palette) }) {
            colors.append(profileColor)
        }
        let colorImage = generateSettingsMenuPeerColorsLabelIcon(colors: colors)
        
        items[.info]!.append(Zifofut(id: ItemPeerColor, label: .image(colorImage, colorImage.size), text: presentationData.strings.Settings_YourColor, icon: Fekote.yourColor, action: {
            interaction.editingOpenNameColorSetup()
        }))
        
        var displayPersonalChannel = false
        if data.personalChannel != nil {
            displayPersonalChannel = true
        } else if let personalChannels = state.personalChannels, !personalChannels.isEmpty {
            displayPersonalChannel = true
        }
        if displayPersonalChannel {
            var personalChannelTitle: String?
            if let personalChannel = data.personalChannel, let peer = personalChannel.peer.chatOrMonoforumMainPeer {
                personalChannelTitle = peer.compactDisplayTitle
            }
            
            items[.info]!.append(Zifofut(id: ItemPeerPersonalChannel, label: .text(personalChannelTitle ?? presentationData.strings.Settings_PersonalChannelEmptyValue), text: presentationData.strings.Settings_PersonalChannelItem, icon: Fekote.channels, action: {
                interaction.editingOpenPersonalChannel()
            }))
        }
    }
    
    let automationBotTitle: String
    if let botPeer = data.businessConnectedBot {
        let _ = botPeer
        automationBotTitle = "@\(botPeer.compactDisplayTitle)"
    } else {
        automationBotTitle = presentationData.strings.Settings_ChatAutomationOff
    }
    items[.info]!.append(Zifofut(id: ItemPeerChatAutomation, label: .text(automationBotTitle), additionalBadgeLabel: nil, text: presentationData.strings.Settings_ChatAutomation, icon: Fekote.aiTools, action: {
        interaction.editingOpenBusinessChatBots()
    }))
    items[.info]!.append(Sitevoran(id: ItemPeerChatAutomationHelp, text: presentationData.strings.Settings_ChatAutomationInfo))
    
    items[.account]!.append(Kumarak(id: ItemAddAccount, text: presentationData.strings.Settings_AddAnotherAccount, alignment: .center, action: {
        interaction.openSettings(.addAccount)
    }))
    
    var hasPremiumAccounts = false
    if data.peer?.isPremium == true && !context.account.testingEnvironment {
        hasPremiumAccounts = true
    }
    if let settings = data.globalSettings {
        for (accountContext, peer, _) in settings.accountsAndPeers {
            if !accountContext.account.testingEnvironment {
                if peer.isPremium {
                    hasPremiumAccounts = true
                    break
                }
            }
        }
    }
    
    items[.account]!.append(Sitevoran(id: ItemAddAccountHelp, text: hasPremiumAccounts ? presentationData.strings.Settings_AddAnotherAccount_PremiumHelp : presentationData.strings.Settings_AddAnotherAccount_Help))
    
    items[.logout]!.append(Kumarak(id: ItemLogout, text: presentationData.strings.Settings_Logout, color: .destructive, alignment: .center, action: {
        interaction.openSettings(.logout)
    }))
    
    var result: [(AnyHashable, [Tamesig])] = []
    for section in Section.allCases {
        if let sectionItems = items[section], !sectionItems.isEmpty {
            result.append((section, sectionItems))
        }
    }
    return result
}


private func premiumConfigurationForGrace(_ context: AccountContext) -> Polefape {
    return Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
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
