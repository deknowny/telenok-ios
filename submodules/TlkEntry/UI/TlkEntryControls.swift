import Foundation
import UIKit
import SwiftUI

/// The bottom button: a 50 pt capsule in the theme's button colour with its title centred; dimmed to 55% while
/// pressed, grey while there is nothing to send, a turning ring instead of the title while the request runs.
struct TlkEntryProceed: View {
    let size: CGSize
    let title: TlkEntryInk
    let disabledTitle: TlkEntryInk
    let enabled: Bool
    let busy: Bool
    let palette: TlkEntryPalette
    let action: @MainActor () -> Void

    var body: some View {
        Button {
            if self.enabled && !self.busy {
                self.action()
            }
        } label: {
            ZStack(alignment: .topLeading) {
                let shown = self.enabled ? self.title : self.disabledTitle
                TlkEntryInkView(ink: shown)
                    .offset(x: floor((self.size.width - shown.size.width) / 2.0), y: floor((self.size.height - shown.size.height) / 2.0))
                    .opacity(self.busy ? 0.0 : 1.0)
                    .animation(.easeInOut(duration: 0.2), value: self.busy)
                if self.busy {
                    TlkEntrySpinner(color: self.enabled ? self.palette.buttonText : self.palette.buttonDisabledText, diameter: self.size.height - 22.0)
                        .offset(x: floor((self.size.width - (self.size.height - 22.0)) / 2.0), y: 11.0)
                        .transition(.opacity.animation(.easeInOut(duration: 0.2)))
                }
            }
            .frame(width: self.size.width, height: self.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(TlkEntryProceedStyle(fill: Color(self.enabled ? self.palette.buttonFill : self.palette.buttonDisabledFill), radius: self.size.height / 2.0, pressable: self.enabled && !self.busy))
        .animation(.easeInOut(duration: 0.2), value: self.enabled)
        .allowsHitTesting(!self.busy)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(self.title.text.string.string))
        .accessibilityAddTraits(.isButton)
    }
}

struct TlkEntryProceedStyle: ButtonStyle {
    let fill: Color
    let radius: CGFloat
    let pressable: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: self.radius, style: .circular).fill(self.fill))
            .opacity(self.pressable && configuration.isPressed ? 0.55 : 1.0)
    }
}

/// The progress ring: 3 pt wide with a 30° gap, one turn a second.
struct TlkEntrySpinner: View {
    let color: UIColor
    let diameter: CGFloat
    @State private var turning = false

    var body: some View {
        Circle()
            .inset(by: 1.5)
            .trim(from: 0.0, to: 330.0 / 360.0)
            .stroke(Color(self.color), style: StrokeStyle(lineWidth: 3.0, lineCap: .round))
            .frame(width: self.diameter, height: self.diameter)
            .rotationEffect(.degrees(self.turning ? 360.0 : 0.0))
            .animation(.linear(duration: 1.0).repeatForever(autoreverses: false), value: self.turning)
            .onAppear {
                self.turning = true
            }
    }
}

/// A text button (Forgot password, Reset account, the photo circle): 40% while pressed, back over 0.2 s.
struct TlkEntryDimStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.4 : 1.0)
            .animation(configuration.isPressed ? nil : .easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

/// A link inside a text: the pressed link gets a tinted rounded box behind it.
struct TlkEntryLinkStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 4.0, style: .circular).fill(configuration.isPressed ? self.tint : Color.clear))
    }
}

/// A text with tappable links: the picture, and over every link line a button.
struct TlkEntryLinkedText: View {
    let ink: TlkEntryInk
    let tint: Color
    let label: String
    let open: @MainActor () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(self.ink.linkRects().enumerated()), id: \.offset) { _, rect in
                Button {
                    self.open()
                } label: {
                    Color.clear
                        .frame(width: rect.width + 4.0, height: rect.height)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TlkEntryLinkStyle(tint: self.tint))
                .offset(x: rect.minX - 2.0, y: rect.minY)
            }
            TlkEntryInkView(ink: self.ink)
                .allowsHitTesting(false)
        }
        .frame(width: self.ink.size.width, height: self.ink.size.height, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(self.label))
        .accessibilityAddTraits(.isLink)
        .accessibilityAction {
            self.open()
        }
    }
}
