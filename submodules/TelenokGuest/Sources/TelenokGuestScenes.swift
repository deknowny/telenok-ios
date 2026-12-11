import Foundation
import SwiftUI

/// The colours a guest scene draws with. Built on the account's presentation theme (TelegramUI side) so the scenes
/// read in light and dark: the ink and surfaces follow the theme, the device bodies stay the icon's near-black (as the
/// calf's circle does) so a phone looks like a switched-off phone in either theme, and the accent is the app's accent.
public struct TelenokGuestScenePalette: Equatable {
    public var accent: Color
    public var accentSoft: Color
    public var ink: Color
    public var inkSecondary: Color
    public var device: Color
    public var deviceScreen: Color
    public var surface: Color
    public var isDark: Bool
    /// The screen's background (the icon's badge is ringed with it) and the ink on the accent.
    public var background: Color
    public var onAccent: Color

    public init(accent: Color, accentSoft: Color, ink: Color, inkSecondary: Color, device: Color, deviceScreen: Color, surface: Color, isDark: Bool, background: Color = Color.white, onAccent: Color = Color.white) {
        self.accent = accent
        self.accentSoft = accentSoft
        self.ink = ink
        self.inkSecondary = inkSecondary
        self.device = device
        self.deviceScreen = deviceScreen
        self.surface = surface
        self.isDark = isDark
        self.background = background
        self.onAccent = onAccent
    }

    public static let placeholder = TelenokGuestScenePalette(
        accent: Color(rgb: 0x3e88f7),
        accentSoft: Color(rgb: 0x3e88f7, alpha: 0.18),
        ink: Color(rgb: 0xffffff),
        inkSecondary: Color(rgb: 0xffffff, alpha: 0.55),
        device: Color(rgb: 0x2c2c31),
        deviceScreen: Color(rgb: 0x17171a),
        surface: Color(rgb: 0x2c2c2e),
        isDark: true
    )

    /// A readable fill for a device's dark screen (the keyhole, a punched hole).
    var screenHole: Color {
        return self.isDark ? Color(rgb: 0x17171a) : Color.white
    }
}

/// One live native scene per pre-login tab (OD-361). Driven by `TimelineView(.animation)` so the motion is continuous
/// and analytic; `animated: false` draws one composed rest frame. The geometry is kept upright, centred and symmetric
/// (owner 07.12: the artwork must not look skewed), with one device silhouette, one stroke weight and one corner style.
public struct TelenokGuestSceneView: View {
    let scene: TelenokGuestScene
    let palette: TelenokGuestScenePalette
    let animated: Bool

    private static let restTime: Double = 1.4

    public init(scene: TelenokGuestScene, palette: TelenokGuestScenePalette, animated: Bool = true) {
        self.scene = scene
        self.palette = palette
        self.animated = animated
    }

    public var body: some View {
        Group {
            if self.animated {
                TimelineView(.animation) { timeline in
                    self.content(at: timeline.date.timeIntervalSinceReferenceDate)
                }
            } else {
                self.content(at: TelenokGuestSceneView.restTime)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func content(at time: Double) -> some View {
        switch self.scene {
        case .feed:
            TelenokFeedScene(palette: self.palette, time: time)
        case .calls:
            TelenokCallsScene(palette: self.palette, time: time)
        case .messages:
            TelenokMessagesScene(palette: self.palette, time: time)
        case .profile:
            TelenokProfileScene(palette: self.palette, time: time)
        }
    }
}

// MARK: - Shared pieces

private func loopPhase(_ time: Double, _ period: Double) -> Double {
    let p = time.truncatingRemainder(dividingBy: period) / period
    return p < 0.0 ? p + 1.0 : p
}

/// Ramps 0→1 over the in-range, holds 1, then ramps 1→0 over the out-range (fractions of a 0…1 cycle). Lets the scenes
/// drive piecewise motion from a result builder, where `if`/`else` statements are not allowed.
private func pulseValue(_ phase: Double, inStart: Double, inEnd: Double, outStart: Double, outEnd: Double) -> CGFloat {
    if phase <= inStart || phase >= outEnd {
        return 0.0
    } else if phase < inEnd {
        return CGFloat((phase - inStart) / (inEnd - inStart))
    } else if phase <= outStart {
        return 1.0
    } else {
        return CGFloat(1.0 - (phase - outStart) / (outEnd - outStart))
    }
}

/// The single phone silhouette every scene uses: an upright rounded body, an inset screen and a centred notch. One
/// corner style and bezel, so the four scenes' devices match.
private struct TelenokPhoneFrame<Content: View>: View {
    let palette: TelenokGuestScenePalette
    @ViewBuilder let screen: () -> Content

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let corner = w * 0.22
            let bezel: CGFloat = 4.0
            let notchWidth = w * 0.3
            let notchHeight: CGFloat = 4.0
            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(self.palette.device)
                RoundedRectangle(cornerRadius: corner - bezel, style: .continuous)
                    .fill(self.palette.deviceScreen)
                    .padding(bezel)
                self.screen()
                    .clipShape(RoundedRectangle(cornerRadius: corner - bezel, style: .continuous))
                    .padding(bezel)
                Capsule()
                    .fill(self.palette.deviceScreen)
                    .frame(width: notchWidth, height: notchHeight)
                    .position(x: w / 2.0, y: bezel + notchHeight)
            }
        }
    }
}

/// A clean generic avatar (a filled disc with a person) — unambiguous at small sizes, unlike the brand calf which reads
/// as an apple when tiny.
private struct TelenokMiniAvatar: View {
    let diameter: CGFloat
    let background: Color
    let foreground: Color

    var body: some View {
        ZStack {
            Circle().fill(self.background)
            Image(systemName: "person.fill")
                .resizable()
                .scaledToFit()
                .frame(width: self.diameter * 0.52, height: self.diameter * 0.52)
                .foregroundColor(self.foreground)
                .offset(y: self.diameter * 0.03)
        }
        .frame(width: self.diameter, height: self.diameter)
    }
}

/// A rounded diamond: a lattice point, the post-quantum cue.
private struct TelenokLatticeDot: View {
    let color: Color
    var body: some View {
        RoundedRectangle(cornerRadius: 2.0, style: .continuous)
            .fill(self.color)
            .rotationEffect(.degrees(45.0))
    }
}

// MARK: - Feed

/// «Все ваши каналы — одной лентой»: three opaque post cards in a centred stack float gently as one, the front card
/// fully covering the others, which show only by their top edge.
private struct TelenokFeedScene: View {
    let palette: TelenokGuestScenePalette
    let time: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let illoH = min(size.height * 0.80, size.width * 0.58)
            let peek: CGFloat = 12.0
            let cardHeight = illoH - 2.0 * peek
            let cardWidth = min(size.width * 0.82, 230.0)
            let centerX = size.width / 2.0
            let centerY = size.height / 2.0
            let bob = CGFloat(sin(self.time / 1.8)) * 4.0
            ZStack {
                ForEach(0 ..< 3, id: \.self) { index in
                    let depth = CGFloat(2 - index)
                    let scale = 1.0 - depth * 0.05
                    let yOffset = -depth * peek
                    // The front card sits a touch low so the back cards peek up to the block's top and the front edge
                    // reaches its bottom — the visible stack fills the same band as the other scenes.
                    TelenokPostCard(palette: self.palette, accented: index == 2, width: cardWidth, height: cardHeight)
                        .scaleEffect(scale)
                        .position(x: centerX, y: centerY + peek + yOffset + bob)
                }
            }
            .frame(width: size.width, height: size.height)
        }
    }
}

private struct TelenokPostCard: View {
    let palette: TelenokGuestScenePalette
    let accented: Bool
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let pad = self.height * 0.14
        return HStack(spacing: pad * 0.9) {
            VStack(alignment: .leading, spacing: pad * 0.7) {
                HStack(spacing: pad * 0.6) {
                    TelenokMiniAvatar(diameter: self.height * 0.26, background: self.palette.accentSoft, foreground: self.palette.accent)
                    RoundedRectangle(cornerRadius: 3.0).fill(self.palette.ink.opacity(0.85)).frame(width: self.width * 0.3, height: self.height * 0.1)
                }
                RoundedRectangle(cornerRadius: 3.0).fill(self.palette.inkSecondary).frame(width: self.width * 0.44, height: self.height * 0.075)
                RoundedRectangle(cornerRadius: 3.0).fill(self.palette.inkSecondary).frame(width: self.width * 0.32, height: self.height * 0.075)
                Spacer(minLength: 0.0)
                HStack(spacing: pad * 0.5) {
                    Image(systemName: "heart.fill").font(.system(size: self.height * 0.12)).foregroundColor(self.palette.accent)
                    RoundedRectangle(cornerRadius: 3.0).fill(self.palette.inkSecondary).frame(width: self.width * 0.1, height: self.height * 0.06)
                }
            }
            RoundedRectangle(cornerRadius: self.height * 0.1, style: .continuous)
                .fill(self.accented ? self.palette.accent.opacity(0.85) : self.palette.accentSoft)
                .frame(width: self.width * 0.24)
        }
        .padding(pad)
        .frame(width: self.width, height: self.height)
        .background(
            RoundedRectangle(cornerRadius: self.height * 0.14, style: .continuous)
                .fill(self.palette.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: self.height * 0.14, style: .continuous)
                        .stroke(self.palette.inkSecondary.opacity(0.12), lineWidth: 1.0)
                )
        )
    }
}

// MARK: - Calls

/// «Постквантовые звонки»: two upright phones face forward; a lattice of key dots streams along a level line between
/// them into the padlock at the centre, which pulses as the keys arrive. The lock stays shut (a clean, upright
/// padlock); the lattice is the quiet post-quantum cue.
private struct TelenokCallsScene: View {
    let palette: TelenokGuestScenePalette
    let time: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // One shared illustration-block height across all four scenes, so the visible top and bottom line up.
            let illoH = min(size.height * 0.80, size.width * 0.58)
            let phoneH = illoH
            let phoneW = illoH * 0.47
            let midY = size.height * 0.5
            let leftX = size.width * 0.19
            let rightX = size.width * 0.81
            let lockW = phoneW * 0.78

            let flow = loopPhase(self.time, 1.6)
            let pulse = loopPhase(self.time, 1.6)
            let glow = 0.4 + 0.6 * (0.5 - 0.5 * cos(pulse * 2.0 * .pi))

            let lockHalf = lockW * 0.5
            let leftSegW = (size.width / 2.0 - lockHalf) - (leftX + phoneW / 2.0)
            ZStack {
                // Two channel segments — the line does not pass under the lock.
                Capsule()
                    .fill(self.palette.accentSoft)
                    .frame(width: leftSegW, height: 2.5)
                    .position(x: (leftX + phoneW / 2.0 + size.width / 2.0 - lockHalf) / 2.0, y: midY)
                Capsule()
                    .fill(self.palette.accentSoft)
                    .frame(width: leftSegW, height: 2.5)
                    .position(x: (rightX - phoneW / 2.0 + size.width / 2.0 + lockHalf) / 2.0, y: midY)

                ForEach(0 ..< 4, id: \.self) { i in
                    let t = (flow + Double(i) / 4.0).truncatingRemainder(dividingBy: 1.0)
                    let fade = sin(t * .pi)
                    let reach = (size.width / 2.0 - lockHalf) - (leftX + phoneW / 2.0)
                    TelenokLatticeDot(color: self.palette.accent)
                        .frame(width: 7.0, height: 7.0)
                        .opacity(fade)
                        .position(x: leftX + phoneW / 2.0 + reach * CGFloat(t), y: midY)
                    TelenokLatticeDot(color: self.palette.accent)
                        .frame(width: 7.0, height: 7.0)
                        .opacity(fade)
                        .position(x: rightX - phoneW / 2.0 - reach * CGFloat(t), y: midY)
                }

                TelenokPhoneFrame(palette: self.palette) {
                    TelenokMiniAvatar(diameter: phoneW * 0.46, background: self.palette.accentSoft, foreground: self.palette.accent)
                }
                .frame(width: phoneW, height: phoneH)
                .position(x: leftX, y: midY)

                TelenokPhoneFrame(palette: self.palette) {
                    TelenokMiniAvatar(diameter: phoneW * 0.46, background: self.palette.accentSoft, foreground: self.palette.accent)
                }
                .frame(width: phoneW, height: phoneH)
                .position(x: rightX, y: midY)

                TelenokPadlock(palette: self.palette)
                    .frame(width: lockW, height: lockW * 1.2)
                    .shadow(color: self.palette.accent.opacity(0.55 * glow), radius: 9.0)
                    .position(x: size.width / 2.0, y: midY)
            }
        }
    }
}

/// A clean, upright, closed padlock: the shackle is a true arc (a semicircle with two straight legs), drawn as an open
/// stroked path so its inside stays empty; the body is a filled rounded rectangle over the legs with a round keyhole.
private struct TelenokPadlock: View {
    let palette: TelenokGuestScenePalette

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let bodyW = w * 0.9
            let bodyH = h * 0.52
            ZStack {
                TelenokShackleShape()
                    .stroke(self.palette.accent, style: StrokeStyle(lineWidth: w * 0.12, lineCap: .round, lineJoin: .round))
                    .frame(width: w, height: h)
                RoundedRectangle(cornerRadius: w * 0.17, style: .continuous)
                    .fill(self.palette.accent)
                    .frame(width: bodyW, height: bodyH)
                    .position(x: w / 2.0, y: h - bodyH / 2.0)
                Circle()
                    .fill(self.palette.screenHole)
                    .frame(width: w * 0.15, height: w * 0.15)
                    .position(x: w / 2.0, y: h - bodyH / 2.0)
            }
        }
    }
}

/// The padlock shackle: two vertical legs joined by a clean semicircular arch at the top.
private struct TelenokShackleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let radius = rect.width * 0.26
        let archCenterY = rect.height * 0.3
        let legBottomY = rect.height * 0.56
        var path = Path()
        path.move(to: CGPoint(x: cx - radius, y: legBottomY))
        path.addLine(to: CGPoint(x: cx - radius, y: archCenterY))
        path.addArc(center: CGPoint(x: cx, y: archCenterY), radius: radius, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        path.addLine(to: CGPoint(x: cx + radius, y: legBottomY))
        return path
    }
}

// MARK: - Messages

/// «Пишите тем, кто рядом»: two upright phones side by side, each showing a little chat; a bubble hops across the gap
/// while direct proximity waves pulse between them. A small lock on the bubble is the secret chat's encryption.
private struct TelenokMessagesScene: View {
    let palette: TelenokGuestScenePalette
    let time: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let illoH = min(size.height * 0.80, size.width * 0.58)
            let phoneH = illoH
            let phoneW = illoH * 0.47
            let midY = size.height * 0.5
            let leftX = size.width * 0.27
            let rightX = size.width * 0.73
            let gapX = size.width / 2.0
            let innerGap = (rightX - leftX) - phoneW

            let cycle = loopPhase(self.time, 3.2)
            let travel = min(1.0, cycle / 0.62)
            let goingRight = Int(floor(self.time / 3.2)).isMultiple(of: 2)
            let from = goingRight ? leftX : rightX
            let to = goingRight ? rightX : leftX
            let arcHeight = phoneH * 0.28
            let bx = from + (to - from) * CGFloat(travel)
            let by = midY - phoneH * 0.18 - CGFloat(sin(travel * .pi)) * arcHeight
            let visible = cycle < 0.64
            let pulse = loopPhase(self.time, 1.3)
            let appear = max(0.0, min(1.0, min(travel / 0.12, (1.0 - travel) / 0.12)))

            ZStack {
                TelenokPhoneFrame(palette: self.palette) {
                    TelenokMiniChat(palette: self.palette)
                }
                .frame(width: phoneW, height: phoneH)
                .position(x: leftX, y: midY)

                TelenokPhoneFrame(palette: self.palette) {
                    TelenokMiniChat(palette: self.palette)
                }
                .frame(width: phoneW, height: phoneH)
                .position(x: rightX, y: midY)

                ForEach(0 ..< 3, id: \.self) { i in
                    let p = (Double(pulse) + Double(i) / 3.0).truncatingRemainder(dividingBy: 1.0)
                    // Rings stay strictly between the phones: the largest is a little under the inner gap.
                    let ring = innerGap * CGFloat(0.28 + p * 0.5)
                    Circle()
                        .stroke(self.palette.accent.opacity(sin(p * .pi) * 0.5), lineWidth: 2.0)
                        .frame(width: ring, height: ring)
                        .position(x: gapX, y: midY)
                }

                TelenokChatBubble(palette: self.palette)
                    .frame(width: phoneW * 0.64, height: phoneW * 0.48)
                    .overlay(
                        Image(systemName: "lock.fill")
                            .font(.system(size: phoneW * 0.15, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.95))
                            .offset(y: -phoneW * 0.035)
                    )
                    .scaleEffect(0.4 + 0.6 * CGFloat(appear))
                    .opacity(visible ? Double(min(1.0, appear * 1.6)) : 0.0)
                    .position(x: bx, y: by)
            }
        }
    }
}

/// A tiny chat on a phone's screen: a few centred alternating bubbles.
private struct TelenokMiniChat: View {
    let palette: TelenokGuestScenePalette
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            VStack(alignment: .leading, spacing: w * 0.13) {
                self.bubble(width: w * 0.58, color: self.palette.surface, trailing: false)
                self.bubble(width: w * 0.48, color: self.palette.accent, trailing: true)
                self.bubble(width: w * 0.62, color: self.palette.surface, trailing: false)
            }
            .padding(.horizontal, w * 0.16)
            .padding(.top, w * 0.26)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }

    private func bubble(width: CGFloat, color: Color, trailing: Bool) -> some View {
        HStack(spacing: 0.0) {
            if trailing { Spacer(minLength: 0.0) }
            RoundedRectangle(cornerRadius: 4.0, style: .continuous).fill(color).frame(width: width, height: 8.0)
            if !trailing { Spacer(minLength: 0.0) }
        }
    }
}

/// A chat bubble with a small symmetric tail at the bottom (the hopping message).
private struct TelenokChatBubble: View {
    let palette: TelenokGuestScenePalette
    var body: some View {
        TelenokBubbleShape().fill(self.palette.accent)
    }
}

/// The chat bubble as ONE continuous path — a rounded rectangle whose bottom edge dips into a small centred tail — so
/// the body and tail are a single filled figure of one colour (no separate triangle, no winding artefact).
private struct TelenokBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let bodyH = h * 0.82
        let r = min(w, bodyH) * 0.3
        let midX = rect.midX
        let tailHalf = min(5.0, w * 0.12)

        var path = Path()
        path.move(to: CGPoint(x: r, y: 0.0))
        path.addLine(to: CGPoint(x: w - r, y: 0.0))
        path.addQuadCurve(to: CGPoint(x: w, y: r), control: CGPoint(x: w, y: 0.0))
        path.addLine(to: CGPoint(x: w, y: bodyH - r))
        path.addQuadCurve(to: CGPoint(x: w - r, y: bodyH), control: CGPoint(x: w, y: bodyH))
        path.addLine(to: CGPoint(x: midX + tailHalf, y: bodyH))
        path.addLine(to: CGPoint(x: midX, y: h))
        path.addLine(to: CGPoint(x: midX - tailHalf, y: bodyH))
        path.addLine(to: CGPoint(x: r, y: bodyH))
        path.addQuadCurve(to: CGPoint(x: 0.0, y: bodyH - r), control: CGPoint(x: 0.0, y: bodyH))
        path.addLine(to: CGPoint(x: 0.0, y: r))
        path.addQuadCurve(to: CGPoint(x: r, y: 0.0), control: CGPoint(x: 0.0, y: 0.0))
        path.closeSubpath()
        return path
    }
}

// MARK: - Profile

/// «Текст, рисунки и стикеры»: one upright phone shows a story canvas with a full story ring around the avatar and an
/// editor rail down the inside of the right edge; a brush stroke draws itself and a text chip pops — the tab is a
/// maker's tool.
private struct TelenokProfileScene: View {
    let palette: TelenokGuestScenePalette
    let time: Double

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // The same illustration-block height and phone size as the other scenes, so the visible top and bottom match.
            let illoH = min(size.height * 0.80, size.width * 0.58)
            let phoneH = illoH
            let phoneW = illoH * 0.47

            let draw = loopPhase(self.time, 4.0)
            let stroke = pulseValue(draw, inStart: 0.08, inEnd: 0.45, outStart: 0.80, outEnd: 0.92)

            TelenokPhoneFrame(palette: self.palette) {
                GeometryReader { s in
                    let sw = s.size.width
                    let sh = s.size.height
                    // Two readable editor tools (the phone is small): Aa and the brush, ~22 pt, fully inside the right edge.
                    let dot = max(22.0, sw * 0.34)
                    let railX = sw - dot / 2.0 - sw * 0.06
                    ZStack {
                        LinearGradient(colors: [self.palette.accent.opacity(0.9), self.palette.accentSoft], startPoint: .topLeading, endPoint: .bottomTrailing)
                            .frame(width: sw, height: sh)

                        Circle()
                            .stroke(Color.white, lineWidth: 2.5)
                            .frame(width: sw * 0.3, height: sw * 0.3)
                            .overlay(TelenokMiniAvatar(diameter: sw * 0.22, background: self.palette.accent, foreground: Color.white))
                            .position(x: sw * 0.4, y: sh * 0.2)

                        // The self-drawing brush, in the left of the canvas, clear of the editor rail.
                        TelenokBrushPath()
                            .trim(from: 0.0, to: CGFloat(stroke))
                            .stroke(Color.white, style: StrokeStyle(lineWidth: 3.0, lineCap: .round, lineJoin: .round))
                            .frame(width: sw * 0.4, height: sh * 0.14)
                            .position(x: sw * 0.35, y: sh * 0.56)

                        TelenokToolDot(system: "textformat", size: dot, on: draw > 0.5)
                            .position(x: railX, y: sh * 0.4)
                        TelenokToolDot(system: "scribble.variable", size: dot, on: stroke > 0.05 && stroke < 0.99)
                            .position(x: railX, y: sh * 0.6)
                    }
                    .frame(width: sw, height: sh)
                }
            }
            .frame(width: phoneW, height: phoneH)
            .position(x: size.width / 2.0, y: size.height / 2.0)
        }
    }
}

private struct TelenokToolDot: View {
    let system: String
    let size: CGFloat
    let on: Bool
    var body: some View {
        Image(systemName: self.system)
            .font(.system(size: self.size * 0.46, weight: .semibold))
            .foregroundColor(self.on ? Color.white : Color.white.opacity(0.7))
            .frame(width: self.size, height: self.size)
            .background(Circle().fill(Color.black.opacity(0.28)))
    }
}

/// A short, smooth freehand stroke for the profile editor demo.
private struct TelenokBrushPath: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control1: CGPoint(x: rect.minX + rect.width * 0.33, y: rect.minY),
            control2: CGPoint(x: rect.maxX - rect.width * 0.33, y: rect.maxY)
        )
        return path
    }
}

// MARK: - Icon (the pre-login tabs' picture since 08.12)

/// The picture of a pre-login tab (owner 08.12, п.8: the drawn scenes read as crooked — devices of different widths,
/// a bubble flying over a notch, cards peeking out — and their motion twitched on a re-tap). As the empty states of
/// Apple's own apps (ContentUnavailableView, Mail, Phone, Photos) and of Things, Signal, WhatsApp: one SF Symbol at
/// rest in a soft accent tile, with a small badge for what is Telenok's own there (the lock of the post-quantum key,
/// the radio of messages without internet, the brush of the stories editor, the heart of the reader's own feed).
/// Symbols are drawn by the system, so they stay crisp, upright and centred at every size, in light and dark.
public struct TelenokGuestIconView: View {
    let scene: TelenokGuestScene
    let palette: TelenokGuestScenePalette

    public init(scene: TelenokGuestScene, palette: TelenokGuestScenePalette) {
        self.scene = scene
        self.palette = palette
    }

    private var symbol: String {
        switch self.scene {
        case .feed:
            return "newspaper.fill"
        case .calls:
            return "phone.fill"
        case .messages:
            return "bubble.left.and.bubble.right.fill"
        case .profile:
            return "person.crop.circle.fill"
        }
    }

    private var badgeSymbol: String {
        switch self.scene {
        case .feed:
            return "heart.fill"
        case .calls:
            return "lock.fill"
        case .messages:
            return "antenna.radiowaves.left.and.right"
        case .profile:
            return "paintbrush.pointed.fill"
        }
    }

    public var body: some View {
        GeometryReader { proxy in
            // The tile is the square the host gives; the symbol is 44 % of it and the badge 36 %, ringed by the
            // background so it reads as cut out of the tile's corner.
            let side = min(proxy.size.width, proxy.size.height)
            let badge = floor(side * 0.36)
            let ring = max(3.0, floor(side * 0.035))
            ZStack {
                RoundedRectangle(cornerRadius: side * 0.28, style: .continuous)
                    .fill(self.palette.accentSoft)
                    .frame(width: side, height: side)
                Image(systemName: self.symbol)
                    .font(.system(size: side * 0.44, weight: .semibold))
                    .foregroundColor(self.palette.accent)
                    .frame(width: side, height: side)
                ZStack {
                    Circle()
                        .fill(self.palette.background)
                        .frame(width: badge + ring * 2.0, height: badge + ring * 2.0)
                    Circle()
                        .fill(self.palette.accent)
                        .frame(width: badge, height: badge)
                    Image(systemName: self.badgeSymbol)
                        .font(.system(size: badge * 0.48, weight: .bold))
                        .foregroundColor(self.palette.onAccent)
                }
                .position(x: side - badge * 0.38, y: side - badge * 0.38)
                .frame(width: side, height: side)
            }
            .frame(width: side, height: side)
            .position(x: proxy.size.width / 2.0, y: proxy.size.height / 2.0)
        }
        .accessibilityHidden(true)
    }
}
