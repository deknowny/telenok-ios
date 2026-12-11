import Foundation
import SwiftUI

/// The calf of Телёнок's icon (avatars-2026-11-24/main.svg): the head and the two spots above it, placed in the
/// icon's square as the icon places them. Drawn from the icon's own paths, so it stays sharp at any size.
struct TelenokCalfShape: Shape {
    enum Part {
        case head
        case leftSpot
        case rightSpot
    }

    let part: Part

    /// The three paths in the icon's 1024 viewBox (before its inner transform).
    private static let head = "M245.6,496.6 C277.56,457.53 330.85,407.8 373.47,400.7 C416.09,393.59 458.72,455.75 501.34,453.98 C543.97,452.2 590.15,388.26 629.22,390.04 C668.29,391.82 714.47,430.89 735.78,464.63 C757.09,498.38 739.33,553.43 757.09,592.51 C774.85,631.58 840.57,663.55 842.34,699.07 C844.12,734.59 803.27,791.42 767.75,805.63 C732.23,819.84 670.07,770.11 629.22,784.32 C588.37,798.53 568.83,878.45 522.66,890.88 C476.48,903.31 398.33,880.22 352.16,858.91 C305.98,837.6 274.01,800.3 245.6,763.01 C217.18,725.71 181.66,679.53 181.66,635.13 C181.66,590.73 213.63,535.67 245.6,496.6Z"
    private static let leftSpot = "M458.78,262.17 C456.99,274.9 450.45,287.38 444.31,298.12 C438.17,308.86 430.21,317.69 421.93,326.61 C413.65,335.54 405.37,345.79 394.63,351.68 C383.89,357.57 369.67,362.42 357.49,361.97 C345.3,361.52 332.94,354.21 321.53,348.99 C310.12,343.77 299.28,338.38 289.01,330.64 C278.74,322.91 266.36,314.01 259.92,302.6 C253.48,291.18 249.92,275.44 250.37,262.17 C250.82,248.89 255.14,233.32 262.6,222.93 C270.06,212.54 284.56,205.95 295.13,199.81 C305.69,193.66 315.61,190.13 326.01,186.08 C336.4,182.03 345.7,178.62 357.49,175.49 C369.27,172.36 383.94,165.62 396.72,167.28 C409.5,168.95 424.45,176.41 434.17,185.48 C443.89,194.56 450.95,208.96 455.05,221.74 C459.16,234.52 460.57,249.44 458.78,262.17Z"
    private static let rightSpot = "M642.27,208.89 C642.75,217.36 641.29,226.57 638.6,234.94 C635.9,243.3 631.75,251.75 626.13,259.08 C620.51,266.4 613.23,275.17 604.87,278.9 C596.5,282.63 585.5,281.69 575.94,281.45 C566.37,281.21 556.41,280.63 547.49,277.46 C538.56,274.29 527.61,269.73 522.39,262.43 C517.17,255.13 517.25,242.59 516.16,233.66 C515.06,224.74 515.36,216.96 515.84,208.89 C516.32,200.81 517.19,193.41 519.03,185.23 C520.87,177.05 522.12,167.3 526.87,159.81 C531.61,152.33 539.31,144.76 547.49,140.31 C555.66,135.86 566.45,133.12 575.94,133.12 C585.42,133.12 596.4,135.68 604.39,140.31 C612.38,144.95 618.67,153.63 623.89,160.93 C629.11,168.23 632.65,176.12 635.72,184.11 C638.78,192.1 641.79,200.41 642.27,208.89Z"

    private static let paths: [Part: Path] = [
        .head: parse(head),
        .leftSpot: parse(leftSpot),
        .rightSpot: parse(rightSpot)
    ]

    /// The icon's inner transform: translate(512,512) scale(0.88) translate(-512.9,-518.2), in its 1024 box.
    private static func iconPoint(_ point: CGPoint) -> CGPoint {
        return CGPoint(x: 512.0 + (point.x - 512.9) * 0.88, y: 512.0 + (point.y - 518.2) * 0.88)
    }

    /// The part where the icon has it, in the square of `rect` (the circle's box).
    func path(in rect: CGRect) -> Path {
        let source = TelenokCalfShape.paths[self.part] ?? Path()
        let side = min(rect.width, rect.height)
        let scale = side / 1024.0
        let transform = CGAffineTransform(translationX: rect.midX - side / 2.0, y: rect.midY - side / 2.0)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: 512.0, y: 512.0)
            .scaledBy(x: 0.88, y: 0.88)
            .translatedBy(x: -512.9, y: -518.2)
        return source.applying(transform)
    }

    /// The anchor of a part in unit coordinates of the square: the head nods around its chin, a spot grows from its
    /// middle.
    static func anchor(_ part: Part) -> UnitPoint {
        let point: CGPoint
        switch part {
        case .head:
            point = iconPoint(CGPoint(x: 512.0, y: 880.0))
        case .leftSpot:
            point = iconPoint(CGPoint(x: 355.0, y: 265.0))
        case .rightSpot:
            point = iconPoint(CGPoint(x: 579.0, y: 208.0))
        }
        return UnitPoint(x: point.x / 1024.0, y: point.y / 1024.0)
    }

    /// The icon's paths use only absolute M, C and Z.
    private static func parse(_ string: String) -> Path {
        var path = Path()
        var numbers: [CGFloat] = []
        var command: Character = " "
        func flush() {
            switch command {
            case "M" where numbers.count >= 2:
                path.move(to: CGPoint(x: numbers[0], y: numbers[1]))
            case "C":
                var index = 0
                while index + 5 < numbers.count {
                    path.addCurve(
                        to: CGPoint(x: numbers[index + 4], y: numbers[index + 5]),
                        control1: CGPoint(x: numbers[index], y: numbers[index + 1]),
                        control2: CGPoint(x: numbers[index + 2], y: numbers[index + 3])
                    )
                    index += 6
                }
            default:
                break
            }
            numbers.removeAll()
        }
        var token = ""
        func endToken() {
            if let value = Double(token) {
                numbers.append(CGFloat(value))
            }
            token = ""
        }
        for character in string {
            if character == "M" || character == "C" || character == "Z" {
                endToken()
                flush()
                command = character
                if character == "Z" {
                    path.closeSubpath()
                }
            } else if character == "," || character == " " {
                endToken()
            } else {
                token.append(character)
            }
        }
        endToken()
        flush()
        return path
    }
}

/// Телёнок's icon as the picture of an empty state: the white calf on its dark circle (the bot's avatar). Telegram's
/// empty screens show a looping sticker; this calf nods now and then and its spots bounce. `animated: false` draws
/// the rest pose (previews, the small promo card).
public struct TelenokCalfMark: View {
    /// The icon's own colours.
    static let circleColor = Color(rgb: 0x2c2c31)
    static let calfColor = Color(rgb: 0xffffff)

    let animated: Bool

    @State private var phase: Bool = false

    public init(animated: Bool = true) {
        self.animated = animated
    }

    public var body: some View {
        ZStack {
            Circle()
                .fill(TelenokCalfMark.circleColor)
            TelenokCalfShape(part: .head)
                .fill(TelenokCalfMark.calfColor)
                .rotationEffect(.degrees(self.phase ? -5.0 : 0.0), anchor: TelenokCalfShape.anchor(.head))
            TelenokCalfShape(part: .leftSpot)
                .fill(TelenokCalfMark.calfColor)
                .scaleEffect(self.phase ? 1.12 : 1.0, anchor: TelenokCalfShape.anchor(.leftSpot))
                .offset(y: self.phase ? -2.0 : 0.0)
            TelenokCalfShape(part: .rightSpot)
                .fill(TelenokCalfMark.calfColor)
                .scaleEffect(self.phase ? 1.16 : 1.0, anchor: TelenokCalfShape.anchor(.rightSpot))
                .offset(y: self.phase ? -3.0 : 0.0)
        }
        .aspectRatio(1.0, contentMode: .fit)
        .onAppear {
            guard self.animated else {
                return
            }
            withAnimation(Animation.easeInOut(duration: 0.9).delay(0.6).repeatForever(autoreverses: true)) {
                self.phase = true
            }
        }
        .accessibilityHidden(true)
    }
}
