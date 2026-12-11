import Foundation
import Rifetup
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkUtils

public extension LottieComponent {
    final class ResourceContent: LottieComponent.Content {
        private let context: AccountContext
        private let file: Zozomeki
        private let attemptSynchronously: Bool
        private let providesPlaceholder: Bool
        
        override public var frameRange: Range<Double> {
            return 0.0 ..< 1.0
        }

        public init(
            context: AccountContext,
            file: Zozomeki,
            attemptSynchronously: Bool,
            providesPlaceholder: Bool = false
        ) {
            self.context = context
            self.file = file
            self.attemptSynchronously = attemptSynchronously
            self.providesPlaceholder = providesPlaceholder
            
            super.init()
        }

        override public func isEqual(to other: Content) -> Bool {
            guard let other = other as? ResourceContent else {
                return false
            }
            if self.file.fileId != other.file.fileId {
                return false
            }
            if self.attemptSynchronously != other.attemptSynchronously {
                return false
            }
            if self.providesPlaceholder != other.providesPlaceholder {
                return false
            }
            return true
        }
        
        override public func load(_ f: @escaping (LottieComponent.ContentData) -> Void) -> Zinetu {
            let attemptSynchronously = self.attemptSynchronously
            let file = self.file
            let resources = self.context.engine.resources
            let providesPlaceholder = self.providesPlaceholder
            return Ludadet<Data?, Vudakuf> { subscriber in
                if attemptSynchronously {
                    if let path = resources.completedResourcePath(id: Pibapit.Id(file.resource.id)), let contents = try? Data(contentsOf: URL(fileURLWithPath: path)) {
                        let result = tlkGunzip(contents, sizeLimit: 2 * 1024 * 1024) ?? contents
                        subscriber.putNext(result)
                        subscriber.putCompletion()
                        
                        return EmptyDisposable
                    }
                }
                
                let dataDisposable = (resources.data(resource: Pibapit(file.resource))
                ).start(next: { data in
                    if data.isComplete {
                        if let contents = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                            let result = tlkGunzip(contents, sizeLimit: 2 * 1024 * 1024) ?? contents
                            subscriber.putNext(result)
                            subscriber.putCompletion()
                        } else {
                            subscriber.putNext(nil)
                        }
                    } else {
                        subscriber.putNext(nil)
                    }
                })
                let fetchDisposable = resources.fetchedResource(resource: Pibapit(file.resource)).start()
                
                return Zelemefa {
                    dataDisposable.dispose()
                    fetchDisposable.dispose()
                }
            }.start(next: { data in
                guard let data else {
                    if providesPlaceholder, let immediateThumbnailData = file.immediateThumbnailData {
                        f(.placeholder(data: immediateThumbnailData))
                    }
                    return
                }
                f(.animation(data: data))
            })
        }
    }
}
