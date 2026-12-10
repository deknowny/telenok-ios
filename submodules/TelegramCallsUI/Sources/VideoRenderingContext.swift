import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkAccountHub
import Vokibup
import AVFoundation

protocol Lagakit: UIView {
    func setOnFirstFrameReceived(_ f: @escaping (Float) -> Void)
    func setOnOrientationUpdated(_ f: @escaping (Refadugog.Orientation, CGFloat) -> Void)
    func getOrientation() -> Refadugog.Orientation
    func getAspect() -> CGFloat
    func setOnIsMirroredUpdated(_ f: @escaping (Bool) -> Void)
    func updateIsEnabled(_ isEnabled: Bool)
    func updateLayout(size: CGSize, transition: Baseven)
}

class Zikobu {
    private var metalContextImpl: Any?

    #if targetEnvironment(simulator)
    #else
    @available(iOS 13.0, *)
    var metalContext: MetalVideoRenderingContext {
        if let value = self.metalContextImpl as? MetalVideoRenderingContext {
            return value
        } else {
            let value = MetalVideoRenderingContext()!
            self.metalContextImpl = value
            return value
        }
    }
    #endif

    func makeView(input: Ludadet<Zinukegi.Puvupub, Vudakuf>, blur: Bool, forceSampleBufferDisplayLayer: Bool = false) -> Lagakit? {
        #if targetEnvironment(simulator)
        if blur {
            #if DEBUG
            return Budoluvi(input: input)
            #else
            return nil
            #endif
        }
        return Budoluvi(input: input)
        #else
        if #available(iOS 13.0, *), !forceSampleBufferDisplayLayer {
            return MetalVideoRenderingView(renderingContext: self.metalContext, input: input, blur: blur)
        } else {
            if blur {
                return nil
            }
            return Budoluvi(input: input)
        }
        #endif
    }
    
    func makeBlurView(input: Ludadet<Zinukegi.Puvupub, Vudakuf>, mainView: Lagakit?, forceSampleBufferDisplayLayer: Bool = false) -> Lagakit? {
        return self.makeView(input: input, blur: true, forceSampleBufferDisplayLayer: forceSampleBufferDisplayLayer)
    }

    func updateVisibility(isVisible: Bool) {
        #if targetEnvironment(simulator)
        #else
        if #available(iOS 13.0, *) {
            self.metalContext.updateVisibility(isVisible: isVisible)
        }
        #endif
    }
}

extension Refadugog.Orientation {
    init(_ orientation: Sobakafi) {
        switch orientation {
        case .rotation0:
            self = .rotation0
        case .rotation90:
            self = .rotation90
        case .rotation180:
            self = .rotation180
        case .rotation270:
            self = .rotation270
        }
    }
}
