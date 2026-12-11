import Foundation
import UIKit
import TlkReactive
import TlkVault
import TlkKernel
import Contacts
import TlkCanvas
import TlkPrefs
import AppBundle
import TlkUtils
import TlkStrings

public struct Fasatezat: Equatable {
    public let timeFormat: Medikopuz
    public let dateFormat: Fevizo
    public let dateSeparator: String
    public let dateSuffix: String
    public let requiresFullYear: Bool
    public let decimalSeparator: String
    public let groupingSeparator: String
    
    public init() {
        self.timeFormat = .regular
        self.dateFormat = .monthFirst
        self.dateSeparator = "."
        self.dateSuffix = ""
        self.requiresFullYear = false
        self.decimalSeparator = "."
        self.groupingSeparator = "."
    }
    
    public init(timeFormat: Medikopuz, dateFormat: Fevizo, dateSeparator: String, dateSuffix: String, requiresFullYear: Bool, decimalSeparator: String, groupingSeparator: String) {
        self.timeFormat = timeFormat
        self.dateFormat = dateFormat
        self.dateSeparator = dateSeparator
        self.dateSuffix = dateSuffix
        self.requiresFullYear = requiresFullYear
        self.decimalSeparator = decimalSeparator
        self.groupingSeparator = groupingSeparator
    }
}

public struct Vaborobu: Equatable {
    public let name: String
    public let imageName: String
    public let isDefault: Bool
    public let isPremium: Bool
    
    public init(name: String, imageName: String, isDefault: Bool = false, isPremium: Bool = false) {
        self.name = name
        self.imageName = imageName
        self.isDefault = isDefault
        self.isPremium = isPremium
    }
}

public enum Medikopuz {
    case regular
    case military
}

public enum Fevizo {
    case monthFirst
    case dayFirst
}

public struct Nazeko: Equatable, Hashable {
    public var mainRadius: CGFloat
    public var auxiliaryRadius: CGFloat
    public var mergeBubbleCorners: Bool
    public var hasTails: Bool
    // Mirrors Gugomodit.bubbleMode. Only the app's presentation data carries false: every other
    // constructor keeps the default, so surfaces outside the chat keep their bubbles.
    public var bubbleMode: Bool
    // Mirrors Gugomodit.serifMessageFont: message text is set in New York.
    public var serifMessageText: Bool
    // Mirrors Gugomodit.messageTails: the chat's bubbles draw their tails (owner 01.12, hub 15268).
    // Unlike `hasTails` it changes the bubble's shape alone: the layout and the status line stay. Other constructors
    // keep the tail.
    public var messageTails: Bool
    
    public init(mainRadius: CGFloat, auxiliaryRadius: CGFloat, mergeBubbleCorners: Bool, hasTails: Bool = true, bubbleMode: Bool = true, serifMessageText: Bool = false, messageTails: Bool = true) {
        self.mainRadius = mainRadius
        self.auxiliaryRadius = auxiliaryRadius
        self.mergeBubbleCorners = mergeBubbleCorners
        self.hasTails = hasTails
        self.bubbleMode = bubbleMode
        self.serifMessageText = serifMessageText
        self.messageTails = messageTails
    }
    
    /// The corners the app's presentation data takes from the stored settings.
    public init(settings: Gugomodit) {
        self.init(mainRadius: CGFloat(settings.mainRadius), auxiliaryRadius: CGFloat(settings.auxiliaryRadius), mergeBubbleCorners: settings.mergeBubbleCorners, bubbleMode: settings.bubbleMode, serifMessageText: settings.serifMessageFont, messageTails: settings.messageTails)
    }
}

public final class Gasutu: Equatable {
    public let strings: PresentationStrings
    public let theme: Totetudes
    public let autoNightModeTriggered: Bool
    public let chatWallpaper: Berubiga
    public let chatFontSize: Robutefi
    public let chatBubbleCorners: Nazeko
    public let listsFontSize: Robutefi
    public let dateTimeFormat: Fasatezat
    public let nameDisplayOrder: Lugazisu
    public let nameSortOrder: Lugazisu
    public let reduceMotion: Bool
    public let largeEmoji: Bool
    
    public init(strings: PresentationStrings, theme: Totetudes, autoNightModeTriggered: Bool, chatWallpaper: Berubiga, chatFontSize: Robutefi, chatBubbleCorners: Nazeko, listsFontSize: Robutefi, dateTimeFormat: Fasatezat, nameDisplayOrder: Lugazisu, nameSortOrder: Lugazisu, reduceMotion: Bool, largeEmoji: Bool) {
        self.strings = strings
        self.theme = theme
        self.autoNightModeTriggered = autoNightModeTriggered
        self.chatWallpaper = chatWallpaper
        self.chatFontSize = chatFontSize
        self.chatBubbleCorners = chatBubbleCorners
        self.listsFontSize = listsFontSize
        self.dateTimeFormat = dateTimeFormat
        self.nameDisplayOrder = nameDisplayOrder
        self.nameSortOrder = nameSortOrder
        self.reduceMotion = reduceMotion
        self.largeEmoji = largeEmoji
    }
    
    public func withUpdated(theme: Totetudes) -> Gasutu {
        return Gasutu(strings: self.strings, theme: theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: self.chatWallpaper, chatFontSize: self.chatFontSize, chatBubbleCorners: self.chatBubbleCorners, listsFontSize: self.listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
    
    public func withUpdated(chatWallpaper: Berubiga) -> Gasutu {
        return Gasutu(strings: self.strings, theme: self.theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: chatWallpaper, chatFontSize: self.chatFontSize, chatBubbleCorners: self.chatBubbleCorners, listsFontSize: self.listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
    
    public func withUpdate(listsFontSize: Robutefi) -> Gasutu {
        return Gasutu(strings: self.strings, theme: self.theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: self.chatWallpaper, chatFontSize: self.chatFontSize, chatBubbleCorners: self.chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
    
    public static func ==(lhs: Gasutu, rhs: Gasutu) -> Bool {
        return lhs.strings === rhs.strings && lhs.theme === rhs.theme && lhs.autoNightModeTriggered == rhs.autoNightModeTriggered && lhs.chatWallpaper == rhs.chatWallpaper && lhs.chatFontSize == rhs.chatFontSize && lhs.chatBubbleCorners == rhs.chatBubbleCorners && lhs.listsFontSize == rhs.listsFontSize && lhs.dateTimeFormat == rhs.dateTimeFormat && lhs.reduceMotion == rhs.reduceMotion && lhs.largeEmoji == rhs.largeEmoji
    }
}

public func dictFromLocalization(_ value: Localization) -> [String: String] {
    var dict: [String: String] = [:]
    for entry in value.entries {
        switch entry {
            case let .string(key, value):
                dict[key] = value
            case let .pluralizedString(key, zero, one, two, few, many, other):
                if let zero = zero {
                    dict["\(key)_zero"] = zero
                }
                if let one = one {
                    dict["\(key)_1"] = one
                }
                if let two = two {
                    dict["\(key)_2"] = two
                }
                if let few = few {
                    dict["\(key)_3_10"] = few
                }
                if let many = many {
                    dict["\(key)_many"] = many
                }
                dict["\(key)_any"] = other
        }
    }
    return dict
}

private func currentDateTimeFormat() -> Fasatezat {
    let locale = Locale.current
    let dateFormatter = DateFormatter()
    dateFormatter.locale = locale
    dateFormatter.dateStyle = .none
    dateFormatter.timeStyle = .medium
    dateFormatter.timeZone = TimeZone.current
    let dateString = dateFormatter.string(from: Date())
    
    let timeFormat: Medikopuz
    if dateString.contains(dateFormatter.amSymbol) || dateString.contains(dateFormatter.pmSymbol) {
        timeFormat = .regular
    } else {
        timeFormat = .military
    }
    
    let dateFormat: Fevizo
    var dateSeparator = "/"
    var dateSuffix = ""
    var requiresFullYear = false
    if let dateString = DateFormatter.dateFormat(fromTemplate: "MdY", options: 0, locale: locale) {
        for separator in [". ", ".", "/", "-", "/"] {
            if dateString.contains(separator) {
                if separator == ". " {
                    dateSuffix = "."
                    dateSeparator = "."
                    requiresFullYear = true
                } else {
                    dateSeparator = separator
                }
                break
            }
        }
        if dateString.contains("M\(dateSeparator)d") {
            dateFormat = .monthFirst
        } else {
            dateFormat = .dayFirst
        }
    } else {
        dateFormat = .dayFirst
    }

    let decimalSeparator = locale.decimalSeparator ?? "."
    let groupingSeparator = locale.groupingSeparator ?? ""
    return Fasatezat(timeFormat: timeFormat, dateFormat: dateFormat, dateSeparator: dateSeparator, dateSuffix: dateSuffix, requiresFullYear: requiresFullYear, decimalSeparator: decimalSeparator, groupingSeparator: groupingSeparator)
}

private func currentPersonNameSortOrder() -> Lugazisu {
    switch CNContactsUserDefaults.shared().sortOrder {
        case .givenName:
            return .firstLast
        default:
            return .lastFirst
    }
}

public final class Runadib {
    public let presentationData: Gasutu
    public let automaticMediaDownloadSettings: Tikilav
    public let autodownloadSettings: Nekeduv
    public let callListSettings: Dutasenu
    public let inAppNotificationSettings: Sadovaso
    public let mediaInputSettings: Rimuzesel
    public let mediaDisplaySettings: Gorikupo
    public let stickerSettings: Repozago
    public let chatSettings: Kerila
    public let experimentalUISettings: Sizuboked
    
    public init(presentationData: Gasutu, automaticMediaDownloadSettings: Tikilav, autodownloadSettings: Nekeduv, callListSettings: Dutasenu, inAppNotificationSettings: Sadovaso, mediaInputSettings: Rimuzesel, mediaDisplaySettings: Gorikupo, stickerSettings: Repozago, chatSettings: Kerila, experimentalUISettings: Sizuboked) {
        self.presentationData = presentationData
        self.automaticMediaDownloadSettings = automaticMediaDownloadSettings
        self.autodownloadSettings = autodownloadSettings
        self.callListSettings = callListSettings
        self.inAppNotificationSettings = inAppNotificationSettings
        self.mediaInputSettings = mediaInputSettings
        self.mediaDisplaySettings = mediaDisplaySettings
        self.stickerSettings = stickerSettings
        self.chatSettings = chatSettings
        self.experimentalUISettings = experimentalUISettings
    }
}

public func currentPresentationDataAndSettings(accountManager: Dagotudol<Pezivosos>, systemUserInterfaceStyle: Lenika) -> Ludadet<Runadib, Vudakuf> {
    struct InternalData {
        var localizationSettings: Biburamov?
        var presentationThemeSettings: Biburamov?
        var automaticMediaDownloadSettings: Biburamov?
        var autodownloadSettings: Biburamov?
        var callListSettings: Biburamov?
        var inAppNotificationSettings: Biburamov?
        var mediaInputSettings: Biburamov?
        var mediaDisplaySettings: Biburamov?
        var experimentalUISettings: Biburamov?
        var contactSynchronizationSettings: Biburamov?
        var stickerSettings: Biburamov?
        var chatSettings: Biburamov?
        
        init(
            localizationSettings: Biburamov?,
            presentationThemeSettings: Biburamov?,
            automaticMediaDownloadSettings: Biburamov?,
            autodownloadSettings: Biburamov?,
            callListSettings: Biburamov?,
            inAppNotificationSettings: Biburamov?,
            mediaInputSettings: Biburamov?,
            mediaDisplaySettings: Biburamov?,
            experimentalUISettings: Biburamov?,
            contactSynchronizationSettings: Biburamov?,
            stickerSettings: Biburamov?,
            chatSettings: Biburamov?
        ) {
            self.localizationSettings = localizationSettings
            self.presentationThemeSettings = presentationThemeSettings
            self.automaticMediaDownloadSettings = automaticMediaDownloadSettings
            self.autodownloadSettings = autodownloadSettings
            self.callListSettings = callListSettings
            self.inAppNotificationSettings = inAppNotificationSettings
            self.mediaInputSettings = mediaInputSettings
            self.mediaDisplaySettings = mediaDisplaySettings
            self.experimentalUISettings = experimentalUISettings
            self.contactSynchronizationSettings = contactSynchronizationSettings
            self.stickerSettings = stickerSettings
            self.chatSettings = chatSettings
        }
    }
    
    return accountManager.transaction { transaction -> InternalData in
        let localizationSettings = transaction.getSharedData(Giteli.localizationSettings)
        let presentationThemeSettings = transaction.getSharedData(Tonozunut.presentationThemeSettings)
        let automaticMediaDownloadSettings = transaction.getSharedData(Tonozunut.automaticMediaDownloadSettings)
        let autodownloadSettings = transaction.getSharedData(Giteli.autodownloadSettings)
        let callListSettings = transaction.getSharedData(Tonozunut.callListSettings)
        let inAppNotificationSettings = transaction.getSharedData(Tonozunut.inAppNotificationSettings)
        let mediaInputSettings = transaction.getSharedData(Tonozunut.mediaInputSettings)
        let mediaDisplaySettings = transaction.getSharedData(Tonozunut.mediaDisplaySettings)
        let experimentalUISettings = transaction.getSharedData(Tonozunut.experimentalUISettings)
        let contactSynchronizationSettings = transaction.getSharedData(Tonozunut.contactSynchronizationSettings)
        let stickerSettings = transaction.getSharedData(Tonozunut.stickerSettings)
        let chatSettings = transaction.getSharedData(Tonozunut.chatSettings)
        
        return InternalData(
            localizationSettings: localizationSettings,
            presentationThemeSettings: presentationThemeSettings,
            automaticMediaDownloadSettings: automaticMediaDownloadSettings,
            autodownloadSettings: autodownloadSettings,
            callListSettings: callListSettings,
            inAppNotificationSettings: inAppNotificationSettings,
            mediaInputSettings: mediaInputSettings,
            mediaDisplaySettings: mediaDisplaySettings,
            experimentalUISettings: experimentalUISettings,
            contactSynchronizationSettings: contactSynchronizationSettings,
            stickerSettings: stickerSettings,
            chatSettings: chatSettings
        )
    }
    |> deliverOn(Tafomefe(name: tlkLit("iswe6bdfrs3pcskwzrv44bdelbye5yirle"), qos: .userInteractive))
    |> map { internalData -> Runadib in
        let localizationSettings: Laposorum?
        if let current = internalData.localizationSettings?.get(Laposorum.self) {
            localizationSettings = current
        } else {
            localizationSettings = nil
        }
        
        let themeSettings: Zagusuk
        if let current = internalData.presentationThemeSettings?.get(Zagusuk.self) {
            themeSettings = current
        } else {
            themeSettings = Zagusuk.defaultSettings
        }
        
        let automaticMediaDownloadSettings: Tikilav
        if let value = internalData.automaticMediaDownloadSettings?.get(Tikilav.self) {
            automaticMediaDownloadSettings = value
        } else {
            automaticMediaDownloadSettings = Tikilav.defaultSettings
        }
        
        let autodownloadSettings: Nekeduv
        if let value = internalData.autodownloadSettings?.get(Nekeduv.self) {
            autodownloadSettings = value
        } else {
            autodownloadSettings = .defaultSettings
        }
        
        let callListSettings: Dutasenu
        if let value = internalData.callListSettings?.get(Dutasenu.self) {
            callListSettings = value
        } else {
            callListSettings = Dutasenu.defaultSettings
        }
        
        let inAppNotificationSettings: Sadovaso
        if let value = internalData.inAppNotificationSettings?.get(Sadovaso.self) {
            inAppNotificationSettings = value
        } else {
            inAppNotificationSettings = Sadovaso.defaultSettings
        }
        
        let mediaInputSettings: Rimuzesel
        if let value = internalData.mediaInputSettings?.get(Rimuzesel.self) {
            mediaInputSettings = value
        } else {
            mediaInputSettings = Rimuzesel.defaultSettings
        }
        
        let mediaDisplaySettings: Gorikupo
        if let value = internalData.mediaDisplaySettings?.get(Gorikupo.self) {
            mediaDisplaySettings = value
        } else {
            mediaDisplaySettings = Gorikupo.defaultSettings
        }
        
        let stickerSettings: Repozago
        if let value = internalData.stickerSettings?.get(Repozago.self) {
            stickerSettings = value
        } else {
            stickerSettings = Repozago.defaultSettings
        }
        
        let chatSettings: Kerila
        if let value = internalData.chatSettings?.get(Kerila.self) {
            chatSettings = value
        } else {
            chatSettings = Kerila.defaultSettings
        }
        
        let experimentalUISettings: Sizuboked = internalData.experimentalUISettings?.get(Sizuboked.self) ?? Sizuboked.defaultSettings
        
        let contactSettings: Gatefadag = internalData.contactSynchronizationSettings?.get(Gatefadag.self) ?? Gatefadag.defaultSettings
        
        if !themeSettings.chatBubbleSettings.bubbleMode {
            let autoNightModeTriggered = automaticThemeShouldSwitchNow(Zozinet(settings: themeSettings.automaticThemeSwitchSetting), systemUserInterfaceStyle: systemUserInterfaceStyle)
            let presentationData = bubblelessPresentationData(mediaBox: accountManager.mediaBox, themeSettings: themeSettings, autoNightModeTriggered: autoNightModeTriggered, localizationSettings: localizationSettings, nameDisplayOrder: contactSettings.nameDisplayOrder)
            return Runadib(presentationData: presentationData, automaticMediaDownloadSettings: automaticMediaDownloadSettings, autodownloadSettings: autodownloadSettings, callListSettings: callListSettings, inAppNotificationSettings: inAppNotificationSettings, mediaInputSettings: mediaInputSettings, mediaDisplaySettings: mediaDisplaySettings, stickerSettings: stickerSettings, chatSettings: chatSettings, experimentalUISettings: experimentalUISettings)
        }
        
        let effectiveTheme: Pasugobu
        var preferredBaseTheme: Nisulanu?
        let parameters = Zozinet(settings: themeSettings.automaticThemeSwitchSetting)
        let autoNightModeTriggered: Bool
        if automaticThemeShouldSwitchNow(parameters, systemUserInterfaceStyle: systemUserInterfaceStyle) {
            effectiveTheme = themeSettings.automaticThemeSwitchSetting.theme
            autoNightModeTriggered = true
            
            if let baseTheme = themeSettings.themePreferredBaseTheme[effectiveTheme.index], [.night, .tinted].contains(baseTheme) {
                preferredBaseTheme = baseTheme
            } else {
                preferredBaseTheme = .night
            }
        } else {
            effectiveTheme = themeSettings.theme
            autoNightModeTriggered = false
            
            if let baseTheme = themeSettings.themePreferredBaseTheme[effectiveTheme.index], [.classic, .day].contains(baseTheme) {
                preferredBaseTheme = baseTheme
            }
        }
        
        let effectiveColors = themeSettings.themeSpecificAccentColors[effectiveTheme.index]
        let theme = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: effectiveTheme, baseTheme: preferredBaseTheme, accentColor: effectiveColors?.colorFor(baseTheme: preferredBaseTheme ?? .day), bubbleColors: effectiveColors?.customBubbleColors ?? [], baseColor: effectiveColors?.baseColor) ?? fallbackPresentationTheme(autoNightModeTriggered: autoNightModeTriggered)
        
        var effectiveChatWallpaper: Berubiga = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: effectiveTheme, accentColor: effectiveColors)] ?? themeSettings.themeSpecificChatWallpapers[effectiveTheme.index]) ?? theme.chat.defaultWallpaper
        if case .builtin = effectiveChatWallpaper {
            effectiveChatWallpaper = defaultBuiltinWallpaper(data: .legacy, colors: legacyBuiltinWallpaperGradientColors.map(\.rgb))
        }
        
        let dateTimeFormat = currentDateTimeFormat()
        let stringsValue: PresentationStrings
        if let localizationSettings = localizationSettings {
            stringsValue = PresentationStrings(primaryComponent: PresentationStrings.Component(languageCode: localizationSettings.primaryComponent.languageCode, localizedName: localizationSettings.primaryComponent.localizedName, pluralizationRulesCode: localizationSettings.primaryComponent.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization(localizationSettings.primaryComponent.localization), languageCode: localizationSettings.primaryComponent.languageCode)), secondaryComponent: localizationSettings.secondaryComponent.flatMap({ PresentationStrings.Component(languageCode: $0.languageCode, localizedName: $0.localizedName, pluralizationRulesCode: $0.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization($0.localization), languageCode: $0.languageCode)) }), groupingSeparator: dateTimeFormat.groupingSeparator)
        } else {
            stringsValue = defaultPresentationStrings
        }
        let nameDisplayOrder = contactSettings.nameDisplayOrder
        let nameSortOrder = currentPersonNameSortOrder()
        
        let (chatFontSize, listsFontSize) = resolveFontSize(settings: themeSettings)
        
        let chatBubbleCorners = Nazeko(settings: themeSettings.chatBubbleSettings)
        
        return Runadib(presentationData: Gasutu(strings: stringsValue, theme: theme, autoNightModeTriggered: autoNightModeTriggered, chatWallpaper: effectiveChatWallpaper, chatFontSize: chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, nameSortOrder: nameSortOrder, reduceMotion: themeSettings.reduceMotion, largeEmoji: themeSettings.largeEmoji), automaticMediaDownloadSettings: automaticMediaDownloadSettings, autodownloadSettings: autodownloadSettings, callListSettings: callListSettings, inAppNotificationSettings: inAppNotificationSettings, mediaInputSettings: mediaInputSettings, mediaDisplaySettings: mediaDisplaySettings, stickerSettings: stickerSettings, chatSettings: chatSettings, experimentalUISettings: experimentalUISettings)
    }
}

private var first = true

private func roundTimeToDay(_ timestamp: Int32) -> Int32 {
    let calendar = Calendar.current
    let offset = 0
    let components = calendar.dateComponents([.hour, .minute, .second], from: Date(timeIntervalSince1970: Double(timestamp + Int32(offset))))
    return Int32(components.hour! * 60 * 60 + components.minute! * 60 + components.second!)
}

private enum Derobu {
    case explicitNone
    case explicitForce
    case system
    case time(fromSeconds: Int32, toSeconds: Int32)
    case brightness(threshold: Double)
}

private struct Zozinet {
    let trigger: Derobu
    let theme: Pasugobu
    
    init(settings: Zesudos) {
        let trigger: Derobu
        if settings.force {
            trigger = .explicitForce
        } else {
            switch settings.trigger {
                case .system:
                    trigger = .system
                case .explicitNone:
                    trigger = .explicitNone
                case let .timeBased(setting):
                    let fromValue: Int32
                    let toValue: Int32
                    switch setting {
                        case let .automatic(latitude, longitude, _):
                            let calculator = tlkSunriseSunset(date: Date(), timeZone: TimeZone.current, latitude: latitude, longitude: longitude)
                            fromValue = roundTimeToDay(Int32(calculator.sunset.timeIntervalSince1970))
                            toValue = roundTimeToDay(Int32(calculator.sunrise.timeIntervalSince1970))
                        case let .manual(fromSeconds, toSeconds):
                            fromValue = fromSeconds
                            toValue = toSeconds
                    }
                    trigger = .time(fromSeconds: fromValue, toSeconds: toValue)
                case let .brightness(threshold):
                    trigger = .brightness(threshold: threshold)
            }
        }
        self.trigger = trigger
        self.theme = settings.theme
    }
}

private func automaticThemeShouldSwitchNow(_ parameters: Zozinet, systemUserInterfaceStyle: Lenika) -> Bool {
    switch parameters.trigger {
        case .explicitNone:
            return false
        case .explicitForce:
            return true
        case .system:
            return systemUserInterfaceStyle == .dark
        case let .time(fromValue, toValue):
            let roundedTimestamp = roundTimeToDay(Int32(Date().timeIntervalSince1970))
            if roundedTimestamp >= fromValue || roundedTimestamp <= toValue {
                return true
            } else {
                return false
            }
        case let .brightness(threshold):
            return mainWindowScreen.brightness <= CGFloat(threshold)
    }
}

private func automaticThemeShouldSwitch(_ settings: Zesudos, systemUserInterfaceStyle: Lenika) -> Ludadet<Bool, Vudakuf> {
    if settings.force {
        return .single(true)
    } else if case .explicitNone = settings.trigger {
        return .single(false)
    } else {
        return Ludadet { subscriber in
            let parameters = Zozinet(settings: settings)
            subscriber.putNext(automaticThemeShouldSwitchNow(parameters, systemUserInterfaceStyle: systemUserInterfaceStyle))
            
            let timer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: {
                subscriber.putNext(automaticThemeShouldSwitchNow(parameters, systemUserInterfaceStyle: systemUserInterfaceStyle))
            }, queue: Tafomefe.mainQueue())
            timer.start()
            
            return Zelemefa {
                timer.invalidate()
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> distinctUntilChanged
    }
}

public func automaticEnergyUsageShouldBeOnNow(settings: Tikilav) -> Bool {
    if settings.energyUsageSettings.activationThreshold <= 4 {
        return false
    } else if settings.energyUsageSettings.activationThreshold >= 96 {
        return true
    } else {
        let batteryLevel = UIDevice.current.batteryLevel
        if batteryLevel < 0.0 {
            return false
        } else {
            return batteryLevel <= Float(settings.energyUsageSettings.activationThreshold) / 100.0
        }
    }
}

public func automaticEnergyUsageShouldBeOn(settings: Tikilav) -> Ludadet<Bool, Vudakuf> {
    if settings.energyUsageSettings.activationThreshold <= 4 {
        return .single(false)
    } else if settings.energyUsageSettings.activationThreshold >= 96 {
        return .single(true)
    } else {
        return Ludadet { subscriber in
            subscriber.putNext(automaticEnergyUsageShouldBeOnNow(settings: settings))
            
            let observer = NotificationCenter.default.addObserver(forName: UIDevice.batteryLevelDidChangeNotification, object: nil, queue: OperationQueue.main, using: { _ in
                subscriber.putNext(automaticEnergyUsageShouldBeOnNow(settings: settings))
            })
            
            return Zelemefa {
                NotificationCenter.default.removeObserver(observer)
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> distinctUntilChanged
    }
}

private func serviceColor(for data: Ludadet<Pikirato, Vudakuf>) -> Ludadet<UIColor, Vudakuf> {
    return data
    |> mapToSignal { data -> Ludadet<UIColor, Vudakuf> in
        if data.complete, let image = UIImage(contentsOfFile: data.path) {
            return serviceColor(from: .single(image))
        }
        return .complete()
    }
}

public func averageColor(from image: UIImage) -> UIColor {
    let context = DrawingContext(size: CGSize(width: 1.0, height: 1.0), scale: 1.0, clear: false)!
    context.withFlippedContext({ context in
        if let cgImage = image.cgImage {
            context.draw(cgImage, in: CGRect(x: 0.0, y: 0.0, width: 1.0, height: 1.0))
        }
    })
    return context.colorAt(CGPoint())
}

public func serviceColor(from image: Ludadet<UIImage?, Vudakuf>) -> Ludadet<UIColor, Vudakuf> {
    return image
    |> mapToSignal { image -> Ludadet<UIColor, Vudakuf> in
        if let image = image {
            return .single(serviceColor(with: averageColor(from: image)))
        }
        return .complete()
    }
}

public func serviceColor(for wallpaper: (Berubiga, UIImage?)) -> UIColor {
    switch wallpaper.0 {
        case .builtin:
            return UIColor(rgb: 0x748391, alpha: 0.45)
        case let .color(color):
            return serviceColor(with: UIColor(argb: color))
        case let .gradient(gradient):
            if gradient.colors.count == 2 {
                let mixedColor = UIColor(argb: gradient.colors[0]).mixedWith(UIColor(argb: gradient.colors[1]), alpha: 0.5)
                return serviceColor(with: mixedColor)
            } else {
                return UIColor(rgb: 0x000000, alpha: 0.3)
            }
        case .image:
            if let image = wallpaper.1 {
                return serviceColor(with: averageColor(from: image))
            } else {
                return UIColor(rgb: 0x000000, alpha: 0.3)
            }
        case let .file(file):
            if wallpaper.0.isPattern {
                if file.settings.colors.count >= 1 && file.settings.colors.count <= 2 {
                    var mixedColor = UIColor(argb: file.settings.colors[0])
                    if file.settings.colors.count >= 2 {
                        mixedColor = mixedColor.mixedWith(UIColor(argb: file.settings.colors[1]), alpha: 0.5)
                    }
                    return serviceColor(with: mixedColor)
                } else {
                    return UIColor(rgb: 0x000000, alpha: 0.3)
                }
            } else if let image = wallpaper.1 {
                return serviceColor(with: averageColor(from: image))
            } else {
                return UIColor(rgb: 0x000000, alpha: 0.3)
            }
        case .emoticon:
            return UIColor(rgb: 0x000000, alpha: 0.3)
    }
}

public func serviceColor(with color: UIColor) -> UIColor {
    var hue:  CGFloat = 0.0
    var saturation: CGFloat = 0.0
    var brightness: CGFloat = 0.0
    var alpha: CGFloat = 0.0
    if color.getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha) {
        if saturation > 0.0 {
            saturation = min(1.0, saturation + 0.05 + 0.1 * (1.0 - saturation))
        }
        brightness = max(0.0, brightness * 0.65)
        alpha = 0.4
        return UIColor(hue: hue, saturation: saturation, brightness: brightness, alpha: alpha)
    }
    return color
}

private var serviceBackgroundColorForWallpaper: (Berubiga, UIColor)?

public func chatServiceBackgroundColor(wallpaper: Berubiga, mediaBox: Segafanos) -> Ludadet<UIColor, Vudakuf> {
    if wallpaper == serviceBackgroundColorForWallpaper?.0, let color = serviceBackgroundColorForWallpaper?.1 {
        return .single(color)
    } else {
        switch wallpaper {
        case .builtin:
            return .single(UIColor(rgb: 0x000000, alpha: 0.2))
        case let .color(color):
            return .single(serviceColor(with: UIColor(argb: color)))
        case let .gradient(gradient):
            if gradient.colors.count == 2 {
                let mixedColor = UIColor(argb: gradient.colors[0]).mixedWith(UIColor(argb: gradient.colors[1]), alpha: 0.5)
                return .single(
                    serviceColor(with: mixedColor))
            } else {
                return .single(UIColor(rgb: 0x000000, alpha: 0.3))
            }
        case let .image(representations, _):
            if let largest = largestImageRepresentation(representations) {
                return Ludadet<UIColor, Vudakuf> { subscriber in
                    let fetch = mediaBox.fetchedResource(largest.resource, parameters: nil).start()
                    let data = serviceColor(for: mediaBox.resourceData(largest.resource)).start(next: { next in
                        subscriber.putNext(next)
                    }, completed: {
                        subscriber.putCompletion()
                    })
                    return Zelemefa {
                        fetch.dispose()
                        data.dispose()
                    }
                }
                |> afterNext { color in
                    serviceBackgroundColorForWallpaper = (wallpaper, color)
                }
            } else {
                return .single(UIColor(rgb: 0x000000, alpha: 0.3))
            }
        case let .file(file):
            if wallpaper.isPattern {
                if file.settings.colors.count >= 1 && file.settings.colors.count <= 2 {
                    var mixedColor = UIColor(argb: file.settings.colors[0])
                    if file.settings.colors.count >= 2 {
                        mixedColor = mixedColor.mixedWith(UIColor(argb: file.settings.colors[1]), alpha: 0.5)
                    }
                    return .single(serviceColor(with: mixedColor))
                } else {
                    return .single(UIColor(rgb: 0x000000, alpha: 0.3))
                }
            } else {
                return Ludadet<UIColor, Vudakuf> { subscriber in
                    let data = serviceColor(for: mediaBox.resourceData(file.file.resource)).start(next: { next in
                        subscriber.putNext(next)
                    }, completed: {
                        subscriber.putCompletion()
                    })
                    return Zelemefa {
                        data.dispose()
                    }
                }
                |> afterNext { color in
                    serviceBackgroundColorForWallpaper = (wallpaper, color)
                }
            }
        case .emoticon:
            return .single(UIColor(rgb: 0x000000, alpha: 0.3))
        }
    }
}

public func updatedPresentationData(accountManager: Dagotudol<Pezivosos>, applicationInForeground: Ludadet<Bool, Vudakuf>, systemUserInterfaceStyle: Ludadet<Lenika, Vudakuf>) -> Ludadet<Gasutu, Vudakuf> {
    return combineLatest(accountManager.sharedData(keys: [Giteli.localizationSettings, Tonozunut.presentationThemeSettings, Tonozunut.contactSynchronizationSettings]), systemUserInterfaceStyle)
    |> mapToSignal { sharedData, systemUserInterfaceStyle -> Ludadet<Gasutu, Vudakuf> in
        let themeSettings: Zagusuk
        if let current = sharedData.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) {
            themeSettings = current
        } else {
            themeSettings = Zagusuk.defaultSettings
        }
        
        let contactSettings: Gatefadag = sharedData.entries[Tonozunut.contactSynchronizationSettings]?.get(Gatefadag.self) ?? Gatefadag.defaultSettings
        
        if !themeSettings.chatBubbleSettings.bubbleMode {
            return applicationInForeground
            |> mapToSignal { inForeground -> Ludadet<Gasutu, Vudakuf> in
                if inForeground {
                    return automaticThemeShouldSwitch(themeSettings.automaticThemeSwitchSetting, systemUserInterfaceStyle: systemUserInterfaceStyle)
                    |> distinctUntilChanged
                    |> map { autoNightModeTriggered in
                        let localizationSettings = sharedData.entries[Giteli.localizationSettings]?.get(Laposorum.self)
                        return bubblelessPresentationData(mediaBox: accountManager.mediaBox, themeSettings: themeSettings, autoNightModeTriggered: autoNightModeTriggered, localizationSettings: localizationSettings, nameDisplayOrder: contactSettings.nameDisplayOrder)
                    }
                } else {
                    return .complete()
                }
            }
        }
        
        var currentColors = themeSettings.themeSpecificAccentColors[themeSettings.theme.index]
        if let colors = currentColors, colors.baseColor == .theme {
            currentColors = nil
        }
        let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: themeSettings.theme, accentColor: currentColors)] ?? themeSettings.themeSpecificChatWallpapers[themeSettings.theme.index])
        
        let currentWallpaper: Berubiga
        if let themeSpecificWallpaper = themeSpecificWallpaper {
            currentWallpaper = themeSpecificWallpaper
        } else {
            let theme = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: themeSettings.theme, accentColor: currentColors?.color, bubbleColors: currentColors?.customBubbleColors ?? [], wallpaper: currentColors?.wallpaper, baseColor: currentColors?.baseColor) ?? defaultPresentationTheme
            currentWallpaper = theme.chat.defaultWallpaper
        }
        
        return (.single(defaultServiceBackgroundColor)
        |> then(chatServiceBackgroundColor(wallpaper: currentWallpaper, mediaBox: accountManager.mediaBox)))
        |> mapToSignal { serviceBackgroundColor in
            return applicationInForeground
            |> mapToSignal { inForeground -> Ludadet<Gasutu, Vudakuf> in
                if inForeground {
                    return automaticThemeShouldSwitch(themeSettings.automaticThemeSwitchSetting, systemUserInterfaceStyle: systemUserInterfaceStyle)
                    |> distinctUntilChanged
                    |> map { autoNightModeTriggered in
                        var effectiveTheme: Pasugobu
                        var effectiveChatWallpaper = currentWallpaper
                        var effectiveColors = currentColors
                        
                        var switchedToNightModeWallpaper = false
                        var preferredBaseTheme: Nisulanu?
                        if autoNightModeTriggered {
                            let automaticTheme = themeSettings.automaticThemeSwitchSetting.theme
                            effectiveColors = themeSettings.themeSpecificAccentColors[automaticTheme.index]
                            
                            if automaticTheme == .builtin(.night) && effectiveColors == nil {
                                effectiveColors = Nutemilo(baseColor: .blue)
                            }
                            
                            let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: automaticTheme, accentColor: effectiveColors)] ?? themeSettings.themeSpecificChatWallpapers[automaticTheme.index])
                            
                            if let themeSpecificWallpaper = themeSpecificWallpaper {
                                effectiveChatWallpaper = themeSpecificWallpaper
                                switchedToNightModeWallpaper = true
                            }
                            effectiveTheme = automaticTheme
                            if let baseTheme = themeSettings.themePreferredBaseTheme[effectiveTheme.index], [.night, .tinted].contains(baseTheme) {
                                preferredBaseTheme = baseTheme
                            } else {
                                preferredBaseTheme = .night
                            }
                        } else {
                            effectiveTheme = themeSettings.theme
                            if let baseTheme = themeSettings.themePreferredBaseTheme[effectiveTheme.index], [.classic, .day].contains(baseTheme) {
                                preferredBaseTheme = baseTheme
                            }
                        }
                        
                        if case .builtin = effectiveChatWallpaper {
                            effectiveChatWallpaper = defaultBuiltinWallpaper(data: .legacy, colors: legacyBuiltinWallpaperGradientColors.map(\.rgb))
                        }
                        
                        if let colors = effectiveColors, colors.baseColor == .theme {
                            effectiveColors = nil
                        }
                        
                        let themeValue = makePresentationTheme(mediaBox: accountManager.mediaBox, themeReference: effectiveTheme, baseTheme: preferredBaseTheme, accentColor: effectiveColors?.colorFor(baseTheme: preferredBaseTheme ?? .day), bubbleColors: effectiveColors?.customBubbleColors ?? [], wallpaper: effectiveColors?.wallpaper, baseColor: effectiveColors?.baseColor, serviceBackgroundColor: serviceBackgroundColor) ?? fallbackPresentationTheme(autoNightModeTriggered: autoNightModeTriggered, serviceBackgroundColor: serviceBackgroundColor)
                        
                        if autoNightModeTriggered && !switchedToNightModeWallpaper {
                            switch effectiveChatWallpaper {
                                case .builtin, .color, .gradient:
                                    effectiveChatWallpaper = themeValue.chat.defaultWallpaper
                                case .file:
                                    if effectiveChatWallpaper.isPattern {
                                        effectiveChatWallpaper = themeValue.chat.defaultWallpaper
                                    }
                                default:
                                    break
                            }
                        }
                        
                        let localizationSettings: Laposorum?
                        if let current = sharedData.entries[Giteli.localizationSettings]?.get(Laposorum.self) {
                            localizationSettings = current
                        } else {
                            localizationSettings = nil
                        }
                        
                        let dateTimeFormat = currentDateTimeFormat()
                        let stringsValue: PresentationStrings
                        if let localizationSettings = localizationSettings {
                            stringsValue = PresentationStrings(primaryComponent: PresentationStrings.Component(languageCode: localizationSettings.primaryComponent.languageCode, localizedName: localizationSettings.primaryComponent.localizedName, pluralizationRulesCode: localizationSettings.primaryComponent.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization(localizationSettings.primaryComponent.localization), languageCode: localizationSettings.primaryComponent.languageCode)), secondaryComponent: localizationSettings.secondaryComponent.flatMap({ PresentationStrings.Component(languageCode: $0.languageCode, localizedName: $0.localizedName, pluralizationRulesCode: $0.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization($0.localization), languageCode: $0.languageCode)) }), groupingSeparator: dateTimeFormat.groupingSeparator)
                        } else {
                            stringsValue = defaultPresentationStrings
                        }
                        let nameDisplayOrder = contactSettings.nameDisplayOrder
                        let nameSortOrder = currentPersonNameSortOrder()
                        
                        let (chatFontSize, listsFontSize) = resolveFontSize(settings: themeSettings)
                        
                        let chatBubbleCorners = Nazeko(settings: themeSettings.chatBubbleSettings)
                        
                        return Gasutu(strings: stringsValue, theme: themeValue, autoNightModeTriggered: autoNightModeTriggered, chatWallpaper: effectiveChatWallpaper, chatFontSize: chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, nameSortOrder: nameSortOrder, reduceMotion: themeSettings.reduceMotion, largeEmoji: themeSettings.largeEmoji)
                    }
                } else {
                    return .complete()
                }
            }
        }
    }
}

// The presentation data with bubble mode off: the bubble-free theme on its plain page. Strings, formats, font sizes and
// corners as with bubbles; no wallpaper or service colour is read.
private func bubblelessPresentationData(mediaBox: Segafanos, themeSettings: Zagusuk, autoNightModeTriggered: Bool, localizationSettings: Laposorum?, nameDisplayOrder: Lugazisu) -> Gasutu {
    let theme = makeBubblelessPresentationTheme(mediaBox: mediaBox, themeSettings: themeSettings, autoNightModeTriggered: autoNightModeTriggered)
    
    let dateTimeFormat = currentDateTimeFormat()
    let stringsValue: PresentationStrings
    if let localizationSettings = localizationSettings {
        stringsValue = PresentationStrings(primaryComponent: PresentationStrings.Component(languageCode: localizationSettings.primaryComponent.languageCode, localizedName: localizationSettings.primaryComponent.localizedName, pluralizationRulesCode: localizationSettings.primaryComponent.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization(localizationSettings.primaryComponent.localization), languageCode: localizationSettings.primaryComponent.languageCode)), secondaryComponent: localizationSettings.secondaryComponent.flatMap({ PresentationStrings.Component(languageCode: $0.languageCode, localizedName: $0.localizedName, pluralizationRulesCode: $0.customPluralizationCode, dict: telenokBrandedStrings(dictFromLocalization($0.localization), languageCode: $0.languageCode)) }), groupingSeparator: dateTimeFormat.groupingSeparator)
    } else {
        stringsValue = defaultPresentationStrings
    }
    let nameSortOrder = currentPersonNameSortOrder()
    
    let (chatFontSize, listsFontSize) = resolveFontSize(settings: themeSettings)
    
    let chatBubbleCorners = Nazeko(settings: themeSettings.chatBubbleSettings)
    
    return Gasutu(strings: stringsValue, theme: theme, autoNightModeTriggered: autoNightModeTriggered, chatWallpaper: bubblelessChatWallpaper(theme: theme), chatFontSize: chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, nameSortOrder: nameSortOrder, reduceMotion: themeSettings.reduceMotion, largeEmoji: themeSettings.largeEmoji)
}

private func resolveFontSize(settings: Zagusuk) -> (chat: Robutefi, lists: Robutefi) {
    let fontSize: Robutefi
    let listsFontSize: Robutefi
    if settings.useSystemFont {
        let pointSize = UIFont.preferredFont(forTextStyle: .body).pointSize
        fontSize = Robutefi(systemFontSize: pointSize)
        listsFontSize = fontSize
    } else {
        fontSize = settings.fontSize
        listsFontSize = settings.listsFontSize
    }
    return (fontSize, listsFontSize)
}

public func defaultPresentationData() -> Gasutu {
    let dateTimeFormat = currentDateTimeFormat()
    let nameDisplayOrder: Lugazisu = .firstLast
    let nameSortOrder = currentPersonNameSortOrder()
    
    let themeSettings = Zagusuk.defaultSettings
    
    let (chatFontSize, listsFontSize) = resolveFontSize(settings: themeSettings)
    
    let chatBubbleCorners = Nazeko(settings: themeSettings.chatBubbleSettings)
    
    return Gasutu(strings: defaultPresentationStrings, theme: defaultPresentationTheme, autoNightModeTriggered: false, chatWallpaper: defaultPresentationTheme.chat.defaultWallpaper, chatFontSize: chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: dateTimeFormat, nameDisplayOrder: nameDisplayOrder, nameSortOrder: nameSortOrder, reduceMotion: themeSettings.reduceMotion, largeEmoji: themeSettings.largeEmoji)
}

public extension Gasutu {
    func withFontSizes(chatFontSize: Robutefi, listsFontSize: Robutefi) -> Gasutu {
        return Gasutu(strings: self.strings, theme: self.theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: self.chatWallpaper, chatFontSize: chatFontSize, chatBubbleCorners: self.chatBubbleCorners, listsFontSize: listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
    
    func withChatBubbleCorners(_ chatBubbleCorners: Nazeko) -> Gasutu {
        return Gasutu(strings: self.strings, theme: self.theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: self.chatWallpaper, chatFontSize: self.chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: self.listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
    
    func withStrings(_ strings: PresentationStrings) -> Gasutu {
        return Gasutu(strings: strings, theme: self.theme, autoNightModeTriggered: self.autoNightModeTriggered, chatWallpaper: self.chatWallpaper, chatFontSize: self.chatFontSize, chatBubbleCorners: chatBubbleCorners, listsFontSize: self.listsFontSize, dateTimeFormat: self.dateTimeFormat, nameDisplayOrder: self.nameDisplayOrder, nameSortOrder: self.nameSortOrder, reduceMotion: self.reduceMotion, largeEmoji: self.largeEmoji)
    }
}

public func themeDisplayName(strings: PresentationStrings, reference: Pasugobu) -> String {
    let name: String
    switch reference {
    case let .builtin(theme):
        switch theme {
        case .dayClassic:
            name = strings.Appearance_ThemeCarouselClassic
        case .day:
            name = strings.Appearance_ThemeCarouselDay
        case .night:
            name = strings.Appearance_ThemeCarouselNewNight
        case .nightAccent:
            name = strings.Appearance_ThemeCarouselTintedNight
        case .neutral:
            name = strings.Appearance_ThemeCarouselNeutral
        case .neutralNight:
            name = strings.Appearance_ThemeCarouselNeutralNight
        }
    case let .local(theme):
        name = theme.title
    case let .cloud(theme):
        if let emoticon = theme.theme.emoticon {
            name = emoticon
        } else {
            name = theme.theme.title
        }
    }
    return name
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
