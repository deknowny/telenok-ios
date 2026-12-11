import Foundation
import UIKit
import TlkCanvas
import AppBundle

public func generateItemListCheckIcon(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 12.0, height: 10.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(1.98)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.translateBy(x: 1.0, y: 1.0)
        
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b755dc1d7e8ae)
    })
}

public func generateItemListPlusIcon(_ color: UIColor) -> UIImage? {
    return generateTintedImage(image: UIImage(bundleImageName: "Chat List/tl2nmmdeo6ma"), color: color)
}

public struct Siruvuzek {
    public static func downArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDownArrow.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/y2ei4f226o5ehhes"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func disclosureArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDisclosureArrow.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/jvgafwpkohxvzpjy6co7jsks"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func disclosureOptionArrowsImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.disclosureOptionArrowsImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/jbnxmctubcf2cvydxef4un57bvlm53b4wyua"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func disclosureLockedImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDisclosureLocked.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/t4gq2c2b5ntvoya"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func disclosureSwitchLockImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDisclosureSwitchLock.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/ai3wx4jcpcggprrwccuzavq"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func checkIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListCheckIcon.rawValue, { theme in
            return generateItemListCheckIcon(color: theme.list.itemAccentColor)
        })
    }
    
    public static func secondaryCheckIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListSecondaryCheckIcon.rawValue, { theme in
            return generateItemListCheckIcon(color: theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func disabledCheckIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDisabledCheckIcon.rawValue, { theme in
            return generateItemListCheckIcon(color: theme.list.itemDisabledTextColor)
        })
    }
    
    public static func plusIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListPlusIcon.rawValue, { theme in
            return generateItemListPlusIcon(theme.list.itemAccentColor)
        })
    }
    
    public static func roundPlusIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListRoundPlusIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/iy6z6pxoyhkm6iaybcba"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func accentDeleteIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAccentDeleteIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/lg5vsbdbqwt4gwctyztp4dd7k4exb3ydku"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func deleteIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDeleteIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/lg5vsbdbqwt4gwctyztp4dd7k4exb3ydku"), color: theme.list.itemDestructiveColor)
        })
    }
    
    public static func stickerUnreadDotImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListStickerItemUnreadDot.rawValue, { theme in
            return generateFilledCircleImage(diameter: 6.0, color: theme.list.itemAccentColor)
        })
    }
    
    public static func verifiedPeerIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListVerifiedPeerIcon.rawValue, { theme in
            if let backgroundImage = UIImage(bundleImageName: "Chat List/3ymwwqcrrtjffxiv5offqs4xwa5yvappkxap5ev32e"), let foregroundImage = UIImage(bundleImageName: "Chat List/3ymwwqcrrtjffxiv5offqs4xwa7yjehbkxap5ev32e") {
                return generateImage(backgroundImage.size, contextGenerator: { size, context in
                    if let backgroundCgImage = backgroundImage.cgImage, let foregroundCgImage = foregroundImage.cgImage {
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        context.saveGState()
                        context.clip(to: CGRect(origin: .zero, size: size), mask: backgroundCgImage)

                        context.setFillColor(theme.chatList.unreadBadgeActiveBackgroundColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                        context.restoreGState()
                        
                        context.clip(to: CGRect(origin: .zero, size: size), mask: foregroundCgImage)
                        context.setFillColor(theme.chatList.unreadBadgeActiveTextColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                    }
                }, opaque: false)
            } else {
                return nil
            }
        })
    }
    
    public static func itemListDeleteIndicatorIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListDeleteIndicatorIcon.rawValue, { theme in
            guard let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/amsw72rxowexzqbqccuzavq"), color: theme.list.itemDestructiveColor) else {
                return nil
            }
            return generateImage(image.size, rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.tabBar.badgeTextColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 2, y: 2), size: CGSize(width: size.width - 4.0, height: size.height - 4.0)))
                context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
            })
        })
    }
    
    public static func itemListReorderIndicatorIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListReorderIndicatorIcon.rawValue, { theme in
            return generateImage(CGSize(width: 17.0, height: 14.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.list.itemPlaceholderTextColor.cgColor)

                let lineHeight = 1.0 + UIScreenPixel
                context.addPath(CGPath(roundedRect: CGRect(x: 0.0, y: UIScreenPixel, width: 17.0, height: lineHeight), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.addPath(CGPath(roundedRect: CGRect(x: 0.0, y: UIScreenPixel + 6.0, width: 17.0, height: lineHeight), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.addPath(CGPath(roundedRect: CGRect(x: 0.0, y: UIScreenPixel + 12.0, width: 17.0, height: lineHeight), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func itemListAddIndicatorIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddIndicatorIcon.rawValue, { theme in
            return generateImage(CGSize(width: 17.0, height: 15.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.list.itemPlaceholderTextColor.cgColor)

                let lineHeight = 1.0 + UIScreenPixel
                context.addPath(CGPath(roundedRect: CGRect(x: 1.0, y: 7.0, width: 15.0, height: lineHeight), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.addPath(CGPath(roundedRect: CGRect(x: 8.0, y: 0.0, width: lineHeight, height: 15.0), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func linkIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListLinkIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Contact List/duuwz3qaoo2gdsrtccuzavq"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func addPersonIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddPersonIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Contact List/hc75gkkukyighjmh7nodw"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func createGroupIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListCreateGroupIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Location/jjlrjw7sppnvxibiygtolskl"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func addChannelIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddExceptionIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/casgnrrjogxgnqbrccuzavq"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func voiceCallIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListVoiceCallIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/ygdjkfk26o5ehhes"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func videoCallIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListVideoCallIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/l5gblx7jlx6uliy7ysn7fskl"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func addPhoneIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddPhoneIcon.rawValue, { theme in
            guard let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/ixsjbk5ajg65el3cxy"), color: theme.list.itemAccentColor) else {
                return nil
            }
            return generateImage(image.size, rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.tabBar.badgeTextColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 2, y: 2), size: CGSize(width: size.width - 4.0, height: size.height - 4.0)))
                context.draw(image.cgImage!, in: CGRect(origin: CGPoint(), size: size))
            })
        })
    }
    
    public static func addPhotoIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddPhotoIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/t4crqjs3yz6fk6i"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func itemListClearInputIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListClearInputIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Components/Search Bar/gu4k45uj"), color: theme.list.inputClearButtonColor)
        })
    }
    
    public static func cloudFetchIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListCloudFetchIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/c4uw5yacpsxx3qi3hs7jyua"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func itemListCloseIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListCloseIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setBlendMode(.copy)
                context.setStrokeColor(theme.list.disclosureArrowColor.cgColor)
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
    
    public static func itemListRemoveIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListRemoveIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 15.0, height: 15.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setBlendMode(.copy)
                context.setStrokeColor(theme.list.disclosureArrowColor.cgColor)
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
        
    public static func editThemeIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListEditThemeIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/recake3zz5wvs3q"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func knobImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListKnob.rawValue, { theme in
            return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setShadow(offset: CGSize(width: 0.0, height: -3.0), blur: 12.0, color: UIColor(white: 0.0, alpha: 0.25).cgColor)
                context.setFillColor(UIColor.white.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 6.0, y: 6.0), size: CGSize(width: 28.0, height: 28.0)))
            })
        })
    }
    
    public static func blockAccentIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListBlockAccentIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/gq4ki5eq"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func blockDestructiveIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListBlockDestructiveIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/gq4ki5eq"), color: theme.list.itemDestructiveColor)
        })
    }
    
    public static func addDeviceIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddDeviceIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func resetIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListResetIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/eqy3q4up"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func imageIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListImageIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Attach Menu/h442u4e6"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func cloudIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListCloudIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Attach Menu/gu4kiyu7"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func scanIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListScanIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/im4xrzi"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func addBoostsIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListAddBoostsIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Premium/k4zx77y"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func premiumIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListPremiumIcon.rawValue, { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), contextGenerator: { size, context in
                let bounds = CGRect(origin: .zero, size: size)
                context.clear(bounds)
                
                let image = UIImage(bundleImageName: "Item List/ktzjdd55lg65el3cxy")!
                context.clip(to: bounds, mask: image.cgImage!)
                
                let colorsArray: [CGColor] = [
                    UIColor(rgb: 0x6b93ff).cgColor,
                    UIColor(rgb: 0x6b93ff).cgColor,
                    UIColor(rgb: 0x8d77ff).cgColor,
                    UIColor(rgb: 0xb56eec).cgColor,
                    UIColor(rgb: 0xb56eec).cgColor
                ]
                var locations: [CGFloat] = [0.0, 0.3, 0.5, 0.7, 1.0]
                let gradient = CGGradient(colorsSpace: deviceColorSpace, colors: colorsArray as CFArray, locations: &locations)!

                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: size.height), options: CGGradientDrawingOptions())
            })
        })
    }
    
    public static func cornersImage(_ theme: Totetudes, top: Bool, bottom: Bool, glass: Bool = false) -> UIImage? {
        if !top && !bottom {
            return nil
        }
        let key: Malaros
        if top && bottom {
            key = glass ? Malaros.itemListCornersBothGlass : Malaros.itemListCornersBoth
        } else if top {
            key = glass ? Malaros.itemListCornersTopGlass : Malaros.itemListCornersTop
        } else {
            key = glass ? Malaros.itemListCornersBottomGlass : Malaros.itemListCornersBottom
        }
        return theme.image(key.rawValue, { theme in
            return generateImage(CGSize(width: 56.0, height: 56.0), rotatedContext: { (size, context) in
                let bounds = CGRect(origin: CGPoint(), size: size)
                context.setFillColor(theme.list.blocksBackgroundColor.cgColor)
                context.fill(bounds)
                
                context.setBlendMode(.clear)
                
                var corners: UIRectCorner = []
                if top {
                    corners.insert(.topLeft)
                    corners.insert(.topRight)
                }
                if bottom {
                    corners.insert(.bottomLeft)
                    corners.insert(.bottomRight)
                }
                let cornerRadius: CGFloat = glass ? 26.0 : 11.0
                let path = UIBezierPath(roundedRect: bounds, byRoundingCorners: corners, cornerRadii: CGSize(width: cornerRadius, height: cornerRadius))
                context.addPath(path.cgPath)
                context.fillPath()
            })?.stretchableImage(withLeftCapWidth: 28, topCapHeight: 28)
        })
    }
    
    public static func uploadToneIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.uploadToneIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/26lzkftz4knfrhmz"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func topicArrowDescriptionIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListTopicArrowIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/auxxf3bckgzhvsrkccuzavq"), color: theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func statsReactionsIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.statsReactionsIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chart/tycq2bczzztvu6a"), color: theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func statsForwardsIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.statsForwardsIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chart/k6h52rwjvvvp4"), color: theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func sharedLinkIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.sharedLinkIcon.rawValue, { theme in
            return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
                UIGraphicsPushContext(context)
                defer {
                    UIGraphicsPopContext()
                }
                
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.list.itemCheckColors.fillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.list.itemCheckColors.foregroundColor) {
                    image.draw(at: CGPoint(x: floor((size.width - image.size.width) * 0.5), y: floor((size.height - image.size.height) * 0.5)))
                }
            })
        })
    }
    
    public static func hideIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.hideIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/Archive/lcb4ax7awzvoq"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func peerStatusLockedImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.peerStatusLockedImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Stickers/t4gq2c2b5ntvoya"), color: theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func expandDownArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.expandDownArrowImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/sh6viakjcxsnkmk5f3py4nznd7na4vj6twdomizhbcy424wr7zriu"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func expandSmallDownArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.expandSmallDownArrowImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/tfevkzdhw7outbr7azsk72zwvlakcnu5nwvhkeycepcymu3jme"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func itemListRoundTopupIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListRoundTopupIcon.rawValue, { theme in
            return generateImage(CGSize(width: 16.0, height: 18.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.translateBy(x: 0.0, y: 2.0 - UIScreenPixel)
                context.setFillColor(theme.list.itemCheckColors.foregroundColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.width)))
                
                context.setBlendMode(.clear)
                context.addPath(CGPath(roundedRect: CGRect(x: 7.0, y: 3.0, width: 2.0, height: 10.0), cornerWidth: 1.0, cornerHeight: 1.0, transform: nil))
                context.addPath(CGPath(roundedRect: CGRect(x: 3.0, y: 7.0, width: 10.0, height: 2.0), cornerWidth: 1.0, cornerHeight: 1.0, transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func itemListRoundWithdrawIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListRoundWithdrawIcon.rawValue, { theme in
            return generateImage(CGSize(width: 16.0, height: 18.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.translateBy(x: 0.0, y: 2.0 - UIScreenPixel)
                context.setFillColor(theme.list.itemCheckColors.foregroundColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.width)))
                
                context.setBlendMode(.clear)
                context.addPath(CGPath(roundedRect: CGRect(x: 3.0, y: 7.0, width: 10.0, height: 2.0), cornerWidth: 1.0, cornerHeight: 1.0, transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func itemListStatsIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.itemListStatsIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Premium/Stars/euqkuy4i"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
}
