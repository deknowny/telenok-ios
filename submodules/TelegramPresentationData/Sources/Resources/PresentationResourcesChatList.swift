import Foundation
import UIKit
import TlkCanvas
import AppBundle
import TlkStrings

private func generateStatusCheckImage(theme: Totetudes, single: Bool) -> UIImage? {
    return generateImage(CGSize(width: single ? 13.0 : 18.0, height: 13.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.translateBy(x: 1.0, y: 2.0)
        context.setStrokeColor(theme.chatList.checkmarkColor.cgColor)
        context.setLineWidth(1.32)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b68001f33e58d)
        
        if !single {
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5ef4f69c8d97)
        }
    })
}

private func generateBadgeBackgroundImage(theme: Totetudes, diameter: CGFloat, active: Bool, reaction: Bool, provisional: Bool, icon: UIImage? = nil) -> UIImage? {
    return generateImage(CGSize(width: diameter, height: diameter), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        if active {
            if reaction {
                context.setFillColor(theme.chatList.reactionBadgeActiveBackgroundColor.cgColor)
            } else if provisional {
                context.setFillColor(theme.chatList.unreadBadgeActiveBackgroundColor.withMultipliedAlpha(0.1).cgColor)
            } else {
                context.setFillColor(theme.chatList.unreadBadgeActiveBackgroundColor.cgColor)
            }
        } else {
            if provisional {
                context.setFillColor(theme.chatList.unreadBadgeInactiveBackgroundColor.withMultipliedAlpha(0.2).cgColor)
            } else {
                context.setFillColor(theme.chatList.unreadBadgeInactiveBackgroundColor.cgColor)
            }
        }
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        if let icon = icon, let cgImage = icon.cgImage {
            context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - icon.size.width) / 2.0), y: floor((size.height - icon.size.height) / 2.0)), size: icon.size))
        }
    })?.stretchableImage(withLeftCapWidth: Int(diameter / 2.0), topCapHeight: Int(diameter / 2.0))
}

private func generateClockFrameImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 11.0, height: 11.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setStrokeColor(color.cgColor)
        context.setFillColor(color.cgColor)
        let strokeWidth: CGFloat = 1.0
        context.setLineWidth(strokeWidth)
        context.strokeEllipse(in: CGRect(x: strokeWidth / 2.0, y: strokeWidth / 2.0, width: size.width - strokeWidth, height: size.height - strokeWidth))
        context.fill(CGRect(x: (11.0 - strokeWidth) / 2.0, y: strokeWidth * 3.0, width: strokeWidth, height: 11.0 / 2.0 - strokeWidth * 3.0))
    })
}

private func generateClockMinImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 11.0, height: 11.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        context.setFillColor(color.cgColor)
        let strokeWidth: CGFloat = 1.0
        context.fill(CGRect(x: (11.0 - strokeWidth) / 2.0, y: (11.0 - strokeWidth) / 2.0, width: 11.0 / 2.0 - strokeWidth, height: strokeWidth))
    })
}

public enum Vosepur {
    case regular
    case highlighted
    case pinned
    case panel
}

public enum Mopomiri {
    case regular
    case outgoing
    case service
}

public struct Tanetarev {
    public static func pendingImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListPending.rawValue, { theme in
            return generateImage(CGSize(width: 12.0, height: 14.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.translateBy(x: 0.0, y: 1.0)
                context.setStrokeColor(theme.chatList.pendingIndicatorColor.cgColor)
                let lineWidth: CGFloat = 0.99
                context.setLineWidth(lineWidth)
                context.strokeEllipse(in: CGRect(origin: CGPoint(x: lineWidth / 2.0, y: lineWidth / 2.0), size: CGSize(width: 12.0 - lineWidth, height: 12.0 - lineWidth)))
                context.setLineCap(.round)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bb69e8d5c91c7)
            })
        })
    }
    
    public static func singleCheckImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListSingleCheck.rawValue, { theme in
            return generateStatusCheckImage(theme: theme, single: true)
        })
    }
    
    public static func doubleCheckImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListDoubleCheck.rawValue, { theme in
            return generateStatusCheckImage(theme: theme, single: false)
        })
    }
    
    public static func clockFrameImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListClockFrame.rawValue, { theme in
            return generateClockFrameImage(color: theme.chatList.pendingIndicatorColor)
        })
    }
    
    public static func clockMinImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListClockMin.rawValue, { theme in
            return generateClockMinImage(color: theme.chatList.pendingIndicatorColor)
        })
    }
    
    public static func lockTopUnlockedImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListLockTopUnlockedImage.rawValue, { theme in
            return generateImage(CGSize(width: 7.0, height: 6.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.navigationBar.primaryTextColor.cgColor)
                context.setStrokeColor(theme.rootController.navigationBar.primaryTextColor.cgColor)
                context.setLineWidth(1.5)
                context.addPath(UIBezierPath(roundedRect: CGRect(x: 0.75, y: 0.75, width: 5.5, height: 12.0), cornerRadius: 2.5).cgPath)
                context.strokePath()
                context.setBlendMode(.clear)
                context.setFillColor(UIColor.clear.cgColor)
                context.fill(CGRect(x: 4.0, y: 5.33, width: 3.0, height: 2.0))
            })
        })
    }
    
    public static func lockBottomUnlockedImage(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListLockBottomUnlockedImage.rawValue, { theme in
            return generateImage(CGSize(width: 10.0, height: 8.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.rootController.navigationBar.primaryTextColor.cgColor)
                context.addPath(UIBezierPath(roundedRect: CGRect(x: 0.0, y: 0.0, width: 10.0, height: 8.0), cornerRadius: 1.5).cgPath)
                context.fillPath()
            })
        })
    }
    
    public static func recentStatusOnlineIcon(_ theme: Totetudes, state: Vosepur, voiceChat: Bool = false) -> UIImage? {
        let key: Malaros
        switch state {
            case .regular:
                key = voiceChat ? Malaros.chatListRecentStatusVoiceChatIcon : Malaros.chatListRecentStatusOnlineIcon
            case .highlighted:
                key = voiceChat ? Malaros.chatListRecentStatusVoiceChatHighlightedIcon : Malaros.chatListRecentStatusOnlineHighlightedIcon
            case .pinned:
                key = voiceChat ? Malaros.chatListRecentStatusVoiceChatPinnedIcon : Malaros.chatListRecentStatusOnlinePinnedIcon
            case .panel:
                key = voiceChat ? Malaros.chatListRecentStatusVoiceChatPanelIcon : Malaros.chatListRecentStatusOnlinePanelIcon
        }
        return theme.image(key.rawValue, { theme in
            let size: CGFloat = voiceChat ? 22.0 : 14.0
            return generateImage(CGSize(width: size, height: size), rotatedContext: { size, context in
                let bounds = CGRect(origin: CGPoint(), size: size)
                context.clear(bounds)
                switch state {
                    case .regular:
                        context.setFillColor(theme.chatList.itemBackgroundColor.cgColor)
                    case .highlighted:
                        context.setFillColor(theme.chatList.itemHighlightedBackgroundColor.cgColor)
                    case .pinned:
                        context.setFillColor(theme.chatList.pinnedItemBackgroundColor.cgColor)
                    case .panel:
                        context.setFillColor(theme.actionSheet.itemBackgroundColor.withAlphaComponent(1.0).cgColor)
                }
                
                context.fillEllipse(in: bounds)
                context.setFillColor(theme.chatList.onlineDotColor.cgColor)
                context.fillEllipse(in: bounds.insetBy(dx: 2.0, dy: 2.0))
            })
        })
    }
    
    public static func badgeBackgroundActive(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundActive(diameter), { theme in
            return generateBadgeBackgroundImage(theme: theme, diameter: diameter, active: true, reaction: false, provisional: false)
        })
    }
    
    public static func badgeBackgroundActiveProvisional(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundActiveProvisional(diameter), { theme in
            return generateBadgeBackgroundImage(theme: theme, diameter: diameter, active: true, reaction: false, provisional: true)
        })
    }
    
    public static func badgeBackgroundInactive(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundInactive(diameter), { theme in
            return generateBadgeBackgroundImage(theme: theme, diameter: diameter, active: false, reaction: false, provisional: false)
        })
    }
    
    public static func badgeBackgroundInactiveProvisional(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundInactiveProvisional(diameter), { theme in
            return generateBadgeBackgroundImage(theme: theme, diameter: diameter, active: false, reaction: false, provisional: true)
        })
    }
    
    public static func badgeBackgroundMention(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundMention(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/e64rah33u4jwy5lazrrpxno274"), color: theme.chatList.unreadBadgeActiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }
    
    public static func badgeBackgroundInactiveMention(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundInactiveMention(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/e64rah33u4jwy5lazrrpxno274"), color: theme.chatList.unreadBadgeInactiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }
    
    public static func badgeBackgroundReactions(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundReactions(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/r7ja5jr6vcxmkiz3xpkndxy5ciebm"), color: theme.chatList.reactionBadgeActiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }
    
    public static func badgeBackgroundInactiveReactions(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundInactiveReactions(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/r7ja5jr6vcxmkiz3xpkndxy5ciebm"), color: theme.chatList.unreadBadgeInactiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }
    
    public static func badgeBackgroundPollVotes(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundPollVotes(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/rxmahki4v2244iz3xpkndxy5ciebm"), color: theme.chatList.unreadBadgeActiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }

    public static func badgeBackgroundGram(_ theme: Totetudes, diameter: CGFloat, inactive: Bool) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundGram(diameter, inactive), { theme in
            let color = inactive ? theme.chatList.unreadBadgeInactiveBackgroundColor : theme.chatList.unreadBadgeActiveBackgroundColor
            return generateImage(CGSize(width: diameter, height: diameter), contextGenerator: { size, context in
                context.clear(CGRect(origin: .zero, size: size))

                if let background = generateTintedImage(image: UIImage(bundleImageName: "Chat List/tlcq5kadukxmkeqyxhn5dsb3aqery"), color: color), let cgImage = background.cgImage {
                    context.draw(cgImage, in: CGRect(origin: .zero, size: size))
                }
                
                if let foreground = UIImage(bundleImageName: "Chat List/tlcq5kadukxmkfqwvdk5dsb3aqery"), let cgImage = foreground.cgImage {
                    context.draw(cgImage, in: CGRect(origin: .zero, size: size))
                }
            })
        })
    }
    
    public static func badgeBackgroundInactivePollVotes(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundInactivePollVotes(diameter), { theme in
            return generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat List/rxmahki4v2244iz3xpkndxy5ciebm"), color: theme.chatList.unreadBadgeInactiveBackgroundColor), size: CGSize(width: diameter, height: diameter), opaque: false)
        })
    }
    
    public static func badgeBackgroundPinned(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.chatListBadgeBackgroundPinned(diameter), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/aeswp5yrpgxgnqbzccuzavq"), color: theme.chatList.pinnedBadgeColor)
        })
    }
    
    public static func badgeBackgroundBorder(_ theme: Totetudes, diameter: CGFloat) -> UIImage? {
        return theme.image(Kelitep.badgeBackgroundBorder(diameter), { theme in
            return generateStretchableFilledCircleImage(diameter: diameter, color: theme.chatList.pinnedItemBackgroundColor.blitOver(theme.chatList.backgroundColor, alpha: 1.0))
        })
    }
    
    public static func mutedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListMutedIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fg7neft4jydghm4h7nodw"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func hiddenIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListHiddenIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/zkhj2hl55cdvjhes"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func forwardedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListForwardedIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/h62mke2qjelghm4h7nodw"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func storyReplyIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListStoryReplyIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/ai2g35zyiksxrsjeccuzavq"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func giftIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListGiftIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/k2e4srpbxrq6g"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func locationIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListLocationIcon.rawValue, { theme in
            if let image =  UIImage(bundleImageName: "Chat/Attach Menu/lwh4yug4wzq6g") {
                return generateImage(CGSize(width: 20.0, height: 20.0), contextGenerator: { size, context in
                    if let cgImage = image.cgImage {
                        context.clear(CGRect(origin: CGPoint(), size: size))
                       
                        context.clip(to: CGRect(origin: .zero, size: size), mask: cgImage)
                        context.setFillColor(theme.chatList.muteIconColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                    }
                })
            } else {
                return nil
            }
        })
    }
    
    public static func pollIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListPollIcon.rawValue, { theme in
            if let image =  UIImage(bundleImageName: "Chat List/fg2nwcdtlilgdmuh7nodw") {
                return generateImage(CGSize(width: 20.0, height: 20.0), contextGenerator: { size, context in
                    if let cgImage = image.cgImage {
                        context.clear(CGRect(origin: CGPoint(), size: size))
                       
                        context.clip(to: CGRect(origin: .zero, size: size).insetBy(dx: 2.0, dy: 2.0), mask: cgImage)
                        context.setFillColor(theme.chatList.muteIconColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                    }
                })
            } else {
                return nil
            }
        })
    }
    
    public static func todoIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListTodoIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/iwh4wxxbxrq6g"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func gameIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListGameIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/k2a4evhbxrq6g"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func callIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListCallIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fg6reb23uypec6lnyvqpxno274"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func callOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListCallOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fg6reb25xueus63nyvqpxno274"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func callVideoIncomingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListCallVideoIncomingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/k67umg2wrotpkutwzvtokcdzk45ex3i7km"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func callVideoOutgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListCallVideoOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/k67umg2wrotpkutq2zy62ctzk45ex3i7km"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func voiceMessageIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListVoiceMessageIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/hszrocdxqumf2z3fzrrpxno274"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func audioIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListAudioIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/rukqqdsc5zvvwzi"), color: theme.chatList.muteIconColor)
        })
    }
    
    public static func verifiedIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListVerifiedIcon.rawValue, { theme in
            if let backgroundImage = UIImage(bundleImageName: "Chat List/3ymwwqcrrtjffxiv5offqs4xwa5yvappkxap5ev32e"), let foregroundImage = UIImage(bundleImageName: "Chat List/3ymwwqcrrtjffxiv5offqs4xwa7yjehbkxap5ev32e") {
                return generateImage(backgroundImage.size, contextGenerator: { size, context in
                    if let backgroundCgImage = backgroundImage.cgImage, let foregroundCgImage = foregroundImage.cgImage {
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        context.saveGState()
                        context.clip(to: CGRect(origin: .zero, size: size), mask: backgroundCgImage)

                        context.setFillColor(theme.list.itemCheckColors.fillColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                        context.restoreGState()
                        
                        context.clip(to: CGRect(origin: .zero, size: size), mask: foregroundCgImage)
                        context.setFillColor(theme.list.itemCheckColors.foregroundColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                    }
                }, opaque: false)
            } else {
                return nil
            }
        })
    }
    
    public static func premiumIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListPremiumIcon.rawValue, { theme in
            if let image = UIImage(bundleImageName: "Chat List/lfabjsgwnt4ujjri3stolskl") {
                return generateImage(image.size, contextGenerator: { size, context in
                    if let cgImage = image.cgImage {
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        context.clip(to: CGRect(origin: .zero, size: size), mask: cgImage)

                        context.setFillColor(theme.list.itemCheckColors.fillColor.cgColor)
                        context.fill(CGRect(origin: CGPoint(), size: size))
                    }
                }, opaque: false)
            } else {
                return nil
            }
        })
    }

    public static func scamIcon(_ theme: Totetudes, strings: PresentationStrings, type: Mopomiri) -> UIImage? {
        let key: Malaros
        let color: UIColor
        switch type {
            case .regular:
                key = Malaros.chatListScamRegularIcon
                color = theme.chat.message.incoming.scamColor
            case .outgoing:
                key = Malaros.chatListScamOutgoingIcon
                color = theme.chat.message.outgoing.scamColor
            case .service:
                key = Malaros.chatListScamServiceIcon
                color = theme.chat.serviceMessage.components.withDefaultWallpaper.scam
        }
        return theme.image(key.rawValue, { theme in
            let titleString = NSAttributedString(string: strings.Message_ScamAccount.uppercased(), font: Font.bold(10.0), textColor: color, paragraphAlignment: .center)
            let stringRect = titleString.boundingRect(with: CGSize(width: 100.0, height: 16.0), options: .usesLineFragmentOrigin, context: nil)
            
            return generateImage(CGSize(width: floor(stringRect.width) + 11.0, height: 16.0), contextGenerator: { size, context in
                let bounds = CGRect(origin: CGPoint(), size: size)
                context.clear(bounds)
                
                context.setFillColor(color.cgColor)
                context.setStrokeColor(color.cgColor)
                context.setLineWidth(1.0)
                
                context.addPath(UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 2.0).cgPath)
                context.strokePath()
                
                let titlePath = CGMutablePath()
                titlePath.addRect(bounds.offsetBy(dx: 0.0, dy: -2.0 + UIScreenPixel))
                let titleFramesetter = CTFramesetterCreateWithAttributedString(titleString as CFAttributedString)
                let titleFrame = CTFramesetterCreateFrame(titleFramesetter, CFRangeMake(0, titleString.length), titlePath, nil)
                CTFrameDraw(titleFrame, context)
            })
        })
    }
    
    public static func fakeIcon(_ theme: Totetudes, strings: PresentationStrings, type: Mopomiri) -> UIImage? {
        let key: Malaros
        let color: UIColor
        switch type {
            case .regular:
                key = Malaros.chatListFakeRegularIcon
                color = theme.chat.message.incoming.scamColor
            case .outgoing:
                key = Malaros.chatListFakeOutgoingIcon
                color = theme.chat.message.outgoing.scamColor
            case .service:
                key = Malaros.chatListFakeServiceIcon
                color = theme.chat.serviceMessage.components.withDefaultWallpaper.scam
        }
        return theme.image(key.rawValue, { theme in
            let titleString = NSAttributedString(string: strings.Message_FakeAccount.uppercased(), font: Font.bold(10.0), textColor: color, paragraphAlignment: .center)
            let stringRect = titleString.boundingRect(with: CGSize(width: 100.0, height: 16.0), options: .usesLineFragmentOrigin, context: nil)
            
            return generateImage(CGSize(width: floor(stringRect.width) + 11.0, height: 16.0), contextGenerator: { size, context in
                let bounds = CGRect(origin: CGPoint(), size: size)
                context.clear(bounds)
                
                context.setFillColor(color.cgColor)
                context.setStrokeColor(color.cgColor)
                context.setLineWidth(1.0)
                
                context.addPath(UIBezierPath(roundedRect: bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 2.0).cgPath)
                context.strokePath()
                
                let titlePath = CGMutablePath()
                titlePath.addRect(bounds.offsetBy(dx: 0.0, dy: -2.0 + UIScreenPixel))
                let titleFramesetter = CTFramesetterCreateWithAttributedString(titleString as CFAttributedString)
                let titleFrame = CTFramesetterCreateFrame(titleFramesetter, CFRangeMake(0, titleString.length), titlePath, nil)
                CTFrameDraw(titleFrame, context)
            })
        })
    }
    
    public static func secretIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListSecretIcon.rawValue, { theme in
            return generateImage(CGSize(width: 9.0, height: 12.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(theme.chatList.secretIconColor.cgColor)
                context.setStrokeColor(theme.chatList.secretIconColor.cgColor)
                context.setLineWidth(1.32)
                
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b1a13f38de459)
                let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b4f8f4a6391cd)
            })
        })
    }
    
    public static func statusLockIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListStatusLockIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/ai2gh4jumoggprrwccuzavq"), color: theme.chatList.unreadBadgeInactiveBackgroundColor)
        })
    }
    
    public static func topicArrowIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListTopicArrowIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/auxxf3bckgzhvsrkccuzavq"), color: theme.chatList.titleColor)
        })
    }
    
    public static func generalTopicSmallIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListGeneralTopicSmallIcon.rawValue, { theme in
            let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: theme.chatList.unreadBadgeInactiveBackgroundColor)
            return generateImage(CGSize(width: 18.0, height: 18.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: .zero, size: size))
                if let cgImage = image?.cgImage {
                    context.draw(cgImage, in: CGRect(origin: .zero, size: size))
                }
            })
        })
    }
    
    public static func generalTopicIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListGeneralTopicIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: theme.chatList.unreadBadgeInactiveBackgroundColor)
        })
    }
    
    public static func generalTopicTemplateIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListGeneralTopicTemplateIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat List/fw4radtaveixu63uyjspxno274"), color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func newTopicTemplateIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.chatListNewTopicTemplateIcon.rawValue, { theme in
            guard let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: .white) else {
                return nil
            }
            let size = CGSize(width: 24.0, height: 24.0)
            return generateImage(size, rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                UIGraphicsPushContext(context)
                defer {
                    UIGraphicsPopContext()
                }
                image.draw(in: CGRect(origin: CGPoint(), size: size))
            })?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func statusAutoremoveIcon(_ theme: Totetudes, isActive: Bool) -> UIImage? {
        return theme.image(Kelitep.statusAutoremoveIcon(isActive: isActive), { theme in
            return generateTintedImage(image: UIImage(bundleImageName: isActive ? "Chat List/lbahscteao3imui6tmjnck5ydjpob2blsyyq" : "Chat List/fvgvgnakimmgolsip47jbyx4n754r6uoul2gm"), color: isActive ? theme.list.itemAccentColor : theme.list.itemSecondaryTextColor)
        })
    }
    
    public static func avatarPremiumLockBadgeBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.avatarPremiumLockBadgeBackground.rawValue, { theme in
            return generateFilledCircleImage(diameter: 17.0, color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func avatarPremiumLockBadge(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.avatarPremiumLockBadge.rawValue, { theme in
            return generateImage(CGSize(width: 16.0, height: 16.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.addPath(CGPath(ellipseIn: CGRect(origin: CGPoint(), size: size), transform: nil))
                context.clip()
                
                var locations: [CGFloat] = [0.0, 1.0]
                let colors: [CGColor] = [UIColor(rgb: 0x9981FF).cgColor, UIColor(rgb: 0xBA6DE9).cgColor]
                
                let colorSpace = CGColorSpaceCreateDeviceRGB()
                let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
                
                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: 0.0), options: CGGradientDrawingOptions())
                
                context.resetClip()
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/ai2gh4jumoggprrwccuzavq"), color: .white), let cgImage = image.cgImage {
                    let imageSize = image.size.fitted(CGSize(width: 8.0, height: 8.0))
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - imageSize.width) * 0.5), y: floor((size.height - imageSize.height) * 0.5)), size: imageSize))
                }
            })
        })
    }
    
    public static func shareAvatarPremiumLockBadgeBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.shareAvatarPremiumLockBadgeBackground.rawValue, { theme in
            return generateFilledCircleImage(diameter: 22.0, color: .white)?.withRenderingMode(.alwaysTemplate)
        })
    }
    
    public static func shareAvatarStarsLockBadgeBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.shareAvatarStarsLockBadgeBackground.rawValue, { theme in
            return generateImage(CGSize(width: 20.0, height: 20.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: .zero, size: size))
                context.setFillColor(UIColor.white.cgColor)
                let rect = CGRect(origin: .zero, size: CGSize(width: 20.0, height: 18.0 + UIScreenPixel)).insetBy(dx: 1.0 - UIScreenPixel, dy: 0.0)
                context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: rect.height / 2.0).cgPath)
                context.fillPath()
            })?.withRenderingMode(.alwaysTemplate).stretchableImage(withLeftCapWidth: 10, topCapHeight: 10)
        })
    }
    
    public static func shareAvatarStarsLockBadgeInnerBackground(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.shareAvatarStarsLockBadgeInnerBackground.rawValue, { theme in
            return generateImage(CGSize(width: 20.0, height: 16.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: .zero, size: size))
                context.setFillColor(UIColor.white.cgColor)
                context.addPath(UIBezierPath(roundedRect: CGRect(origin: .zero, size: CGSize(width: 20.0, height: 15.0)), cornerRadius: 7.5).cgPath)
                context.fillPath()
            })?.withRenderingMode(.alwaysTemplate).stretchableImage(withLeftCapWidth: 10, topCapHeight: 0)
        })
    }
    
    public static func shareAvatarPremiumLockBadge(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.shareAvatarPremiumLockBadge.rawValue, { theme in
            return generateImage(CGSize(width: 20.0, height: 20.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.addPath(CGPath(ellipseIn: CGRect(origin: CGPoint(), size: size), transform: nil))
                context.clip()
                
                var locations: [CGFloat] = [0.0, 1.0]
                let colors: [CGColor] = [UIColor(rgb: 0x9981FF).cgColor, UIColor(rgb: 0xBA6DE9).cgColor]
                
                let colorSpace = CGColorSpaceCreateDeviceRGB()
                let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
                
                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: 0.0), options: CGGradientDrawingOptions())
                
                context.resetClip()
                
                if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat List/ai2gh4jumoggprrwccuzavq"), color: .white), let cgImage = image.cgImage {
                    let imageSize = image.size.fitted(CGSize(width: 14.0, height: 14.0))
                    context.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((size.width - imageSize.width) * 0.5), y: floor((size.height - imageSize.height) * 0.5)), size: imageSize))
                }
            })
        })
    }
    
    public static func searchAdIcon(_ theme: Totetudes, strings: PresentationStrings) -> UIImage? {
        return theme.image(Malaros.searchAdIcon.rawValue, { theme in
            let titleString = NSAttributedString(string: strings.ChatList_Search_Ad, font: Font.regular(11.0), textColor: theme.list.itemAccentColor, paragraphAlignment: .center)
            let stringRect = titleString.boundingRect(with: CGSize(width: 200.0, height: 20.0), options: .usesLineFragmentOrigin, context: nil)
            
            return generateImage(CGSize(width: floor(stringRect.width) + 18.0, height: 15.0), rotatedContext: { size, context in
                let bounds = CGRect(origin: CGPoint(), size: size)
                context.clear(bounds)
                
                context.setFillColor(theme.list.itemAccentColor.withMultipliedAlpha(0.1).cgColor)
                context.addPath(UIBezierPath(roundedRect: bounds, cornerRadius: size.height / 2.0).cgPath)
                context.fillPath()
                
                context.setFillColor(theme.list.itemAccentColor.cgColor)
                
                let circleSize = CGSize(width: 2.0 - UIScreenPixel, height: 2.0 - UIScreenPixel)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: size.width - 8.0, y: 3.0 + UIScreenPixel), size: circleSize))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: size.width - 8.0, y: 7.0 - UIScreenPixel), size: circleSize))
                context.fillEllipse(in: CGRect(origin: CGPoint(x: size.width - 8.0, y: 10.0), size: circleSize))
                
                let textRect = CGRect(
                    x: 5.0,
                    y: (size.height - stringRect.height) / 2.0 - UIScreenPixel,
                    width: stringRect.width,
                    height: stringRect.height
                )
                           
                UIGraphicsPushContext(context)
                titleString.draw(in: textRect)
                UIGraphicsPopContext()
            })
        })
    }
}
