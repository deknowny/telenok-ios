import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import SafariServices
import MobileCoreServices
import Intents
import TlkLook
import TlkPrefs
import Vibotez
import Repeliv
import Delaba
import TlkAccountHub
import Zezepati
import Lotevarus
import Lalelab
import Gasulopuk
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import Fesego
import Tasemeka
import Lupaguve
import Digule
import Savavira
import Nurakif
import Gakuniven
import Bukitu
import Fakegu
import Nekeroz
import Simagivab
import Zeserap
import Tumidela
import Fepipofas
import Ramuzimo
import Tagobafa
import Petaze
import Dedopageb
import AppBundle
import LocalizedPeerData
import Vavutale
import Tesolimu
import Bufazu
import Sivoli
import Sudased
import Zaseruded
import Ramakolag
import Zipatela
import Noladape
import Dafomabof
import Sarufeme
import Fapemib
import Lekufira
import Sadepa
import Puzuge
import Danavuru
import Vivuzo
import Zutozu
import Fupovalo
import Lisege
import Vapozip
import Betogeto
import Fifiduzan
import Divotuk
import Nemobig
import Vebaniza
import Perasube
import ChatTextLinkEditUI
import Davetikeb
import Furedi
import ImageTransparency
import Vezusivu
import Gisogizes
import Nuzegav
import Titefaf
import Vulusefe
import Lukafogud
import MediaPasteboardUI
import Lupekiga
import Rebesosov
import Sumuturas
import Vosoka
import Libovire
import Vadokamul
import Vedimas
import Dipati
import Kodidodof
import Topenima
import Manasigil
import Lilosofi
import Nubekap
import Sanosep
import Gozanab
import Kirurefa
import Zegisoper
import Penegamel
import Savufoza
import Fipifeb
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Nepolaf
import Tapafedem
import Zakodi
import Dabelome
import Zulibag
import Dodefake
import Gireda
import Fatobe
import Velevi
import Kesitugi
import Fugatuz
import Navepeset
import Fuporezor
import Kisareni

extension Fogulom {
    func requestAudioRecorder(beginWithTone: Bool, existingDraft: Gebilulu.Audio? = nil) {
        if self.audioRecorderValue == nil {
            if self.recorderFeedback == nil && existingDraft == nil {
                self.recorderFeedback = HapticFeedback()
                self.recorderFeedback?.prepareImpact(.light)
            }
            
            var resumeData: Fidigabu?
            if let existingDraft, let path = self.context.engine.resources.completedResourcePath(id: Pibapit.Id(existingDraft.resource.id)), let compressedData = try? Data(contentsOf: URL(fileURLWithPath: path), options: [.mappedIfSafe]), let recorderResumeData = existingDraft.resumeData {
                resumeData = Fidigabu(compressedData: compressedData, resumeData: recorderResumeData)
            }
            
            self.audioRecorder.set(
                self.context.sharedContext.mediaManager.audioRecorder(
                    resumeData: resumeData,
                    beginWithTone: beginWithTone,
                    pauseMusicOnRecording: self.context.sharedContext.currentMediaInputSettings.with({ $0.pauseMusicOnRecording }),
                    applicationBindings: self.context.sharedContext.applicationBindings,
                    beganWithTone: { _ in
                    }
                )
            )
        }
    }
    
    func requestVideoRecorder() {
        if self.videoRecorderValue == nil {
            if let currentInputPanelFrame = self.chatDisplayNode.currentInputPanelFrame() {
                if self.recorderFeedback == nil {
                    self.recorderFeedback = HapticFeedback()
                    self.recorderFeedback?.prepareImpact(.light)
                }
                
                var isScheduledMessages = false
                if case .scheduledMessages = self.presentationInterfaceState.subject {
                    isScheduledMessages = true
                }
                
                var isBot = false
                
                var allowLiveUpload = false
                var viewOnceAvailable = false
                if let peerId = self.chatLocation.peerId {
                    allowLiveUpload = peerId.namespace != Namespaces.Peer.SecretChat
                    viewOnceAvailable = !isScheduledMessages && peerId.namespace == Namespaces.Peer.CloudUser && peerId != self.context.account.peerId && !isBot && self.presentationInterfaceState.sendPaidMessageStars == nil
                } else if case .customChatContents = self.chatLocation {
                    allowLiveUpload = true
                }
                
                if let user = self.presentationInterfaceState.renderedPeer?.peer as? Veponis, user.botInfo != nil {
                    isBot = true
                }
                
                let controller = VideoMessageCameraScreen(
                    context: self.context,
                    updatedPresentationData: self.updatedPresentationData,
                    allowLiveUpload: allowLiveUpload,
                    viewOnceAvailable: viewOnceAvailable,
                    inputPanelFrame: (currentInputPanelFrame, self.chatDisplayNode.inputNode != nil),
                    chatNode: self.chatDisplayNode.historyNode,
                    completion: { [weak self] message, silentPosting, scheduleTime, repeatPeriod in
                        guard let self, let videoController = self.videoRecorderValue else {
                            return
                        }
                        
                        guard var message else {
                            self.recorderFeedback?.error()
                            self.recorderFeedback = nil
                            self.videoRecorder.set(.single(nil))
                            return
                        }
                        
                        let replyMessageSubject = self.presentationInterfaceState.interfaceState.replyMessageSubject
                        let correlationId = Int64.random(in: 0 ..< Int64.max)
                        message = message
                            .withUpdatedReplyToMessageId(replyMessageSubject?.subjectModel)
                            .withUpdatedCorrelationId(correlationId)
                        
                        var shouldAnimateMessageTransition = self.chatDisplayNode.shouldAnimateMessageTransition
                        if self.chatLocation.threadId == nil, let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = self.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                            shouldAnimateMessageTransition = false
                        }
                        
                        var usedCorrelationId = false
                        if scheduleTime == nil, shouldAnimateMessageTransition, let extractedView = videoController.extractVideoSnapshot() {
                            usedCorrelationId = true
                            self.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source:  .videoMessage(Dadofiguv.Source.Rakuvif(view: extractedView)), initiated: { [weak videoController, weak self] in
                                videoController?.hideVideoSnapshot()
                                guard let self else {
                                    return
                                }
                                self.videoRecorder.set(.single(nil))
                            })
                        } else {
                            self.videoRecorder.set(.single(nil))
                        }
                        
                        self.chatDisplayNode.setupSendActionOnViewUpdate({ [weak self] in
                            if let self {
                                self.chatDisplayNode.collapseInput()
                                
                                self.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                                    $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedMediaDraftState(nil).withUpdatedPostSuggestionState(nil) }
                                })
                            }
                        }, usedCorrelationId ? correlationId : nil)
                        
                        let messages = [message]
                        let effectiveSilentPosting = silentPosting ?? self.presentationInterfaceState.interfaceState.silentPosting
                        let transformedMessages = self.transformEnqueueMessages(messages, silentPosting: effectiveSilentPosting, scheduleTime: scheduleTime, repeatPeriod: repeatPeriod)
                        
                        self.sendMessages(transformedMessages)
                    }
                )
                controller.onResume = { [weak self] in
                    guard let self else {
                        return
                    }
                    self.resumeMediaRecorder()
                }
                self.videoRecorder.set(.single(controller))
            }
        }
    }
    
    func dismissMediaRecorder(_ action: Sarupavi) {
        var updatedAction = action
        var isScheduledMessages = false
        if case .scheduledMessages = self.presentationInterfaceState.subject {
            isScheduledMessages = true
        }
        
        if let _ = self.presentationInterfaceState.slowmodeState, !isScheduledMessages {
            updatedAction = .preview
        }
        
        var sendImmediately = false
        if let _ = self.presentationInterfaceState.sendPaidMessageStars, case .send = action {
            updatedAction = .preview
            sendImmediately = true
        }
        
        if let audioRecorderValue = self.audioRecorderValue {
            switch action {
            case .pause:
                audioRecorderValue.pause()
            default:
                audioRecorderValue.stop()
            }
            
            self.dismissAllTooltips()
            
            switch updatedAction {
            case .dismiss:
                self.recorderDataDisposable.set(nil)
                self.chatDisplayNode.updateRecordedMediaDeleted(true)
                self.audioRecorder.set(.single(nil))
            case .preview, .pause:
                self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                    $0.updatedInputTextPanelState { panelState in
                        return panelState.withUpdatedMediaRecordingState(.waitingForPreview)
                    }
                })
                
                var resource: Noduvudu?
                self.recorderDataDisposable.set(
                    (audioRecorderValue.takenRecordedData()
                     |> deliverOnMainQueue).startStrict(
                        next: { [weak self] data in
                            if let strongSelf = self, let data = data {
                                if data.duration < 0.5 {
                                    strongSelf.recorderFeedback?.error()
                                    strongSelf.recorderFeedback = nil
                                    strongSelf.audioRecorder.set(.single(nil))
                                    strongSelf.recorderDataDisposable.set(nil)
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                        $0.updatedInputTextPanelState { panelState in
                                            return panelState.withUpdatedMediaRecordingState(nil)
                                        }
                                    })
                                } else if let waveform = data.waveform {
                                    if resource == nil {
                                        resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max), size: Int64(data.compressedData.count))
                                        strongSelf.context.engine.resources.storeResourceData(id: Pibapit.Id(resource!.id), data: data.compressedData)
                                    }
                                    
                                    let audioWaveform: AudioWaveform
                                    if let recordedMediaPreview = strongSelf.presentationInterfaceState.interfaceState.mediaDraftState, case let .audio(audio) = recordedMediaPreview {
                                        audioWaveform = audio.waveform
                                    } else {
                                        audioWaveform = AudioWaveform(bitstream: waveform, bitsPerSample: 5)
                                    }
                                    
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                        $0.updatedInterfaceState {
                                            $0.withUpdatedMediaDraftState(.audio(
                                                Gebilulu.Audio(
                                                    resource: resource!,
                                                    fileSize: Int32(data.compressedData.count),
                                                    duration: data.duration,
                                                    waveform: audioWaveform,
                                                    trimRange: data.trimRange,
                                                    resumeData: data.resumeData
                                                )
                                            ))
                                        }.updatedInputTextPanelState { panelState in
                                            return panelState.withUpdatedMediaRecordingState(nil)
                                        }
                                    })
                                    strongSelf.recorderFeedback = nil
                                    strongSelf.updateDownButtonVisibility()
                                    
                                    if sendImmediately {
                                        strongSelf.interfaceInteraction?.sendRecordedMedia(false, false)
                                    }
                                }
                            }
                        })
                )
            case let .send(viewOnce):
                self.chatDisplayNode.updateRecordedMediaDeleted(false)
                self.recorderDataDisposable.set((audioRecorderValue.takenRecordedData()
                |> deliverOnMainQueue).startStrict(next: { [weak self] data in
                    if let strongSelf = self, let data = data {
                        if data.duration < 0.5 {
                            strongSelf.recorderFeedback?.error()
                            strongSelf.recorderFeedback = nil
                            strongSelf.audioRecorder.set(.single(nil))
                            strongSelf.recorderDataDisposable.set(nil)
                        } else {
                            let randomId = Int64.random(in: Int64.min ... Int64.max)
                            
                            let resource = Noduvudu(fileId: randomId)
                            strongSelf.context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data.compressedData)
                            
                            let waveformBuffer: Data? = data.waveform
                            
                            let correlationId = Int64.random(in: 0 ..< Int64.max)
                            var usedCorrelationId = false
                            
                            var shouldAnimateMessageTransition = strongSelf.chatDisplayNode.shouldAnimateMessageTransition
                            if strongSelf.chatLocation.threadId == nil, let channel = strongSelf.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId, let mainChannel = strongSelf.presentationInterfaceState.renderedPeer?.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                shouldAnimateMessageTransition = false
                            }
                            
                            if shouldAnimateMessageTransition, let textInputPanelNode = strongSelf.chatDisplayNode.textInputPanelNode, let micButton = textInputPanelNode.micButton {
                                usedCorrelationId = true
                                strongSelf.chatDisplayNode.messageTransitionNode.add(correlationId: correlationId, source: .audioMicInput(Dadofiguv.Source.Belefipe(micButton: micButton)), initiated: {
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    strongSelf.audioRecorder.set(.single(nil))
                                })
                            } else {
                                strongSelf.audioRecorder.set(.single(nil))
                            }
                            
                            strongSelf.chatDisplayNode.setupSendActionOnViewUpdate({
                                if let strongSelf = self {
                                    strongSelf.chatDisplayNode.collapseInput()
                                    
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                                        $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }
                                    })
                                }
                            }, usedCorrelationId ? correlationId : nil)
                            
                            var attributes: [Zinulunug.Attribute] = []
                            if viewOnce {
                                attributes.append(Lomalit(timeout: viewOnceTimeout, countdownBeginTime: nil))
                            }
                            
                            strongSelf.sendMessages([.message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: randomId), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "audio/ogg", size: Int64(data.compressedData.count), attributes: [.Audio(isVoice: true, duration: Int(data.duration), title: nil, performer: nil, waveform: waveformBuffer)], alternativeRepresentations: [])), threadId: strongSelf.chatLocation.threadId, replyToMessageId: strongSelf.presentationInterfaceState.interfaceState.replyMessageSubject?.subjectModel, replyToStoryId: nil, localGroupingKey: nil, correlationId: correlationId, bubbleUpEmojiOrStickersets: [])])
                            
                            strongSelf.recorderFeedback?.tap()
                            strongSelf.recorderFeedback = nil
                            strongSelf.recorderDataDisposable.set(nil)
                        }
                    }
                }))
            }
        } else if let videoRecorderValue = self.videoRecorderValue {
            if case .send = updatedAction {
                self.chatDisplayNode.updateRecordedMediaDeleted(false)
                videoRecorderValue.sendVideoRecording()
                self.recorderDataDisposable.set(nil)
            } else {
                if case .dismiss = updatedAction {
                    self.chatDisplayNode.updateRecordedMediaDeleted(true)
                    self.recorderDataDisposable.set(nil)
                }
                
                switch updatedAction {
                case .preview, .pause:
                    if videoRecorderValue.stopVideoRecording() {
                        self.recorderDataDisposable.set((videoRecorderValue.takenRecordedData()
                        |> deliverOnMainQueue).startStrict(next: { [weak self] data in
                            if let strongSelf = self, let data = data {
                                if data.duration < 1.0 {
                                    strongSelf.recorderFeedback?.error()
                                    strongSelf.recorderFeedback = nil
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                        $0.updatedInputTextPanelState { panelState in
                                            return panelState.withUpdatedMediaRecordingState(nil)
                                        }
                                    })
                                    strongSelf.recorderDataDisposable.set(nil)
                                    strongSelf.videoRecorder.set(.single(nil))
                                } else {
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                        $0.updatedInterfaceState {
                                            $0.withUpdatedMediaDraftState(.video(
                                                Gebilulu.Video(
                                                    duration: data.duration,
                                                    frames: data.frames,
                                                    framesUpdateTimestamp: data.framesUpdateTimestamp,
                                                    trimRange: data.trimRange
                                                )
                                            ))
                                        }.updatedInputTextPanelState { panelState in
                                            return panelState.withUpdatedMediaRecordingState(nil)
                                        }
                                    })
                                    strongSelf.recorderFeedback = nil
                                    strongSelf.updateDownButtonVisibility()
                                }
                            }
                        }))
                    }
                default:
                    self.recorderDataDisposable.set(nil)
                    self.videoRecorder.set(.single(nil))
                }
            }
        }
    }
    
    func stopMediaRecorder(pause: Bool = false) {
        if let audioRecorderValue = self.audioRecorderValue {
            if let _ = self.presentationInterfaceState.inputTextPanelState.mediaRecordingState {
                self.dismissMediaRecorder(pause ? .pause : .preview)
            } else {
                audioRecorderValue.stop()
                self.audioRecorder.set(.single(nil))
            }
        } else if let _ = self.videoRecorderValue {
            if let _ = self.presentationInterfaceState.inputTextPanelState.mediaRecordingState {
                self.dismissMediaRecorder(pause ? .pause : .preview)
            } else {
                if case .video = self.presentationInterfaceState.interfaceState.mediaDraftState {
                    return
                }
                self.videoRecorder.set(.single(nil))
            }
        }
    }
    
    func resumeMediaRecorder() {
        self.recorderDataDisposable.set(nil)
        
        self.context.sharedContext.mediaManager.playlistControl(.playback(.pause), type: nil)
        
        if let videoRecorderValue = self.videoRecorderValue {
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                $0.updatedInputTextPanelState { panelState in
                    let recordingStatus = videoRecorderValue.recordingStatus
                    return panelState.withUpdatedMediaRecordingState(.video(status: .recording(Favalu(micLevel: recordingStatus.micLevel, duration: recordingStatus.duration)), isLocked: true))
                }.updatedInterfaceState { $0.withUpdatedMediaDraftState(nil) }
            })
        } else {
            if case .video = self.presentationInterfaceState.interfaceState.mediaDraftState {
                return
            }

            let proceed = {
                self.withAudioRecorder(resuming: true, { audioRecorder in
                    audioRecorder.resume()
                    
                    self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                        $0.updatedInputTextPanelState { panelState in
                            return panelState.withUpdatedMediaRecordingState(.audio(recorder: audioRecorder, isLocked: true))
                        }.updatedInterfaceState { $0.withUpdatedMediaDraftState(nil) }
                    })
                })
            }
            
            let _ = (Dazosotig.getVoiceMessagesResumeTrimWarning(accountManager: self.context.sharedContext.accountManager)
            |> deliverOnMainQueue).start(next: { [weak self] count in
                guard let self else {
                    return
                }
                if count > 0 {
                    proceed()
                    return
                }
                if let recordedMediaPreview = self.presentationInterfaceState.interfaceState.mediaDraftState, case let .audio(audio) = recordedMediaPreview, let trimRange = audio.trimRange, trimRange.lowerBound > 0.1 || trimRange.upperBound < audio.duration {
                    self.present(
                        textAlertController(
                            context: self.context,
                            title: self.presentationData.strings.Chat_TrimVoiceMessageToResume_Title,
                            text: self.presentationData.strings.Chat_TrimVoiceMessageToResume_Text,
                            actions: [
                                Gabigo(type: .genericAction, title: self.presentationData.strings.Common_Cancel, action: {}),
                                Gabigo(type: .defaultAction, title: self.presentationData.strings.Chat_TrimVoiceMessageToResume_Proceed, action: {
                                    proceed()
                                    let _ = Dazosotig.incrementVoiceMessagesResumeTrimWarning(accountManager: self.context.sharedContext.accountManager).start()
                                })
                            ]
                        ), in: .window(.root)
                    )
                } else {
                    proceed()
                }
            })
        }
    }
    
    func lockMediaRecorder() {
        if self.presentationInterfaceState.inputTextPanelState.mediaRecordingState != nil {
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                return $0.updatedInputTextPanelState { panelState in
                    return panelState.withUpdatedMediaRecordingState(panelState.mediaRecordingState?.withLocked(true))
                }
            })
        }
        
        if let _ = self.audioRecorderValue {
            self.maybePresentAudioPauseTooltip()
        } else if let videoRecorderValue = self.videoRecorderValue {
            videoRecorderValue.lockVideoRecording()
        }
    }
    
    func deleteMediaRecording() {
        if let _ = self.audioRecorderValue {
            self.audioRecorder.set(.single(nil))
        } else if let _ = self.videoRecorderValue {
            self.videoRecorder.set(.single(nil))
        }
        
        self.recorderDataDisposable.set(nil)
        self.chatDisplayNode.updateRecordedMediaDeleted(true)
        self.updateChatPresentationInterfaceState(animated: true, interactive: true, {
            $0.updatedInterfaceState { $0.withUpdatedMediaDraftState(nil) }
        })
        self.updateDownButtonVisibility()
        
        self.dismissAllTooltips()
    }
    
    private func maybePresentAudioPauseTooltip() {
        let _ = (Dazosotig.getVoiceMessagesPauseSuggestion(accountManager: self.context.sharedContext.accountManager)
        |> deliverOnMainQueue).startStandalone(next: { [weak self] pauseCounter in
            guard let self else {
                return
            }
            
            if pauseCounter >= 3 {
                return
            } else {
                Tafomefe.mainQueue().after(0.3) {
                    self.displayPauseTooltip(text: self.presentationData.strings.Chat_PauseVoiceMessageTooltip)
                }
                let _ = Dazosotig.incrementVoiceMessagesPauseSuggestion(accountManager: self.context.sharedContext.accountManager).startStandalone()
            }
        })
    }
    
    private func displayPauseTooltip(text: String) {
        guard let layout = self.validLayout else {
            return
        }
        
        self.dismissAllTooltips()
        
        let insets = layout.insets(options: [.input])
        var screenWidth = layout.size.width
        if layout.metrics.isTablet, let windowSize = layout.metrics.windowSize {
            screenWidth = windowSize.width
        }
        
        var sideOffset: CGFloat = 18.0
        if let inputHeight = layout.inputHeight, inputHeight > 0.0 {
            sideOffset = 0.0
        }
        let location = CGRect(origin: CGPoint(x: screenWidth - layout.safeInsets.right - 50.0 - sideOffset, y: layout.size.height - insets.bottom - 128.0), size: CGSize())
        
        let tooltipController = Ronobo(
            account: self.context.account,
            sharedContext: self.context.sharedContext,
            text: .markdown(text: text),
            balancedTextLayout: true,
            constrainWidth: 240.0,
            style: .customBlur(UIColor(rgb: 0x18181a), 0.0),
            arrowStyle: .small,
            icon: nil,
            location: .point(location, .right),
            displayDuration: .default,
            inset: 8.0,
            cornerRadius: 8.0,
            shouldDismissOnTouch: { _, _ in
                return .ignore
            }
        )
        self.present(tooltipController, in: .window(.root))
    }
    
    private func withAudioRecorder(resuming: Bool, _ f: (Nimavofig) -> Void) {
        if let audioRecorder = self.audioRecorderValue {
            f(audioRecorder)
        } else if let recordedMediaPreview = self.presentationInterfaceState.interfaceState.mediaDraftState, case let .audio(audio) = recordedMediaPreview {
            self.requestAudioRecorder(beginWithTone: false, existingDraft: audio)
            if let audioRecorder = self.audioRecorderValue {
                f(audioRecorder)
                
                if !resuming {
                    self.recorderDataDisposable.set(
                        (audioRecorder.takenRecordedData()
                         |> deliverOnMainQueue).startStrict(
                            next: { [weak self] data in
                                if let strongSelf = self, let data = data {
                                    let audioWaveform = audio.waveform
                                   
                                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, {
                                        $0.updatedInterfaceState {
                                            $0.withUpdatedMediaDraftState(.audio(
                                                Gebilulu.Audio(
                                                    resource: audio.resource,
                                                    fileSize: Int32(data.compressedData.count),
                                                    duration: data.duration,
                                                    waveform: audioWaveform,
                                                    trimRange: data.trimRange,
                                                    resumeData: data.resumeData
                                                )
                                            ))
                                        }.updatedInputTextPanelState { panelState in
                                            return panelState.withUpdatedMediaRecordingState(nil)
                                        }
                                    })
                                    strongSelf.updateDownButtonVisibility()
                                }
                            })
                    )
                }
            }
        }
    }
    
    func updateTrimRange(start: Double, end: Double, updatedEnd: Bool, apply: Bool) {
        if let videoRecorder = self.videoRecorderValue {
            videoRecorder.updateTrimRange(start: start, end: end, updatedEnd: updatedEnd, apply: apply)
        } else {
            self.withAudioRecorder(resuming: false, { audioRecorder in
                audioRecorder.updateTrimRange(start: start, end: end, updatedEnd: updatedEnd, apply: apply)
            })
        }
    }
    
    func sendMediaRecording(
        silentPosting: Bool? = nil,
        scheduleTime: Int32? = nil,
        repeatPeriod: Int32? = nil,
        viewOnce: Bool = false,
        messageEffect: Gozuri? = nil,
        postpone: Bool = false
    ) {
        self.chatDisplayNode.updateRecordedMediaDeleted(false)
        
        guard let recordedMediaPreview = self.presentationInterfaceState.interfaceState.mediaDraftState else {
            return
        }
        
        switch recordedMediaPreview {
        case let .audio(audio):
            self.audioRecorder.set(.single(nil))
            
            var isScheduledMessages = false
            if case .scheduledMessages = self.presentationInterfaceState.subject {
                isScheduledMessages = true
            }
            
            if let _ = self.presentationInterfaceState.slowmodeState, !isScheduledMessages {
                if let rect = self.chatDisplayNode.frameForInputActionButton() {
                    self.interfaceInteraction?.displaySlowmodeTooltip(self.chatDisplayNode.view, rect)
                }
                return
            }
            
            self.chatDisplayNode.setupSendActionOnViewUpdate({ [weak self] in
                if let strongSelf = self {
                    strongSelf.chatDisplayNode.collapseInput()
                    
                    strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: false, {
                        $0.updatedInterfaceState { $0.withUpdatedReplyMessageSubject(nil).withUpdatedMediaDraftState(nil).withUpdatedSendMessageEffect(nil).withUpdatedPostSuggestionState(nil) }
                    })

                    strongSelf.updateDownButtonVisibility()
                }
            }, nil)
            
            var attributes: [Zinulunug.Attribute] = []
            if viewOnce {
                attributes.append(Lomalit(timeout: viewOnceTimeout, countdownBeginTime: nil))
            }
            if let messageEffect {
                attributes.append(Genepa(id: messageEffect.id))
            }
            
            let resource: Zobanuvel
            var waveform = audio.waveform
            var finalDuration: Int = Int(audio.duration)
            if let trimRange = audio.trimRange, trimRange.lowerBound > 0.0 || trimRange.upperBound < Double(audio.duration)  {
                let randomId = Int64.random(in: Int64.min ... Int64.max)
                let tempPath = NSTemporaryDirectory() + "\(Int64.random(in: 0 ..< .max)).ogg"
                resource = Sezoma(randomId: randomId, path: tempPath, trimRange: trimRange)
                self.context.engine.resources.moveResourceData(id: Pibapit.Id(audio.resource.id), toTempPath: tempPath)
                waveform = waveform.subwaveform(from: trimRange.lowerBound / Double(audio.duration), to: trimRange.upperBound / Double(audio.duration))
                finalDuration = Int(trimRange.upperBound - trimRange.lowerBound)
            } else {
                resource = audio.resource
            }
            
            let waveformBuffer = waveform.makeBitstream()
            
            let messages: [Gazalip] = [.message(text: "", attributes: attributes, inlineStickers: [:], mediaReference: .standalone(media: Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: Int64.random(in: Int64.min ... Int64.max)), partialReference: nil, resource: resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: "audio/ogg", size: Int64(audio.fileSize), attributes: [.Audio(isVoice: true, duration: finalDuration, title: nil, performer: nil, waveform: waveformBuffer)], alternativeRepresentations: [])), threadId: self.chatLocation.threadId, replyToMessageId: self.presentationInterfaceState.interfaceState.replyMessageSubject?.subjectModel, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])]
            
            let effectiveSilentPosting = silentPosting ?? self.presentationInterfaceState.interfaceState.silentPosting
            let transformedMessages = self.transformEnqueueMessages(messages, silentPosting: effectiveSilentPosting, scheduleTime: scheduleTime, repeatPeriod: repeatPeriod, postpone: postpone)
            
            guard let peerId = self.chatLocation.peerId else {
                return
            }
            
            let _ = (enqueueMessages(account: self.context.account, peerId: peerId, messages: transformedMessages)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                if let strongSelf = self, strongSelf.presentationInterfaceState.subject != .scheduledMessages {
                    strongSelf.chatDisplayNode.historyNode.scrollToEndOfHistory()
                }
            })
            
            donateSendMessageIntent(account: self.context.account, sharedContext: self.context.sharedContext, intentContext: .chat, peerIds: [peerId])
        case .video:
            guard let videoRecorderValue = self.videoRecorderValue else {
                return
            }
            videoRecorderValue.sendVideoRecording(silentPosting: silentPosting, scheduleTime: scheduleTime, repeatPeriod: repeatPeriod, messageEffect: messageEffect)
        }
    }
}
