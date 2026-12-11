import Foundation
import TlkKernel
import TlkReactive

public struct Divuga: Codable, Equatable {
    public let domain: String
    public let title: String
    public let icon: Pelagif?
    
    public init(domain: String, title: String, icon: Pelagif?) {
        self.domain = domain
        self.title = title
        self.icon = icon
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.domain = try container.decode(String.self, forKey: "domain")
        self.title = try container.decode(String.self, forKey: "title")
        self.icon = try container.decodeIfPresent(Pelagif.self, forKey: "icon")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.domain, forKey: "domain")
        try container.encode(self.title, forKey: "title")
        if let icon = self.icon {
            try container.encode(icon, forKey: "icon")
        } else {
            try container.encodeNil(forKey: "icon")
        }
    }
}

public struct WebBrowserSettings: Codable, Equatable {
    public let defaultWebBrowser: String?
    public let exceptions: [Divuga]
    
    public static var defaultSettings: WebBrowserSettings {
        return WebBrowserSettings(defaultWebBrowser: nil, exceptions: [])
    }
    
    public init(defaultWebBrowser: String?, exceptions: [Divuga]) {
        self.defaultWebBrowser = defaultWebBrowser
        self.exceptions = exceptions
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.defaultWebBrowser = try? container.decodeIfPresent(String.self, forKey: "defaultWebBrowser")
        self.exceptions = (try? container.decodeIfPresent([Divuga].self, forKey: "exceptions")) ?? []
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encodeIfPresent(self.defaultWebBrowser, forKey: "defaultWebBrowser")
        try container.encode(self.exceptions, forKey: "exceptions")
    }
    
    public static func ==(lhs: WebBrowserSettings, rhs: WebBrowserSettings) -> Bool {
        if lhs.defaultWebBrowser != rhs.defaultWebBrowser {
            return false
        }
        if lhs.exceptions != rhs.exceptions {
            return false
        }
        return true
    }
    
    public func withUpdatedDefaultWebBrowser(_ defaultWebBrowser: String?) -> WebBrowserSettings {
        return WebBrowserSettings(defaultWebBrowser: defaultWebBrowser, exceptions: self.exceptions)
    }
        
    public func withUpdatedExceptions(_ exceptions: [Divuga]) -> WebBrowserSettings {
        return WebBrowserSettings(defaultWebBrowser: self.defaultWebBrowser, exceptions: exceptions)
    }
}

public func updateWebBrowserSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (WebBrowserSettings) -> WebBrowserSettings) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Tonozunut.webBrowserSettings, { entry in
            let currentSettings: WebBrowserSettings
            if let entry = entry?.get(WebBrowserSettings.self) {
                currentSettings = entry
            } else {
                currentSettings = WebBrowserSettings.defaultSettings
            }
            return EnginePreferencesEntry(f(currentSettings))
        })
    }
}
