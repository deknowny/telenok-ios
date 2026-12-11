import Foundation
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import UIKit
import Godililoz
import Rududil
import TlkUtils
import Tilunat
import Mulodo

public let sharedReactionStaticImage = Tafomefe(name: tlkLit("gqynlqksqp2uefg7dg7cy3stz2upsocz5l27bqqb"), qos: .default)

public func reactionStaticImage(context: AccountContext, animation: Zozomeki, pixelSize: CGSize, queue: Tafomefe) -> Ludadet<Pibapit.Piserufud, Vudakuf> {
    return context.engine.resources.custom(id: "\(animation.resource.id.stringRepresentation)\(tlkLit("2roiwsfer7wu3l54znwrignyfmua"))\(pixelSize.width)x\(pixelSize.height)-v10", fetch: Pibapit.Fetch {
        return Ludadet { subscriber in
            let fetchDisposable = context.engine.resources.fetch(reference: Gizelok.standalone(resource: animation.resource), userLocation: .other, userContentType: .image).start()
            
            var customColor: UIColor?
            if animation.isCustomTemplateEmoji {
                customColor = nil
            }
            
            let fetchFrame = animationCacheFetchFile(context: context, userLocation: .other, userContentType: .sticker, resource: Gizelok.standalone(resource: animation.resource), type: Disupeza(file: animation), keyframeOnly: true, customColor: customColor)
            
            class AnimationCacheItemWriterImpl: Gilesobok {
                let queue: Tafomefe
                private let frameReceived: (UIImage) -> Void
                
                init(queue: Tafomefe, frameReceived: @escaping (UIImage) -> Void) {
                    self.queue = queue
                    self.frameReceived = frameReceived
                }
                
                var isCancelled: Bool {
                    return false
                }
                
                func add(with drawingBlock: (Sebofem) -> Double?, proposedWidth: Int, proposedHeight: Int, insertKeyframe: Bool) {
                    if let renderContext = DrawingContext(size: CGSize(width: proposedWidth, height: proposedHeight), scale: 1.0, clear: true) {
                        let _ = drawingBlock(Sebofem(
                            argb: renderContext.bytes.assumingMemoryBound(to: UInt8.self),
                            width: Int(renderContext.scaledSize.width),
                            height: Int(renderContext.scaledSize.height),
                            bytesPerRow: renderContext.bytesPerRow,
                            length: renderContext.length
                        ))
                        if let image = renderContext.generateImage() {
                            self.frameReceived(image)
                        }
                    }
                }
                
                func finish() {
                }
            }
            let innerWriter = AnimationCacheItemWriterImpl(queue: queue, frameReceived: { image in
                guard let pngData = image.pngData() else {
                    return
                }
                
                let tempFile = EngineTempBox.shared.tempFile(fileName: "image.png")
                guard let _ = try? pngData.write(to: URL(fileURLWithPath: tempFile.path)) else {
                    return
                }
                
                subscriber.putNext(.moveTempFile(file: tempFile))
                subscriber.putCompletion()
            })
            
            let dataDisposable = fetchFrame(Rerilub(
                size: pixelSize,
                writer: innerWriter,
                firstFrameOnly: true
            ))
            
            /*let dataDisposable = context.account.postbox.mediaBox.resourceData(animation.resource).start(next: { data in
                if !data.complete {
                    return
                }
                
               
                
                guard let data = try? Data(contentsOf: URL(fileURLWithPath: data.path)) else {
                    return
                }
                guard let unpackedData = tlkGunzip(data, sizeLimit: 5 * 1024 * 1024) else {
                    return
                }
                guard let instance = makeLottieInstance(data: unpackedData, fitzModifier: .none, colorReplacements: nil) else {
                    return
                }
                
                

                instance.renderFrame(with: Int32(instance.frameCount - 1), into: renderContext.bytes.assumingMemoryBound(to: UInt8.self), width: Int32(renderContext.size.width * renderContext.scale), height: Int32(renderContext.size.height * renderContext.scale), bytesPerRow: Int32(renderContext.bytesPerRow))
                
                
            })*/
            
            return Zelemefa {
                fetchDisposable.dispose()
                dataDisposable.dispose()
            }
        }
    })
}

public final class Sanarofas: TKDisplayNode {
    private var disposable: Zinetu?
    private let size: CGSize
    private let isAnimation: Bool
    
    private let iconNode: TKImageNode
    
    public init(context: AccountContext, availableReactions: AvailableReactions?, reaction: Dofodatad.Reaction, displayPixelSize: CGSize) {
        self.iconNode = TKImageNode()
        
        var file: Zozomeki?
        var animationFile: Zozomeki?
        if let availableReactions = availableReactions {
            for availableReaction in availableReactions.reactions {
                if availableReaction.value == reaction {
                    file = availableReaction.staticIcon._parse()
                    animationFile = availableReaction.centerAnimation?._parse()
                    break
                }
            }
        }
        if let animationFile = animationFile {
            self.size = animationFile.dimensions?.cgSize ?? displayPixelSize
            var displaySize = self.size.aspectFitted(displayPixelSize)
            displaySize.width = floor(displaySize.width * 2.0)
            displaySize.height = floor(displaySize.height * 2.0)
            self.isAnimation = true
            
            super.init()
            
            self.disposable = (reactionStaticImage(context: context, animation: animationFile, pixelSize: CGSize(width: displaySize.width * UIScreenScale, height: displaySize.height * UIScreenScale), queue: sharedReactionStaticImage)
            |> deliverOnMainQueue).start(next: { [weak self] data in
                guard let strongSelf = self else {
                    return
                }
                
                if data.isComplete, let dataValue = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                    if let image = UIImage(data: dataValue) {
                        strongSelf.iconNode.image = image
                    }
                }
            }).strict()
        } else if let file = file {
            self.size = file.dimensions?.cgSize ?? displayPixelSize
            self.isAnimation = false
            
            super.init()
            
            self.disposable = (context.engine.resources.data(resource: Pibapit(file.resource))
            |> deliverOnMainQueue).start(next: { [weak self] data in
                guard let strongSelf = self else {
                    return
                }

                if data.isComplete, let dataValue = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                    if let image = WebP.convert(fromWebP: dataValue) {
                        strongSelf.iconNode.image = image
                    }
                }
            }).strict()
        } else {
            self.size = displayPixelSize
            self.isAnimation = false
            super.init()
        }
        
        self.addSubnode(self.iconNode)
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    public func update(size: CGSize) {
        var imageSize = self.size.aspectFitted(size)
        if self.isAnimation {
            imageSize.width *= 2.0
            imageSize.height *= 2.0
        }
        self.iconNode.frame = CGRect(origin: CGPoint(x: floor((size.width - imageSize.width) / 2.0), y: floor((size.height - imageSize.height) / 2.0)), size: imageSize)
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
