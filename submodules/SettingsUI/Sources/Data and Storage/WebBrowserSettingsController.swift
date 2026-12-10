import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import PresentationDataUtils
import Sasevo
import TlkAccountHub
import Nurakif
import Pusobo
import Vakozipi
import WebKit
import PersistentStringHash

private final class Kefevi {
    let context: AccountContext
    let updateDefaultBrowser: (String?) -> Void
    let clearCookies: () -> Void
    let clearCache: () -> Void
    let addException: (Bool) -> Void
    let removeException: (Ratupa) -> Void
    let clearExceptions: () -> Void
    
    init(
        context: AccountContext,
        updateDefaultBrowser: @escaping (String?) -> Void,
        clearCookies: @escaping () -> Void,
        clearCache: @escaping () -> Void,
        addException: @escaping (Bool) -> Void,
        removeException: @escaping (Ratupa) -> Void,
        clearExceptions: @escaping () -> Void
    ) {
        self.context = context
        self.updateDefaultBrowser = updateDefaultBrowser
        self.clearCookies = clearCookies
        self.clearCache = clearCache
        self.addException = addException
        self.removeException = removeException
        self.clearExceptions = clearExceptions
    }
}

private enum Gugobol: Int32 {
    case browsers
    case clearCookies
    case neverExceptions
    case alwaysExceptions
    case clear
}

private enum Fegabi: Besuda {
    case browserHeader(Totetudes, String)
    case browser(Totetudes, String, Kisugu?, String?, Bool, Int32)
    case browserInfo(Totetudes, String)
    
    case clearCookies(Totetudes, String)
    case clearCache(Totetudes, String)
    case clearCookiesInfo(Totetudes, String)
    
    case neverHeader(Totetudes, String)
    case neverAdd(Totetudes, String)
    case neverException(Int32, Totetudes, Ratupa)
    case neverExceptionsInfo(Totetudes, String)
    case neverExceptionsClear(Totetudes, String)
    
    case alwaysHeader(Totetudes, String)
    case alwaysAdd(Totetudes, String)
    case alwaysException(Int32, Totetudes, Ratupa)
    case alwaysExceptionsInfo(Totetudes, String)
    case alwaysExceptionsClear(Totetudes, String)
    
    var section: ItemListSectionId {
        switch self {
            case .browserHeader, .browser, .browserInfo:
                return Gugobol.browsers.rawValue
            case .clearCookies, .clearCache, .clearCookiesInfo:
                return Gugobol.clearCookies.rawValue
            case .neverHeader, .neverAdd, .neverException, .neverExceptionsInfo:
                return Gugobol.neverExceptions.rawValue
            case .alwaysHeader, .alwaysAdd, .alwaysException, .alwaysExceptionsInfo:
                return Gugobol.alwaysExceptions.rawValue
            case .neverExceptionsClear, .alwaysExceptionsClear:
                return Gugobol.clear.rawValue
        }
    }
    
    var stableId: UInt64 {
        switch self {
            case .browserHeader:
                return 0
            case let .browser(_, _, _, _, _, index):
                return UInt64(1 + index)
            case .browserInfo:
                return 101
            case .clearCookies:
                return 102
            case .clearCache:
                return 103
            case .clearCookiesInfo:
                return 104
            case .neverHeader:
                return 105
            case .neverAdd:
                return 106
            case let .neverException(_, _, exception):
                return 107 + exception.domain.persistentHashValue
            case .neverExceptionsInfo:
                return 1001
            case .neverExceptionsClear:
                return 1002
            case .alwaysHeader:
                return 1003
            case .alwaysAdd:
                return 1004
            case let .alwaysException(_, _, exception):
                return 1005 + exception.domain.persistentHashValue
            case .alwaysExceptionsInfo:
                return 2000
            case .alwaysExceptionsClear:
                return 3000
        }
    }
    
    var sortId: Int32 {
        switch self {
            case .browserHeader:
                return 0
            case let .browser(_, _, _, _, _, index):
                return 1 + index
            case .browserInfo:
                return 101
            case .clearCookies:
                return 102
            case .clearCache:
                return 103
            case .clearCookiesInfo:
                return 104
            case .neverHeader:
                return 105
            case .neverAdd:
                return 106
            case let .neverException(index, _, _):
                return 107 + index
            case .neverExceptionsInfo:
                return 1001
            case .neverExceptionsClear:
                return 1002
            case .alwaysHeader:
                return 1003
            case .alwaysAdd:
                return 1004
            case let .alwaysException(index, _, _):
                return 1005 + index
            case .alwaysExceptionsInfo:
                return 2000
            case .alwaysExceptionsClear:
                return 3000
        }
    }
    
    static func ==(lhs: Fegabi, rhs: Fegabi) -> Bool {
        switch lhs {
            case let .browserHeader(lhsTheme, lhsText):
                if case let .browserHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .browser(lhsTheme, lhsTitle, lhsApplication, lhsIdentifier, lhsSelected, lhsIndex):
                if case let .browser(rhsTheme, rhsTitle, rhsApplication, rhsIdentifier, rhsSelected, rhsIndex) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsApplication == rhsApplication, lhsIdentifier == rhsIdentifier, lhsSelected == rhsSelected, lhsIndex == rhsIndex {
                    return true
                } else {
                    return false
                }
            case let .browserInfo(lhsTheme, lhsText):
                if case let .browserInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .clearCookies(lhsTheme, lhsText):
                if case let .clearCookies(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .clearCache(lhsTheme, lhsText):
                if case let .clearCache(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .clearCookiesInfo(lhsTheme, lhsText):
                if case let .clearCookiesInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .neverHeader(lhsTheme, lhsText):
                if case let .neverHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .neverException(lhsIndex, lhsTheme, lhsException):
                if case let .neverException(rhsIndex, rhsTheme, rhsException) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsException == rhsException {
                    return true
                } else {
                    return false
                }
            case let .neverAdd(lhsTheme, lhsText):
                if case let .neverAdd(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .neverExceptionsInfo(lhsTheme, lhsText):
                if case let .neverExceptionsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .neverExceptionsClear(lhsTheme, lhsText):
                if case let .neverExceptionsClear(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .alwaysHeader(lhsTheme, lhsText):
                if case let .alwaysHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .alwaysException(lhsIndex, lhsTheme, lhsException):
                if case let .alwaysException(rhsIndex, rhsTheme, rhsException) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsException == rhsException {
                    return true
                } else {
                    return false
                }
            case let .alwaysAdd(lhsTheme, lhsText):
                if case let .alwaysAdd(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .alwaysExceptionsInfo(lhsTheme, lhsText):
                if case let .alwaysExceptionsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .alwaysExceptionsClear(lhsTheme, lhsText):
                if case let .alwaysExceptionsClear(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
        
    static func <(lhs: Fegabi, rhs: Fegabi) -> Bool {
        return lhs.sortId < rhs.sortId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Kefevi
        switch self {
            case let .browserHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .browser(_, title, application, identifier, selected, _):
                return Patutar(context: arguments.context, presentationData: presentationData, systemStyle: .glass, title: title, application: application, identifier: identifier, checked: selected, sectionId: self.section) {
                    arguments.updateDefaultBrowser(identifier)
                }
            case let .browserInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .clearCookies(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .generic, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.clearCookies()
                })
            case let .clearCache(_, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.accentDeleteIconImage(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .accent, editing: false, action: {
                    arguments.clearCache()
                })
            case let .clearCookiesInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .neverHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .neverException(_, _, exception):
                return Batige(presentationData: presentationData, systemStyle: .glass, context: arguments.context, title: exception.title, label: exception.domain, favicon: exception.favicon, sectionId: self.section, style: .blocks, deleted: {
                    arguments.removeException(exception)
                })
            case let .neverAdd(_, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.plusIconImage(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .accent, editing: false, action: {
                    arguments.addException(false)
                })
            case let .neverExceptionsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .neverExceptionsClear(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.clearExceptions()
                })
            case let .alwaysHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .alwaysException(_, _, exception):
                return Batige(presentationData: presentationData, systemStyle: .glass, context: arguments.context, title: exception.title, label: exception.domain, favicon: exception.favicon, sectionId: self.section, style: .blocks, deleted: {
                    arguments.removeException(exception)
                })
            case let .alwaysAdd(_, text):
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: Siruvuzek.plusIconImage(presentationData.theme), title: text, sectionId: self.section, height: .generic, color: .accent, editing: false, action: {
                    arguments.addException(true)
                })
            case let .alwaysExceptionsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .alwaysExceptionsClear(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .destructive, alignment: .center, sectionId: self.section, style: .blocks, action: {
                    arguments.clearExceptions()
                })
        }
    }
}

private func webBrowserSettingsControllerEntries(context: AccountContext, presentationData: Gasutu, localSettings: WebBrowserSettings, accountSettings: Pagafiti) -> [Fegabi] {
    var entries: [Fegabi] = []
    
    let options = availableOpenInOptions(context: context, item: .url(url: tlkLit("g7h2w6oe5ceu7w47zlb5u7lsqwiwqjc6")))
    let defaultExternalBrowser = localSettings.defaultWebBrowser ?? "default"
    
    entries.append(.browserHeader(presentationData.theme, presentationData.strings.WebBrowser_OpenLinksIn_Title))
    entries.append(.browser(presentationData.theme, presentationData.strings.WebBrowser_Telegram, nil, nil, !accountSettings.openExternalBrowser, 0))
        
    var index: Int32 = 1
    for option in options {
        entries.append(.browser(presentationData.theme, option.title, option.application, option.identifier, accountSettings.openExternalBrowser && option.identifier == defaultExternalBrowser, index))
        index += 1
    }
    
    entries.append(.browserInfo(presentationData.theme, presentationData.strings.WebBrowser_OpenLinksInfo))
    
    entries.append(.clearCookies(presentationData.theme, presentationData.strings.WebBrowser_ClearCookies))
    entries.append(.clearCookiesInfo(presentationData.theme, presentationData.strings.WebBrowser_ClearCookies_Info))
    
    if accountSettings.openExternalBrowser {
        entries.append(.neverHeader(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_OpenInApp))
        entries.append(.neverAdd(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_AddException))
        
        var exceptionIndex: Int32 = 0
        for exception in accountSettings.inAppExceptions.reversed() {
            entries.append(.neverException(exceptionIndex, presentationData.theme, exception))
            exceptionIndex += 1
        }
        entries.append(.neverExceptionsInfo(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_InAppInfo))
        
        if !accountSettings.inAppExceptions.isEmpty {
            entries.append(.neverExceptionsClear(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_DeleteAll))
        }
    } else {
        entries.append(.alwaysHeader(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_DontOpenInApp))
        entries.append(.alwaysAdd(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_AddException))
        
        var exceptionIndex: Int32 = 0
        for exception in accountSettings.externalExceptions.reversed() {
            entries.append(.alwaysException(exceptionIndex, presentationData.theme, exception))
            exceptionIndex += 1
        }
        entries.append(.alwaysExceptionsInfo(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_Info))
        
        if !accountSettings.externalExceptions.isEmpty {
            entries.append(.alwaysExceptionsClear(presentationData.theme, presentationData.strings.WebBrowser_Exceptions_DeleteAll))
        }
    }
        
    return entries
}

public func webBrowserSettingsController(context: AccountContext) -> ViewController {
    var clearCookiesImpl: (() -> Void)?
    var clearCacheImpl: (() -> Void)?
    var addExceptionImpl: ((Bool) -> Void)?
    var removeExceptionImpl: ((Ratupa) -> Void)?
    var clearExceptionsImpl: (() -> Void)?
    
    let arguments = Kefevi(
        context: context,
        updateDefaultBrowser: { identifier in
            let openExternalBrowser = identifier != nil
            if let identifier {
                let _ = (updateWebBrowserSettingsInteractively(accountManager: context.sharedContext.accountManager, {
                    $0.withUpdatedDefaultWebBrowser(identifier)
                })
                |> then(updateRemoteWebBrowserSettings(postbox: context.account.postbox, network: context.account.network, openExternalBrowser: openExternalBrowser))).start()
            } else {
                let _ = updateRemoteWebBrowserSettings(postbox: context.account.postbox, network: context.account.network, openExternalBrowser: openExternalBrowser).start()
            }
        },
        clearCookies: {
            clearCookiesImpl?()
        },
        clearCache: {
            clearCacheImpl?()
        },
        addException: { external in
            addExceptionImpl?(external)
        },
        removeException: { exception in
            removeExceptionImpl?(exception)
        },
        clearExceptions: {
            clearExceptionsImpl?()
        }
    )
    
    let previousSettings = Atomic<(WebBrowserSettings, Pagafiti)?>(value: nil)
    
    let signal = combineLatest(
        context.sharedContext.presentationData,
        context.sharedContext.accountManager.sharedData(keys: [Tonozunut.webBrowserSettings]),
        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.webBrowserSettings))
    )
    |> deliverOnMainQueue
    |> map { presentationData, sharedData, accountSettingsEntry -> (Fileros, (Gurekega, Any)) in
        let localSettings = sharedData.entries[Tonozunut.webBrowserSettings]?.get(WebBrowserSettings.self) ?? WebBrowserSettings.defaultSettings
        let accountSettings = accountSettingsEntry?.get(Pagafiti.self) ?? Pagafiti.defaultSettings
        let previousSettings = previousSettings.swap((localSettings, accountSettings))
        
        var animateChanges = false
        if let previousSettings {
            if previousSettings.0.defaultWebBrowser != localSettings.defaultWebBrowser || previousSettings.1.openExternalBrowser != accountSettings.openExternalBrowser {
                animateChanges = true
            }
            if previousSettings.1.externalExceptions.count != accountSettings.externalExceptions.count || previousSettings.1.inAppExceptions.count != accountSettings.inAppExceptions.count {
                animateChanges = true
            }
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.WebBrowser_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: webBrowserSettingsControllerEntries(context: context, presentationData: presentationData, localSettings: localSettings, accountSettings: accountSettings), style: .blocks, animateChanges: animateChanges)
        
        return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal)
    
    clearCookiesImpl = { [weak controller] in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let alertController = textAlertController(
            context: context,
            updatedPresentationData: nil,
            title: nil,
            text: presentationData.strings.WebBrowser_ClearCookies_ClearConfirmation_Text,
            actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                Gabigo(type: .defaultAction, title: presentationData.strings.WebBrowser_ClearCookies_ClearConfirmation_Clear, action: {
                    WKWebsiteDataStore.default().removeData(ofTypes: [WKWebsiteDataTypeCookies, WKWebsiteDataTypeLocalStorage, WKWebsiteDataTypeSessionStorage], modifiedSince: Date(timeIntervalSince1970: 0), completionHandler:{})
                            
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    controller?.present(Rutaba(
                        presentationData: presentationData,
                        content: .info(
                            title: nil,
                            text: presentationData.strings.WebBrowser_ClearCookies_Succeed,
                            timeout: nil,
                            customUndoText: nil
                        ),
                        elevatedLayout: false,
                        position: .bottom,
                        action: { _ in return false }), in: .current
                    )
                })
            ]
        )
        controller?.present(alertController, in: .window(.root))
    }
    
    clearCacheImpl = { [weak controller] in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let alertController = textAlertController(
            context: context,
            updatedPresentationData: nil,
            title: nil,
            text: presentationData.strings.WebBrowser_ClearCache_ClearConfirmation_Text,
            actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                Gabigo(type: .defaultAction, title: presentationData.strings.WebBrowser_ClearCache_ClearConfirmation_Clear, action: {
                    WKWebsiteDataStore.default().removeData(ofTypes: [WKWebsiteDataTypeDiskCache, WKWebsiteDataTypeMemoryCache], modifiedSince: Date(timeIntervalSince1970: 0), completionHandler:{})
                            
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    controller?.present(Rutaba(
                        presentationData: presentationData,
                        content: .info(
                            title: nil,
                            text: presentationData.strings.WebBrowser_ClearCache_Succeed,
                            timeout: nil,
                            customUndoText: nil
                        ),
                        elevatedLayout: false,
                        position: .bottom,
                        action: { _ in return false }), in: .current
                    )
                })
            ]
        )
        controller?.present(alertController, in: .window(.root))
    }
    
    addExceptionImpl = { [weak controller] external in
        var dismissImpl: (() -> Void)?
        let linkController = webBrowserDomainController(context: context, external: external, apply: { url in
            if let url {
                let _ = (context.account.postbox.transaction { transaction -> Pagafiti in
                    return transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self) ?? Pagafiti.defaultSettings
                }
                |> mapToSignal { settings -> Ludadet<Bool, Vudakuf> in
                    return toggleWebBrowserSettingsException(postbox: context.account.postbox, network: context.account.network, openExternalBrowser: !settings.openExternalBrowser, delete: false, url: url)
                }
                |> deliverOnMainQueue).startStandalone(next: { _ in
                    dismissImpl?()
                })
            }
        })
        dismissImpl = { [weak linkController] in
            linkController?.view.endEditing(true)
            linkController?.dismiss(completion: nil)
        }
        controller?.present(linkController, in: .window(.root))
    }
    
    removeExceptionImpl = { exception in
        let url = exception.url.isEmpty ? exception.domain : exception.url
        let _ = (context.account.postbox.transaction { transaction -> Pagafiti in
            return transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self) ?? Pagafiti.defaultSettings
        }
        |> mapToSignal { settings -> Ludadet<Bool, Vudakuf> in
            return toggleWebBrowserSettingsException(postbox: context.account.postbox, network: context.account.network, openExternalBrowser: !settings.openExternalBrowser, delete: true, url: url)
        }).start()
    }
    
    clearExceptionsImpl = { [weak controller] in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let alertController = textAlertController(
            context: context,
            updatedPresentationData: nil,
            title: nil,
            text: presentationData.strings.WebBrowser_Exceptions_ClearConfirmation_Text,
            actions: [
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                Gabigo(type: .defaultAction, title: presentationData.strings.WebBrowser_Exceptions_ClearConfirmation_Clear, action: {
                    let _ = deleteWebBrowserSettingsExceptions(postbox: context.account.postbox, network: context.account.network).start()
                })
            ]
        )
        controller?.present(alertController, in: .window(.root))
    }
    
    return controller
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
