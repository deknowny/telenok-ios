import Foundation
import CoreGraphics

/// The avatar editor's Tools tab controls — TGPhotoEditorSliderView, TGPhotoEditorGenericToolView (the list's rows are
/// made `explicit:true` by TGPhotoToolCell) and TGPhotoEditorHUDView (telenok-main 4586e98de3,
/// submodules/LegacyComponents/Sources/TGPhotoEditorSliderView.m, TGPhotoEditorGenericToolView.m, TGPhotoToolCell.m:37-50,
/// TGPhotoEditorHUDView.m, TGPhotoEditorInterfaceAssets.m:31-43, :365-393). Numbers, geometry and value mapping only;
/// the views (AuthorizationUI/Sources/TlkSignUpAvatarToolControls.swift) draw with them.
public enum TlkAvatarSliderRules {
    // MARK: - Slider constants (TGPhotoEditorSliderView.m:7-9, :39-52)

    public static let defaultLineSize: CGFloat = 3.0
    public static let margin: CGFloat = 15.0
    public static let internalMargin: CGFloat = 7.0
    public static let defaultDotSize: CGFloat = 10.5
    /// The knob: a 21×21 image, a white 17×17 ellipse at (2, 2) over a black 0.5 shadow offset (0, 0.5), blur 1.5.
    public static let knobImageSize: CGFloat = 21.0
    public static let knobEllipse = CGRect(x: 2.0, y: 2.0, width: 17.0, height: 17.0)
    public static let knobShadowOffset = CGSize(width: 0.0, height: 0.5)
    public static let knobShadowBlur: CGFloat = 1.5
    public static let knobShadowAlpha: CGFloat = 0.5
    /// `sliderBackColor` 0x808080 at 0.6, `sliderTrackColor` (also the start mark) 0xcccccc.
    public static let backColorRGB: UInt32 = 0x808080
    public static let backColorAlpha: CGFloat = 0.6
    public static let trackColorRGB: UInt32 = 0xcccccc
    /// The border drawn while the row's labels are hidden: black 0.6, 1 pt out of the back and start frames, the knob's
    /// ellipse 1 pt in.
    public static let borderAlpha: CGFloat = 0.6
    public static let borderOutset: CGFloat = 1.0
    /// The start/end marks and the positions' lines: 4 × 12.
    public static let markSize = CGSize(width: 4.0, height: 12.0)
    public static let dotInset: CGFloat = 1.5
    /// Edge tap: 16 pt at either end, not within 8 pt of the knob.
    public static let edgeTapWidth: CGFloat = 16.0
    public static let edgeTapKnobOutset: CGFloat = 8.0
    /// A tap snaps to a position within 0.3 of it.
    public static let tapSnapDistance: CGFloat = 0.3
    /// Dragging begins (interactionBegan) once the touch moves more than 1 pt along x.
    public static let dragStartDistance: CGFloat = 1.0
    /// `maybeCancelParentViewScrolling:depth:` gives up beyond depth 5 (the stock passed `depth++`, so it never grew).
    public static let parentScrollCancelMaxDepth: Int = 5

    /// The stock's single-precision epsilon (`FLT_EPSILON`).
    public static let epsilon: CGFloat = CGFloat(Float.ulpOfOne)

    public struct Slider: Equatable, Sendable {
        public var minimumValue: CGFloat = 0.0
        public var maximumValue: CGFloat = 1.0
        public var startValue: CGFloat = 0.0
        public var value: CGFloat = 0.0
        public var lowerBoundValue: CGFloat = 0.0
        public var positionsCount: Int = 0
        public var disableSnapToPositions: Bool = false
        public var knobPadding: CGFloat = TlkAvatarSliderRules.internalMargin
        public var knobSize: CGFloat = TlkAvatarSliderRules.knobImageSize
        /// `_startHidden`: set once the start value equals the minimum, never cleared (the init's start value of 0
        /// goes in without the setter, so it is visible until `startValue` is set).
        public var startHidden: Bool = false

        public init() {}

        /// `-setStartValue:`.
        public mutating func setStartValue(_ startValue: CGFloat) {
            self.startValue = startValue
            if abs(startValue - minimumValue) < TlkAvatarSliderRules.epsilon {
                startHidden = true
            }
        }

        /// `-setValue:animated:`.
        public mutating func setValue(_ newValue: CGFloat) {
            if lowerBoundValue > TlkAvatarSliderRules.epsilon {
                value = min(max(lowerBoundValue, max(newValue, minimumValue)), maximumValue)
            } else {
                value = min(max(newValue, minimumValue), maximumValue)
            }
        }

        /// `-setPositionsCount:`: tap snapping when there are positions, the double tap (reset) otherwise.
        public var tapEnabled: Bool {
            return !disableSnapToPositions && positionsCount > 1
        }

        public var doubleTapEnabled: Bool {
            return !tapEnabled
        }

        /// `-centerPositionForValue:totalLength:knobSize:vertical:`. The stock's negative-side branch reads `_value`
        /// (the current value), not the argument; kept.
        public func centerPosition(for v: CGFloat, totalLength: CGFloat, vertical: Bool) -> CGFloat {
            if minimumValue < 0 {
                let knob = knobSize
                if abs(minimumValue) > 1.0 && Int(v) == 0 {
                    return totalLength / 2
                } else if abs(v) < 0.01 {
                    return totalLength / 2
                } else {
                    let edgeValue = v > 0 ? maximumValue : minimumValue
                    if (v < 0 && vertical) || (v > 0 && !vertical) {
                        return ((totalLength + knob) / 2) + ((totalLength - knob) / 2) * abs(v / edgeValue)
                    } else {
                        return ((totalLength - knob) / 2) * abs((edgeValue - value) / edgeValue)
                    }
                }
            }
            var result = totalLength / (maximumValue - minimumValue) * (abs(minimumValue) + v)
            if vertical {
                result = totalLength - result
            }
            return result
        }

        /// `-valueForCenterPosition:totalLength:knobSize:vertical:`.
        public func value(forCenterPosition position: CGFloat, totalLength: CGFloat, vertical: Bool) -> CGFloat {
            var result: CGFloat = 0
            if minimumValue < 0 {
                let knob = knobSize
                var position = position
                if position < (totalLength - knob) / 2 {
                    var edgeValue = minimumValue
                    if vertical {
                        edgeValue = maximumValue
                        position *= -1
                    }
                    result = edgeValue + position / ((totalLength - knob) / 2) * abs(edgeValue)
                } else if position >= (totalLength - knob) / 2 && position <= (totalLength + knob) / 2 {
                    result = 0
                } else if position > (totalLength + knob) / 2 {
                    let edgeValue = vertical ? minimumValue : maximumValue
                    result = (position - ((totalLength + knob) / 2)) / ((totalLength - knob) / 2) * edgeValue
                }
            } else {
                result = minimumValue + (!vertical ? position : (totalLength - position)) / totalLength * (maximumValue - minimumValue)
            }
            return min(max(result, minimumValue), maximumValue)
        }

        /// `-handleTap:`: the position the tap snaps to, or nil.
        public func tapSnapPosition(location: CGFloat, totalLength: CGFloat) -> CGFloat? {
            let position = (location / totalLength) * CGFloat(positionsCount - 1)
            let previousPosition = max(0, position.rounded(.down))
            let nextPosition = min(CGFloat(positionsCount - 1), position.rounded(.up))
            if abs(position - previousPosition) < TlkAvatarSliderRules.tapSnapDistance {
                return previousPosition
            } else if abs(position - nextPosition) < TlkAvatarSliderRules.tapSnapDistance {
                return nextPosition
            }
            return nil
        }

        /// `-handleEdgeTap:` (on ended): the value an edge tap sets, or nil.
        public func edgeTapValue(location: CGPoint, boundsWidth: CGFloat, knobFrame: CGRect) -> CGFloat? {
            let edgeWidth = TlkAvatarSliderRules.edgeTapWidth
            if location.x < edgeWidth || location.x > boundsWidth - edgeWidth {
                let knobRect = knobFrame.insetBy(dx: -TlkAvatarSliderRules.edgeTapKnobOutset, dy: -TlkAvatarSliderRules.edgeTapKnobOutset)
                if !knobRect.contains(location) {
                    return location.x < edgeWidth ? minimumValue : maximumValue
                }
            }
            return nil
        }

        /// `-handleContinueTracking:` from the knob's drag centre (touch start/centre start already applied): the
        /// snapped drag centre and the new value.
        public func trackedDrag(dragCenter: CGFloat, size: CGSize) -> (dragCenter: CGFloat, value: CGFloat) {
            var dragCenter = dragCenter
            let vertical = !(size.width > size.height)
            var totalLength = vertical ? size.height : size.width
            totalLength -= knobPadding * 2
            if positionsCount > 1 && !disableSnapToPositions {
                var position = Int((dragCenter / totalLength * CGFloat(positionsCount - 1)).rounded(.toNearestOrAwayFromZero))
                if lowerBoundValue > 0.0 {
                    position = max(position, Int(lowerBoundValue))
                }
                dragCenter = CGFloat(position) * totalLength / CGFloat(positionsCount - 1)
            } else if lowerBoundValue > 0.0 {
                dragCenter = max(dragCenter, lowerBoundValue * totalLength)
            }
            return (dragCenter, self.value(forCenterPosition: dragCenter, totalLength: totalLength, vertical: vertical))
        }

        /// The selection haptic after a drag step (`-handleContinueTracking:`).
        public func dragFeedback(previousValue: CGFloat) -> Bool {
            return previousValue != value && !disableSnapToPositions
                && (positionsCount > 1 || value == minimumValue || value == maximumValue
                    || (minimumValue != startValue && value == startValue))
        }

        /// `-layoutSubviews`: the knob's frame (the drag centre while tracking without positions).
        public func knobFrame(size: CGSize, tracking: Bool, dragCenter: CGFloat) -> CGRect {
            let vertical = size.width < size.height
            let totalLength = (vertical ? size.height : size.width) - TlkAvatarSliderRules.internalMargin * 2
            let sideLength = vertical ? size.width : size.height
            var knobPosition = knobPadding + (tracking && positionsCount < 2 ? dragCenter : centerPosition(for: value, totalLength: totalLength, vertical: vertical))
            knobPosition = max(knobPadding, min(knobPosition, knobPadding + totalLength))
            let frame = CGRect(x: knobPosition - knobSize / 2, y: (sideLength - knobSize) / 2, width: knobSize, height: knobSize)
            if size.width > size.height {
                return frame
            }
            return CGRect(x: frame.origin.y, y: frame.origin.x, width: frame.width, height: frame.height)
        }

        public struct Frames: Equatable, Sendable {
            public var back: CGRect
            public var track: CGRect
            public var start: CGRect
            public var end: CGRect
            public var knob: CGRect
            public var lowerBoundPosition: CGFloat
        }

        /// `-drawRect:`'s frames. While tracking the drawn knob follows the drag centre even with positions (layout
        /// snaps it; the stock's draw and layout differ there).
        public func drawFrames(size: CGSize, lineSize: CGFloat, tracking: Bool, dragCenter: CGFloat) -> Frames {
            let margin = TlkAvatarSliderRules.internalMargin
            let visualMargin = positionsCount > 1 ? margin : 2.0
            var totalLength = size.width - margin * 2
            var visualTotalLength = size.width - 2 * (positionsCount > 1 ? margin : visualMargin)
            var sideLength = size.height
            var vertical = false
            if size.width < size.height {
                totalLength = size.height - margin * 2
                visualTotalLength = size.height - 2 * (positionsCount > 1 ? margin : visualMargin)
                sideLength = size.width
                vertical = true
            }
            var knobPosition = knobPadding + (tracking ? dragCenter : centerPosition(for: value, totalLength: totalLength, vertical: vertical))
            knobPosition = max(knobPadding, min(knobPosition, knobPadding + totalLength))
            let lowerBoundPosition = knobPadding + centerPosition(for: lowerBoundValue, totalLength: totalLength, vertical: vertical)

            var startPosition = visualMargin + visualTotalLength / (maximumValue - minimumValue) * (abs(minimumValue) + startValue)
            if vertical {
                startPosition = 2 * visualMargin + visualTotalLength - startPosition
            }
            var endPosition = visualMargin + visualTotalLength / (maximumValue - minimumValue) * (abs(minimumValue) + maximumValue)
            if vertical {
                endPosition = 2 * visualMargin + visualTotalLength - endPosition
            }
            var origin = startPosition
            var track = knobPosition - startPosition
            if track < 0 {
                track = abs(track)
                origin -= track
            }
            let mark = TlkAvatarSliderRules.markSize
            var back = CGRect(x: visualMargin, y: (sideLength - lineSize) / 2, width: visualTotalLength, height: lineSize)
            var trackFrame = CGRect(x: origin, y: (sideLength - lineSize) / 2, width: track, height: lineSize)
            var start = CGRect(x: startPosition - mark.width / 2, y: (sideLength - mark.height) / 2, width: mark.width, height: mark.height)
            var end = CGRect(x: endPosition - mark.width / 2, y: (sideLength - mark.height) / 2, width: mark.width, height: mark.height)
            var knob = CGRect(x: knobPosition - knobSize / 2, y: (sideLength - knobSize) / 2, width: knobSize, height: knobSize)
            if vertical {
                back = CGRect(x: back.origin.y, y: back.origin.x, width: back.height, height: back.width)
                trackFrame = CGRect(x: trackFrame.origin.y, y: trackFrame.origin.x, width: trackFrame.height, height: trackFrame.width)
                start = CGRect(x: start.origin.y, y: start.origin.x, width: start.height, height: start.width)
                end = CGRect(x: end.origin.y, y: end.origin.x, width: end.height, height: end.width)
                knob = CGRect(x: knob.origin.y, y: knob.origin.x, width: knob.width, height: knob.height)
            }
            return Frames(back: back, track: trackFrame, start: start, end: end, knob: knob, lowerBoundPosition: lowerBoundPosition)
        }

        /// The start mark is lit when the track passes its middle and the edges are displayed.
        public static func startMarkHighlighted(start: CGRect, track: CGRect, vertical: Bool, displayEdges: Bool) -> Bool {
            let highlighted = vertical ? start.midY > track.minY : start.midX < track.maxX
            return highlighted && displayEdges
        }
    }

    /// The pan recognizer begins only for a mostly horizontal velocity (`-gestureRecognizerShouldBegin:`).
    public static func panShouldBegin(velocity: CGPoint) -> Bool {
        return abs(velocity.x) > abs(velocity.y)
    }

    // MARK: - Row (TGPhotoEditorGenericToolView, explicit)

    /// The slider in a row: pan handling on, line 2, corner 1, start 0, background clear (explicit), value from the
    /// tool's integer value (TGPhotoEditorGenericToolView.m:47-60).
    public static let rowSliderLineSize: CGFloat = 2.0
    public static let rowSliderTrackCornerRadius: CGFloat = 1.0
    /// Title and value: bold system 13 (`editorItemTitleFont`); title 0x808080, white once the tool has a value; the
    /// value in the editor accent 0xffd300.
    public static let rowTitleFontSize: CGFloat = 13.0
    public static let rowTitleColorRGB: UInt32 = 0x808080
    public static let rowActiveTitleColorRGB: UInt32 = 0xffffff
    public static let accentColorRGB: UInt32 = 0xffd300
    /// The labels fade back in 0.15 s after a drag (default UIView curve, as the stock's plain `animateWithDuration:`);
    /// they hide at once when it starts and the slider is bordered meanwhile.
    public static let rowLabelsShowDuration: TimeInterval = 0.15
    public static let rowTitleSize = CGSize(width: 160.0, height: 20.0)
    public static let rowValueSize = CGSize(width: 100.0, height: 20.0)
    public static let rowSliderThickness: CGFloat = 32.0

    public struct Kodegari: Equatable, Sendable {
        public var title: CGRect
        public var slider: CGRect
        public var value: CGRect
        /// The slider's hitTestEdgeInsets (negative = outset): the whole row height below/above it, the side margins.
        public var sliderHitOutsets: (top: CGFloat, left: CGFloat, bottom: CGFloat, right: CGFloat)

        public static func == (lhs: Kodegari, rhs: Kodegari) -> Bool {
            return lhs.title == rhs.title && lhs.slider == rhs.slider && lhs.value == rhs.value
                && lhs.sliderHitOutsets == rhs.sliderHitOutsets
        }
    }

    /// `-layoutSubviews` (explicit; the landscape branch is the non-explicit one and is not used by the list).
    public static func rowLayout(size: CGSize) -> Kodegari {
        let sliderMargin = margin + 7.0
        let title = CGRect(x: margin + 6.0, y: 4.0, width: rowTitleSize.width, height: rowTitleSize.height)
        let slider = CGRect(x: sliderMargin, y: 19.0, width: size.width - sliderMargin * 2.0, height: rowSliderThickness)
        let value = CGRect(x: size.width - margin - rowValueSize.width - 6.0, y: 4.0, width: rowValueSize.width, height: rowValueSize.height)
        let outsets = (top: -slider.origin.x, left: -slider.origin.y, bottom: -(size.height - slider.origin.y - slider.height), right: -slider.origin.x)
        return Kodegari(title: title, slider: slider, value: value, sliderHitOutsets: outsets)
    }

    /// `-updateColor` (explicit): white while the tool shows a value string.
    public static func rowTitleIsActive(hasStringValue: Bool) -> Bool {
        return hasStringValue
    }

    /// `-sliderValueChanged:`: the row reports `(NSInteger)floor(value)`.
    public static func rowReportedValue(_ sliderValue: CGFloat) -> Int {
        return Int(sliderValue.rounded(.down))
    }

    // MARK: - HUD (TGPhotoEditorHUDView)

    /// The background: a 21×21 rounded rect, corner 6, `panelBackgroundColor` black 0.9, stretched with 5-pt caps.
    public static let hudBackgroundImageSize: CGFloat = 21.0
    public static let hudCornerRadius: CGFloat = 6.0
    public static let hudCapInset: CGFloat = 5.0
    public static let hudBackgroundAlpha: CGFloat = 0.9
    /// Title: system 14, white, left; value: system 14 medium with monospaced digits, accent, right.
    public static let hudFontSize: CGFloat = 14.0
    public static let hudPadding: CGFloat = 8.0
    public static let hudLabelY: CGFloat = 6.0
    public static let hudValueWidth: CGFloat = 50.0
    public static let hudValueGap: CGFloat = 3.0
    public static let hudTop: CGFloat = 15.0
    public static let hudHeight: CGFloat = 30.0
    /// Show/hide: alpha in 0.1 s, ease-out, from the current state.
    public static let hudFadeDuration: TimeInterval = 0.1

    /// `-layoutSubviews`: the background's width and frame in a HUD view of `width`.
    public static func hudFrames(width: CGFloat, labelSize: CGSize, valueHeight: CGFloat, valueHidden: Bool) -> (label: CGRect, value: CGRect, background: CGRect) {
        let label = CGRect(x: hudPadding, y: hudLabelY, width: labelSize.width.rounded(.up), height: labelSize.height.rounded(.up))
        let backgroundWidth: CGFloat
        if valueHidden {
            backgroundWidth = label.width + 2.0 * hudPadding
        } else {
            backgroundWidth = 2.0 * hudPadding + label.width + hudValueWidth + hudValueGap
        }
        let value = CGRect(x: backgroundWidth - hudPadding - hudValueWidth, y: hudLabelY, width: hudValueWidth, height: valueHeight.rounded(.up))
        let background = CGRect(x: (width - backgroundWidth) / 2, y: hudTop, width: backgroundWidth, height: hudHeight)
        return (label, value, background)
    }

    /// The value label's hidden state after a call: a non-empty `-setText:` (the «Original» hold) hides it, and
    /// `-setTitle:value:` never unhides it, so once «Original» was shown the HUD keeps titles only; an empty text or
    /// title only fades the HUD out and leaves the label as it was.
    public static func hudValueHidden(wasHidden: Bool, setText text: String?) -> Bool {
        if let text = text, !text.isEmpty {
            return true
        }
        return wasHidden
    }
}
