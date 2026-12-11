import Foundation
import UIKit
import TlkCanvas
import AppBundle

private func generateShareButtonImage(theme: Totetudes) -> UIImage? {
    return generateTintedImage(image: UIImage(bundleImageName: "Chat List/i5capu7bp7uebibt4kd6pvca"), color: theme.rootController.navigationBar.accentTextColor)
}

public func generateIndefiniteActivityIndicatorImage(color: UIColor, diameter: CGFloat = 22.0, lineWidth: CGFloat = 2.0) -> UIImage? {
    return generateImage(CGSize(width: diameter, height: diameter), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(lineWidth)
        context.setLineCap(.round)
        let cutoutAngle: CGFloat = CGFloat.pi * 30.0 / 180.0
        context.addArc(center: CGPoint(x: size.width / 2.0, y: size.height / 2.0), radius: size.width / 2.0 - lineWidth / 2.0, startAngle: 0.0, endAngle: CGFloat.pi * 2.0 - cutoutAngle, clockwise: false)
        context.strokePath()
    })
}

public func generatePlayerRateIcon(_ color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 19.0, height: 16.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(4.0)
        context.scaleBy(x: 0.3333, y: 0.3333)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b82d6a00e1f74)
    })
}

public struct Kesulol {
    public static func navigationIndefiniteActivityImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.rootNavigationIndefiniteActivity.rawValue, { theme in
            generateIndefiniteActivityIndicatorImage(color: theme.rootController.navigationBar.accentTextColor)
        })
    }
        
    public static func navigationComposeIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationComposeIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/i7xztev3l625el3cxy"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
    
    public static func navigationShareIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationShareIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/gnoecmy6k42fojcklmujbzhbmtimr7u4rtqgi"), color: theme.chat.inputPanel.panelControlColor)
        })
//        return theme.image(Malaros.navigationShareIcon.rawValue, generateShareButtonImage)
    }
    
    public static func navigationCallIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCallIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Call List/kka4gxpbxrq6g"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
    
    public static func navigationInfoIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationInfoIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/lchmsxxbxrq6g"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
    
    public static func navigationSearchIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationSearchIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Navigation/hwatgmdlye"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func navigationSearchTagIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationSearchTagIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Navigation/t4cq2fkoz5ofk3a"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func navigationCompactSearchIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCompactSearchIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/2gbjqc3352dvjhes"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func navigationCompactSearchWhiteIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCompactSearchWhiteIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/2gbjqc3352dvjhes"), color: .white)
        })
    }
    
    public static func navigationCompactTagsSearchIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCompactTagsSearchIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/hpn6rqxd7gb5jraqk2aurl5uwyalihozcyw7yua"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func navigationCompactTagsSearchWhiteIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCompactTagsSearchWhiteIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/hpn6rqxd7gb5jraqk2aurl5uwyalihozcyw7yua"), color: .white)
        })
    }

    public static func navigationCalendarIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCalendarIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/kka4gvggxnx76"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
    
    public static func navigationMoreIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationMoreIcon.rawValue, { theme in
            return generateImage(CGSize(width: 30.0, height: 30.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.navigationBar.accentTextColor.cgColor)
                let dotSize: CGFloat = 4.0
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 6.0, y: floor((size.height - dotSize) / 2.0)), size: CGSize(width: dotSize, height: dotSize)))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 13.0, y: floor((size.height - dotSize) / 2.0)), size: CGSize(width: dotSize, height: dotSize)))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 20.0, y: floor((size.height - dotSize) / 2.0)), size: CGSize(width: dotSize, height: dotSize)))
            })
        })
    }

    public static func navigationMoreCircledIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationMoreCircledIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat List/d4qxj3bgog2gdsrtcssy2xi"), color: theme.rootController.navigationBar.buttonColor)
        })
    }

    public static func navigationQrCodeIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationQrCodeIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: .white)
        })
    }
    
    public static func navigationAddIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationAddIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/tl2nmmdeo6ma"), color: theme.rootController.navigationBar.buttonColor)
        })
    }
    
    public static func navigationPlayerCloseButton(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPlayerCloseButton.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setStrokeColor(theme.rootController.navigationBar.controlColor.cgColor)
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.move(to: CGPoint(x: 1.0, y: 1.0))
                context.addLine(to: CGPoint(x: size.width - 1.0, y: size.height - 1.0))
                context.strokePath()
                context.move(to: CGPoint(x: size.width - 1.0, y: 1.0))
                context.addLine(to: CGPoint(x: 1.0, y: size.height - 1.0))
                context.strokePath()
            })
        })
    }
    
    public static func navigationPlayerRateActiveIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPlayerRateActiveIcon.rawValue, { theme in
            return generatePlayerRateIcon(theme.rootController.navigationBar.accentTextColor)
        })
    }
    
    public static func navigationPlayerRateInactiveIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPlayerRateInactiveIcon.rawValue, { theme in
            return generatePlayerRateIcon(theme.rootController.navigationBar.controlColor)
        })
    }
    
    public static func navigationPlayerMaximizedRateActiveIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPlayerMaximizedRateActiveIcon.rawValue, { theme in
            return generatePlayerRateIcon(theme.list.itemAccentColor)
        })
    }
    
    public static func navigationPlayerMaximizedRateInactiveIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPlayerMaximizedRateInactiveIcon.rawValue, { theme in
            return generatePlayerRateIcon(theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func navigationLiveLocationIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationLiveLocationIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/lc3vyesmrwq7cskwzrv5ubd6lqyux3i7km"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
        
    public static func inAppNotificationBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.inAppNotificationBackground.rawValue, { theme in
            let inset: CGFloat = 16.0
            let cornerRadius: CGFloat = 26.0
            let diameter = cornerRadius * 2.0
            return generateImage(CGSize(width: diameter + inset * 2.0, height: diameter + 8.0 * 2.0 + 20.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setShadow(offset: CGSize(width: 0.0, height: -4.0), blur: 40.0, color: UIColor(white: 0.0, alpha: 0.3).cgColor)
                context.setFillColor(theme.inAppNotification.fillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: inset, y: 8.0 * 2.0), size: CGSize(width: diameter, height: diameter)))
            })?.stretchableImage(withLeftCapWidth: Int(inset + cornerRadius), topCapHeight: 8 * 2 + Int(cornerRadius))
        })
    }
    
    public static func navigationPostStoryIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationPostStoryIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/iy6z6p7v3peneiaybcba"), color: .white)
        })
    }
    
    public static func navigationSortIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationSortIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Peer Info/ikh52rpbxrq6g"), color: .white)
        })
    }
    
    public static func navigationBackIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationBackIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Navigation/ki5xvya"), color: .white)
        })
    }
    
    public static func navigationCloseIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.navigationCloseIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Navigation/gu4kize6"), color: .white)
        })
    }
    
    public static func callListCallIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.callListCallIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Call List/i5aan6pholygljroywtolskl"), color: theme.rootController.navigationBar.accentTextColor)
        })
    }
}
