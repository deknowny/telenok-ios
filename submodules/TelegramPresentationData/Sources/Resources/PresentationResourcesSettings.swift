import Foundation
import UIKit
import TlkCanvas
import AppBundle

private let gradientImage = UIImage(bundleImageName: "Item List/Icons/k2jm4vobxjqps")
private let backdropImage = UIImage(bundleImageName: "Item List/Icons/koa4ywwmvvq72")
public func renderSettingsIcon(name: String, scaleFactor: CGFloat = 1.0, backgroundColors: [UIColor]? = nil) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        if let backgroundColors {
            var locations: [CGFloat] = [0.0, 1.0]
            let colors: [CGColor] = backgroundColors.map(\.cgColor)
            
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
            
            context.drawLinearGradient(gradient, start: CGPoint(x: size.width, y: size.height), end: CGPoint(x: 0.0, y: 0.0), options: CGGradientDrawingOptions())
            
            if let gradientImage, let cgImage = gradientImage.cgImage {
                context.setBlendMode(.plusLighter)
                context.draw(cgImage, in: CGRect(origin: .zero, size: size))
            }
            
            if let backdropImage, let cgImage = backdropImage.cgImage {
                context.setBlendMode(.overlay)
                context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size))
            }
                        
            context.setBlendMode(.normal)
            
            if let image = UIImage(bundleImageName: name), let maskImage = image.cgImage {
                let imageSize = CGSize(width: image.size.width * scaleFactor, height: image.size.height * scaleFactor)
                let imageRect = CGRect(origin: CGPoint(x: (bounds.width - imageSize.width) * 0.5, y: (bounds.height - imageSize.height) * 0.5), size: imageSize)
                
                context.saveGState()
                context.clip(to: imageRect, mask: maskImage)
                context.setFillColor(UIColor.white.cgColor)
                context.fill(imageRect)
                context.restoreGState()
            }
            
            let outerPath = UIBezierPath(rect: CGRect(origin: .zero, size: size))
            let innerPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8.0)
            outerPath.append(innerPath)

            context.saveGState()
            outerPath.usesEvenOddFillRule = true
            context.addPath(outerPath.cgPath)
            context.clip(using: .evenOdd)

            context.setBlendMode(.clear)
            context.fill(CGRect(origin: .zero, size: size))
            context.restoreGState()
        } else {
            if let image = UIImage(bundleImageName: name), let cgImage = image.cgImage {
                let imageSize: CGSize
                if scaleFactor == 1.0 {
                    imageSize = size
                } else {
                    imageSize = CGSize(width: image.size.width * scaleFactor, height: image.size.height * scaleFactor)
                }
                context.draw(cgImage, in: CGRect(origin: CGPoint(x: (bounds.width - imageSize.width) * 0.5, y: (bounds.height - imageSize.height) * 0.5), size: imageSize))
            }
        }
    })
}

public func renderAttachAppIcon(iconImage: UIImage?) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
                
        if let iconImage, let cgImage = iconImage.cgImage {
            context.draw(cgImage, in: CGRect(origin: .zero, size: size))
        }

        if let gradientImage, let cgImage = gradientImage.cgImage {
            context.saveGState()
            context.setBlendMode(.plusLighter)
            context.draw(cgImage, in: CGRect(origin: .zero, size: size))
            context.restoreGState()
        }
        
        if let backdropImage, let cgImage = backdropImage.cgImage {
            context.saveGState()
            context.setBlendMode(.overlay)
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size))
            context.restoreGState()
        }
        
        let outerPath = UIBezierPath(rect: CGRect(origin: .zero, size: size))
        let innerPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8.0)
        outerPath.append(innerPath)

        context.saveGState()
        outerPath.usesEvenOddFillRule = true
        context.addPath(outerPath.cgPath)
        context.clip(using: .evenOdd)

        context.setBlendMode(.clear)
        context.fill(CGRect(origin: .zero, size: size))
        context.restoreGState()
    })
}

let colorRed = UIColor(rgb: 0xFF453A)
let colorGreen = UIColor(rgb: 0x34C759)
let colorBlue = UIColor(rgb: 0x0a84ff)
let colorLightBlue = UIColor(rgb: 0x32ADE6)
let colorTeal = UIColor(rgb: 0x00c7be)
let colorOrange = UIColor(rgb: 0xFF9F0A)
let colorPurple = UIColor(rgb: 0xAF52DE)
let colorGray = UIColor(rgb: 0x8E8E93)
let colorViolet = UIColor(rgb: 0x5E5CE6)

public struct Fekote {
    public static let proxy = renderSettingsIcon(name: "Item List/Icons/eytki34c", backgroundColors: [colorGreen])
    public static let savedMessages = renderSettingsIcon(name: "Item List/Icons/fk5mcakvoylxljfp75lcm", backgroundColors: [colorBlue])
    public static let recentCalls = renderSettingsIcon(name: "Item List/Icons/ey6ki6m6", backgroundColors: [colorGreen])
    public static let contacts = renderSettingsIcon(name: "Item List/Icons/s3256g3cnkcq", backgroundColors: [colorViolet])
    public static let devices = renderSettingsIcon(name: "Item List/Icons/t724iedepwcq", backgroundColors: [colorOrange])
    public static let chatFolders = renderSettingsIcon(name: "Item List/Icons/fcft4jtn3m", backgroundColors: [colorLightBlue])
    public static let stickers = renderSettingsIcon(name: "Item List/Icons/rdsnwgtmpwca", backgroundColors: [colorOrange])
    public static let notifications = renderSettingsIcon(name: "Item List/Icons/g62mgdkxkiiwpi5h65osm", backgroundColors: [colorRed])
    public static let security = renderSettingsIcon(name: "Item List/Icons/rprnwd3gpohq", backgroundColors: [colorGray])
    public static let dataAndStorage = renderSettingsIcon(name: "Item List/Icons/kq5w32q", backgroundColors: [colorGreen])
    public static let appearance = renderSettingsIcon(name: "Item List/Icons/yolyshdz6sxvteez", backgroundColors: [colorLightBlue])
    public static let language = renderSettingsIcon(name: "Item List/Icons/lwa4cvw5xzu6q", backgroundColors: [colorPurple])
    public static let powerSaving = renderSettingsIcon(name: "Item List/Icons/ktxyhb5gp6y62jldw4", backgroundColors: [colorOrange])
    public static let business = renderSettingsIcon(name: "Item List/Icons/kok5ywggxj674", backgroundColors: [UIColor(rgb: 0xA95CE3), UIColor(rgb: 0xF16B80)])
    public static let myProfile = renderSettingsIcon(name: "Item List/Icons/rprn2h3oosjq", backgroundColors: [colorRed])
    
    public static let birthday = renderSettingsIcon(name: "Item List/Icons/km5xf3q", backgroundColors: [colorBlue])
    public static let aiTools = renderSettingsIcon(name: "Item List/Icons/tlm6mftioscq", backgroundColors: [colorPurple])
    public static let yourColor = renderSettingsIcon(name: "Item List/Icons/gqtl4zet", backgroundColors: [colorLightBlue])
    
    public static let storageUsage = renderSettingsIcon(name: "Item List/Icons/mtoka", backgroundColors: [colorOrange])
    public static let dataUsage = renderSettingsIcon(name: "Item List/Icons/euqkuy4i", backgroundColors: [colorPurple])
    
    public static let cellular = renderSettingsIcon(name: "Item List/Icons/kkc4gxo5wnx76", backgroundColors: [colorGreen])
    public static let wifi = renderSettingsIcon(name: "Item List/Icons/i4zx7yq", backgroundColors: [colorBlue])
    
    public static let privateChats = renderSettingsIcon(name: "Item List/Icons/eoat6idn3m", backgroundColors: [colorBlue])
    public static let groups = renderSettingsIcon(name: "Item List/Icons/getkiyul", backgroundColors: [colorGreen])
    public static let channels = renderSettingsIcon(name: "Item List/Icons/td4ngf3jpwna", backgroundColors: [colorOrange])
    public static let stories = renderSettingsIcon(name: "Item List/Icons/rdsn2c3opwcq", backgroundColors: [colorViolet])
    public static let reactions = renderSettingsIcon(name: "Item List/Icons/tycq2bczzztvu6a", backgroundColors: [UIColor(rgb: 0xFF2D55)])
    
    public static let photos = renderSettingsIcon(name: "Item List/Icons/ey6kiy4u", backgroundColors: [colorOrange])
    public static let videos = renderSettingsIcon(name: "Item List/Icons/ea6264uu", backgroundColors: [colorRed])
    public static let files = renderSettingsIcon(name: "Item List/Icons/kyzxl3q", backgroundColors: [colorBlue])
    public static let gifs = renderSettingsIcon(name: "Item List/Icons/opokg", backgroundColors: [colorOrange])
    public static let stickersGreen = renderSettingsIcon(name: "Item List/Icons/rdsnwgtmpwca", backgroundColors: [colorGreen])
    public static let emoji = renderSettingsIcon(name: "Item List/Icons/gm42i7ms", backgroundColors: [colorLightBlue])
    public static let emojiTeal = renderSettingsIcon(name: "Item List/Icons/gm42i7ms", backgroundColors: [colorTeal])
    public static let archivedSticker = renderSettingsIcon(name: "Item List/Icons/jblrfuxpnd4u3hbj3cgo3q2x", backgroundColors: [colorGreen])
    public static let trendingSticker = renderSettingsIcon(name: "Item List/Icons/lvlrjvhco7ze5hbj3cgo3q2x", backgroundColors: [colorOrange])
    public static let effects = renderSettingsIcon(name: "Item List/Icons/fobdij3l3u", backgroundColors: [colorLightBlue])
    public static let photosBlue = renderSettingsIcon(name: "Item List/Icons/ey6kiy4u", backgroundColors: [colorBlue])
    public static let clock = renderSettingsIcon(name: "Item List/Icons/gu4ki5eq", backgroundColors: [colorPurple])
    public static let photosLightBlue = renderSettingsIcon(name: "Item List/Icons/ey6kiy4u", backgroundColors: [colorLightBlue])
    public static let videosBlue = renderSettingsIcon(name: "Item List/Icons/ea6264uu", backgroundColors: [colorBlue])
    
    public static let block = renderSettingsIcon(name: "Item List/Icons/gq4ki5eq", backgroundColors: [colorRed])
    public static let activeSessions = renderSettingsIcon(name: "Item List/Icons/lwa4cvw5xzu6q", backgroundColors: [colorBlue])
    public static let faceId = renderSettingsIcon(name: "Item List/Icons/fcctcj2bzu", backgroundColors: [colorGreen])
    public static let lockOrange = renderSettingsIcon(name: "Item List/Icons/rprnwd3gpohq", backgroundColors: [colorOrange])
    public static let passkeys = renderSettingsIcon(name: "Item List/Icons/p7ily", backgroundColors: [colorViolet])
    public static let timer = renderSettingsIcon(name: "Item List/Icons/ei62m4uj", backgroundColors: [colorPurple])
    public static let email = renderSettingsIcon(name: "Item List/Icons/gm42u7ux", backgroundColors: [colorViolet])
        
    public static let premium = generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
                
        let colorsArray: [CGColor] = [
            UIColor(rgb: 0x6b93ff).cgColor,
            UIColor(rgb: 0x6b93ff).cgColor,
            UIColor(rgb: 0x8d77ff).cgColor,
            UIColor(rgb: 0xb56eec).cgColor,
            UIColor(rgb: 0xb56eec).cgColor
        ]
        var locations: [CGFloat] = [0.0, 0.15, 0.5, 0.85, 1.0]
        let gradient = CGGradient(colorsSpace: deviceColorSpace, colors: colorsArray as CFArray, locations: &locations)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: size.height), options: CGGradientDrawingOptions())
        
        if let gradientImage, let cgImage = gradientImage.cgImage {
            context.setBlendMode(.plusLighter)
            context.draw(cgImage, in: CGRect(origin: .zero, size: size))
        }
        
        if let backdropImage, let cgImage = backdropImage.cgImage {
            context.setBlendMode(.overlay)
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size))
        }
        
        context.setBlendMode(.normal)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/Icons/rprnofdonwnq"), color: UIColor(rgb: 0xffffff)), let cgImage = image.cgImage {
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: floorToScreenPixels((bounds.width - image.size.width) / 2.0), y: floorToScreenPixels((bounds.height - image.size.height) / 2.0)), size: image.size))
        }
        
        let outerPath = UIBezierPath(rect: CGRect(origin: .zero, size: size))
        let innerPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8.0)
        outerPath.append(innerPath)

        context.saveGState()
        outerPath.usesEvenOddFillRule = true
        context.addPath(outerPath.cgPath)
        context.clip(using: .evenOdd)

        context.setBlendMode(.clear)
        context.fill(CGRect(origin: .zero, size: size))
        context.restoreGState()
    })
    
    public static let ton = renderSettingsIcon(name: "Item List/Icons/k4uhrzq", backgroundColors: [colorBlue])
    public static let gramEarnings = renderSettingsIcon(name: "Item List/Icons/ksa52x6bwfu74", backgroundColors: [colorBlue])
    
    public static let money = UIImage(bundleImageName: "Settings/k4uhrzq")
 
    public static let stars = generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        let colorsArray: [CGColor] = [
            UIColor(rgb: 0xfec80f).cgColor,
            UIColor(rgb: 0xdd6f12).cgColor
        ]
        var locations: [CGFloat] = [0.0, 1.0]
        let gradient = CGGradient(colorsSpace: deviceColorSpace, colors: colorsArray as CFArray, locations: &locations)!

        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: size.height), options: CGGradientDrawingOptions())
        
        if let gradientImage, let cgImage = gradientImage.cgImage {
            context.setBlendMode(.plusLighter)
            context.draw(cgImage, in: CGRect(origin: .zero, size: size))
        }
        
        if let backdropImage, let cgImage = backdropImage.cgImage {
            context.setBlendMode(.overlay)
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size))
        }
        
        context.setBlendMode(.normal)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/Icons/euqkuzmi"), color: UIColor(rgb: 0xffffff)), let cgImage = image.cgImage {
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: floorToScreenPixels((bounds.width - image.size.width) / 2.0), y: floorToScreenPixels((bounds.height - image.size.height) / 2.0)), size: image.size))
        }
        
        let outerPath = UIBezierPath(rect: CGRect(origin: .zero, size: size))
        let innerPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8.0)
        outerPath.append(innerPath)

        context.saveGState()
        outerPath.usesEvenOddFillRule = true
        context.addPath(outerPath.cgPath)
        context.clip(using: .evenOdd)

        context.setBlendMode(.clear)
        context.fill(CGRect(origin: .zero, size: size))
        context.restoreGState()
    })
    
    public static let premiumGift = generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        let colorsArray: [CGColor] = [
            UIColor(rgb: 0x3ba1f2).cgColor,
            UIColor(rgb: 0x3ba1f2).cgColor,
            UIColor(rgb: 0x39b3b4).cgColor,
            UIColor(rgb: 0x34c27d).cgColor,
            UIColor(rgb: 0x34c27d).cgColor
        ]
        var locations: [CGFloat] = [0.0, 0.15, 0.5, 0.85, 1.0]
        let gradient = CGGradient(colorsSpace: deviceColorSpace, colors: colorsArray as CFArray, locations: &locations)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: size.height), options: CGGradientDrawingOptions())
        
        if let gradientImage, let cgImage = gradientImage.cgImage {
            context.setBlendMode(.plusLighter)
            context.draw(cgImage, in: CGRect(origin: .zero, size: size))
        }
        
        if let backdropImage, let cgImage = backdropImage.cgImage {
            context.setBlendMode(.overlay)
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: size))
        }
        
        context.setBlendMode(.normal)
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/Icons/k4zx77y"), color: UIColor(rgb: 0xffffff)), let cgImage = image.cgImage {
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: floorToScreenPixels((bounds.width - image.size.width) / 2.0), y: floorToScreenPixels((bounds.height - image.size.height) / 2.0)), size: image.size))
        }
        
        let outerPath = UIBezierPath(rect: CGRect(origin: .zero, size: size))
        let innerPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 8.0)
        outerPath.append(innerPath)

        context.saveGState()
        outerPath.usesEvenOddFillRule = true
        context.addPath(outerPath.cgPath)
        context.clip(using: .evenOdd)

        context.setBlendMode(.clear)
        context.fill(CGRect(origin: .zero, size: size))
        context.restoreGState()
    })
    
    public static let bot = renderSettingsIcon(name: "Item List/Icons/o3nlc", backgroundColors: [colorBlue])

    
    public static let support = renderSettingsIcon(name: "Item List/Icons/rds4eclinkba", backgroundColors: [colorOrange])
    public static let faq = renderSettingsIcon(name: "Item List/Icons/olkli", backgroundColors: [colorLightBlue])
    public static let tips = renderSettingsIcon(name: "Item List/Icons/iqzwt6a", backgroundColors: [UIColor(rgb: 0xffcc02)])
        
    public static let changePhoneNumber = renderSettingsIcon(name: "Item List/Icons/i7ujldftjgapgi3dwu", backgroundColors: [colorPurple])
    public static let deleteAddAccount = renderSettingsIcon(name: "Item List/Icons/eoat6idn3m", backgroundColors: [colorBlue])
    public static let deleteSetTwoStepAuth = renderSettingsIcon(name: "Item List/Icons/p7ily", backgroundColors: [colorViolet])
    public static let deleteChats = renderSettingsIcon(name: "Item List/Icons/fkat4j34zq", backgroundColors: [colorRed])
    public static let clearSynced = renderSettingsIcon(name: "Item List/Icons/getkiyul", backgroundColors: [colorOrange])
    
    public static let groupType = renderSettingsIcon(name: "Item List/Icons/s3256g3cnkcq", backgroundColors: [colorBlue])
    public static let channelType = renderSettingsIcon(name: "Item List/Icons/td4ngf3jpwna", backgroundColors: [colorBlue])
    public static let chatHistory = renderSettingsIcon(name: "Item List/Icons/kmzhr7y", backgroundColors: [colorGreen])
    public static let topics = renderSettingsIcon(name: "Item List/Icons/hkfsek3l3i", backgroundColors: [colorLightBlue])
    public static let links = renderSettingsIcon(name: "Item List/Icons/lqzxpya", backgroundColors: [colorOrange])
    public static let chatAppearance = renderSettingsIcon(name: "Item List/Icons/gqtl4zet", backgroundColors: [colorOrange])
    public static let admins = renderSettingsIcon(name: "Item List/Icons/g4ykm7uv", backgroundColors: [colorGreen])
    public static let subscribers = renderSettingsIcon(name: "Item List/Icons/getkiyul", backgroundColors: [colorBlue])
    public static let stats = renderSettingsIcon(name: "Item List/Icons/euqkuy4i", backgroundColors: [colorViolet])
    public static let balance = renderSettingsIcon(name: "Item List/Icons/thy54gdjpojq", backgroundColors: [colorGreen])
    public static let affiliateProgram = renderSettingsIcon(name: "Item List/Icons/rudaudsbzzuua3q", backgroundColors: [colorViolet])
    public static let earnStars = renderSettingsIcon(name: "Item List/Icons/ku5wxzi", backgroundColors: [colorGreen])
    public static let channelMessages = renderSettingsIcon(name: "Item List/Icons/lsc5yqwjxbv74", backgroundColors: [colorViolet])
    public static let settings = renderSettingsIcon(name: "Item List/Icons/ikc5wrobwfu74", backgroundColors: [colorOrange])
    public static let antiSpam = renderSettingsIcon(name: "Item List/Icons/kchnwwh3v5x6a", backgroundColors: [colorGreen])
    public static let recentActions = renderSettingsIcon(name: "Item List/Icons/iyzxz7a", backgroundColors: [colorOrange])
    public static let permissions = renderSettingsIcon(name: "Item List/Icons/p7ily", backgroundColors: [colorGray])
    public static let autoTranslate = renderSettingsIcon(name: "Item List/Icons/kdzjldfhicy66jlcxy", backgroundColors: [colorPurple])
    public static let emojiStatus = renderSettingsIcon(name: "Item List/Icons/hwidgnt53i", backgroundColors: [colorBlue])
    public static let location = renderSettingsIcon(name: "Item List/Icons/lwh4yug4wzq6g", backgroundColors: [colorLightBlue])
    public static let groupRequests = renderAttachAppIcon(iconImage: UIImage(bundleImageName: "Chat/Info/vfoicxfxvhqvhnhuznwqmjfse5vq"))
    
    public static let calls = renderSettingsIcon(name: "Item List/Icons/ey6ki6m6", backgroundColors: [colorOrange])
    public static let messages = renderSettingsIcon(name: "Item List/Icons/kmzhr7y", backgroundColors: [colorViolet])
    public static let filesGreen = renderSettingsIcon(name: "Item List/Icons/kyzxl3q", backgroundColors: [colorGreen])
    public static let stickersYellow = renderSettingsIcon(name: "Item List/Icons/rdsnwgtmpwca", backgroundColors: [colorOrange])
    public static let music = renderSettingsIcon(name: "Item List/Icons/ia3hr4q", backgroundColors: [colorRed])
    public static let voices = renderSettingsIcon(name: "Item List/Icons/z6hjuc3x62tfrhmz", backgroundColors: [colorPurple])
    public static let upload = renderSettingsIcon(name: "Item List/Icons/hokd4lljzu", backgroundColors: [colorBlue])
    public static let download = renderSettingsIcon(name: "Item List/Icons/kwh5qx6ewbx6s", backgroundColors: [colorGreen])
    
    public static let welcome = renderSettingsIcon(name: "Item List/Icons/la5xp3y", backgroundColors: [colorViolet])
}
