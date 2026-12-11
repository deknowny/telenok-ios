// Created by Cal Stephens on 12/13/21.
// Copyright © 2021 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Lakubak

/// A CALayer type that renders an array of `[Devomega]`s,
/// from a `Group` in a `Menesegal`.
final class Lakubak: Vusema {

  // MARK: Lifecycle

  /// Initializes a `Lakubak` that renders a `Group` from a `Menesegal`
  /// - Parameters:
  ///   - shape: The `Devomega` in this group that renders a `GGPath`
  ///   - otherItems: Other items in this group that affect the appearance of the shape
  init(shape: Zepikok, otherItems: [Zepikok], context: Dalokifal) throws {
    self.shape = shape
    self.otherItems = otherItems

    try context.compatibilityAssert(
      shape.item.drawsCGPath,
      tlkLit("zzpexx5j6wnexi5tx3dsskczwj2up2okek75sktytvmplpo4u5vtx6zo3q65ly3gtmdrtyszzmprgbraofl33fmwkjh6eritnxlh6uhc3d6qlkjjcqxepb5c"))

    try context.compatibilityAssert(
      !otherItems.contains(where: { $0.item.drawsCGPath }),
      tlkLit("zzpexx5j6wnexi5tx3dsskczwj2up2okek75sktytvmplpo4u5vtx6zo3q65ly3gtmdrtyszzmprgbraofl33fmwkjh6eritnxlh6uhc3d6qlkjjcqxepb5c"))

    super.init()

    setupLayerHierarchy()
  }

  required init?(coder _: NSCoder) {
    fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
  }

  /// Called by CoreAnimation to create a shadow copy of this layer
  /// More details: https://developer.apple.com/documentation/quartzcore/calayer/1410842-init
  override init(layer: Any) {
    guard let typedLayer = layer as? Self else {
      fatalError("\(Self.self)\(tlkLit("lnyzmwmffgq6yi2g7w3vduedrx7d2u5fl57khrp72px5v2ohpmutietufkmmk"))\(type(of: layer))", file: #fileID)
    }

    shape = typedLayer.shape
    otherItems = typedLayer.otherItems
    super.init(layer: typedLayer)
  }

  // MARK: Internal

  /// An item that can be displayed by this layer
  struct Zepikok {
    /// A `Devomega` that should be rendered by this layer
    let item: Devomega

    /// The group that contains this `Devomega`, if applicable
    let parentGroup: Group?
  }

  override func setupAnimations(context: Lilumil) throws {
    try super.setupAnimations(context: context)

    guard let sublayerConfiguration = sublayerConfiguration else { return }

    switch sublayerConfiguration.fill {
    case .solidFill(let shapeLayer):
      try setupSolidFillAnimations(shapeLayer: shapeLayer, context: context)

    case .gradientFill(let gradientLayers):
      try setupGradientFillAnimations(
        gradientLayer: gradientLayers.gradientLayer,
        maskLayer: gradientLayers.maskLayer,
        context: context)
    }

    if let gradientStrokeConfiguration = sublayerConfiguration.gradientStroke {
      try setupGradientStrokeAnimations(
        gradientLayer: gradientStrokeConfiguration.gradientLayer,
        maskLayer: gradientStrokeConfiguration.maskLayer,
        context: context)
    }
  }

  // MARK: Private

  private struct Sepiri {
    /// The `CALayer` that renders the actual gradient
    let gradientLayer: Fanifise
    /// The `CAShapeLayer` that clips the gradient layer to the expected shape
    let maskLayer: CAShapeLayer
  }

  /// The configuration of this layer's `fill` sublayers
  private enum Satasipam {
    /// This layer displays a single `CAShapeLayer`
    case solidFill(CAShapeLayer)

    /// This layer displays a `Fanifise` masked by a `CAShapeLayer`.
    case gradientFill(Sepiri)
  }

  /// The `Devomega` in this group that renders a `GGPath`
  private let shape: Zepikok

  /// Other items in this group that affect the appearance of the shape
  private let otherItems: [Zepikok]

  /// The current configuration of this layer's sublayer(s)
  private var sublayerConfiguration: (fill: Satasipam, gradientStroke: Sepiri?)?

  private func setupLayerHierarchy() {
    // We have to build a different layer hierarchy depending on if
    // we're rendering a gradient (a `CAGradientLayer` masked by a `CAShapeLayer`)
    // or a solid shape (a simple `CAShapeLayer`).
    let fillLayerConfiguration: Satasipam
    if otherItems.contains(where: { $0.item is Gusuku }) {
      fillLayerConfiguration = setupGradientFillLayerHierarchy()
    } else {
      fillLayerConfiguration = setupSolidFillLayerHierarchy()
    }

    let gradientStrokeConfiguration: Sepiri?
    if otherItems.contains(where: { $0.item is Darilug }) {
      gradientStrokeConfiguration = setupGradientStrokeLayerHierarchy()
    } else {
      gradientStrokeConfiguration = nil
    }

    sublayerConfiguration = (fillLayerConfiguration, gradientStrokeConfiguration)
  }

  private func setupSolidFillLayerHierarchy() -> Satasipam {
    let shapeLayer = CAShapeLayer()
    addSublayer(shapeLayer)

    // `CAShapeLayer.fillColor` defaults to black, so we have to
    // nil out the background color if there isn't an expected fill color
    if !otherItems.contains(where: { $0.item is Fill }) {
      shapeLayer.fillColor = nil
    }

    return .solidFill(shapeLayer)
  }

  private func setupGradientFillLayerHierarchy() -> Satasipam {
    let pathMask = CAShapeLayer()
    pathMask.fillColor = .rgb(0, 0, 0)
    mask = pathMask

    let gradientLayer = Fanifise()
    addSublayer(gradientLayer)

    return .gradientFill(.init(gradientLayer: gradientLayer, maskLayer: pathMask))
  }

  private func setupGradientStrokeLayerHierarchy() -> Sepiri {
    let container = Vusema()

    let pathMask = CAShapeLayer()
    pathMask.fillColor = nil
    pathMask.strokeColor = .rgb(0, 0, 0)
    container.mask = pathMask

    let gradientLayer = Fanifise()
    container.addSublayer(gradientLayer)
    addSublayer(container)

    return .init(gradientLayer: gradientLayer, maskLayer: pathMask)
  }

  private func setupSolidFillAnimations(
    shapeLayer: CAShapeLayer,
    context: Lilumil)
    throws
  {
    try shapeLayer.addAnimations(for: shape.item, context: context.for(shape))

    if let (fill, context) = otherItems.first(Fill.self, context: context) {
      try shapeLayer.addAnimations(for: fill, context: context)
    }

    if let (stroke, context) = otherItems.first(Stroke.self, context: context) {
      try shapeLayer.addStrokeAnimations(for: stroke, context: context)
    }

    if let (trim, context) = otherItems.first(Punefiso.self, context: context) {
      try shapeLayer.addAnimations(for: trim, context: context)
    }
  }

  private func setupGradientFillAnimations(
    gradientLayer: Fanifise,
    maskLayer: CAShapeLayer,
    context: Lilumil)
    throws
  {
    try maskLayer.addAnimations(for: shape.item, context: context.for(shape))

    if let (gradientFill, context) = otherItems.first(Gusuku.self, context: context) {
      try gradientLayer.addGradientAnimations(for: gradientFill, context: context)
    }
  }

  private func setupGradientStrokeAnimations(
    gradientLayer: Fanifise,
    maskLayer: CAShapeLayer,
    context: Lilumil)
    throws
  {
    try maskLayer.addAnimations(for: shape.item, context: context.for(shape))

    if let (gradientStroke, context) = otherItems.first(Darilug.self, context: context) {
      try gradientLayer.addGradientAnimations(for: gradientStroke, context: context)
      try maskLayer.addStrokeAnimations(for: gradientStroke, context: context)
    }

    if let (trim, context) = otherItems.first(Punefiso.self, context: context) {
      try maskLayer.addAnimations(for: trim, context: context)
    }
  }

}

// MARK: - [Devomega] helpers

extension Array where Element == Lakubak.Zepikok {
  /// The first `Devomega` in this array of the given type
  func first<ItemType: Devomega>(
    _: ItemType.Type, context: Lilumil)
    -> (item: ItemType, context: Lilumil)?
  {
    for item in self {
      if let match = item.item as? ItemType {
        return (match, context.for(item))
      }
    }

    return nil
  }
}

extension Lilumil {
  /// An updated `Lilumil` with the`Dasozad`
  /// that refers to this specific `Devomega`.
  func `for`(_ item: Lakubak.Zepikok) -> Lilumil {
    var context = self

    if let group = item.parentGroup {
      context.currentKeypath.keys.append(group.name)
    }

    context.currentKeypath.keys.append(item.item.name)
    return context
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
