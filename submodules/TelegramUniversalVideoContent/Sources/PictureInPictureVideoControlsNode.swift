import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import Danavuru
import AppBundle

private let leaveImage = UIImage(bundleImageName: "Media Gallery/is3usa3vsct5su3pzjtp4edclqiwp3ygla")?.precomposed()
private let pauseImage = UIImage(bundleImageName: "Media Gallery/is3usa3vsct5su3pzjtp4edclqgwh6ydla")?.precomposed()
private let playImage = UIImage(bundleImageName: "Media Gallery/b7jly7ocudbstqnkz7c4s6tbrxxwwn2a")?.precomposed()
private let closeImage = UIImage(bundleImageName: "Media Gallery/is3usa3vsct5su3pzjtp4edclqpg5yidla")?.precomposed()

final class Guvega: TKDisplayNode {
    private let leave: () -> Void
    private let playPause: () -> Void
    private let close: () -> Void
    
    private let leaveButton: TlkPIPButton
    private let pauseButton: TlkPIPButton
    private let playButton: TlkPIPButton
    private let closeButton: TlkPIPButton
    
    private var playbackStatusValue: Satekofu?
    private var statusValue: Safokafis? {
        didSet {
            if self.statusValue != oldValue {
                let playbackStatus = self.statusValue?.status
                if self.playbackStatusValue != playbackStatus {
                    self.playbackStatusValue = playbackStatus
                    if let playbackStatus = playbackStatus {
                        switch playbackStatus {
                            case .paused:
                                self.playButton.isHidden = false
                                self.pauseButton.isHidden = true
                            case .playing:
                                self.playButton.isHidden = true
                                self.pauseButton.isHidden = false
                            case let .buffering(_, whilePlaying, _, _):
                                if whilePlaying {
                                    self.playButton.isHidden = true
                                    self.pauseButton.isHidden = false
                                } else {
                                    self.playButton.isHidden = false
                                    self.pauseButton.isHidden = true
                                }
                        }
                    }
                }
            }
        }
    }
    
    private var statusDisposable: Zinetu?
    private var statusValuePromise = Promise<Safokafis>()
    
    var status: Ludadet<Safokafis, Vudakuf>? {
        didSet {
            if let status = self.status {
                self.statusValuePromise.set(status)
            } else {
                self.statusValuePromise.set(.never())
            }
        }
    }
    
    init(leave: @escaping () -> Void, playPause: @escaping () -> Void, close: @escaping () -> Void) {
        self.leave = leave
        self.playPause = playPause
        self.close = close
        
        self.leaveButton = TlkPIPButton(frame: CGRect(origin: CGPoint(), size: tlkPIPButtonSize))
        self.pauseButton = TlkPIPButton(frame: CGRect(origin: CGPoint(), size: tlkPIPButtonSize))
        self.playButton = TlkPIPButton(frame: CGRect(origin: CGPoint(), size: tlkPIPButtonSize))
        self.closeButton = TlkPIPButton(frame: CGRect(origin: CGPoint(), size: tlkPIPButtonSize))
        
        super.init()
        
        self.leaveButton.setIconImage(leaveImage)
        self.pauseButton.setIconImage(pauseImage)
        self.playButton.setIconImage(playImage)
        self.closeButton.setIconImage(closeImage)
        
        self.view.addSubview(self.leaveButton)
        self.view.addSubview(self.pauseButton)
        self.view.addSubview(self.playButton)
        self.view.addSubview(self.closeButton)
        
        self.leaveButton.addTarget(self, action: #selector(self.leavePressed), for: .touchUpInside)
        self.playButton.addTarget(self, action: #selector(self.playPausePressed), for: .touchUpInside)
        self.pauseButton.addTarget(self, action: #selector(self.playPausePressed), for: .touchUpInside)
        self.closeButton.addTarget(self, action: #selector(self.closePressed), for: .touchUpInside)
        
        self.statusDisposable = (self.statusValuePromise.get()
            |> deliverOnMainQueue).start(next: { [weak self] status in
                if let strongSelf = self {
                    strongSelf.statusValue = status
                }
            })
    }
    
    deinit {
        self.statusDisposable?.dispose()
    }
    
    func updateLayout(size: CGSize, transition: Baseven) {
        let forth = floor(size.width / 4.0)
        
        let buttonSize = tlkPIPButtonSize
        
        transition.updateFrame(view: self.leaveButton, frame: CGRect(origin: CGPoint(x: forth - floor(buttonSize.width / 2.0) - 10.0, y: size.height - buttonSize.height - 15.0), size: buttonSize))
        
        transition.updateFrame(view: self.pauseButton, frame: CGRect(origin: CGPoint(x: floor((size.width - buttonSize.width) / 2.0), y: size.height - buttonSize.height - 15.0), size: buttonSize))
        transition.updateFrame(view: self.playButton, frame: CGRect(origin: CGPoint(x: floor((size.width - buttonSize.width) / 2.0), y: size.height - buttonSize.height - 15.0), size: buttonSize))
        
        transition.updateFrame(view: self.closeButton, frame: CGRect(origin: CGPoint(x: self.playButton.frame.origin.x + forth + 10.0, y: size.height - buttonSize.height - 15.0), size: buttonSize))
    }
    
    @objc(ka91a2e33) func leavePressed() {
        self.leave()
    }
    
    @objc(k8a2ab80f) func playPausePressed() {
        self.playPause()
    }
    
    @objc func closePressed() {
        self.close()
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        return super.hitTest(point, with: event)
    }
}
