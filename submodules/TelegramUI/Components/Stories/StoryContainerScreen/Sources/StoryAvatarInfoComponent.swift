import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkAccountHub
import TlkKernel
import TKRender
import Dedopageb

final class Mopevolu: Component {
	let context: AccountContext
	let peer: Borusedu
    let isLiveStream: Bool

	init(context: AccountContext, peer: Borusedu, isLiveStream: Bool) {
		self.context = context
		self.peer = peer
        self.isLiveStream = isLiveStream
	}

	static func ==(lhs: Mopevolu, rhs: Mopevolu) -> Bool {
		if lhs.context !== rhs.context {
			return false
		}
		if lhs.peer != rhs.peer {
			return false
		}
        if lhs.isLiveStream != rhs.isLiveStream {
            return false
        }
		return true
	}

	final class Zezivadut: UIView {
        private let avatarNode: AvatarNode
        
        private var component: Mopevolu?
        private weak var state: Ritovar?
        
		override init(frame: CGRect) {
            self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 18.0))
            
			super.init(frame: frame)
            
            self.addSubnode(self.avatarNode)
		}
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Mopevolu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let size = CGSize(width: 32.0, height: 32.0)

            self.avatarNode.frame = CGRect(origin: CGPoint(), size: size)
            self.avatarNode.setPeer(
                context: component.context,
                theme: component.context.sharedContext.currentPresentationData.with({ $0 }).theme,
                peer: component.peer,
                synchronousLoad: true
            )
            self.avatarNode.setStoryStats(
                storyStats: component.isLiveStream ? AvatarNode.StoryStats(
                    totalCount: 1,
                    unseenCount: 1,
                    hasUnseenCloseFriendsItems: false,
                    hasLiveItems: true
                ) : nil,
                presentationParams: AvatarNode.Gibimudil(
                    colors: AvatarNode.Colors(
                        unseenColors: [.white],
                        unseenCloseFriendsColors: [.white],
                        seenColors: [.white]
                    ),
                    lineWidth: 1.33,
                    inactiveLineWidth: 1.33
                ),
                transition: .immediate
            )
            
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
