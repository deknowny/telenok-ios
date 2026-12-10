import Foundation
import UIKit
import TlkCanvas
import AppBundle

public struct Vevatekag {
    public static let generic = renderSettingsIcon(name: "Item List/Icons/t724iedepwcq", backgroundColors: [colorGray])
    
    public static let iPhone = renderSettingsIcon(name: "Settings/Devices/a62dullgzq", backgroundColors: [colorBlue])
    public static let iPad = renderSettingsIcon(name: "Settings/Devices/pefhr3y", backgroundColors: [colorBlue])
    public static let macbook = renderSettingsIcon(name: "Settings/Devices/phkkm", backgroundColors: [colorBlue])
    public static let iOS = renderAttachAppIcon(iconImage: UIImage(bundleImageName: "Settings/Devices/lx5jm"))
    
    public static let android = renderSettingsIcon(name: "Settings/Devices/tl7nmc3iogja", backgroundColors: [colorGreen])
    
    public static let safari = renderAttachAppIcon(iconImage: UIImage(bundleImageName: "Settings/Devices/hwctii32ya"))
    public static let chrome = renderSettingsIcon(name: "Settings/Devices/fwgcallfzq", backgroundColors: [colorGreen])
    
    public static let windows = renderSettingsIcon(name: "Settings/Devices/rt45yhlin6cq", backgroundColors: [colorBlue])
    public static let linux = renderSettingsIcon(name: "Settings/Devices/hi62kyud", backgroundColors: [colorGray])
    public static let ubuntu = renderSettingsIcon(name: "Settings/Devices/hodcold43q", backgroundColors: [colorOrange])
}
