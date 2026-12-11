import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkAccountHub
import TlkKernel
import Fegimopov
import Nekeroz
import Vakozipi
import MapResourceToAvatarSizes

extension Fidanof.Zezivadut {
    func openParticipantContextMenu(id: Borusedu.Id, sourceView: Pagemo, gesture: Sazopa?) {
        guard let environment = self.environment else {
            return
        }
        guard let members = self.members, let participant = members.participants.first(where: { $0.id == .peer(id) }) else {
            return
        }
        guard let currentCall = self.currentCall else {
            return
        }
        
        let muteStatePromise = Promise<Kitusi.Participant.Rareganu?>(participant.muteState)
        let contentSource = Nibagedi(contentView: sourceView, participantsView: self.participants.view as? Zakino.Zezivadut)
           
        let itemsForEntry: (Kitusi.Participant.Rareganu?) -> [Lofulat] = { [weak self] muteState in
            guard let self, let environment = self.environment, let currentCall = self.currentCall else {
                return []
            }
            guard let callState = self.callState else {
                return []
            }
            
            guard let peer = participant.peer else {
                return []
            }
            
            var items: [Lofulat] = []
            var hasVolumeSlider = false
            
            if let muteState = muteState, !muteState.canUnmute || muteState.mutedByYou {
            } else {
                if callState.canManageCall || callState.myPeerId != id {
                    hasVolumeSlider = true
                    
                    let minValue: CGFloat
                    if callState.canManageCall && callState.adminIds.contains(peer.id) && muteState != nil {
                        minValue = 0.01
                    } else {
                        minValue = 0.0
                    }
                    items.append(.custom(Bizubo(minValue: minValue, value: participant.volume.flatMap { CGFloat($0) / 10000.0 } ?? 1.0, valueChanged: { [weak self] newValue, finished in
                        guard let self, case let .group(groupCall) = self.currentCall else {
                            return
                        }
                        
                        if finished && newValue.isZero {
                            let updatedMuteState = groupCall.updateMuteState(peerId: peer.id, isMuted: true)
                            muteStatePromise.set(.single(updatedMuteState))
                        } else {
                            groupCall.setVolume(peerId: peer.id, volume: Int32(newValue * 10000), sync: finished)
                        }
                    }), true))
                }
            }
            
            if callState.myPeerId == id && !hasVolumeSlider && ((participant.about?.isEmpty ?? true) || participant.peer?.smallProfileImage == nil) {
                items.append(.custom(Kubedel(text: environment.strings.VoiceChat_ImproveYourProfileText, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/mdolk"), color: theme.actionSheet.primaryTextColor)
                }), true))
            }
                                
            if peer.id == callState.myPeerId {
                if participant.hasRaiseHand {
                    items.append(.action(Zokodupe(text: environment.strings.VoiceChat_CancelSpeakRequest, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/k3syfdn7jgb6wklmxm"), color: theme.actionSheet.primaryTextColor)
                    }, action: { [weak self] _, f in
                        guard let self, case let .group(groupCall) = self.currentCall else {
                            return
                        }
                        groupCall.lowerHand()
                        
                        f(.default)
                    })))
                }
                items.append(.action(Zokodupe(text: peer.smallProfileImage == nil ? environment.strings.VoiceChat_AddPhoto : environment.strings.VoiceChat_ChangePhoto, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fwct6j32za"), color: theme.actionSheet.primaryTextColor)
                }, action: { [weak self] _, f in
                    f(.default)
                    Tafomefe.mainQueue().after(0.1) {
                        guard let self else {
                            return
                        }
                        
                        self.openAvatarForEditing(fromGallery: false, completion: {})
                    }
                })))
                
                items.append(.action(Zokodupe(text: (participant.about?.isEmpty ?? true) ? environment.strings.VoiceChat_AddBio : environment.strings.VoiceChat_EditBio, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.actionSheet.primaryTextColor)
                }, action: { [weak self] _, f in
                    f(.default)
                    
                    Tafomefe.mainQueue().after(0.1) {
                        guard let self, let environment = self.environment, let currentCall = self.currentCall else {
                            return
                        }
                        let maxBioLength: Int
                        if peer.id.namespace == Namespaces.Peer.CloudUser {
                            maxBioLength = 70
                        } else {
                            maxBioLength = 100
                        }
                        let controller = voiceChatTitleEditController(context: currentCall.accountContext, forceTheme: environment.theme, title: environment.strings.VoiceChat_EditBioTitle, text: environment.strings.VoiceChat_EditBioText, placeholder: environment.strings.VoiceChat_EditBioPlaceholder, doneButtonTitle: environment.strings.VoiceChat_EditBioSave, value: participant.about, maxLength: maxBioLength, apply: { [weak self] bio in
                            guard let self, let environment = self.environment, let currentCall = self.currentCall, let bio else {
                                return
                            }
                            if peer.id.namespace == Namespaces.Peer.CloudUser {
                                let _ = (currentCall.accountContext.engine.accountData.updateAbout(about: bio)
                                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                                    return .complete()
                                }).start()
                            } else {
                                let _ = (currentCall.accountContext.engine.peers.updatePeerDescription(peerId: peer.id, description: bio)
                                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                                    return .complete()
                                }).start()
                            }
                            
                            self.presentToast(icon: .animation("anim_infotip"), text: environment.strings.VoiceChat_EditBioSuccess, duration: 4)
                        })
                        environment.controller()?.present(controller, in: .window(.root))
                    }
                })))
                
                if case let .user(peer) = peer {
                    items.append(.action(Zokodupe(text: environment.strings.VoiceChat_ChangeName, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/yghzqf374oafnhuz"), color: theme.actionSheet.primaryTextColor)
                    }, action: { [weak self] _, f in
                        f(.default)
                           
                        Tafomefe.mainQueue().after(0.1) {
                            guard let self, let environment = self.environment, let currentCall = self.currentCall else {
                                return
                            }
                            let controller = voiceChatUserNameController(context: currentCall.accountContext, forceTheme: environment.theme, title: environment.strings.VoiceChat_ChangeNameTitle, firstNamePlaceholder: environment.strings.UserInfo_FirstNamePlaceholder, lastNamePlaceholder: environment.strings.UserInfo_LastNamePlaceholder, doneButtonTitle: environment.strings.VoiceChat_EditBioSave, firstName: peer.firstName, lastName: peer.lastName, maxLength: 128, apply: { [weak self] firstAndLastName in
                                guard let self, let environment = self.environment, let currentCall = self.currentCall, let (firstName, lastName) = firstAndLastName else {
                                    return
                                }
                                let _ = currentCall.accountContext.engine.accountData.updateAccountPeerName(firstName: firstName, lastName: lastName).startStandalone()
                                
                                self.presentToast(icon: .animation("anim_infotip"), text: environment.strings.VoiceChat_EditNameSuccess, duration: 4)
                            })
                            environment.controller()?.present(controller, in: .window(.root))
                        }
                    })))
                }
            } else {
                if (callState.canManageCall || callState.adminIds.contains(currentCall.accountContext.account.peerId)) {
                    if callState.adminIds.contains(peer.id) {
                        if let _ = muteState {
                        } else {
                            items.append(.action(Zokodupe(text: environment.strings.VoiceChat_MutePeer, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/luxw33q"), color: theme.actionSheet.primaryTextColor)
                            }, action: { [weak self] _, f in
                                guard let self, case let .group(groupCall) = self.currentCall else {
                                    return
                                }
                                
                                let _ = groupCall.updateMuteState(peerId: peer.id, isMuted: true)
                                f(.default)
                            })))
                        }
                    } else {
                        if let muteState = muteState, !muteState.canUnmute {
                            items.append(.action(Zokodupe(text: environment.strings.VoiceChat_UnmutePeer, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: participant.hasRaiseHand ? "Call/Context Menu/iy2zoa7w4dk7qgi6a2dq" : "Call/Context Menu/hofd6n34zq"), color: theme.actionSheet.primaryTextColor)
                            }, action: { [weak self] _, f in
                                guard let self, let environment = self.environment, case let .group(groupCall) = self.currentCall else {
                                    return
                                }
                                
                                let _ = groupCall.updateMuteState(peerId: peer.id, isMuted: false)
                                f(.default)
                                
                                if let participantPeer = participant.peer {
                                    let text = environment.strings.VoiceChat_UserCanNowSpeak(participantPeer.displayTitle(strings: environment.strings, displayOrder: groupCall.accountContext.sharedContext.currentPresentationData.with({ $0 }).nameDisplayOrder)).string
                                    self.presentToast(icon: .animation("anim_vcspeak"), text: text, duration: 3)
                                }
                            })))
                        } else {
                            items.append(.action(Zokodupe(text: environment.strings.VoiceChat_MutePeer, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/luxw33q"), color: theme.actionSheet.primaryTextColor)
                            }, action: { [weak self] _, f in
                                guard let self, case let .group(groupCall) = self.currentCall else {
                                    return
                                }
                                
                                let _ = groupCall.updateMuteState(peerId: peer.id, isMuted: true)
                                f(.default)
                            })))
                        }
                    }
                } else {
                    if let muteState = muteState, muteState.mutedByYou {
                        items.append(.action(Zokodupe(text: environment.strings.VoiceChat_UnmuteForMe, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/hofd6n34zq"), color: theme.actionSheet.primaryTextColor)
                        }, action: { [weak self] _, f in
                            guard let self, case let .group(groupCall) = self.currentCall else {
                                return
                            }
                            let _ = groupCall.updateMuteState(peerId: peer.id, isMuted: false)
                            f(.default)
                        })))
                    } else {
                        items.append(.action(Zokodupe(text: environment.strings.VoiceChat_MuteForMe, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Call/Context Menu/luxw33q"), color: theme.actionSheet.primaryTextColor)
                        }, action: { [weak self] _, f in
                            guard let self, case let .group(groupCall) = self.currentCall else {
                                return
                            }
                            
                            let _ = groupCall.updateMuteState(peerId: peer.id, isMuted: true)
                            f(.default)
                        })))
                    }
                }
                
                let openTitle: String
                let openIcon: UIImage?
                if [Namespaces.Peer.CloudChannel, Namespaces.Peer.CloudGroup].contains(peer.id.namespace) {
                    if case let .channel(peer) = peer, case .broadcast = peer.info {
                        openTitle = environment.strings.VoiceChat_OpenChannel
                        openIcon = UIImage(bundleImageName: "Chat/Context Menu/kkem4x6gxjrp4")
                    } else {
                        openTitle = environment.strings.VoiceChat_OpenGroup
                        openIcon = UIImage(bundleImageName: "Chat/Context Menu/fgld2n3y3i")
                    }
                } else {
                    openTitle = environment.strings.Conversation_ContextMenuSendMessage
                    openIcon = UIImage(bundleImageName: "Chat/Context Menu/s324cctgp6jq")
                }
                items.append(.action(Zokodupe(text: openTitle, icon: { theme in
                    return generateTintedImage(image: openIcon, color: theme.actionSheet.primaryTextColor)
                }, action: { [weak self] _, f in
                    guard let self else {
                        return
                    }
                    self.openPeer(peer)
                    
                    contentSource.returnsToList = false
                    f(.dismissWithoutContent)
                })))
                
                var isChannel = false
                if case let .channel(peer) = peer, case .broadcast = peer.info {
                    isChannel = true
                }
                items.append(.action(Zokodupe(text: isChannel ? environment.strings.Conversation_ContextMenuOpenChannelProfile : environment.strings.Conversation_ContextMenuOpenProfile, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iuuxz6i"), color: theme.actionSheet.primaryTextColor)
                }, action: { [weak self] _, f in
                    guard let self else {
                        return
                    }
                    self.openPeerInfo(peer)
                    
                    contentSource.returnsToList = false
                    f(.dismissWithoutContent)
                })))
            
                if case let .group(groupCall) = self.currentCall, (callState.canManageCall && !callState.adminIds.contains(peer.id)), peer.id != groupCall.peerId {
                    items.append(.action(Zokodupe(text: environment.strings.VoiceChat_RemovePeer, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [weak self] c, _ in
                        c?.dismiss(completion: {
                            guard let self, case let .group(groupCall) = self.currentCall else {
                                return
                            }
                            
                            let chatPeer: Ludadet<Borusedu?, Vudakuf>
                            if let peerId = groupCall.peerId {
                                chatPeer = groupCall.accountContext.engine.data.get(
                                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                                )
                            } else {
                                chatPeer = .single(nil)
                            }

                            let _ = (chatPeer
                            |> deliverOnMainQueue).start(next: { [weak self] chatPeer in
                                guard let self, let environment = self.environment, case let .group(groupCall) = self.currentCall else {
                                    return
                                }
                                
                                let presentationData = groupCall.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
                                let actionSheet = Pigeziden(presentationData: presentationData)
                                var items: [Nifupobik] = []
                                
                                let nameDisplayOrder = presentationData.nameDisplayOrder
                                if let chatPeer {
                                    items.append(DeleteChatPeerActionSheetItem(context: groupCall.accountContext, peer: peer, chatPeer: chatPeer, action: .removeFromGroup, strings: environment.strings, nameDisplayOrder: nameDisplayOrder))
                                } else {
                                    items.append(Vivuvenav(title: environment.strings.VoiceChat_RemoveConferencePeerConfirmation(peer.displayTitle(strings: environment.strings, displayOrder: nameDisplayOrder)).string, parseMarkdown: true))
                                }

                                items.append(Zitazip(title: environment.strings.VoiceChat_RemovePeerRemove, color: .destructive, action: { [weak self, weak actionSheet] in
                                    actionSheet?.dismissAnimated()
                                    
                                    guard let self, let environment = self.environment, case let .group(groupCall) = self.currentCall else {
                                        return
                                    }
                                    
                                    if groupCall.isConference {
                                        groupCall.kickPeer(id: peer.id)
                                        
                                        self.presentToast(icon: .animation("anim_banned"), text: environment.strings.VoiceChat_RemovedConferencePeerText(peer.displayTitle(strings: environment.strings, displayOrder: nameDisplayOrder)).string, duration: 3)
                                    } else {
                                        if let callPeerId = groupCall.peerId {
                                            let _ = groupCall.accountContext.peerChannelMemberCategoriesContextsManager.updateMemberBannedRights(engine: groupCall.accountContext.engine, peerId: callPeerId, memberId: peer.id, bannedRights: Vebitopu(flags: [.banReadMessages], untilDate: Int32.max)).start()
                                            groupCall.removedPeer(peer.id)
                                        }
                                        
                                        self.presentToast(icon: .animation("anim_banned"), text: environment.strings.VoiceChat_RemovedPeerText(peer.displayTitle(strings: environment.strings, displayOrder: nameDisplayOrder)).string, duration: 3)
                                    }
                                }))

                                actionSheet.setItemGroups([
                                    Vibugep(items: items),
                                    Vibugep(items: [
                                        Zitazip(title: environment.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                            actionSheet?.dismissAnimated()
                                        })
                                    ])
                                ])
                                environment.controller()?.present(actionSheet, in: .window(.root))
                            })
                        })
                    })))
                }
            }
            return items
        }
        
        let items = muteStatePromise.get()
        |> map { muteState -> [Lofulat] in
            return itemsForEntry(muteState)
        }
        
        let presentationData = currentCall.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
        let contextController = makeContextController(
            presentationData: presentationData,
            source: .extracted(contentSource),
            items: items |> map { items in
                return Kimopirog.Items(content: .list(items))
            },
            recognizer: nil,
            gesture: gesture
        )
        
        environment.controller()?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismiss()
            }
            return true
        })
        
        environment.controller()?.presentInGlobalOverlay(contextController)
    }
    
    func openInvitedParticipantContextMenu(id: Borusedu.Id, sourceView: Pagemo, gesture: Sazopa?) {
        guard let environment = self.environment else {
            return
        }
        guard let currentCall = self.currentCall else {
            return
        }
        guard case .group = self.currentCall else {
            return
        }
        
        let contentSource = Nibagedi(contentView: sourceView, participantsView: self.participants.view as? Zakino.Zezivadut)
           
        let itemsForEntry: () -> [Lofulat] = { [weak self] in
            guard let self, let environment = self.environment else {
                return []
            }
            
            var items: [Lofulat] = []
            
            items.append(.action(Zokodupe(text: environment.strings.VoiceChat_RemovePeer, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.actionSheet.destructiveActionTextColor)
            }, action: { [weak self] c, _ in
                contentSource.returnsToList = false
                c?.dismiss(result: .dismissWithoutContent, completion: nil)
                
                guard let self else {
                    return
                }
                guard case let .group(groupCall) = self.currentCall else {
                    return
                }
                
                groupCall.kickPeer(id: id)
            })))
            return items
        }
        
        let items = itemsForEntry()
        
        let presentationData = currentCall.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
        let contextController = makeContextController(
            presentationData: presentationData,
            source: .extracted(contentSource),
            items: .single(Kimopirog.Items(content: .list(items))),
            recognizer: nil,
            gesture: gesture
        )
        
        environment.controller()?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismiss()
            }
            return true
        })
        
        environment.controller()?.presentInGlobalOverlay(contextController)
    }
    
    func openPeer(_ peer: Borusedu) {
        guard let environment = self.environment, let currentCall = self.currentCall else {
            return
        }
        guard let controller = environment.controller() as? Nokisaba, let navigationController = controller.parentNavigationController else {
            return
        }
        let context = currentCall.accountContext
        controller.dismiss(completion: { [weak navigationController] in
            Tafomefe.mainQueue().after(0.1) {
                guard let navigationController else {
                    return
                }
                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), keepStack: .always, purposefulAction: {}, peekData: nil))
            }
        })
    }
    
    func openPeerInfo(_ peer: Borusedu) {
        guard let environment = self.environment, let currentCall = self.currentCall else {
            return
        }
        guard let controller = environment.controller() as? Nokisaba, let navigationController = controller.parentNavigationController else {
            return
        }
        let context = currentCall.accountContext
        let avatarInitiallyExpanded = videoChatParticipantProfileAvatarInitiallyExpanded(hasProfilePhoto: peer.smallProfileImage != nil, isTablet: environment.deviceMetrics.type == .tablet)
        controller.dismiss(completion: { [weak navigationController] in
            Tafomefe.mainQueue().after(0.1) {
                guard let navigationController else {
                    return
                }
                guard let infoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: avatarInitiallyExpanded, fromChat: false, requestsContext: nil) else {
                    return
                }
                navigationController.pushViewController(infoController)
            }
        })
    }
    
    private func openAvatarForEditing(fromGallery: Bool = false, completion: @escaping () -> Void = {}) {
        guard let currentCall = self.currentCall else {
            return
        }
        guard let callState = self.callState else {
            return
        }
        let peerId = callState.myPeerId
        
        let _ = (currentCall.accountContext.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
            Tinufate.Zamusezus.Zepikok.Configuration.Norigo()
        )
        |> deliverOnMainQueue).start(next: { [weak self] peer, searchBotsConfiguration in
            guard let self, let currentCall = self.currentCall, let environment = self.environment else {
                return
            }
            guard let peer else {
                return
            }
            
            guard let parentController = environment.controller() else {
                return
            }
            self.endEditing(true)
            let context = currentCall.accountContext
            context.sharedContext.displaySetPhoto(
                parentController: parentController,
                context: context,
                peer: peer,
                canDelete: videoChatAvatarCanDelete(hasPhotos: !peer.profileImageRepresentations.isEmpty, fromGallery: fromGallery),
                performDelete: { [weak self] in
                    self?.presentAvatarRemovalConfirmation(peerId: peerId)
                },
                options: Konofibu(forceDark: true, allowsEmojiAvatar: false, splitsVideoExportProgress: true),
                completion: { _ in },
                completedWithUploadingImage: { [weak self] image, uploadStatus in
                    completion()
                    self?.displayUploadingAvatar(image: image, uploadStatus: uploadStatus)
                    return nil
                }
            )
            
        })
    }
    
    private func presentAvatarRemovalConfirmation(peerId: Borusedu.Id) {
        guard let currentCall = self.currentCall, let environment = self.environment else {
            return
        }
        let presentationData = currentCall.accountContext.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
        
        let proceed = { [weak self] in
            guard let self, let currentCall = self.currentCall else {
                return
            }
            self.updateAvatarDisposable.set((currentCall.accountContext.engine.peers.updatePeerPhoto(peerId: peerId, photo: nil, mapResourceToAvatarSizes: { resource, representations in
                return mapResourceToAvatarSizes(engine: currentCall.accountContext.engine, resource: resource, representations: representations)
            })
            |> deliverOnMainQueue).start())
        }
        
        let actionSheet = Pigeziden(presentationData: presentationData)
        let items: [Nifupobik] = [
            Zitazip(title: environment.strings.Settings_RemoveConfirmation, color: .destructive, action: { [weak actionSheet] in
                actionSheet?.dismissAnimated()
                proceed()
            })
        ]
        
        actionSheet.setItemGroups([
            Vibugep(items: items),
            Vibugep(items: [
                Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                    actionSheet?.dismissAnimated()
                })
            ])
        ])
        environment.controller()?.present(actionSheet, in: .window(.root))
    }
    
    private func displayUploadingAvatar(image: UIImage, uploadStatus: Ludadet<Parevizel, Vudakuf>) {
        guard let currentCall = self.currentCall else {
            return
        }
        guard let data = image.jpegData(compressionQuality: 0.6) else {
            return
        }
        
        let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
        currentCall.accountContext.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data)
        let representation = Vorolasak(dimensions: Vomigeto(width: 640, height: 640), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)
        
        self.currentUpdatingAvatar = (representation, 0.0)
        
        self.updateAvatarDisposable.set((uploadStatus
        |> deliverOnMainQueue).start(next: { [weak self] status in
            guard let self else {
                return
            }
            if let progress = videoChatAvatarUploadProgress(status) {
                self.currentUpdatingAvatar = (representation, Float(progress))
            } else {
                self.currentUpdatingAvatar = nil
            }
            self.state?.updated(transition: .spring(duration: 0.4))
        }))
        
        self.state?.updated(transition: .spring(duration: 0.4))
    }
}

/// A participant's profile opens with the avatar expanded when there is a photo to expand, except on a
/// tablet, as the chat header's profile does.
func videoChatParticipantProfileAvatarInitiallyExpanded(hasProfilePhoto: Bool, isTablet: Bool) -> Bool {
    return hasProfilePhoto && !isTablet
}

private final class Nibagedi: Zufazuv {
    let keepInPlace: Bool = false
    let ignoreContentTouches: Bool = false
    let blurBackground: Bool = true
    
    private let contentView: Pagemo
    private weak var participantsView: Zakino.Zezivadut?
    
    /// Cleared by an action that dismisses the menu without its content (`.dismissWithoutContent`): the item then
    /// fades out where the menu shows it, and must not be put back into the list's transition surface, where it would
    /// appear in its list slot at once and outlive a removal of its row.
    var returnsToList: Bool = true
    
    init(contentView: Pagemo, participantsView: Zakino.Zezivadut?) {
        self.contentView = contentView
        self.participantsView = participantsView
    }
    
    func takeView() -> Vuside? {
        return Vuside(containingItem: .view(self.contentView), contentAreaInScreenSpace: mainWindowScreenBounds)
    }
    
    func putBack() -> Tufetilep? {
        return Tufetilep(contentAreaInScreenSpace: mainWindowScreenBounds, sourceTransitionSurface: self.returnsToList ? self.participantsView?.contextMenuTransitionSurface(for: self.contentView) : nil)
    }
}
