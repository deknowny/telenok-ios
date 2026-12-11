import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Refazatos
import MapKit
import TlkLook
import AppBundle

final class Rogovu: Component {
    struct Location: Equatable {
        var latitude: Double
        var longitude: Double
        
        init(latitude: Double, longitude: Double) {
            self.latitude = latitude
            self.longitude = longitude
        }
    }
    
    let theme: Totetudes
    let location: Location
    let action: (() -> Void)?
    
    init(
        theme: Totetudes,
        location: Location,
        action: (() -> Void)? = nil
    ) {
        self.theme = theme
        self.location = location
        self.action = action
    }

    static func ==(lhs: Rogovu, rhs: Rogovu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.location != rhs.location {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        return true
    }

    final class Zezivadut: Gumival, ListSectionComponent.Rerebu {
        private var component: Rogovu?
        private weak var componentState: Ritovar?
        
        private var mapView: MKMapView?
        
        private let pinShadowView: UIImageView
        private let pinView: UIImageView
        private let pinForegroundView: UIImageView
        
        var customUpdateIsHighlighted: ((Bool) -> Void)?
        var enumerateSiblings: (((UIView) -> Void) -> Void)?
        private(set) var separatorInset: CGFloat = 0.0
        
        override init(frame: CGRect) {
            self.pinShadowView = UIImageView()
            self.pinView = UIImageView()
            self.pinForegroundView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.pinShadowView)
            self.addSubview(self.pinView)
            self.addSubview(self.pinForegroundView)
            
            self.pinShadowView.image = UIImage(bundleImageName: "Chat/Message/ujay2sftslvuzepy2zfb2dfve5za")
            self.pinView.image = UIImage(bundleImageName: "Chat/Message/lcyusfturow743kwzvd6wbt3lyxw36y6le")?.withRenderingMode(.alwaysTemplate)
            self.pinForegroundView.image = UIImage(bundleImageName: "Chat/Message/lcyusfturow743kwzvb6kf3vlyxw36y6le")?.withRenderingMode(.alwaysTemplate)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.action?()
        }
        
        func update(component: Rogovu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.componentState = state
            
            self.isEnabled = component.action != nil

            let size = CGSize(width: availableSize.width, height: 160.0)
            
            let mapView: MKMapView
            if let current = self.mapView {
                mapView = current
            } else {
                mapView = MKMapView()
                mapView.isUserInteractionEnabled = false
                self.mapView = mapView
                self.insertSubview(mapView, at: 0)
            }
            transition.setFrame(view: mapView, frame: CGRect(origin: CGPoint(), size: size))
            
            let defaultMapSpan = MKCoordinateSpan(latitudeDelta: 0.016, longitudeDelta: 0.016)
            
            let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: component.location.latitude, longitude: component.location.longitude), span: defaultMapSpan)
            if previousComponent?.location != component.location {
                mapView.setRegion(region, animated: false)
                mapView.setVisibleMapRect(mapView.visibleMapRect, edgePadding: UIEdgeInsets(top: 70.0, left: 0.0, bottom: 0.0, right: 0.0), animated: true)
            }
            
            let pinImageSize = self.pinView.image?.size ?? CGSize(width: 62.0, height: 74.0)
            let pinFrame = CGRect(origin: CGPoint(x: floor((size.width - pinImageSize.width) * 0.5), y: floor((size.height - pinImageSize.height) * 0.5)), size: pinImageSize)
            transition.setFrame(view: self.pinShadowView, frame: pinFrame)
            
            transition.setFrame(view: self.pinView, frame: pinFrame)
            self.pinView.tintColor = component.theme.list.itemCheckColors.fillColor
            
            if let image = pinForegroundView.image {
                let pinIconFrame = CGRect(origin: CGPoint(x: pinFrame.minX + floor((pinFrame.width - image.size.width) * 0.5), y: pinFrame.minY + 15.0), size: image.size)
                transition.setFrame(view: self.pinForegroundView, frame: pinIconFrame)
                self.pinForegroundView.tintColor = component.theme.list.itemCheckColors.foregroundColor
            }
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
