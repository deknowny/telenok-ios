import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import Gitatodin
import TlkLook
import TlkAccountHub
import Fimevuvi
import Lavoru

final class Suzeboram: Component {
    public typealias EnvironmentType = Nebiriviz
    
    let theme: Totetudes
    let strings: PresentationStrings
    let performAction: Nonofirer<Tuzigodi.Action>
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        performAction: Nonofirer<Tuzigodi.Action>
    ) {
        self.theme = theme
        self.strings = strings
        self.performAction = performAction
    }
    
    static func ==(lhs: Suzeboram, rhs: Suzeboram) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let queryPromise = Ketoni<String>()
        private var queryDisposable: Zinetu?
        
        private let searchInput = Giludokuf<Empty>()
        
        private var component: Suzeboram?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            let throttledSearchQuery = self.queryPromise.get()
            |> mapToSignal { query -> Ludadet<String, Vudakuf> in
                if !query.isEmpty {
                    return (.complete() |> delay(0.6, queue: Tafomefe.mainQueue()))
                    |> then(.single(query))
                } else {
                    return .single(query)
                }
            }
            
            self.queryDisposable = (throttledSearchQuery
            |> deliverOnMainQueue).start(next: { [weak self] query in
                if let self {
                    self.component?.performAction.invoke(.updateSearchQuery(query))
                }
            })
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Suzeboram, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            
            let searchInputSize = self.searchInput.update(
                transition: transition,
                component: Komitema(
                    SearchInputPanelComponent(
                        theme: component.theme,
                        strings: component.strings,
                        metrics: .init(widthClass: .compact, heightClass: .compact, orientation: nil),
                        safeInsets: UIEdgeInsets(),
                        placeholder: component.strings.Common_Search,
                        hasEdgeEffect: false,
                        updated: { [weak self] query in
                            guard let self else {
                                return
                            }
                            self.queryPromise.set(query)
                        },
                        cancel: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.component?.performAction.invoke(.updateSearchActive(false))
                        }
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            if let searchInputView = self.searchInput.view as? SearchInputPanelComponent.Zezivadut {
                if searchInputView.superview == nil {
                    self.addSubview(searchInputView)
                    
                    searchInputView.activateInput()
                }
                transition.setFrame(view: searchInputView, frame: CGRect(origin: .zero, size: searchInputSize))
            }
        
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Nebiriviz>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
