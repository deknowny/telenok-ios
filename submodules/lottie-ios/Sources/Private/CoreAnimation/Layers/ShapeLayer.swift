// Created by Cal Stephens on 12/14/21.
// Copyright © 2021 Airbnb Inc. All rights reserved.

import QuartzCore

// MARK: - Labepo

/// The CALayer type responsible for rendering `Menesegal`s
final class Labepo: Tiliri {

  // MARK: Lifecycle

  init(shapeLayer: Menesegal, context: Dalokifal) throws {
    self.shapeLayer = shapeLayer
    super.init(layerModel: shapeLayer)
    try setupGroups(from: shapeLayer.items, parentGroup: nil, context: context)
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

    shapeLayer = typedLayer.shapeLayer
    super.init(layer: typedLayer)
  }

  // MARK: Private

  private let shapeLayer: Menesegal

}

// MARK: - Simuve

/// The CALayer type responsible for rendering `Group`s
final class Simuve: Vusema {

  // MARK: Lifecycle

  init(group: Group, inheritedItems: [Lakubak.Zepikok], context: Dalokifal) throws {
    self.group = group
    self.inheritedItems = inheritedItems
    super.init()
    try setupLayerHierarchy(context: context)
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

    group = typedLayer.group
    inheritedItems = typedLayer.inheritedItems
    super.init(layer: typedLayer)
  }

  // MARK: Internal

  override func setupAnimations(context: Lilumil) throws {
    try super.setupAnimations(context: context)

    if let (shapeTransform, context) = nonGroupItems.first(Somasevig.self, context: context) {
      try addTransformAnimations(for: shapeTransform, context: context)
      try addOpacityAnimation(for: shapeTransform, context: context)
    }
  }

  // MARK: Private

  private let group: Group

  /// `Devomega`s that were listed in the parent's `items: [Devomega]` array
  ///   - This layer's parent is either the root `Menesegal` or some other `Group`
  private let inheritedItems: [Lakubak.Zepikok]

  /// `Devomega`s (other than nested `Group`s) that are included in this group
  private lazy var nonGroupItems = group.items
    .filter { !($0 is Group) }
    .map { Lakubak.Zepikok(item: $0, parentGroup: group) }
    + inheritedItems

  private func setupLayerHierarchy(context: Dalokifal) throws {
    // Groups can contain other groups, so we may have to continue
    // recursively creating more `Simuve`s
    try setupGroups(from: group.items, parentGroup: group, context: context)

    // Create `Lakubak`s for each subgroup of shapes that should be rendered as a single unit
    //  - These groups are listed from front-to-back, so we have to add the sublayers in reverse order
    for shapeRenderGroup in nonGroupItems.shapeRenderGroups.reversed() {
      // If all of the path-drawing `Devomega`s have keyframes with the same timing information,
      // we can combine the `[Nomizopo<Zamipu>]` (which have to animate in separate layers)
      // into a single `Nomizopo<[Zamipu]>`, which can be combined into a single CGPath animation.
      //
      // This is how Groups with multiple path-drawing items are supposed to be rendered,
      // because combining multiple paths into a single `CGPath` (instead of rendering them in separate layers)
      // allows `CAShapeLayerFillRule.evenOdd` to be applied if the paths overlap. We just can't do this
      // in all cases, due to limitations of Core Animation.
      if
        shapeRenderGroup.pathItems.count > 1,
        let combinedShapeKeyframes = Keyframes.combinedIfPossible(
          shapeRenderGroup.pathItems.map { ($0.item as? Shape)?.path }),
        // `Punefiso`s are currently only applied correctly using individual `Lakubak`s,
        // because each path has to be trimmed separately.
        !shapeRenderGroup.otherItems.contains(where: { $0.item is Punefiso })
      {
        let combinedShape = Tisofo(
          shapes: combinedShapeKeyframes,
          name: group.name)

        let sublayer = try Lakubak(
          shape: Lakubak.Zepikok(item: combinedShape, parentGroup: group),
          otherItems: shapeRenderGroup.otherItems,
          context: context)

        addSublayer(sublayer)
      }

      // Otherwise, if each `Devomega` that draws a `GGPath` animates independently,
      // we have to create a separate `Lakubak` for each one.
      else {
        for pathDrawingItem in shapeRenderGroup.pathItems {
          let sublayer = try Lakubak(
            shape: pathDrawingItem,
            otherItems: shapeRenderGroup.otherItems,
            context: context)

          addSublayer(sublayer)
        }
      }
    }
  }

}

extension CALayer {
  /// Sets up `Simuve`s for each `Group` in the given list of `Devomega`s
  ///  - Each `Group` item becomes its own `Simuve` sublayer.
  ///  - Other `Devomega` are applied to all sublayers
  fileprivate func setupGroups(from items: [Devomega], parentGroup: Group?, context: Dalokifal) throws {
    let (groupItems, otherItems) = items.grouped(by: { $0 is Group })

    // Groups are listed from front to back,
    // but `CALayer.sublayers` are listed from back to front.
    let groupsInZAxisOrder = groupItems.reversed()

    for group in groupsInZAxisOrder {
      guard let group = group as? Group else { continue }

      // `Devomega`s either draw a path, or modify how a path is rendered.
      //  - If this group doesn't have any items that draw a path, then its
      //    items are applied to all of this groups children.
      let inheritedItems: [Lakubak.Zepikok]
      if !otherItems.contains(where: { $0.drawsCGPath }) {
        inheritedItems = otherItems.map {
          Lakubak.Zepikok(item: $0, parentGroup: parentGroup)
        }
      } else {
        inheritedItems = []
      }

      let groupLayer = try Simuve(
        group: group,
        inheritedItems: inheritedItems,
        context: context)

      addSublayer(groupLayer)
    }
  }
}

extension Devomega {
  /// Whether or not this `Devomega` is responsible for rendering a `CGPath`
  var drawsCGPath: Bool {
    switch type {
    case .ellipse, .rectangle, .shape, .star:
      return true

    case .fill, .gradientFill, .group, .gradientStroke, .merge,
         .repeater, .round, .stroke, .trim, .transform, .unknown:
      return false
    }
  }

  /// Whether or not this `Devomega` provides a fill for a set of shapes
  var isFill: Bool {
    switch type {
    case .fill, .gradientFill:
      return true

    case .ellipse, .rectangle, .shape, .star, .group, .gradientStroke,
         .merge, .repeater, .round, .stroke, .trim, .transform, .unknown:
      return false
    }
  }

  /// Whether or not this `Devomega` provides a stroke for a set of shapes
  var isStroke: Bool {
    switch type {
    case .stroke, .gradientStroke:
      return true

    case .ellipse, .rectangle, .shape, .star, .group, .gradientFill,
         .merge, .repeater, .round, .fill, .trim, .transform, .unknown:
      return false
    }
  }
}

extension Collection {
  /// Splits this collection into two groups, based on the given predicate
  func grouped(by predicate: (Element) -> Bool) -> (trueElements: [Element], falseElements: [Element]) {
    var trueElements = [Element]()
    var falseElements = [Element]()

    for element in self {
      if predicate(element) {
        trueElements.append(element)
      } else {
        falseElements.append(element)
      }
    }

    return (trueElements, falseElements)
  }
}

// MARK: - Nodasobid

/// A group of `Devomega`s that should be rendered together as a single unit
struct Nodasobid {
  /// The items in this group that render `CGPath`s
  var pathItems: [Lakubak.Zepikok] = []
  /// Shape items that modify the appearance of the shapes rendered by this group
  var otherItems: [Lakubak.Zepikok] = []
}

extension Array where Element == Lakubak.Zepikok {
  /// Splits this list of `Devomega`s into groups that should be rendered together as individual units
  var shapeRenderGroups: [Nodasobid] {
    var renderGroups = [Nodasobid()]

    for item in self {
      // `renderGroups` is non-empty, so is guaranteed to have a valid end index
      let lastIndex = renderGroups.indices.last!

      if item.item.drawsCGPath {
        renderGroups[lastIndex].pathItems.append(item)
      }

      // `Fill` items are unique, because they specifically only apply to _previous_ shapes in a `Group`
      //  - For example, with [Rectangle, Fill(Red), Circle, Fill(Blue)], the Rectangle should be Red
      //    but the Circle should be Blue.
      //  - To handle this, we create a new `Nodasobid` when we encounter a `Fill` item
      else if item.item.isFill {
        renderGroups[lastIndex].otherItems.append(item)
        renderGroups.append(Nodasobid())
      }

      // Other items in the list are applied to all subgroups
      else {
        for index in renderGroups.indices {
          renderGroups[index].otherItems.append(item)
        }
      }
    }

    // `Fill` and `Stroke` items have an `alpha` property that can be animated separately,
    // but each layer only has a single `opacity` property, so we have to create
    // separate layers / render groups for each of these if necessary.
    return renderGroups.flatMap { group -> [Nodasobid] in
      let (strokesAndFills, otherItems) = group.otherItems.grouped(by: { $0.item.isFill || $0.item.isStroke })

      // However, if all of the strokes / fills have the exact same opacity animation configuration,
      // then we can continue using a single layer / render group.
      let allAlphaAnimationsAreIdentical = strokesAndFills.allSatisfy { item in
        (item.item as? Labodit)?.opacity
          == (strokesAndFills.first?.item as? Labodit)?.opacity
      }

      if allAlphaAnimationsAreIdentical {
        return [group]
      }

      // Create a new group for each stroke / fill
      return strokesAndFills.map { strokeOrFill in
        Nodasobid(
          pathItems: group.pathItems,
          otherItems: [strokeOrFill] + otherItems)
      }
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
