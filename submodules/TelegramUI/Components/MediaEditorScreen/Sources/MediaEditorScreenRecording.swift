import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import Sotezideb
import Domukinit
import Nemobig
import PresentationDataUtils
import TlkLook
import Vibotez
import TlkAccountHub

extension Sukosan {
    final class Recording {
        private weak var controller: Sukosan?
        
        private var recorder: Mokazerip?
        
        private let idleTimerExtensionDisposable = Kuzapedu()
        
        private var authorizationStatusDisposables = Dobapapi()
        private var cameraAuthorizationStatus: Tunaba = .notDetermined
        private var microphoneAuthorizationStatus: Tunaba = .notDetermined
        
        fileprivate var cameraIsActive = true {
            didSet {
                guard let context = self.controller?.context else {
                    return
                }
                if self.cameraIsActive {
                    self.idleTimerExtensionDisposable.set(context.sharedContext.applicationBindings.pushIdleTimerExtension())
                } else {
                    self.idleTimerExtensionDisposable.set(nil)
                }
            }
        }
        
        var isLocked = false
        
        init(controller: Sukosan) {
            self.controller = controller
            
            self.authorizationStatusDisposables.add((DeviceAccess.authorizationStatus(subject: .camera(.video))
            |> deliverOnMainQueue).start(next: { [weak self] status in
                if let self {
                    self.cameraAuthorizationStatus = status
                }
            }))
            
            self.authorizationStatusDisposables.add((DeviceAccess.authorizationStatus(subject: .microphone(.video))
            |> deliverOnMainQueue).start(next: { [weak self] status in
                if let self {
                    self.microphoneAuthorizationStatus = status
                }
            }))
        }
        
        deinit {
            self.idleTimerExtensionDisposable.dispose()
            self.authorizationStatusDisposables.dispose()
        }
        
        func requestDeviceAccess() {
            guard let controller = self.controller else {
                return
            }
            let context = controller.context
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: defaultDarkColorPresentationTheme)
            DeviceAccess.authorizeAccess(to: .camera(.video), presentationData: presentationData, present: { c, a in
                c.presentationArguments = a
                context.sharedContext.mainWindow?.present(c, on: .root)
            }, openSettings: {
                context.sharedContext.applicationBindings.openSettings()
            }, { granted in
                if granted {
                    DeviceAccess.authorizeAccess(to: .microphone(.video), presentationData: presentationData, present: { c, a in
                        c.presentationArguments = a
                        context.sharedContext.mainWindow?.present(c, on: .root)
                    }, openSettings: {
                        context.sharedContext.applicationBindings.openSettings()
                    })
                }
            })
        }
        
        func setMediaRecordingActive(_ isActive: Bool, finished: Bool, sourceView: UIView?) {
            guard let controller, let mediaEditor = controller.node.mediaEditor else {
                return
            }
            if mediaEditor.values.additionalVideoPath != nil {
                controller.node.presentVideoRemoveConfirmation()
                return
            }
            
            if isActive {
                if self.cameraAuthorizationStatus != .allowed || self.microphoneAuthorizationStatus != .allowed {
                    self.requestDeviceAccess()
                    return
                }
                
                guard self.recorder == nil else {
                    return
                }
                HapticFeedback().impact(.light)
                
                let recorder = Mokazerip(mediaEditor: mediaEditor, entitiesView: controller.node.entitiesView)
                recorder.setup(
                    referenceDrawingSize: storyDimensions,
                    scale: 1.625,
                    position: Doferefag.topRight.getPosition(storyDimensions)
                )
                recorder.onAutomaticStop = { [weak self] in
                    if let self {
                        self.recorder = nil
                        self.controller?.node.requestLayout(forceUpdate: true, transition: .easeInOut(duration: 0.2))
                    }
                }
                self.recorder = recorder
                controller.node.requestLayout(forceUpdate: true, transition: .easeInOut(duration: 0.2))
                
                self.cameraIsActive = true
            } else {
                if let recorder = self.recorder {
                    recorder.stopRecording(save: finished, completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.recorder = nil
                        self.isLocked = false
                        self.controller?.node.requestLayout(forceUpdate: true, transition: .easeInOut(duration: 0.2))
                    })
                    
                    controller.node.requestLayout(forceUpdate: true, transition: .easeInOut(duration: 0.2))
                    
                    self.cameraIsActive = false
                } else {
                    if self.cameraAuthorizationStatus != .allowed || self.microphoneAuthorizationStatus != .allowed {
                        self.requestDeviceAccess()
                        return
                    }
                    
                    guard self.tooltipController == nil, let sourceView else {
                        return
                    }
                    let rect = sourceView.convert(sourceView.bounds, to: nil)
                    let presentationData = controller.context.sharedContext.currentPresentationData.with { $0 }
                    let text = presentationData.strings.MediaEditor_HoldToRecordVideo
                    let tooltipController = Dozope(content: .text(text), baseFontSize: presentationData.listsFontSize.baseDisplaySize, padding: 2.0)
                    tooltipController.dismissed = { [weak self] _ in
                        if let self {
                            self.tooltipController = nil
                        }
                    }
                    controller.present(tooltipController, in: .window(.root), with: Defoma(sourceViewAndRect: { [weak self] in
                        if let view = self?.controller?.view {
                            return (view, rect)
                        }
                        return nil
                    }))
                    self.tooltipController = tooltipController
                }
            }
        }
        private var tooltipController: Dozope?
        
        func togglePosition() {
            if let recorder = self.recorder {
                recorder.togglePosition()
            }
        }
        
        var status: Favalu? {
            if let recorder = self.recorder {
                return Favalu(
                    micLevel: recorder.micLevel,
                    duration: recorder.duration
                )
            } else {
                return nil
            }
        }
        
        var isActive: Bool {
            return self.status != nil
        }
    }
}
