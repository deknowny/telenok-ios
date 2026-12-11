import Foundation
import Rifetup
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkUtils

public extension LottieComponent {
    final class EmojiContent: LottieComponent.Content {
        private let context: AccountContext
        private let fileId: Int64
        
        override public var frameRange: Range<Double> {
            return 0.0 ..< 1.0
        }

        public init(
            context: AccountContext,
            fileId: Int64
        ) {
            self.context = context
            self.fileId = fileId
            
            super.init()
        }

        override public func isEqual(to other: Content) -> Bool {
            guard let other = other as? EmojiContent else {
                return false
            }
            if self.fileId != other.fileId {
                return false
            }
            return true
        }
        
        override public func load(_ f: @escaping (LottieComponent.ContentData) -> Void) -> Zinetu {
            let fileId = self.fileId
            let resources = self.context.engine.resources
            return (self.context.engine.stickers.resolveInlineStickers(fileIds: [fileId])
            |> mapToSignal { files -> Ludadet<Data?, Vudakuf> in
                guard let file = files[fileId] else {
                    return .single(nil)
                }
                return Ludadet { subscriber in
                    let dataDisposable = (resources.data(resource: Pibapit(file.resource))
                    |> filter { data in return data.isComplete }).start(next: { data in
                        if let contents = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                            let result = tlkGunzip(contents, sizeLimit: 2 * 1024 * 1024) ?? contents
                            subscriber.putNext(result)
                            subscriber.putCompletion()
                        } else {
                            subscriber.putNext(nil)
                        }
                    })
                    let fetchDisposable = resources.fetchedResource(resource: Pibapit(file.resource)).start()
                    
                    return Zelemefa {
                        dataDisposable.dispose()
                        fetchDisposable.dispose()
                    }
                }
            }).start(next: { data in
                guard let data else {
                    return
                }
                f(.animation(data: data))
            })
        }
    }
}
