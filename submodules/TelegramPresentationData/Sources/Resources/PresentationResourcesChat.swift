import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import AppBundle

private func generateLineImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 2.0, height: 3.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: CGSize(width: 2.0, height: 2.0)))
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: 1.0), size: CGSize(width: 2.0, height: 2.0)))
    })?.stretchableImage(withLeftCapWidth: 0, topCapHeight: 1)
}

private func generateInstantVideoBackground(fillColor: UIColor, strokeColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 214.0, height: 214.0), rotatedContext: { size, context in
        let lineWidth: CGFloat = 0.5
        
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.setFillColor(strokeColor.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        context.setFillColor(fillColor.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: lineWidth, y: lineWidth), size: CGSize(width: size.width - lineWidth * 2.0, height: size.height - lineWidth * 2.0)))
    })
}

private func generateActionPhotoBackground(fillColor: UIColor, strokeColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 214.0, height: 214.0), rotatedContext: { size, context in
        let lineWidth: CGFloat = 0.5
        let cornerRadius: CGFloat = 16.0
        
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.setFillColor(strokeColor.cgColor)
        let strokePath = UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: cornerRadius)
        context.addPath(strokePath.cgPath)
        context.fillPath()
        context.setFillColor(fillColor.cgColor)
        let fillPath = UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: lineWidth, y: lineWidth), size: CGSize(width: size.width - lineWidth * 2.0, height: size.height - lineWidth * 2.0)), cornerRadius: cornerRadius)
        context.addPath(fillPath.cgPath)
        context.fillPath()
    })
}

private func generateInputPanelButtonStrokeImage(color: UIColor, offset: CGFloat) -> UIImage? {
    let radius: CGFloat = 4.0
    return generateImage(CGSize(width: radius * 2.0 + 1.0, height: radius * 2.0 + 1.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        var path = UIBezierPath(roundedRect: CGRect(origin: .zero, size: CGSize(width: size.width, height: size.height)), cornerRadius: radius)
        context.addPath(path.cgPath)
        context.setFillColor(color.cgColor)
        context.fillPath()
        path = UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: 0.0, y: offset), size: CGSize(width: size.width, height: size.height)), cornerRadius: radius)
        context.setBlendMode(.clear)
        context.addPath(path.cgPath)
        context.fillPath()
    })?.stretchableImage(withLeftCapWidth: Int(radius), topCapHeight: Int(radius))
}

public struct Vanitefot {
    public static func chatTitleLockIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatTitleLockIcon.rawValue, { theme in
            return generateImage(CGSize(width: 9.0, height: 13.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.translateBy(x: 0.0, y: 1.0)
                
                context.setFillColor(theme.rootController.navigationBar.primaryTextColor.cgColor)
                context.setStrokeColor(theme.rootController.navigationBar.primaryTextColor.cgColor)
                context.setLineWidth(1.32)
                
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bb23a9112276f)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b58eaa99de27f)
            })
        })
    }
    
    public static func chatPanelLockIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatPanelLockIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/km6igggn3pm4aiaybcba"), color: theme.rootController.navigationBar.controlColor)
        })
    }
    
    public static func chatPanelBoostIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatPanelBoostIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Premium/iu3jih7v67jmubyvakaa"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatTitleMuteIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatTitleMuteIcon.rawValue, { theme in
            return generateImage(CGSize(width: 9.0, height: 9.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.navigationBar.controlColor.cgColor)
                
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b89ffa34a9256)
            })
        })
    }
    
    public static func principalGraphics(theme: Totetudes, wallpaper: Berubiga, bubbleCorners: Nazeko) -> Pikulu {
        let hasWallpaper = !wallpaper.isEmpty
        return theme.object(Kelitep.chatPrincipalThemeEssentialGraphics(hasWallpaper: hasWallpaper, bubbleCorners: bubbleCorners), { theme in
            return Pikulu(presentationTheme: theme, wallpaper: wallpaper, preview: theme.preview, bubbleCorners: bubbleCorners)
        }) as! Pikulu
    }
    
    public static func additionalGraphics(_ theme: Totetudes, wallpaper: Berubiga, bubbleCorners: Nazeko) -> Tonalisa {
        let key: Kelitep = .chatPrincipalThemeAdditionalGraphics(isCustomWallpaper: !wallpaper.isBuiltin, bubbleCorners: bubbleCorners)
        return theme.object(key, { theme in
            return Tonalisa(theme.chat, wallpaper: wallpaper, bubbleCorners: bubbleCorners)
        }) as! Tonalisa
    }
    
    public static func chatBubbleVerticalLineImage(color: UIColor) -> UIImage? {
        return generateLineImage(color: color)
    }
    
    public static func chatBubbleVerticalLineIncomingImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleVerticalLineIncomingImage.rawValue, { theme in
            return generateLineImage(color: theme.chat.message.incoming.accentTextColor)
        })
    }
    
    public static func chatBubbleVerticalLineOutgoingImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleVerticalLineOutgoingImage.rawValue, { theme in
            return generateLineImage(color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatBubbleArrowImage(color: UIColor) -> UIImage? {
        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/jtszlbvrl2i6sptcu4"), color: color)
    }
    
    public static func chatBubbleArrowFreeImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleArrowFreeImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/jtszlbvrl2i6sptcu4"), color: UIColor(white: 1.0, alpha: 0.4))
        })
    }
    
    public static func chatBubbleArrowIncomingImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleArrowIncomingImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/jtszlbvrl2i6sptcu4"), color: theme.chat.message.incoming.accentTextColor.withAlphaComponent(0.3))
        })
    }
    
    public static func chatBubbleArrowOutgoingImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleArrowOutgoingImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/jtszlbvrl2i6sptcu4"), color: theme.chat.message.outgoing.accentTextColor.withAlphaComponent(0.3))
        })
    }
    
    public static func chatBubbleConsumableContentIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleConsumableContentIncomingIcon.rawValue, { theme in
            return generateFilledCircleImage(diameter: 4.0, color: theme.chat.message.incoming.accentTextColor)
        })
    }
    
    public static func chatBubbleConsumableContentOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleConsumableContentOutgoingIcon.rawValue, { theme in
            return generateFilledCircleImage(diameter: 4.0, color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatMediaConsumableContentIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMediaConsumableContentIcon.rawValue, { theme in
            return generateFilledCircleImage(diameter: 4.0, color: theme.chat.message.mediaDateAndStatusTextColor)
        })
    }
        
    public static func chatInstantVideoBackgroundImage(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatInstantVideoWithoutWallpaperBackgroundImage : Malaros.chatInstantVideoWithWallpaperBackgroundImage
        return theme.image(key.rawValue, { theme in
            return generateInstantVideoBackground(fillColor: theme.chat.message.freeform.withWallpaper.fill[0], strokeColor: theme.chat.message.freeform.withWallpaper.stroke)
        })
    }
    
    public static func chatActionPhotoBackgroundImage(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatActionPhotoWithoutWallpaperBackgroundImage : Malaros.chatActionPhotoWithWallpaperBackgroundImage
        return theme.image(key.rawValue, { theme in
            return generateActionPhotoBackground(fillColor: theme.chat.message.freeform.withWallpaper.fill[0], strokeColor: theme.chat.message.freeform.withWallpaper.stroke)
        })
    }
    
    public static func chatUnreadBarBackgroundImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatUnreadBarBackgroundImage.rawValue, { theme in
            return generateImage(CGSize(width: 1.0, height: 8.0), contextGenerator: { size, context -> Void in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.serviceMessage.unreadBarStrokeColor.cgColor)
                context.fill(CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: UIScreenPixel)))
                context.fill(CGRect(origin: CGPoint(x: 0.0, y: size.height - UIScreenPixel), size: CGSize(width: size.width, height: UIScreenPixel)))
                context.setFillColor(theme.chat.serviceMessage.unreadBarFillColor.cgColor)
                context.fill(CGRect(x: 0.0, y: UIScreenPixel, width: size.width, height: size.height - UIScreenPixel - UIScreenPixel))
            })?.stretchableImage(withLeftCapWidth: 1, topCapHeight: 4)
        })
    }
    
    public static func chatInfoItemBackgroundImageWithoutWallpaper(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInfoItemBackgroundImageWithoutWallpaper.rawValue, { theme in
            return messageSingleBubbleLikeImage(fillColor: theme.chat.message.incoming.bubble.withoutWallpaper.fill[0], strokeColor: theme.chat.message.incoming.bubble.withoutWallpaper.stroke)
        })
    }
    
    public static func chatInfoItemBackgroundImage(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatInfoItemBackgroundImageWithoutWallpaper : Malaros.chatInfoItemBackgroundImageWithWallpaper
        return theme.image(key.rawValue, { theme in
            let components: Boveso = wallpaper ? theme.chat.message.incoming.bubble.withWallpaper : theme.chat.message.incoming.bubble.withoutWallpaper
            return messageSingleBubbleLikeImage(fillColor: components.fill[0], strokeColor: components.stroke)
        })
    }
    
    public static func chatInputPanelCloseIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelCloseIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setBlendMode(.copy)
                context.setStrokeColor(theme.chat.inputPanel.panelControlAccentColor.cgColor)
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
    
    public static func chatInputPanelPinnedListIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelPinnedListIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/2khjof354kbf5aei"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputPanelEncircledCloseIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelEncircledCloseIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/dlk3yygfwhfals5zzle442srtxfxgokx"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func chatInputPanelVerticalSeparatorLineImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelVerticalSeparatorLineImage.rawValue, { theme in
            return generateVerticallyStretchableFilledCircleImage(radius: 1.0, color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputPanelForwardIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelForwardIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/ilxynfnvl22nel3cxy"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputPanelReplyIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelReplyIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/tycryc2u5zvvwzi"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputPanelEditIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelEditIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/kscmmrpbxrq6g"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputPanelWebpageIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelWebpageIconImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/kpsznevvjo25el3cxy"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputMediaPanelAddPackButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputMediaPanelAddPackButtonImage.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 28.0, color: theme.chat.inputPanel.panelControlAccentColor, strokeColor: nil, strokeWidth: 1.0, backgroundColor: nil)
        })
    }
    
    public static func chatInputMediaPanelAddedPackButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputMediaPanelAddedPackButtonImage.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 28.0, color: theme.list.itemCheckColors.fillColor.withAlphaComponent(0.08), strokeColor: nil, strokeWidth: 1.0, backgroundColor: nil)
        })
    }
    
    public static func chatInputMediaPanelGridSetupImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputMediaPanelGridSetupImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/h2u54adclydhhj4h7nodw"), color: theme.chat.inputMediaPanel.panelIconColor.withAlphaComponent(0.65))
        })
    }
    
    public static func chatInputMediaPanelGridDismissImage(_ theme: Totetudes, color: UIColor) -> UIImage? {
        return theme.image(Kelitep.chatInputMediaPanelGridDismissImage(color: color.argb), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/jzlrrxwco7xujjroyktolskl"), color: color)
        })
    }
    
    public static func chatInputButtonPanelButtonHighlightImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputButtonPanelButtonHighlightImage.rawValue, { theme in
            return generateInputPanelButtonStrokeImage(color: theme.chat.inputButtonPanel.buttonHighlightColor, offset: -1.0)
        })
    }
    
    public static func chatInputButtonPanelButtonShadowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputButtonPanelButtonShadowImage.rawValue, { theme in
            return generateInputPanelButtonStrokeImage(color: theme.chat.inputButtonPanel.buttonStrokeColor, offset: 1.0)
        })
    }
    
    public static func chatInputTextFieldBackgroundImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldBackgroundImage.rawValue, { theme in
            let diameter: CGFloat = 35.0
            UIGraphicsBeginImageContextWithOptions(CGSize(width: diameter, height: diameter), false, 0.0)
            let context = UIGraphicsGetCurrentContext()!
            context.setFillColor(theme.chat.inputPanel.panelBackgroundColor.cgColor)
            context.fill(CGRect(x: 0.0, y: 0.0, width: diameter, height: diameter))
            
            context.setBlendMode(.clear)
            context.setFillColor(UIColor.clear.cgColor)
            context.fillEllipse(in: CGRect(x: 0.0, y: 0.0, width: diameter, height: diameter))
            context.setBlendMode(.normal)
            context.setStrokeColor(theme.chat.inputPanel.inputStrokeColor.cgColor)
            let strokeWidth: CGFloat = 0.5
            context.setLineWidth(strokeWidth)
            context.strokeEllipse(in: CGRect(x: strokeWidth / 2.0, y: strokeWidth / 2.0, width: diameter - strokeWidth, height: diameter - strokeWidth))
            let image = UIGraphicsGetImageFromCurrentImageContext()!.stretchableImage(withLeftCapWidth: Int(diameter / 2.0), topCapHeight: Int(diameter / 2.0))
            UIGraphicsEndImageContext()
            
            return image
        })
    }
    
    public static func chatInputTextFieldClearImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldClearImage.rawValue, { theme in
            return generateImage(CGSize(width: 14.0, height: 14.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor.white.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                context.setStrokeColor(UIColor.clear.cgColor)
                context.setBlendMode(.copy)
                
                context.setLineWidth(1.5)
                context.setLineCap(.round)
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.rotate(by: CGFloat.pi / 4.0)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                
                let lineHeight: CGFloat = 7.0
                
                context.beginPath()
                context.move(to: CGPoint(x: size.width / 2.0, y: (size.width - lineHeight) / 2.0))
                context.addLine(to: CGPoint(x: size.width / 2.0, y: (size.width - lineHeight) / 2.0 + lineHeight))
                context.strokePath()
                
                context.beginPath()
                context.move(to: CGPoint(x: (size.width - lineHeight) / 2.0, y: size.width / 2.0))
                context.addLine(to: CGPoint(x: (size.width - lineHeight) / 2.0 + lineHeight, y: size.width / 2.0))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputPanelSendButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelSendButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.inputPanel.actionControlFillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                context.setStrokeColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setFillColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                context.translateBy(x: -UIScreenPixel, y: 0.0)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b7b084d758dc0)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b469a0a1eace1)
            })
        })
    }
    
    public static func chatInputPanelSendIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelSendIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 34.0, height: 34.0), rotatedContext: { size, context in
                UIGraphicsPushContext(context)
                defer {
                    UIGraphicsPopContext()
                }
                
                context.clear(CGRect(origin: CGPoint(), size: size))
                let color: UIColor
                if [.day, .night].contains(theme.referenceTheme.baseTheme) && !theme.chat.message.outgoing.bubble.withWallpaper.hasSingleFillColor {
                    color = telenokForeground(onFill: theme.chat.inputPanel.actionControlFillColor)
                } else {
                    color = theme.chat.inputPanel.actionControlForegroundColor
                }
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ikc4cvpbxrq6g"), color: color) {
                    image.draw(in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - image.size.width) * 0.5), y: floorToScreenPixels((size.height - image.size.height) * 0.5)), size: image.size))
                }
            })
        })
    }
    
    public static func chatInputPanelApplyButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelApplyButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.inputPanel.actionControlFillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                context.setStrokeColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setFillColor(theme.chat.inputPanel.actionControlForegroundColor.cgColor)
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bb5ceb6304373)
            })
        })
    }
    
    public static func chatInputPanelApplyIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelApplyIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                let color: UIColor
                if [.day, .night].contains(theme.referenceTheme.baseTheme) && !theme.chat.message.outgoing.bubble.withWallpaper.hasSingleFillColor {
                    color = telenokForeground(onFill: theme.chat.inputPanel.actionControlFillColor)
                } else {
                    color = theme.chat.inputPanel.actionControlForegroundColor
                }
                context.setStrokeColor(color.cgColor)
                context.setFillColor(color.cgColor)
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bb5ceb6304373)
            })
        })
    }
    
    public static func chatInputPanelScheduleButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelScheduleButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.inputPanel.actionControlFillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                let imageRect = CGRect(origin: CGPoint(), size: size)
                context.translateBy(x: imageRect.midX, y: imageRect.midY)
                context.scaleBy(x: 1.0, y: -1.0)
                context.translateBy(x: -imageRect.midX, y: -imageRect.midY)
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/kq5jgcpfyhlm4iaybcba"), color: theme.chat.inputPanel.actionControlForegroundColor) {
                    context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - image.size.width) / 2.0), y: floorToScreenPixels((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })
        })
    }
    
    public static func chatInputPanelScheduleIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelScheduleIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 33.0, height: 33.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                let imageRect = CGRect(origin: CGPoint(), size: size)
                context.translateBy(x: imageRect.midX, y: imageRect.midY)
                context.scaleBy(x: 1.0, y: -1.0)
                context.translateBy(x: -imageRect.midX, y: -imageRect.midY)
                
                let color: UIColor
                if [.day, .night].contains(theme.referenceTheme.baseTheme) && !theme.chat.message.outgoing.bubble.withWallpaper.hasSingleFillColor {
                    color = telenokForeground(onFill: theme.chat.inputPanel.actionControlFillColor)
                } else {
                    color = theme.chat.inputPanel.actionControlForegroundColor
                }
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/kq5jgcpfyhlm4iaybcba"), color: color) {
                    context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - image.size.width) / 2.0), y: floorToScreenPixels((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })
        })
    }
    
    public static func chatInputPanelVoiceButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelVoiceButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/darw32ympgrxvsrnggszcxi"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func chatInputPanelVideoButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelVideoButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/qubqgcl3zzwfcza"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func chatInputPanelVoiceActiveButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelVoiceActiveButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/darw32ympgrxvsrnggszcxi"), color: theme.chat.inputPanel.mediaRecordingControl.activeIconColor)
        })
    }
    
    public static func chatInputPanelVideoActiveButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelVideoActiveButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/qubqgcl3zzwfcza"), color: theme.chat.inputPanel.mediaRecordingControl.activeIconColor)
        })
    }
    
    public static func chatInputPanelAttachmentButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelAttachmentButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/darw32yams2gtrrvgsxzcta"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputPanelEditAttachmentButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelEditAttachmentButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/rh24eflgpojq"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputPanelExpandButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelExpandButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ibdb5vgdm3werijz7ca7nu2r"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputPanelMediaRecordingDotImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelMediaRecordingDotImage.rawValue, { theme in
            return generateFilledCircleImage(diameter: 9.0, color: theme.chat.inputPanel.mediaRecordingDotColor)
        })
    }
    
    public static func chatInputPanelMediaRecordingCancelArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputPanelMediaRecordingCancelArrowImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/eyw5bwsywxbeigwobg7c2z2d3ot64ncw4lvohsqt"), color: theme.chat.inputPanel.panelControlColor)
        })
    }
    
    public static func chatInputTextFieldStickersImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldStickersImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/kw6usettsgw6erdwybvointeka7gt2ycjy"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldInputButtonsImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldInputButtonsImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ey55pvsestefkdhvb24c2slozk6pse2p27wp5syx"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldCommandsImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldCommandsImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/kw6usettsgw6erdwybvoijt7kqyghyaujy"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldSilentPostOnImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldSilentPostOnImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ey55pvsestefkdhvb24c2u3j22wogjlkztv6l2qk"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldSilentPostOffImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldSilentPostOffImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/z4pw2v3utlhutqrv5wax664rwioilfwulxa6lkft2m"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldSuggestPostImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldSuggestPostImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/gtm73txx5omm7urxm2fupdvcxez3aco6b4q6asq"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldKeyboardImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldKeyboardImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/kw6usettsgw6erdwybvoiltvia7w33ycle"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldTimerImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldTimerImage.rawValue, { theme in
            if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/ttkazibzwkxnskjqxhp5r3r5dqbau"), color: .white) {
                return generateImage(CGSize(width: image.size.width, height: image.size.height + 1.0), contextGenerator: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: 0.0, y: 2.0), size: image.size))
                })?.withRenderingMode(.alwaysTemplate)
            } else {
                return nil
            }
        })
    }
    
    public static func chatInputTextFieldScheduleImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldScheduleImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/kw6usettsgw6erdwybvointtke4gn6y4la"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatInputTextFieldGiftImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputTextFieldGiftImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Text/v5gy2tfurdvvbogy3n3bwkvyfzyq"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryNavigationButtonBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryNavigationButtonBackground.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setLineWidth(0.5)
                context.setStrokeColor(theme.chat.historyNavigation.strokeColor.cgColor)
                context.strokeEllipse(in: CGRect(origin: CGPoint(x: 0.25, y: 0.25), size: CGSize(width: size.width - 0.5, height: size.height - 0.5)))
            })
        })
    }
    
    public static func chatHistoryNavigationButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryNavigationButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setStrokeColor(UIColor.white.cgColor)
                context.setLineWidth(1.5)
                
                let position = CGPoint(x: 9.0 - 0.5, y: 23.0)
                context.move(to: CGPoint(x: position.x + 1.0, y: position.y - 1.0))
                context.addLine(to: CGPoint(x: position.x + 10.0, y: position.y - 10.0))
                context.addLine(to: CGPoint(x: position.x + 19.0, y: position.y - 1.0))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryNavigationUpButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryNavigationUpButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setStrokeColor(UIColor.white.cgColor)
                context.setLineWidth(1.5)
                
                context.translateBy(x: size.width * 0.5, y: size.height * 0.5)
                context.scaleBy(x: 1.0, y: -1.0)
                context.translateBy(x: -size.width * 0.5, y: -size.height * 0.5)
                let position = CGPoint(x: 9.0 - 0.5, y: 24.0)
                context.move(to: CGPoint(x: position.x + 1.0, y: position.y - 1.0))
                context.addLine(to: CGPoint(x: position.x + 10.0, y: position.y - 10.0))
                context.addLine(to: CGPoint(x: position.x + 19.0, y: position.y - 1.0))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryMentionsButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryMentionsButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/splbtlbnuc244baws7k5rtr5dyeqw"), color: UIColor.white), let cgImage = image.cgImage {
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryReactionsButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryReactionsButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/xgcyw7xacyvqlianlpzfkehiqegkbti"), color: UIColor.white), let cgImage = image.cgImage {
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryPollVotesButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryPollVotesButtonImage.rawValue, { theme in
            return generateImage(CGSize(width: 38.0, height: 38.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/xgcyw7xacyvqlianlh4fqh6kq4l2xti"), color: UIColor.white), let cgImage = image.cgImage {
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatHistoryNavigationButtonBadgeImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatHistoryNavigationButtonBadgeImage.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 18.0, color: theme.chat.historyNavigation.badgeBackgroundColor, strokeColor: theme.chat.historyNavigation.badgeStrokeColor, strokeWidth: 1.0, backgroundColor: nil)
        })
    }
    
    public static func sharedMediaFileDownloadStartIcon(_ theme: Totetudes, generate: () -> UIImage?) -> UIImage? {
        return theme.image(Malaros.sharedMediaFileDownloadStartIcon.rawValue, { _ in
            return generate()
        })
    }
    
    public static func sharedMediaFileDownloadPauseIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.sharedMediaFileDownloadPauseIcon.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setStrokeColor(theme.list.itemAccentColor.cgColor)
                context.setLineWidth(1.67)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                
                context.translateBy(x: 2.0, y: 2.0)
                
                context.move(to: CGPoint(x: 0.0, y: 0.0))
                context.addLine(to: CGPoint(x: 8.0, y: 8.0))
                context.strokePath()
                
                context.move(to: CGPoint(x: 8.0, y: 0.0))
                context.addLine(to: CGPoint(x: 0.0, y: 8.0))
                context.strokePath()
            })
        })
    }
    
    public static func sharedMediaInstantViewIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.sharedMediaInstantViewIcon.rawValue, { theme in
            return generateImage(CGSize(width: 9.0, height: 12.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setFillColor(theme.list.itemAccentColor.cgColor)
                
                context.scaleBy(x: 0.3333, y: 0.3333)
                context.translateBy(x: -45.0, y: -44.0)
                
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.be875d63c39b8)
            })
        })
    }
    
    public static func chatInfoCallButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInfoCallButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/ygdjkfk26o5ehhes"), color: theme.list.itemAccentColor)
        })
    }
    
    public static func chatInstantMessageInfoBackgroundImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInstantMessageInfoBackgroundImage.rawValue, { theme in
            return generateImage(CGSize(width: 24.0, height: 24.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.message.mediaDateAndStatusFillColor.withAlphaComponent(0.3).cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
            })?.stretchableImage(withLeftCapWidth: 12, topCapHeight: 12)
        })
    }
    
    public static func chatInstantMessageMuteIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInstantMessageMuteIconImage.rawValue, { theme in
            return generateImage(CGSize(width: 24.0, height: 24.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/eoza2h3tuyexq7lazzup7i6b6q"), color: .white, backgroundColor: nil) {
                    context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size))
                }
            })
        })
    }
    
    public static func chatBubbleIncomingCallButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleIncomingCallButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/ygdjkfk26o5ehhes"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatBubbleOutgoingCallButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleOutgoingCallButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/ygdjkfk26o5ehhes"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatBubbleIncomingVideoCallButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleIncomingVideoCallButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/l5gblx7jlx6uliy7ysn7fskl"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatBubbleOutgoingVideoCallButtonImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleOutgoingVideoCallButtonImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/l5gblx7jlx6uliy7ysn7fskl"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatInputSearchPanelUpImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelUpImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/isio2rg4vnq6g"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputSearchPanelUpDisabledImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelUpDisabledImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/isio2rg4vnq6g"), color: theme.chat.inputPanel.panelControlDisabledColor)
        })
    }
    
    public static func chatInputSearchPanelDownImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelDownImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/y2ei4f226o5ehhes"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputSearchPanelDownDisabledImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelDownDisabledImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/y2ei4f226o5ehhes"), color: theme.chat.inputPanel.panelControlDisabledColor)
        })
    }
    
    public static func chatInputSearchPanelCalendarImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelCalendarImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/kka4gvggxnx76"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
    
    public static func chatInputSearchPanelMembersImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatInputSearchPanelMembersImage.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Search/s3256g3cnkcq"), color: theme.chat.inputPanel.panelControlAccentColor)
        })
    }
        
    public static func chatMessageAttachedContentButtonIncoming(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIncoming.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 16.0, color: nil, strokeColor: theme.chat.message.incoming.accentControlColor, strokeWidth: 1.0, backgroundColor: nil)
        })
    }
    
    public static func chatMessageAttachedContentHighlightedButtonIncoming(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentHighlightedButtonIncoming.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 16.0, color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentButtonOutgoing(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonOutgoing.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 16.0, color: nil, strokeColor: theme.chat.message.outgoing.accentControlColor, strokeWidth: 1.0, backgroundColor: nil)
        })
    }
    
    public static func chatMessageAttachedContentHighlightedButtonOutgoing(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentHighlightedButtonOutgoing.rawValue, { theme in
            return generateStretchableFilledCircleImage(diameter: 16.0, color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentButtonIconInstantIncoming(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconInstantIncoming.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/z4ehuu3eqhcv76at4cnhirums4lzrfxfltdnrbf23m"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentHighlightedButtonIconInstantIncoming(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatMessageAttachedContentHighlightedButtonIconInstantIncomingWithoutWallpaper : Malaros.chatMessageAttachedContentHighlightedButtonIconInstantIncomingWithWallpaper
        return theme.image(key.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/z4ehuu3eqhcv76at4cnhirums4lzrfxfltdnrbf23m"), color: bubbleColorComponents(theme: theme, incoming: true, wallpaper: wallpaper).fill[0])
        })
    }
    
    public static func chatMessageAttachedContentButtonIconInstantOutgoing(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconInstantOutgoing.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/z4ehuu3eqhcv76at4cnhirums4lzrfxfltdnrbf23m"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentHighlightedButtonIconInstantOutgoing(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatMessageAttachedContentHighlightedButtonIconInstantOutgoingWithoutWallpaper : Malaros.chatMessageAttachedContentHighlightedButtonIconInstantOutgoingWithWallpaper
        return theme.image(key.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/z4ehuu3eqhcv76at4cnhirums4lzrfxfltdnrbf23m"), color: bubbleColorComponents(theme: theme, incoming: false, wallpaper: wallpaper).fill[0])
        })
    }
    
    public static func chatMessageAttachedContentButtonIconLinkIncoming(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconLinkIncoming.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/th74mnloo2oq"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
        
    public static func chatMessageAttachedContentHighlightedButtonIconLinkIncoming(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatMessageAttachedContentHighlightedButtonIconLinkIncomingWithoutWallpaper : Malaros.chatMessageAttachedContentHighlightedButtonIconLinkIncomingWithWallpaper
        return theme.image(key.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/th74mnloo2oq"), color: bubbleColorComponents(theme: theme, incoming: true, wallpaper: wallpaper).fill[0])
        })
    }
    
    public static func chatMessageAttachedContentButtonIconBidIncoming(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconBidIncoming.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Premium/Auction/koe4wywfxzroc"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentButtonIconLinkOutgoing(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconLinkOutgoing.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/th74mnloo2oq"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatMessageAttachedContentHighlightedButtonIconLinkOutgoing(_ theme: Totetudes, wallpaper: Bool) -> UIImage? {
        let key: Malaros = !wallpaper ? Malaros.chatMessageAttachedContentHighlightedButtonIconLinkOutgoingWithoutWallpaper : Malaros.chatMessageAttachedContentHighlightedButtonIconLinkOutgoingWithWallpaper
        return theme.image(key.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/th74mnloo2oq"), color: bubbleColorComponents(theme: theme, incoming: false, wallpaper: wallpaper).fill[0])
        })
    }
    
    public static func chatMessageAttachedContentButtonIconBidOutgoing(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatMessageAttachedContentButtonIconBidOutgoing.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Premium/Auction/koe4wywfxzroc"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatBubbleReplyThumbnailPlayImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleReplyThumbnailPlayImage.rawValue, { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor(white: 0.0, alpha: 0.5).cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                let diameter = size.width
                
                context.setFillColor(UIColor(white: 1.0, alpha: 1.0).cgColor)
                
                context.translateBy(x: -2.0, y: -1.0)
                
                let size = CGSize(width: 10.0, height: 13.0)
                context.translateBy(x: (diameter - size.width) / 2.0 + 1.5, y: (diameter - size.height) / 2.0)
                
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: 0.4, y: 0.4)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5882a3076588)
                context.fillPath()
                
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: 1.0 / 0.4, y: 1.0 / 0.4)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                
                context.translateBy(x: -(diameter - size.width) / 2.0 - 1.5, y: -(diameter - size.height) / 2.0)
            })
        })
    }
    
    public static func chatCommandPanelArrowImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatCommandPanelArrowImage.rawValue, { theme in
            return generateImage(CGSize(width: 11.0, height: 11.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: 1.0, y: -1.0)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                
                context.setStrokeColor(theme.list.disclosureArrowColor.cgColor)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                context.setLineWidth(2.0)
                context.setLineJoin(.round)
                
                context.beginPath()
                context.move(to: CGPoint(x: 1.0, y: 2.0))
                context.addLine(to: CGPoint(x: 1.0, y: 10.0))
                context.addLine(to: CGPoint(x: 9.0, y: 10.0))
                context.strokePath()
                
                context.beginPath()
                context.move(to: CGPoint(x: 1.0, y: 10.0))
                context.addLine(to: CGPoint(x: 10.0, y: 1.0))
                context.strokePath()
            })
        })
    }
    
    public static func chatBubbleFileCloudFetchMediaIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleFileCloudFetchMediaIcon.rawValue, { theme in
            guard let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/c4uw5yacpsxx3qi3hs7jyua"), color: theme.chat.message.mediaOverlayControlColors.foregroundColor) else {
                return nil
            }
            return generateImage(image.size, contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.draw(image.cgImage!, in: CGRect(origin: CGPoint(x: 0.0, y: -1.0), size: image.size))
            })
        })
    }
    
    public static func chatBubbleFileCloudFetchIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleFileCloudFetchIncomingIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/c4uw5yacpsxx3qi3hs7jyua"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatBubbleFileCloudFetchOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleFileCloudFetchOutgoingIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/c4uw5yacpsxx3qi3hs7jyua"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatBubbleFileCloudFetchedIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleFileCloudFetchedIncomingIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/fs2redsruqjfw4cczzz5dpwq6u"), color: theme.chat.message.incoming.accentControlColor)
        })
    }
    
    public static func chatBubbleFileCloudFetchedOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleFileCloudFetchedOutgoingIcon.rawValue, { theme in
            generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/fs2redsruqjfw4cczzz5dpwq6u"), color: theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatBubbleDeliveryFailedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleDeliveryFailedIcon.rawValue, { theme in
            return generateImage(CGSize(width: 22.0, height: 22.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chat.message.deliveryFailedColors.fillColor.cgColor)
                context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
                
                context.scaleBy(x: 0.3333, y: 0.3333)
                
                context.setFillColor(theme.chat.message.deliveryFailedColors.foregroundColor.cgColor)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b2340379826eb)
            })
        })
    }
                
    public static func chatOutgoingFullCheck(_ theme: Totetudes, size: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatOutgoingFullCheck(size), { _ in
            return generateCheckImage(partial: false, color: theme.chat.message.outgoingCheckColor, width: size)
        })
    }
    
    public static func chatOutgoingPartialCheck(_ theme: Totetudes, size: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatOutgoingPartialCheck(size), { _ in
            return generateCheckImage(partial: true, color: theme.chat.message.outgoingCheckColor, width: size)
        })
    }
    
    public static func chatMediaFullCheck(_ theme: Totetudes, size: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatMediaFullCheck(size), { _ in
            return generateCheckImage(partial: false, color: .white, width: size)
        })
    }
    
    public static func chatMediaPartialCheck(_ theme: Totetudes, size: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatMediaPartialCheck(size), { _ in
            return generateCheckImage(partial: true, color: .white, width: size)
        })
    }
    
    public static func chatFreeFullCheck(_ theme: Totetudes, size: CGFloat, isDefaultWallpaper: Bool) -> UIImage? {
        return theme.image(Kelitep.chatFreeFullCheck(size, isDefaultWallpaper), { _ in
            let color = isDefaultWallpaper ? theme.chat.serviceMessage.components.withDefaultWallpaper.primaryText : theme.chat.serviceMessage.components.withCustomWallpaper.primaryText
            return generateCheckImage(partial: false, color: color, width: size)
        })
    }
    
    public static func chatFreePartialCheck(_ theme: Totetudes, size: CGFloat, isDefaultWallpaper: Bool) -> UIImage? {
        return theme.image(Kelitep.chatFreePartialCheck(size, isDefaultWallpaper), { _ in
            let color = isDefaultWallpaper ? theme.chat.serviceMessage.components.withDefaultWallpaper.primaryText : theme.chat.serviceMessage.components.withCustomWallpaper.primaryText
            return generateCheckImage(partial: true, color: color, width: size)
        })
    }
    
    public static func chatBubbleMediaCorner(_ theme: Totetudes, incoming: Bool, mainRadius: CGFloat, inset: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatBubbleMediaCorner(incoming: incoming, mainRadius: mainRadius, inset: inset), { _ in
            return mediaBubbleCornerImage(incoming: incoming, radius: mainRadius, inset: inset)
        })
    }
    
    public static func chatBubbleLamp(_ theme: Totetudes, incoming: Bool) -> UIImage? {
        return theme.image(Kelitep.chatBubbleLamp(incoming: incoming), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/lq5xj6y"), color: incoming ? theme.chat.message.incoming.accentControlColor : theme.chat.message.outgoing.accentControlColor)
        })
    }
    
    public static func chatPsaInfo(_ theme: Totetudes, color: UInt32) -> UIImage? {
        return theme.image(Kelitep.chatPsaInfo(color: color), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ick4uqw4wzq6g"), color: UIColor(rgb: color))
        })
    }
    
    public static func chatMessageCommentsIcon(_ theme: Totetudes, incoming: Bool) -> UIImage? {
        return theme.image(Kelitep.chatMessageCommentsIcon(incoming: incoming), { theme in
            let messageTheme = incoming ? theme.chat.message.incoming : theme.chat.message.outgoing
            
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/cm2wbzznowbwpsbqhssiwsy"), color: messageTheme.accentTextColor)
        })
    }
    
    public static func chatMessageRepliesIcon(_ theme: Totetudes, incoming: Bool) -> UIImage? {
        return theme.image(Kelitep.chatMessageRepliesIcon(incoming: incoming), { theme in
            let messageTheme = incoming ? theme.chat.message.incoming : theme.chat.message.outgoing
            
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/hoxnkbs5lyqghj5c6flcm"), color: messageTheme.accentTextColor)
        })
    }
    
    public static func chatMessageCommentsArrowIcon(_ theme: Totetudes, incoming: Bool) -> UIImage? {
        return theme.image(Kelitep.chatMessageCommentsArrowIcon(incoming: incoming), { theme in
            let messageTheme = incoming ? theme.chat.message.incoming : theme.chat.message.outgoing
            
            return generateTintedImage(image: UIImage(bundleImageName: "Item List/jvgafwpkohxvzpjy6co7jsks"), color: messageTheme.accentTextColor)
        })
    }
    
    public static func chatMessageCommentsUnreadDotIcon(_ theme: Totetudes, incoming: Bool) -> UIImage? {
        return theme.image(Kelitep.chatMessageCommentsUnreadDotIcon(incoming: incoming), { theme in
            let messageTheme = incoming ? theme.chat.message.incoming : theme.chat.message.outgoing
            
            return generateFilledCircleImage(diameter: 6.0, color: messageTheme.accentTextColor)
        })
    }
    
    public static func chatFreeCommentButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeCommentButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/j5lrjx6uppweljryyktolskl"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatFreeNavigateButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeNavigateButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/lk7vyhthqo3pk2kq5zqpsftrly4ex3i7km"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatFreeNavigateToThreadButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeNavigateToThreadButtonIcon.rawValue, { _ in
            return generateImage(CGSize(width: 8.0, height: 14.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setStrokeColor(bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper).cgColor)
                context.setLineWidth(1.66)
                context.setLineCap(.round)
                context.setLineJoin(.round)
                context.beginPath()
                context.move(to: CGPoint(x: 1.0, y: 1.0))
                context.addLine(to: CGPoint(x: size.width - 1.0, y: size.height / 2.0))
                context.addLine(to: CGPoint(x: 1.0, y: size.height - 1.0))
                context.strokePath()
            })
        })
    }
    
    public static func chatFreeShareButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeShareButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/t4ea2fki5zvvwzi"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatFreeCloseButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeCloseButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/fkzngalsk4oxlmuh7nodw"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatFreeMoreButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeMoreButtonIcon.rawValue, { _ in
            return generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper).cgColor)
                
                let dotSize = CGSize(width: 3.0 + UIScreenPixel, height: 3.0 + UIScreenPixel)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: floorToScreenPixels((size.height - dotSize.height) / 2.0)), size: dotSize))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - dotSize.width) / 2.0), y: floorToScreenPixels((size.height - dotSize.height) / 2.0)), size: dotSize))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: size.width - dotSize.width, y: floorToScreenPixels((size.height - dotSize.height) / 2.0)), size: dotSize))
            })
        })
    }
    
    public static func chatFreeExpandButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeExpandButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/y6pysgdw4kdvjhes"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatFreeCollapseButtonIcon(_ theme: Totetudes, wallpaper: Berubiga) -> UIImage? {
        return theme.image(Malaros.chatFreeCollapseButtonIcon.rawValue, { _ in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/iq3joahayte44iaybcba"), color: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper))
        })
    }
    
    public static func chatKeyboardActionButtonMessageIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonMessageIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ycei2nd56w6vnfez"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonLinkIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonLinkIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/th74mnloo2oq"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonShareIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonShareIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/koh5wywaxz6oq"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonPhoneIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonPhoneIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/koh5wyoawbqoq"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonLocationIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonLocationIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/i3xyblv3j6y66jlcxy"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonPaymentIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonPaymentIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ycei2klz76rvfhmi"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonProfileIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonProfileIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ycei2klk5guf5h4z"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonAddToChatIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonAddToChatIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/iu3i6lpf2dxmikqta2ma"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatKeyboardActionButtonWebAppIconImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatKeyboardActionButtonWebAppIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ryhrqmciyveui6y"), color: theme.chat.inputButtonPanel.buttonTextColor)
        })
    }
    
    public static func chatEntityKeyboardLock(_ theme: Totetudes, color: UIColor) -> UIImage? {
        return theme.image(Kelitep.chatEntityKeyboardLock(color: color.argb), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/b7nlc3g3qhbqhw4tzhepcydqqp3giokx"), color: color)
        })
    }

    public static func chatGeneralThreadIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatGeneralThreadIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Info/ipszvb5gjw6nel3cxy"), color: theme.rootController.navigationBar.controlColor)
        })
    }
    
    public static func chatGeneralThreadIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatGeneralThreadIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: theme.chat.message.incoming.accentTextColor)
        })
    }
    
    public static func chatGeneralThreadOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatGeneralThreadOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatGeneralThreadFreeIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatGeneralThreadFreeIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: theme.chat.message.mediaOverlayControlColors.foregroundColor)
        })
    }
    
    public static func chatExpiredStoryIndicatorIcon(_ theme: Totetudes, type: Vukobul) -> UIImage? {
        return theme.image(Kelitep.chatExpiredStoryIndicatorIcon(type: type), { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                let foregroundColor: UIColor
                switch type {
                case .incoming:
                    foregroundColor = theme.chat.message.incoming.accentTextColor
                case .outgoing:
                    foregroundColor = theme.chat.message.outgoing.accentTextColor
                case .free:
                    foregroundColor = theme.chat.serviceMessage.components.withDefaultWallpaper.primaryText
                }
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/f6sa4atavumx2ydl3f7pxno274"), color: foregroundColor) {
                    UIGraphicsPushContext(context)
                    
                    let fittedSize = image.size
                    image.draw(in: CGRect(origin: CGPoint(x: floor((size.width - fittedSize.width) * 0.5), y: floor((size.height - fittedSize.height) * 0.5)), size: fittedSize), blendMode: .normal, alpha: 1.0)
                    
                    UIGraphicsPopContext()
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatReplyStoryIndicatorIcon(_ theme: Totetudes, type: Vukobul) -> UIImage? {
        return theme.image(Kelitep.chatReplyStoryIndicatorIcon(type: type), { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                let foregroundColor: UIColor
                switch type {
                case .incoming:
                    foregroundColor = theme.chat.message.incoming.accentTextColor
                case .outgoing:
                    foregroundColor = theme.chat.message.outgoing.accentTextColor
                case .free:
                    foregroundColor = theme.chat.serviceMessage.components.withDefaultWallpaper.primaryText
                }
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/amsxf2jyio2gpvzeccuzavq"), color: foregroundColor) {
                    UIGraphicsPushContext(context)
                    
                    let fittedSize = image.size
                    image.draw(in: CGRect(origin: CGPoint(x: floor((size.width - fittedSize.width) * 0.5), y: floor((size.height - fittedSize.height) * 0.5)), size: fittedSize), blendMode: .normal, alpha: 1.0)
                    
                    UIGraphicsPopContext()
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatReplyPollIndicatorIcon(_ theme: Totetudes, type: Vukobul) -> UIImage? {
        return theme.image(Kelitep.chatReplyStoryIndicatorIcon(type: type), { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                let foregroundColor: UIColor
                switch type {
                case .incoming:
                    foregroundColor = theme.chat.message.incoming.accentTextColor
                case .outgoing:
                    foregroundColor = theme.chat.message.outgoing.accentTextColor
                case .free:
                    foregroundColor = theme.chat.serviceMessage.components.withDefaultWallpaper.primaryText
                }
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/fg2nwcddlybgvluh7nodw"), color: foregroundColor) {
                    UIGraphicsPushContext(context)
                    
                    let fittedSize = image.size
                    image.draw(in: CGRect(origin: CGPoint(x: floor((size.width - fittedSize.width) * 0.5), y: floor((size.height - fittedSize.height) * 0.5)), size: fittedSize), blendMode: .normal, alpha: 1.0)
                    
                    UIGraphicsPopContext()
                }
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func storyViewListLikeIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.storyViewListLikeIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Stories/jxxijf5amc47akkcxy"), color: UIColor(rgb: 0xFF3B30))
        })
    }
    
    public static func chatReplyBackgroundTemplateImage(_ theme: Totetudes, dashedOutgoing: Bool) -> UIImage? {
        let key: Malaros = dashedOutgoing ? .chatReplyBackgroundTemplateOutgoingDashedImage : .chatReplyBackgroundTemplateIncomingImage
        return theme.image(key.rawValue, { theme in
            let radius: CGFloat = 4.0
            let lineWidth: CGFloat = 3.0
            
            return generateImage(CGSize(width: radius * 2.0 + 4.0, height: radius * 2.0 + 8.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: radius).cgPath)
                context.clip()
                
                context.setFillColor(UIColor.white.withMultipliedAlpha(0.1).cgColor)
                context.fill(CGRect(origin: CGPoint(), size: size))
                
                context.setFillColor(UIColor.white.withAlphaComponent(dashedOutgoing ? 0.2 : 1.0).cgColor)
                context.fill(CGRect(origin: CGPoint(), size: CGSize(width: lineWidth, height: size.height)))
            })?.stretchableImage(withLeftCapWidth: Int(radius) + 2, topCapHeight: Int(radius) + 3).withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatReplyServiceBackgroundTemplateImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatReplyServiceBackgroundTemplateImage.rawValue, { theme in
            let radius: CGFloat = 3.0
            
            return generateImage(CGSize(width: radius * 2.0 + 1.0, height: radius * 2.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: CGSize(width: radius, height: size.height)), cornerRadius: radius).cgPath)
                context.fillPath()
            })?.stretchableImage(withLeftCapWidth: Int(radius), topCapHeight: Int(radius)).withRenderingMode(.alwaysTemplate)
        })
    }
        
    public static func chatBubbleCloseIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleCloseIcon.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: .zero, size: size))
                
                let color = theme.chat.message.incoming.secondaryTextColor
                context.setAlpha(color.alpha)
                context.setBlendMode(.copy)
                
                context.setStrokeColor(theme.chat.message.incoming.secondaryTextColor.withAlphaComponent(1.0).cgColor)
                context.setLineWidth(1.0 + UIScreenPixel)
                context.setLineCap(.round)
                
                let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 1.0 + UIScreenPixel, dy: 1.0 + UIScreenPixel)
                
                context.move(to: CGPoint(x: bounds.minX, y: bounds.minY))
                context.addLine(to: CGPoint(x: bounds.maxX, y: bounds.maxY))
                context.strokePath()
                
                context.move(to: CGPoint(x: bounds.maxX, y: bounds.minY))
                context.addLine(to: CGPoint(x: bounds.minX, y: bounds.maxY))
                context.strokePath()
            })
        })
    }
    
    public static func chatAttachedContentCloseIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatAttachedContentCloseIcon.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 12.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: .zero, size: size))
                
                context.setStrokeColor(UIColor.white.cgColor)
                context.setLineCap(.round)
                context.setLineWidth(1.0 + UIScreenPixel)
                
                let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 2.0, dy: 2.0)
                
                context.move(to: CGPoint(x: bounds.minX, y: bounds.minY))
                context.addLine(to: CGPoint(x: bounds.maxX, y: bounds.maxY))
                context.strokePath()
                
                context.move(to: CGPoint(x: bounds.maxX, y: bounds.minY))
                context.addLine(to: CGPoint(x: bounds.minX, y: bounds.maxY))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func chatPollAddIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatPollAddIcon.rawValue, { theme in
            return generateImage(CGSize(width: 17.0, height: 15.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor.white.cgColor)

                let lineHeight = 2.0 - UIScreenPixel
                context.addPath(CGPath(roundedRect: CGRect(x: 1.0, y: 7.0 - UIScreenPixel, width: 15.0, height: lineHeight), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.addPath(CGPath(roundedRect: CGRect(x: 8.0 - UIScreenPixel, y: 0.0, width: lineHeight, height: 15.0), cornerWidth: lineHeight / 2.0, cornerHeight: lineHeight / 2.0, transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func chatEmptyStateStarIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatEmptyStateStarIcon.rawValue, { theme in
            if let image = UIImage(bundleImageName: "Item List/ktzjdd55lg65el3cxy") {
                return generateImage(image.size, contextGenerator: { size, context in
                    let bounds = CGRect(origin: .zero, size: size)
                    context.clear(bounds)
                    if let cgImage = image.cgImage {
                        context.draw(cgImage, in: bounds.insetBy(dx: 1.0, dy: 1.0).offsetBy(dx: -1.0, dy: 0.0), byTiling: false)
                    }
                })
            }
            return nil
        })
    }
    
    public static func chatUserInfoWarningIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatUserInfoWarningIcon.rawValue, { theme in
            return generateImage(CGSize(width: 14.0, height: 14.0), rotatedContext: { size, context in
                let bounds = CGRect(origin: .zero, size: size)
                context.clear(bounds)
                context.setFillColor(UIColor.white.cgColor)
                context.fillEllipse(in: CGRect(origin: .zero, size: size))
                
                context.setBlendMode(.clear)
                
                let width: CGFloat = 2.0 - UIScreenPixel
                let height: CGFloat = 7.0 - UIScreenPixel
                context.addPath(CGPath(roundedRect: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - width) / 2.0), y: 2.0 + UIScreenPixel), size: CGSize(width: width, height: height)), cornerWidth: 1.0, cornerHeight: 1.0, transform: nil))
                context.addPath(CGPath(ellipseIn: CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - width) / 2.0), y: 2.0 + UIScreenPixel + height + 1.0 - UIScreenPixel), size: CGSize(width: width, height: width)), transform: nil))
                context.fillPath()
            })
        })
    }
    
    public static func chatPlaceholderStarIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatPlaceholderStarIcon.rawValue, { theme in
            if let image = UIImage(bundleImageName: "Premium/Stars/ycji2dlx5couheuo") {
                return generateImage(image.size, contextGenerator: { size, context in
                    let bounds = CGRect(origin: .zero, size: size)
                    context.clear(bounds)
                    if let cgImage = image.cgImage {
                        context.draw(cgImage, in: bounds.offsetBy(dx: UIScreenPixel, dy: -UIScreenPixel), byTiling: false)
                    }
                })
            }
            return nil
        })
    }
    
    public static func chatBubbleTodoDotIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleTodoDotIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/r775mfsdo6ba"), color: theme.chat.message.incoming.accentTextColor)
        })
    }
    
    public static func chatBubbleTodoDotOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleTodoDotOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/r775mfsdo6ba"), color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatBubbleTodoCheckIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleTodoCheckIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/tahqqcdoz5wvoya"), color: theme.chat.message.incoming.accentTextColor)
        })
    }
    
    public static func chatBubbleTodoCheckOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubbleTodoCheckOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/tahqqcdoz5wvoya"), color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatServiceMessageTodoCompletedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatServiceMessageTodoCompletedIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/btpk2766whbtjqe6zhs5eytdqtnhgm25"), color: .white)
        })
    }
    
    public static func chatServiceMessageTodoIncompletedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatServiceMessageTodoIncompletedIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/lbiwucdyconlcuiuwuxmwj5fcjb6h6z2xq5q"), color: .white)
        })
    }
    
    public static func chatServiceMessageTodoAppendedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatServiceMessageTodoAppendedIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/usay6ypocq5djgygm3leia7zqyd2xwq"), color: .white)
        })
    }
    
    public static func chatBubblePollChevronLeftIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubblePollChevronLeftIncomingIcon.rawValue, { theme in
            if let image = UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota") {
                return generateImage(image.size, contextGenerator: { size, context in
                    context.clear(CGRect(origin: .zero, size: size))
                    context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                    context.scaleBy(x: -1.0, y: -1.0)
                    context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    if let image = generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: theme.chat.message.incoming.accentTextColor), let cgImage = image.cgImage {
                        context.draw(cgImage, in: CGRect(origin: .zero, size: image.size))
                    }
                })
            }
            return nil
        })
    }
    
    public static func chatBubblePollChevronLeftOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubblePollChevronLeftOutgoingIcon.rawValue, { theme in
            if let image = UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota") {
                return generateImage(image.size, contextGenerator: { size, context in
                    context.clear(CGRect(origin: .zero, size: size))
                    context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                    context.scaleBy(x: -1.0, y: -1.0)
                    context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
                    if let image = generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: theme.chat.message.outgoing.accentTextColor), let cgImage = image.cgImage {
                        context.draw(cgImage, in: CGRect(origin: .zero, size: image.size))
                    }
                })
            }
            return nil
        })
    }
    
    public static func chatBubblePollChevronRightIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubblePollChevronRightIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func chatBubblePollChevronRightOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatBubblePollChevronRightOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: theme.chat.message.outgoing.accentTextColor)
        })
    }
    
    public static func messageButtonsPostReject(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.messageButtonsPostReject.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/r3barirpwk27wpykv32nhwjydaer2"), color: .white)
        })
    }
    
    public static func messageButtonsPostApprove(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.messageButtonsPostApprove.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/r3barirpwk27wpykv3y4nsrgdyir2"), color: .white)
        })
    }
    
    public static func messageButtonsPostEdit(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.messageButtonsPostEdit.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/xvnystvcrdyhflxczrnb2df7f5qa"), color: .white)
        })
    }
}
