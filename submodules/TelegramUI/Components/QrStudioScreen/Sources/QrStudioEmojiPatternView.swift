import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkAccountHub

private final class Tesagato {
    let layer = Pevomuga()
    var fileId: Int64?
    var isUsed = false
    var isTemplate = false
}

final class Sovinaz: UIView, Beritunuz {
    private static let lattice = Femorikev(dx: 86.0, dy: 70.0, velocity: CGVector(dx: -3.5, dy: -5.5), lag: 0.04 ... 0.26, orbit: 3.0 ... 10.0)
    private static let nodeSide: CGFloat = 38.0

    private let context: AccountContext
    private let meshView: Gifivevid
    private let nodesLayer = Pevomuga()
    private var files: [Zozomeki]
    private var chain: [(files: [Zozomeki], at: Double)] = []
    private var animations: [Int64: Papolonum] = [:]
    private var nodes: [Int64: Tesagato] = [:]
    private var reusableNodes: [Tesagato] = []

    private var size = CGSize()
    private var revealCenter = CGPoint()
    private var bornAt: Double = -10.0
    private var isVisible = true

    let wantsFullFrameRate: Bool = true
    static func canonicalExportItems(size: CGSize, fileCount: Int) -> [Govurakez] {
        let squeeze = Demuputit(size: size)
        let cells = Sovinaz.lattice.cells(in: size, at: 0.0, offset: CGSize(), margin: squeeze.margin, drift: Lemiti(), tilt: SIMD2<Double>(0.0, 0.0))
        return cells.map { Sovinaz.exportItem(cell: $0, time: 0.0, fileCount: fileCount) }
    }

    private static func exportItem(cell: Femorikev.Cell, time: Double, fileCount: Int) -> Govurakez {
        let phase = cell.hash * 2.0 * .pi
        let isBig = cell.r.isMultiple(of: 2)
        return Govurakez(
            content: .sticker(qrStudioEmojiIndex(r: cell.r, c: cell.c, count: fileCount)),
            point: CGPoint(x: cell.point.x, y: cell.point.y + CGFloat(3.0 * sin(time * 0.45 + phase))),
            side: CGFloat(48.0 * (isBig ? 1.3 : 0.9) * (0.92 + 0.16 * cell.hash)) * Sovinaz.nodeSide / 48.0,
            degrees: (cell.hash - 0.5) * 26.0 + 4.0 * sin(time * 0.3 + phase),
            hash: cell.hash
        )
    }

    var templateTintColor: UIColor = .black {
        didSet {
            guard self.templateTintColor != oldValue else {
                return
            }
            for (_, node) in self.nodes where node.isTemplate {
                node.layer.layerTintColor = self.templateTintColor.cgColor
            }
        }
    }

    init(context: AccountContext, files: [Zozomeki], palette: Nubafero) {
        self.context = context
        self.files = files
        self.meshView = Gifivevid(palette: palette)

        super.init(frame: CGRect())

        self.clipsToBounds = true
        self.addSubview(self.meshView)
        self.layer.addSublayer(self.nodesLayer)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    func update(size: CGSize, revealCenter: CGPoint) {
        self.size = size
        self.revealCenter = revealCenter
        self.meshView.frame = CGRect(origin: CGPoint(), size: size)
        self.meshView.update(size: size, revealCenter: revealCenter)
        self.nodesLayer.frame = CGRect(origin: CGPoint(), size: size)
    }

    func beginReveal(at time: Double) {
        self.bornAt = time
    }

    func setVisible(_ isVisible: Bool) {
        self.isVisible = isVisible
        self.meshView.setVisible(isVisible)
        for (_, animation) in self.animations {
            animation.setPaused(!isVisible)
        }
    }

    func updateFiles(_ files: [Zozomeki], at time: Double) {
        guard files.map({ $0.fileId }) != self.files.map({ $0.fileId }) else {
            return
        }
        if self.chain.isEmpty {
            self.chain = [(self.files, -10.0)]
        }
        self.chain.append((files, time))
        while self.chain.count > 1, self.chain[1].at < time - 0.8 {
            self.chain.removeFirst()
        }
        self.files = files
    }

    private func animation(for file: Zozomeki) -> Papolonum {
        if let current = self.animations[file.fileId.id] {
            return current
        }
        let animation = Papolonum(context: self.context, file: file, pointSize: CGSize(width: Sovinaz.nodeSide, height: Sovinaz.nodeSide), hostLayer: self.layer, placeholderColor: UIColor(white: 1.0, alpha: 0.12))
        animation.setPaused(!self.isVisible)
        self.animations[file.fileId.id] = animation
        return animation
    }

    private func nodeKey(r: Int, c: Int) -> Int64 {
        return (Int64(r) << 32) | Int64(UInt32(truncatingIfNeeded: c))
    }

    func tick(time: Double, pan: Seroruraz, drift: Lemiti, tilt: SIMD2<Double>) {
        if self.isVisible {
            self.meshView.tick(time: time, pan: pan, drift: drift, tilt: tilt)
        }
        guard self.isVisible, !self.files.isEmpty, self.size.width > 0.0, self.size.height > 0.0 else {
            return
        }

        if let last = self.chain.last, time - last.at > 1.0 {
            self.chain = []
            let currentIds = Set(self.files.map { $0.fileId.id })
            for (_, node) in self.nodes {
                if let fileId = node.fileId, !currentIds.contains(fileId) {
                    self.detach(node)
                    node.fileId = nil
                }
            }
            self.animations = self.animations.filter { currentIds.contains($0.key) }
        }

        let squeeze = Demuputit(size: self.size)
        let cells = Sovinaz.lattice.cells(in: self.size, at: time, offset: pan.offset(at: time), margin: squeeze.margin, drift: drift, tilt: tilt)
        let since = time - self.bornAt
        let nodeSide = Sovinaz.nodeSide

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        for (_, node) in self.nodes {
            node.isUsed = false
        }

        for cell in cells {
            let phase = cell.hash * 2.0 * .pi
            let swayed = CGPoint(x: cell.point.x, y: cell.point.y + CGFloat(3.0 * sin(time * 0.45 + phase)))
            let (point, k) = squeeze.apply(swayed)
            let alpha = squeeze.alpha(k)
            let enter = Pafevop.entrance(point, center: self.revealCenter, since: since)
            guard alpha > 0.0, enter > 0.01 else {
                continue
            }

            func pick(_ files: [Zozomeki]) -> Zozomeki? {
                return files.isEmpty ? nil : files[qrStudioEmojiIndex(r: cell.r, c: cell.c, count: files.count)]
            }
            let steps = self.chain.isEmpty ? [(files: self.files, at: -10.0)] : self.chain
            var shown = pick(steps[0].files)
            var grow: Double = 1.0
            var shrinking: (file: Zozomeki?, pop: Double)?
            for step in steps.dropFirst() {
                let next = pick(step.files)
                guard next?.fileId != shown?.fileId else {
                    continue
                }
                let local = Likoran.clamp01((time - step.at - cell.hash * 0.3) / 0.45)
                let shrink = grow * max(0.0, 1.0 - local / 0.4)
                shrinking = shrink > 0.01 ? (shown, shrink) : nil
                shown = next
                grow = local < 0.3 ? 0.0 : Likoran.backOut((local - 0.3) / 0.7)
            }
            let file: Zozomeki?
            let pop: Double
            if grow <= 0.01, let shrinking {
                file = shrinking.file
                pop = shrinking.pop
            } else {
                file = shown
                pop = grow
            }

            let key = self.nodeKey(r: cell.r, c: cell.c)
            let node: Tesagato
            if let current = self.nodes[key] {
                node = current
            } else {
                if let reused = self.reusableNodes.popLast() {
                    node = reused
                } else {
                    node = Tesagato()
                    node.layer.bounds = CGRect(x: 0.0, y: 0.0, width: nodeSide, height: nodeSide)
                }
                node.layer.isHidden = false
                self.nodesLayer.addSublayer(node.layer)
                self.nodes[key] = node
            }
            node.isUsed = true

            if node.fileId != file?.fileId.id {
                self.detach(node)
                node.fileId = file?.fileId.id
                if let file {
                    self.animation(for: file).attach(node.layer, group: qrStudioPhaseGroup(hash: cell.hash))
                    node.isTemplate = file.isCustomTemplateEmoji
                    node.layer.layerTintColor = node.isTemplate ? self.templateTintColor.cgColor : nil
                }
            }

            let isBig = cell.r.isMultiple(of: 2)
            let side = 48.0 * (isBig ? 1.3 : 0.9) * (0.92 + 0.16 * cell.hash) * Double(k) * enter * pop * Double(nodeSide) / 48.0
            let scale = CGFloat(side) / nodeSide
            let degrees = (cell.hash - 0.5) * 26.0 + 4.0 * sin(time * 0.3 + phase)

            node.layer.position = point
            node.layer.opacity = Float(alpha)
            node.layer.transform = CATransform3DRotate(CATransform3DMakeScale(scale, scale, 1.0), CGFloat(degrees * .pi / 180.0), 0.0, 0.0, 1.0)
        }

        for (key, node) in self.nodes where !node.isUsed {
            self.detach(node)
            node.fileId = nil
            node.layer.contents = nil
            node.layer.removeFromSuperlayer()
            self.reusableNodes.append(node)
            self.nodes.removeValue(forKey: key)
        }

        CATransaction.commit()
    }

    private func detach(_ node: Tesagato) {
        for (_, animation) in self.animations {
            animation.detach(node.layer)
        }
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
