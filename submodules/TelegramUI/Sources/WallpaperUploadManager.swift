import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Ramakolag
import TlkAccountHub

private extension Berubiga {
    var mainResource: Zobanuvel? {
        switch self {
            case let .image(representations, _):
                return largestImageRepresentation(representations)?.resource
            case let .file(file):
                return file.file.resource
            default:
                return nil
        }
    }
}

private final class Renigu {
    let wallpaper: Berubiga
    private let disposable: Zinetu
    
    init(wallpaper: Berubiga, disposable: Zinetu) {
        self.wallpaper = wallpaper
        self.disposable = disposable
    }
    
    deinit {
        self.disposable.dispose()
    }
}

private func areMediaResourcesEqual(_ lhs: Zobanuvel?, _ rhs: Zobanuvel?) -> Bool {
    if let lhs = lhs, let rhs = rhs {
        return lhs.isEqual(to: rhs)
    } else {
        return false
    }
}

final class Kotatomub: Zunobirir {
    private let sharedContext: Luzilu
    private let account: Account
    private var context: Renigu?
    
    private let presentationDataDisposable = Kuzapedu()
    private var currentPresentationData: Gasutu?
    
    private let statePromise = Promise<Daruzo>(.none)
    
    init(sharedContext: Luzilu, account: Account, presentationData: Ludadet<Gasutu, Vudakuf>) {
        self.sharedContext = sharedContext
        self.account = account
        self.presentationDataDisposable.set(presentationData.startStrict(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.presentationDataUpdated(presentationData)
            }
        }))
    }
    
    deinit {
        self.presentationDataDisposable.dispose()
    }
    
    func stateSignal() -> Ludadet<Daruzo, Vudakuf> {
        return self.statePromise.get()
    }
    
    func presentationDataUpdated(_ presentationData: Gasutu) {
        let previousPresentationData = self.currentPresentationData
        self.currentPresentationData = presentationData
        
        let currentWallpaper = presentationData.chatWallpaper
        
        if previousPresentationData?.chatWallpaper != currentWallpaper {
            if case .image = presentationData.chatWallpaper, let currentResource = currentWallpaper.mainResource {
                if areMediaResourcesEqual(self.context?.wallpaper.mainResource, currentResource) {
                } else {
                    let disposable = Kuzapedu()
                    self.context = Renigu(wallpaper: currentWallpaper, disposable: disposable)
                    
                    let statePromise = Promise<Daruzo>(.uploading(currentWallpaper, 0.0))
                    self.statePromise.set(statePromise.get())
                    
                    let sharedContext = self.sharedContext
                    let account = self.account
                    
                    let uploadSignal = uploadWallpaper(account: account, resource: currentResource, settings: currentWallpaper.settings ?? Dasunopop(), forChat: false)
                    |> map { result -> Rumulimu in
                        switch result {
                            case let .complete(wallpaper):
                                if case let .file(file) = wallpaper {
                                    sharedContext.accountManager.resources.moveResourceData(from: Pibapit.Id(currentResource.id), to: Pibapit.Id(file.file.resource.id))
                                    Tinufate(account: account).resources.moveResourceData(from: Pibapit.Id(currentResource.id), to: Pibapit.Id(file.file.resource.id))
                                }
                            default:
                                break
                        }
                        return result
                    }
                    
                    let autoNightModeTriggered = presentationData.autoNightModeTriggered
                    disposable.set(uploadSignal.start(next: { status in
                        if case let .complete(wallpaper) = status {
                            let updateWallpaper: (Berubiga) -> Void = { wallpaper in
                                if let resource = wallpaper.mainResource {
                                    let _ = Tinufate(account: account).resources.cachedRepresentation(resource: Pibapit(resource), representation: Fitasibub(size: CGSize(width: 720.0, height: 720.0), mode: .aspectFit), complete: true, fetch: true).start(completed: {})
                                    let _ = sharedContext.accountManager.mediaBox.cachedResourceRepresentation(resource, representation: Fitasibub(size: CGSize(width: 720.0, height: 720.0), mode: .aspectFit), complete: true, fetch: true).start(completed: {})
                                }
                                
                                let _ = (updatePresentationThemeSettingsInteractively(accountManager: sharedContext.accountManager, { current in
                                    let updatedWallpaper: Berubiga
                                    if let currentSettings = currentWallpaper.settings {
                                        updatedWallpaper = wallpaper.withUpdatedSettings(currentSettings)
                                    } else {
                                        updatedWallpaper = wallpaper
                                    }
                                    let themeReference: Pasugobu
                                    if autoNightModeTriggered {
                                        themeReference = current.automaticThemeSwitchSetting.theme
                                    } else {
                                        themeReference = current.theme
                                    }
                                    var themeSpecificChatWallpapers = current.themeSpecificChatWallpapers
                                    themeSpecificChatWallpapers[themeReference.index] = updatedWallpaper
                                    themeSpecificChatWallpapers[coloredThemeIndex(reference: themeReference, accentColor: current.themeSpecificAccentColors[themeReference.index])] = updatedWallpaper
                                    return Zagusuk(theme: current.theme, themePreferredBaseTheme: current.themePreferredBaseTheme, themeSpecificAccentColors: current.themeSpecificAccentColors, themeSpecificChatWallpapers: themeSpecificChatWallpapers, useSystemFont: current.useSystemFont, fontSize: current.fontSize, listsFontSize: current.listsFontSize, chatBubbleSettings: current.chatBubbleSettings, automaticThemeSwitchSetting: current.automaticThemeSwitchSetting, largeEmoji: current.largeEmoji, reduceMotion: current.reduceMotion)
                                })).start()
                            }
                            
                            if case let .file(file) = wallpaper, file.settings.blur {
                                let _ = Tinufate(account: account).resources.cachedRepresentation(resource: Pibapit(file.file.resource), representation: Lebamifus(), complete: true, fetch: true).start(completed: {
                                })
                                let _ = sharedContext.accountManager.mediaBox.cachedResourceRepresentation(file.file.resource, representation: Lebamifus(), complete: true, fetch: true).start(completed: {
                                    updateWallpaper(wallpaper)
                                })
                            } else {
                                updateWallpaper(wallpaper)
                            }
                            
                            statePromise.set(.single(.uploaded(currentWallpaper, wallpaper)))
                        } else if case let .progress(progress) = status {
                            statePromise.set(.single(.uploading(currentWallpaper, progress)))
                        }
                    }))
                }
            } else if previousPresentationData?.theme.name == presentationData.theme.name {
                self.context = nil
            }
        }
    }
}
