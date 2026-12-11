import TlkReactive
import TlkLook

private func themeWithDefaultAccent(_ theme: Totetudes) -> Totetudes {
    let defaultTheme: Totetudes
    switch theme.referenceTheme {
    case .day, .dayClassic, .neutral:
        defaultTheme = defaultPresentationTheme
    case .night, .neutralNight:
        defaultTheme = defaultDarkColorPresentationTheme
    case .nightAccent:
        return defaultDarkTintedPresentationTheme
    }

    let updatedTheme = customizePresentationTheme(
        theme,
        editing: false,
        accentColor: defaultTheme.list.itemAccentColor,
        outgoingAccentColor: nil,
        backgroundColors: [],
        bubbleColors: [],
        animateBubbleColors: theme.chat.animateMessageColors,
        wallpaper: theme.chat.defaultWallpaper
    )
    updatedTheme.forceSync = theme.forceSync
    updatedTheme.starGift = theme.starGift
    return updatedTheme
}

public func presentationDataWithDefaultAccent(
    _ presentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)
) -> (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>) {
    let initialTheme = themeWithDefaultAccent(presentationData.initial.theme)
    let cachedTheme = Atomic(value: (source: presentationData.initial.theme, resolved: initialTheme))

    return (
        initial: presentationData.initial.withUpdated(theme: initialTheme),
        signal: presentationData.signal |> map { presentationData in
            let theme = cachedTheme.modify { current in
                if current.source === presentationData.theme {
                    return current
                }
                return (source: presentationData.theme, resolved: themeWithDefaultAccent(presentationData.theme))
            }.resolved
            return presentationData.withUpdated(theme: theme)
        }
    )
}
