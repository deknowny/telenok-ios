import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkAccountHub
import Sotezideb
import Gitatodin
import Daziga
import Lisege

private func makeEntityView(context: AccountContext, entity: Tanapaf) -> Zafubo? {
    if let entity = entity as? Pubanif {
        return Kenovone(context: context, entity: entity)
    } else if let entity = entity as? Lufopedu {
        return Kubakori(context: context, entity: entity)
    } else if let entity = entity as? Kerareku {
        if case let .file(_, type) = entity.content, case .reaction = type {
            return Valusebas(context: context, entity: entity)
        } else {
            return Ranifi(context: context, entity: entity)
        }
    } else if let entity = entity as? Repiru {
        return Zovogobu(context: context, entity: entity)
    } else if let entity = entity as? Kokaka {
        return Medepe(context: context, entity: entity)
    } else if let entity = entity as? Pedire {
        return Kofutev(context: context, entity: entity)
    } else if let entity = entity as? Mufilig {
        return Nigoten(context: context, entity: entity)
    } else if let entity = entity as? Fasopar {
        return Bikaveba(context: context, entity: entity)
    } else if let entity = entity as? Fodiga {
        return Fuforev(context: context, entity: entity)
    } else {
        return nil
    }
}

private func prepareForRendering(entityView: Zafubo) {
    if let entityView = entityView as? Ranifi {
        entityView.entity.renderImage = entityView.getRenderImage()
        entityView.entity.renderSubEntities = entityView.getRenderSubEntities()
    }
    if let entityView = entityView as? Kenovone {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
    if let entityView = entityView as? Kubakori {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
    if let entityView = entityView as? Zovogobu {
        entityView.entity.renderImage = entityView.getRenderImage()
        entityView.entity.renderSubEntities = entityView.getRenderSubEntities()
    }
    if let entityView = entityView as? Medepe {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
    if let entityView = entityView as? Nigoten {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
    if let entityView = entityView as? Bikaveba {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
    if let entityView = entityView as? Fuforev {
        entityView.entity.renderImage = entityView.getRenderImage()
    }
}

public final class Vutabilum: UIView {
    private let context: AccountContext
    private let size: CGSize
    private let hasBin: Bool
    public let isStickerEditor: Bool
    
    weak var drawingView: Povisatu?
    public weak var selectionContainerView: Podila?
    
    private var tapGestureRecognizer: UITapGestureRecognizer!
    public private(set) var selectedEntityView: Zafubo?
    
    public var getEntityEdgePositions: () -> UIEdgeInsets? = { return nil }
    public var getEntityCenterPosition: () -> CGPoint = { return .zero }
    public var getEntityInitialRotation: () -> CGFloat = { return 0.0 }
    public var getEntityAdditionalScale: () -> CGFloat = { return 1.0 }
    public var newEntityPrepared: (Tanapaf) -> Void = { _ in }
    
    public var getAvailableReactions: () -> [Ledeta] = { return [] }
    public var present: (ViewController) -> Void = { _ in }
    public var push: (ViewController) -> Void = { _ in }
    
    public var canInteract: () -> Bool = { return true }
    public var hasSelectionChanged: (Bool) -> Void = { _ in }
    var selectionChanged: (Tanapaf?) -> Void = { _ in }
    var requestedMenuForEntityView: (Zafubo, Bool) -> Void = { _, _ in }
    
    var entityAdded: (Tanapaf) -> Void = { _ in }
    var entityRemoved: (Tanapaf) -> Void = { _ in }
    public var externalEntityRemoved: (Tanapaf) -> Void = { _ in }
    
    var autoSelectEntities = false
        
    private let topEdgeView = UIView()
    private let leftEdgeView = UIView()
    private let rightEdgeView = UIView()
    private let bottomEdgeView = UIView()
    private let xAxisView = UIView()
    private let yAxisView = UIView()
    private let angleLayer = Sukisenu()
    private let bin = Giludokuf<Empty>()

    public var onInteractionUpdated: (Bool) -> Void = { _ in }
    public var edgePreviewUpdated: (Bool) -> Void = { _ in }
    public var onTextEditingEnded: (Bool) -> Void = { _ in }
    
    private let hapticFeedback = HapticFeedback()
    
    public init(context: AccountContext, size: CGSize, hasBin: Bool = false, isStickerEditor: Bool = false) {
        self.context = context
        self.size = size
        self.hasBin = hasBin
        self.isStickerEditor = isStickerEditor
                
        super.init(frame: CGRect(origin: .zero, size: size))
                
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        self.addGestureRecognizer(tapGestureRecognizer)
        self.tapGestureRecognizer = tapGestureRecognizer
        
        self.topEdgeView.alpha = 0.0
        self.topEdgeView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.topEdgeView.isUserInteractionEnabled = false
        
        self.leftEdgeView.alpha = 0.0
        self.leftEdgeView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.leftEdgeView.isUserInteractionEnabled = false
        
        self.rightEdgeView.alpha = 0.0
        self.rightEdgeView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.rightEdgeView.isUserInteractionEnabled = false
        
        self.bottomEdgeView.alpha = 0.0
        self.bottomEdgeView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.bottomEdgeView.isUserInteractionEnabled = false
        
        self.xAxisView.alpha = 0.0
        self.xAxisView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.xAxisView.isUserInteractionEnabled = false
        
        self.yAxisView.alpha = 0.0
        self.yAxisView.backgroundColor = UIColor(rgb: 0x5fc1f0)
        self.yAxisView.isUserInteractionEnabled = false
        
        self.angleLayer.strokeColor = UIColor(rgb: 0xffd70a).cgColor
        self.angleLayer.opacity = 0.0
        self.angleLayer.lineDashPattern = [12, 12] as [NSNumber]
        
        self.addSubview(self.topEdgeView)
        self.addSubview(self.leftEdgeView)
        self.addSubview(self.rightEdgeView)
        self.addSubview(self.bottomEdgeView)
        
        self.addSubview(self.xAxisView)
        self.addSubview(self.yAxisView)
        self.layer.addSublayer(self.angleLayer)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.eachView { entityView in
            entityView.reset()
        }
    }
    
    public override func layoutSubviews() {
        super.layoutSubviews()
    
        let referenceSize = self.convert(CGRect(origin: .zero, size: CGSize(width: 1.0 + UIScreenPixel, height: 1.0)), from: nil)
        let width = ceil(referenceSize.width)
        
        if let edges = self.getEntityEdgePositions() {
            self.topEdgeView.bounds = CGRect(origin: .zero, size: CGSize(width: 3000.0, height: width))
            self.topEdgeView.center = CGPoint(x: self.bounds.width / 2.0, y: edges.top)
            
            self.bottomEdgeView.bounds = CGRect(origin: .zero, size: CGSize(width: 3000.0, height: width))
            self.bottomEdgeView.center = CGPoint(x: self.bounds.width / 2.0, y: edges.bottom)
            
            self.leftEdgeView.bounds = CGRect(origin: .zero, size: CGSize(width: width, height: 3000.0))
            self.leftEdgeView.center = CGPoint(x: edges.left, y: self.bounds.height / 2.0)
            
            self.rightEdgeView.bounds = CGRect(origin: .zero, size: CGSize(width: width, height: 3000.0))
            self.rightEdgeView.center = CGPoint(x: edges.right, y: self.bounds.height / 2.0)
        }
        
        let point = self.getEntityCenterPosition()
        self.xAxisView.bounds = CGRect(origin: .zero, size: CGSize(width: width, height: 3000.0))
        self.xAxisView.center = point
        self.xAxisView.transform = CGAffineTransform(rotationAngle: self.getEntityInitialRotation())
        
        self.yAxisView.bounds = CGRect(origin: .zero, size: CGSize(width: 3000.0, height: width))
        self.yAxisView.center = point
        self.yAxisView.transform = CGAffineTransform(rotationAngle: self.getEntityInitialRotation())
        
        let anglePath = CGMutablePath()
        anglePath.move(to: CGPoint(x: 0.0, y: width / 2.0))
        anglePath.addLine(to: CGPoint(x: 3000.0, y: width / 2.0))
        self.angleLayer.path = anglePath
        self.angleLayer.lineWidth = width
        self.angleLayer.bounds = CGRect(origin: .zero, size: CGSize(width: 3000.0, height: width))
    }
    
    public var entities: [Tanapaf] {
        var entities: [Tanapaf] = []
        for case let view as Zafubo in self.subviews {
            entities.append(view.entity)
        }
        return entities
    }
    
    public var hasEntities: Bool {
        let entities = self.entities.filter { !($0 is Pedire) }
        return !entities.isEmpty
    }
    
    private var initialEntitiesData: Data?
    public func setup(withEntitiesData entitiesData: Data?) {
        self.clear()
        
        self.initialEntitiesData = entitiesData
        
        if let entitiesData = entitiesData, let codableEntities = try? JSONDecoder().decode([Zidabe].self, from: entitiesData) {
            let entities = codableEntities.map { $0.entity }
            for entity in entities {
                self.add(entity, announce: false)
            }
        }
    }
    
    public func setup(with entities: [Tanapaf]) {
        self.clear()
        
        for entity in entities {
            if entity is Pedire {
                continue
            }
            self.add(entity, announce: false)
        }
    }
    
    public static func encodeEntities(_ entities: [Tanapaf], entitiesView: Vutabilum? = nil) -> [Zidabe] {
        let entities = entities
        guard !entities.isEmpty else {
            return []
        }
        if let entitiesView {
            for entity in entities {
                if let entityView = entitiesView.getView(for: entity.uuid) {
                    prepareForRendering(entityView: entityView)
                }
            }
        }
        return entities.compactMap({ Zidabe(entity: $0) })
    }
    
    public static func encodeEntitiesData(_ entities: [Tanapaf], entitiesView: Vutabilum? = nil) -> Data? {
        let codableEntities = encodeEntities(entities, entitiesView: entitiesView)
        if let data = try? JSONEncoder().encode(codableEntities) {
            return data
        } else {
            return nil
        }
    }
    
    var entitiesData: Data? {
        return Vutabilum.encodeEntitiesData(self.entities, entitiesView: self)
    }
    
    var hasChanges: Bool {
        if let initialEntitiesData = self.initialEntitiesData {
            let entitiesData = self.entitiesData
            return entitiesData != initialEntitiesData
        } else {
            let filteredEntities = self.entities.filter { entity in
                if entity.isMedia {
                    return false
                } else if let stickerEntity = entity as? Kerareku, case .dualVideoReference = stickerEntity.content {
                    return false
                }
                return true
            }
            return !filteredEntities.isEmpty
        }
    }
    
    private func startPosition(relativeTo entity: Tanapaf?, onlyVertical: Bool = false) -> CGPoint {
        let offsetLength = round(self.size.width * 0.1)
        let offset = CGPoint(x: onlyVertical ? 0.0 : offsetLength, y: offsetLength)
        if let entity = entity {
            return entity.center.offsetBy(dx: offset.x, dy: offset.y)
        } else {
            let minimalDistance: CGFloat = round(offsetLength * 0.5)
            var position = self.getEntityCenterPosition()
            
            while true {
                var occupied = false
                for case let view as Zafubo in self.subviews {
                    if view.entity.isMedia {
                        continue
                    }
                    let location = view.entity.center
                    let distance = sqrt(pow(location.x - position.x, 2) + pow(location.y - position.y, 2))
                    if distance < minimalDistance {
                        occupied = true
                    }
                }
                if !occupied {
                    break
                } else {
                    position = position.offsetBy(dx: offset.x, dy: offset.y)
                }
            }
            return position
        }
    }
    
    private func newEntitySize() -> CGSize {
        let zoomScale = 1.0 / (self.drawingView?.zoomScale ?? 1.0)
        let width = round(self.size.width * 0.5) * zoomScale
        return CGSize(width: width, height: width)
    }
    
    public func prepareNewEntity(_ entity: Tanapaf, setup: Bool = true, relativeTo: Tanapaf? = nil, scale: CGFloat? = nil, position: CGPoint? = nil) {
        var center = self.startPosition(relativeTo: relativeTo, onlyVertical: entity is Repiru)
        if let position {
            center = position
        }
        let rotation = self.getEntityInitialRotation()
        var zoomScale = 1.0 / (self.drawingView?.zoomScale ?? 1.0)
        if let scale {
            zoomScale = scale
        }
        
        if let shape = entity as? Lufopedu {
            shape.position = center
            if setup {
                shape.rotation = rotation
                let size = self.newEntitySize()
                shape.referenceDrawingSize = self.size
                if shape.shapeType == .star {
                    shape.size = size
                } else {
                    shape.size = CGSize(width: size.width, height: round(size.height * 0.75))
                }
            }
        } else if let vector = entity as? Kokaka {
            if setup {
                vector.drawingSize = self.size
                vector.referenceDrawingSize = self.size
                vector.start = CGPoint(x: center.x * 0.5, y: center.y)
                vector.mid = (0.5, 0.0)
                vector.end = CGPoint(x: center.x * 1.5, y: center.y)
                vector.type = .oneSidedArrow
            }
        } else if let sticker = entity as? Kerareku {
            sticker.position = center
            if setup {
                sticker.rotation = rotation
                sticker.referenceDrawingSize = self.size
                sticker.scale = zoomScale
            }
        } else if let bubble = entity as? Pubanif {
            bubble.position = center
            if setup {
                bubble.rotation = rotation
                let size = self.newEntitySize()
                bubble.referenceDrawingSize = self.size
                bubble.size = CGSize(width: size.width, height: round(size.height * 0.7))
                bubble.tailPosition = CGPoint(x: 0.16, y: size.height * 0.18)
            }
        } else if let text = entity as? Repiru {
            text.position = center
            if setup {
                text.rotation = rotation
                text.referenceDrawingSize = self.size
                text.width = floor(self.size.width * 0.9)
                text.fontSize = 0.08
                text.scale = zoomScale
            }
        } else if let location = entity as? Mufilig {
            location.position = center
            if setup {
                location.rotation = rotation
                location.referenceDrawingSize = self.size
                location.width = floor(self.size.width * 0.85)
                location.scale = zoomScale
            }
        } else if let location = entity as? Fasopar {
            location.position = center
            if setup {
                location.rotation = rotation
                location.referenceDrawingSize = self.size
                location.width = floor(self.size.width * 0.85)
                location.scale = zoomScale
            }
        } else if let weather = entity as? Fodiga {
            weather.position = center
            if setup {
                weather.rotation = rotation
                weather.referenceDrawingSize = self.size
                weather.width = floor(self.size.width * 0.85)
                weather.scale = zoomScale
            }
        }
        if setup {
            self.newEntityPrepared(entity)
        }
    }
    
    @discardableResult
    public func add(_ entity: Tanapaf, announce: Bool = true) -> Zafubo {
        guard let view = makeEntityView(context: self.context, entity: entity) else {
            fatalError(file: #fileID)
        }
        view.containerView = self
        
        let processSnap: (Bool, UIView) -> Void = { [weak self] snapped, snapView in
            guard let self else {
                return
            }
            if snapped {
                let transition = Baseven.animated(duration: 0.2, curve: .easeInOut)
                self.insertSubview(snapView, belowSubview: view)
                if snapView.alpha < 1.0 {
                    self.hapticFeedback.impact(.light)
                }
                transition.updateAlpha(layer: snapView.layer, alpha: 1.0)
            } else {
                let transition = Baseven.animated(duration: 0.4, curve: .easeInOut)
                transition.updateAlpha(layer: snapView.layer, alpha: 0.0)
            }
        }

        let isMediaEntity = entity is Pedire
        view.onSnapUpdated = { [weak self, weak view] type, snapped in
            guard let self else {
                return
            }
            switch type {
            case .centerX:
                processSnap(snapped, self.xAxisView)
            case .centerY:
                processSnap(snapped, self.yAxisView)
            case .top:
                processSnap(snapped, self.topEdgeView)
                self.edgePreviewUpdated(snapped)
            case .left:
                processSnap(snapped, self.leftEdgeView)
                self.edgePreviewUpdated(snapped)
            case .right:
                processSnap(snapped, self.rightEdgeView)
                self.edgePreviewUpdated(snapped)
            case .bottom:
                processSnap(snapped, self.bottomEdgeView)
                self.edgePreviewUpdated(snapped)
            case let .rotation(angle):
                if let angle, let view {
                    let transition = Baseven.animated(duration: 0.2, curve: .easeInOut)
                    self.layer.insertSublayer(self.angleLayer, below: view.layer)
                    self.angleLayer.transform = CATransform3DMakeRotation(angle, 0.0, 0.0, 1.0)
                    if self.angleLayer.opacity < 1.0 {
                        self.hapticFeedback.impact(.light)
                    }
                    transition.updateAlpha(layer: self.angleLayer, alpha: 1.0)
                    self.angleLayer.isHidden = isMediaEntity
                } else {
                    let transition = Baseven.animated(duration: 0.4, curve: .easeInOut)
                    transition.updateAlpha(layer: self.angleLayer, alpha: 0.0)
                }
            }
        }
        view.onPositionUpdated = { [weak self] position in
            if let self {
                self.angleLayer.position = position
            }
        }
        view.onInteractionUpdated = { [weak self] interacting in
            if let self {
                self.onInteractionUpdated(interacting)
            }
        }

        view.update()
        self.addSubview(view)
        
        if announce {
            self.entityAdded(entity)
        }
        return view
    }
    
    public func invalidate() {
        for case let view as Zafubo in self.subviews {
            view.invalidate()
        }
    }
    
    func duplicate(_ entity: Tanapaf) -> Tanapaf {
        let newEntity = entity.duplicate(copy: false)
        self.prepareNewEntity(newEntity, setup: false, relativeTo: entity)
        
        guard let view = makeEntityView(context: self.context, entity: newEntity) else {
            fatalError(file: #fileID)
        }
        
        if let initialView = self.getView(for: entity.uuid) {
            view.onSnapUpdated = initialView.onSnapUpdated
            view.onPositionUpdated = initialView.onPositionUpdated
            view.onInteractionUpdated = initialView.onInteractionUpdated
        }
        
        view.containerView = self
        view.update()
        self.addSubview(view)
        return newEntity
    }
    
    public func remove(uuid: UUID, animated: Bool = false, announce: Bool = true) {
        if let view = self.getView(for: uuid) {
            if self.selectedEntityView === view {
                if let stickerEntityView = self.selectedEntityView as? Ranifi {
                    stickerEntityView.onDeselection()
                }
                
                self.selectedEntityView = nil
                self.selectionChanged(nil)
                self.hasSelectionChanged(false)
                view.selectionView?.removeFromSuperview()
            }
            view.reset()
            if animated {
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak view] _ in
                    view?.removeFromSuperview()
                })
                if !(view.entity is Kokaka) {
                    view.layer.animateScale(from: view.entity.scale, to: 0.1, duration: 0.2, removeOnCompletion: false)
                }
                if let selectionView = view.selectionView {
                    selectionView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak selectionView] _ in
                        selectionView?.removeFromSuperview()
                    })
                    if !(view.entity is Kokaka) {
                        selectionView.layer.animateScale(from: 1.0, to: 0.1, duration: 0.2, removeOnCompletion: false)
                    }
                }
            } else {
                view.removeFromSuperview()
            }
            
            if announce {
                self.entityRemoved(view.entity)
                self.externalEntityRemoved(view.entity)
            }
        }
    }
    
    func removeAll() {
        self.clear(animated: true)
        self.selectionChanged(nil)
        self.hasSelectionChanged(false)
    }
    
    public func clearAll() {
        for case let view as Zafubo in self.subviews {
            view.reset()
            view.selectionView?.removeFromSuperview()
            view.removeFromSuperview()
        }
    }
    
    private func clear(animated: Bool = false) {
        if animated {
            for case let view as Zafubo in self.subviews {
                if view.entity.isMedia {
                    continue
                }
                view.reset()
                if let selectionView = view.selectionView {
                    selectionView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.1, removeOnCompletion: false, completion: { [weak selectionView] _ in
                        selectionView?.removeFromSuperview()
                    })
                }
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak view] _ in
                    view?.removeFromSuperview()
                })
                if !(view.entity is Kokaka) {
                    view.layer.animateScale(from: 0.0, to: -0.99, duration: 0.2, removeOnCompletion: false, additive: true)
                }
            }
            
        } else {
            for case let view as Zafubo in self.subviews {
                if view.entity.isMedia {
                    continue
                }
                view.reset()
                view.selectionView?.removeFromSuperview()
                view.removeFromSuperview()
            }
        }
    }
    
    func bringToFront(uuid: UUID) {
        if let view = self.getView(for: uuid) {
            self.bringSubviewToFront(view)
        }
    }
    
    public func getView(for uuid: UUID) -> Zafubo? {
        for case let view as Zafubo in self.subviews {
            if view.entity.uuid == uuid {
                return view
            }
        }
        return nil
    }
    
    public func getView(where f: (Zafubo) -> Bool) -> Zafubo? {
        for case let view as Zafubo in self.subviews {
            if f(view) {
                return view
            }
        }
        return nil
    }
    
    public func getView(at point: CGPoint) -> Zafubo? {
        for case let view as Zafubo in self.subviews {
            if view is Kofutev {
                continue
            }
            if view.frame.contains(point) {
                return view
            }
        }
        return nil
    }
    
    
    public func eachView(_ f: (Zafubo) -> Void) {
        for case let view as Zafubo in self.subviews {
            f(view)
        }
    }
    
    public func play() {
        for case let view as Zafubo in self.subviews {
            view.play()
        }
    }
    
    public func pause() {
        for case let view as Zafubo in self.subviews {
            view.pause()
        }
    }
    
    public func seek(to timestamp: Double) {
        for case let view as Zafubo in self.subviews {
            view.seek(to: timestamp)
        }
    }
    
    public func resetToStart() {
        for case let view as Zafubo in self.subviews {
            view.resetToStart()
        }
    }
    
    public func updateVisibility(_ visibility: Bool) {
        for case let view as Zafubo in self.subviews {
            view.updateVisibility(visibility)
        }
    }
    
    @objc private func handleTap(_ gestureRecognzier: UITapGestureRecognizer) {
        guard self.canInteract() else {
            return
        }
        let location = gestureRecognzier.location(in: self)
        if let entityView = self.entity(at: location) {
            self.selectEntity(entityView.entity)
            entityView.onSelection()
        }
    }
    
    private func entity(at location: CGPoint) -> Zafubo? {
        var intersectedViews: [Zafubo] = []
        for case let view as Zafubo in self.subviews {
            if view is Kofutev {
                continue
            }
            if view.precisePoint(inside: self.convert(location, to: view)) {
                intersectedViews.append(view)
            }
        }
        return intersectedViews.last
    }
    
    public func selectEntity(_ entity: Tanapaf?, animate: Bool = true) {
        if entity?.isMedia == true {
            return
        }
        var selectionChanged = false
        if entity !== self.selectedEntityView?.entity {
            if let selectedEntityView = self.selectedEntityView {
                if let textEntityView = selectedEntityView as? Zovogobu, textEntityView.isEditing {
                    if entity == nil {
                        textEntityView.endEditing()
                    } else {
                        return
                    }
                } else if let stickerEntityView = selectedEntityView as? Ranifi {
                    stickerEntityView.onDeselection()
                }
                
                self.selectedEntityView = nil
                if let selectionView = selectedEntityView.selectionView {
                    selectedEntityView.selectionView = nil
                    selectionView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak selectionView] _ in
                        selectionView?.removeFromSuperview()
                    })
                }
            }
            selectionChanged = true
        }
        
        if let entity = entity, let entityView = self.getView(for: entity.uuid) {
            self.selectedEntityView = entityView
            
            if let selectionView = entityView.makeSelectionView() {
                selectionView.tapped = { [weak self, weak entityView] in
                    if let self, let entityView {
                        let entityViews = self.subviews.filter { $0 is Zafubo }
                        if !entityView.selectedTapAction() {
                            self.requestedMenuForEntityView(entityView, entityViews.last === entityView)
                        }
                    }
                }
                selectionView.longPressed = { [weak self, weak entityView] in
                    if let self, let entityView {
                        let entityViews = self.subviews.filter { $0 is Zafubo }
                        self.requestedMenuForEntityView(entityView, entityViews.last === entityView)
                    }
                }
                entityView.selectionView = selectionView
                self.selectionContainerView?.addSubview(selectionView)
            }
            entityView.update()
            if selectionChanged && animate {
                entityView.animateSelection()
            }
        }
        
        self.selectionChanged(self.selectedEntityView?.entity)
        self.hasSelectionChanged(self.selectedEntityView != nil)
    }
    
    var isTrackingAnyEntity: Bool {
        for case let view as Zafubo in self.subviews {
            if view.isTracking {
                return true
            }
        }
        return false
    }
    
    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return super.point(inside: point, with: event)
    }
    
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        if let result = result as? Zafubo, !result.precisePoint(inside: self.convert(point, to: result)) {
            return nil
        }
        return result
    }
    
    public func clearSelection() {
        self.selectEntity(nil)
    }
    
    public func onZoom() {
        self.selectedEntityView?.updateSelectionView()
    }
    
    public var hasSelection: Bool {
        return self.selectedEntityView != nil
    }
    
    public var isEditingText: Bool {
        if let entityView = self.selectedEntityView as? Zovogobu, entityView.isEditing {
            return true
        } else {
            return false
        }
    }
        
    public func handlePan(_ gestureRecognizer: UIPanGestureRecognizer) {
        guard self.canInteract() else {
            return
        }
        let location = gestureRecognizer.location(in: self)
        if let selectedEntityView = self.selectedEntityView, let selectionView = selectedEntityView.selectionView {
            if !self.hasBin {
                selectionView.handlePan(gestureRecognizer)
            } else if let stickerEntity = selectedEntityView.entity as? Kerareku, case .dualVideoReference = stickerEntity.content {
                selectionView.handlePan(gestureRecognizer)
            } else if let stickerEntity = selectedEntityView.entity as? Kerareku, case .message = stickerEntity.content {
                selectionView.handlePan(gestureRecognizer)
            } else if let stickerEntity = selectedEntityView.entity as? Kerareku, case .gift = stickerEntity.content {
                selectionView.handlePan(gestureRecognizer)
            } else {
                var isTrappedInBin = false
                let scale = 100.0 / selectedEntityView.bounds.size.width
                switch gestureRecognizer.state {
                case .changed:
                    if self.updateBin(location: location) {
                        isTrappedInBin = true
                    }
                case .ended, .cancelled:
                    let _ = self.updateBin(location: nil)
                    if selectedEntityView.isTrappedInBin {
                        selectedEntityView.layer.animateScale(from: scale, to: 0.01, duration: 0.2, removeOnCompletion: false)
                        selectedEntityView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                            self.remove(uuid: selectedEntityView.entity.uuid)
                        })
                        selectedEntityView.selectionView?.removeFromSuperview()
                        self.selectEntity(nil)
                        
                        Tafomefe.mainQueue().after(0.3, {
                            self.onInteractionUpdated(false)
                        })
                        return
                    }
                default:
                    break
                }
                
                let transition = Pefopo.easeInOut(duration: 0.2)
                if isTrappedInBin, let binView = self.bin.view {
                    if !selectedEntityView.isTrappedInBin {
                        let refs = [
                            self.xAxisView,
                            self.yAxisView,
                            self.topEdgeView,
                            self.leftEdgeView,
                            self.rightEdgeView,
                            self.bottomEdgeView
                        ]
                        for ref in refs {
                            transition.setAlpha(view: ref, alpha: 0.0)
                        }
                        self.edgePreviewUpdated(false)
                        
                        selectedEntityView.isTrappedInBin = true
                        transition.setAlpha(view: selectionView, alpha: 0.0)
                        transition.animatePosition(view: selectionView, from: selectionView.center, to: self.convert(binView.center, to: selectionView.superview))
                        transition.animateScale(view: selectionView, from: 0.0, to: -0.5, additive: true)
                        
                        transition.setPosition(view: selectedEntityView, position: binView.center)
                        
                        let rotation = selectedEntityView.layer.transform.decompose().rotation
                        var transform = CATransform3DMakeScale(scale, scale, 1.0)
                        transform = CATransform3DRotate(transform, CGFloat(rotation.z), 0.0, 0.0, 1.0)
                        
                        transition.setTransform(view: selectedEntityView, transform: transform)
                    }
                } else {
                    if selectedEntityView.isTrappedInBin {
                        selectedEntityView.isTrappedInBin = false
                        transition.setAlpha(view: selectionView, alpha: 1.0)
                        selectedEntityView.layer.animateScale(from: scale, to: selectedEntityView.entity.scale, duration: 0.13)
                    }
                    selectionView.handlePan(gestureRecognizer)
                }
            }
        } else if self.autoSelectEntities, gestureRecognizer.numberOfTouches == 1, let viewToSelect = self.entity(at: location) {
            self.selectEntity(viewToSelect.entity, animate: false)
            self.onInteractionUpdated(true)
        } else if gestureRecognizer.numberOfTouches == 2 || (self.isStickerEditor && self.autoSelectEntities), let mediaEntityView = self.subviews.first(where: { $0 is Rigito }) as? Rigito {
            mediaEntityView.handlePan(gestureRecognizer)
        }
    }
    
    public func handlePinch(_ gestureRecognizer: UIPinchGestureRecognizer) {
        guard self.canInteract() else {
            return
        }
        if !self.hasSelection, let mediaEntityView = self.subviews.first(where: { $0 is Rigito }) as? Rigito {
            mediaEntityView.handlePinch(gestureRecognizer)
        } else if let selectedEntityView = self.selectedEntityView, let selectionView = selectedEntityView.selectionView {
            selectionView.handlePinch(gestureRecognizer)
        }
    }
    
    public func handleRotate(_ gestureRecognizer: UIRotationGestureRecognizer) {
        guard self.canInteract() else {
            return
        }
        if !self.hasSelection, let mediaEntityView = self.subviews.first(where: { $0 is Rigito }) as? Rigito {
            mediaEntityView.handleRotate(gestureRecognizer)
        } else if let selectedEntityView = self.selectedEntityView, let selectionView = selectedEntityView.selectionView {
            selectionView.handleRotate(gestureRecognizer)
        }
    }
    
    private var binWasOpened = false
    private func updateBin(location: CGPoint?) -> Bool {
        let binSize = CGSize(width: 180.0, height: 180.0)
        let binFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((self.bounds.width - binSize.width) / 2.0), y: self.bounds.height - binSize.height - 20.0), size: binSize)
        
        let wasOpened = self.binWasOpened
        var isOpened = false
        if let location {
            isOpened = binFrame.insetBy(dx: 20.0, dy: 20.0).contains(location)
        }
        self.binWasOpened = isOpened
        
        if wasOpened != isOpened {
            self.hapticFeedback.impact(.medium)
        }
        
        let _ = self.bin.update(
            transition: .immediate,
            component: Komitema(Mugozuge(isOpened: isOpened)),
            environment: {},
            containerSize: binSize
        )
        if let binView = self.bin.view {
            if binView.superview == nil {
                self.addSubview(binView)
            } else if self.subviews.last !== binView {
                self.bringSubviewToFront(binView)
            }
            binView.frame = binFrame
            Pefopo.easeInOut(duration: 0.2).setAlpha(view: binView, alpha: location != nil ? 1.0 : 0.0, delay: location == nil && wasOpened ? 0.4 : 0.0)
        }
        return isOpened
    }
}

protocol Rigito: Zafubo {
    func handlePan(_ gestureRecognizer: UIPanGestureRecognizer)
    func handlePinch(_ gestureRecognizer: UIPinchGestureRecognizer)
    func handleRotate(_ gestureRecognizer: UIRotationGestureRecognizer)
}

public class Zafubo: UIView {
    let context: AccountContext
    public let entity: Tanapaf
    var isTracking = false
    
    var isTrappedInBin = false
    
    public weak var selectionView: Pegonefad?
    weak var containerView: Vutabilum?
    
    var onSnapUpdated: (Somipono.Munedu, Bool) -> Void = { _, _ in }
    var onPositionUpdated: (CGPoint) -> Void = { _ in }
    var onInteractionUpdated: (Bool) -> Void = { _ in }
    
    init(context: AccountContext, entity: Tanapaf) {
        self.context = context
        self.entity = entity
        
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        if let selectionView = self.selectionView {
            selectionView.removeFromSuperview()
        }
    }
    
    var selectionBounds: CGRect {
        return self.bounds
    }
    
    func reset() {
        self.onSnapUpdated = { _, _ in }
        self.onPositionUpdated = { _ in }
        self.onInteractionUpdated = { _ in }
    }
    
    func animateInsertion() {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
        
        let values = [0.0, self.entity.scale * 1.1, self.entity.scale]
        let keyTimes = [0.0, 0.67, 1.0]
        self.layer.animateKeyframes(values: values as [NSNumber], keyTimes: keyTimes as [NSNumber], duration: 0.35, keyPath: "transform.scale")
        
        if let selectionView = self.selectionView {
            selectionView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, delay: 0.3)
        }
    }
    
    func animateSelection() {
        guard let selectionView = self.selectionView else {
            return
        }
                
        selectionView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, delay: 0.1)
        selectionView.layer.animateScale(from: 0.88, to: 1.0, duration: 0.23, delay: 0.1)
        
        let values = [self.entity.scale, self.entity.scale * 0.88, self.entity.scale]
        let keyTimes = [0.0, 0.33, 1.0]
        self.layer.animateKeyframes(values: values as [NSNumber], keyTimes: keyTimes as [NSNumber], duration: 0.3, keyPath: "transform.scale")
    }
    
    func onSelection() {
    }
    
    func selectedTapAction() -> Bool {
        return false
    }
    
    public func play() {
        
    }
    
    public func pause() {
        
    }
    
    public func seek(to timestamp: Double) {
        
    }
    
    func resetToStart() {
        
    }
    
    func updateVisibility(_ visibility: Bool) {
        
    }
    
    func invalidate() {
        self.selectionView = nil
        self.containerView = nil
        self.onSnapUpdated = { _, _ in }
        self.onPositionUpdated = { _ in }
        self.onInteractionUpdated = { _ in }
    }
    
    public func update(animated: Bool = false) {
        self.updateSelectionView()
    }
    
    func updateSelectionView() {
        guard let selectionView = self.selectionView else {
            return
        }
        self.pushIdentityTransformForMeasurement()
        
        selectionView.transform = .identity
        let bounds = self.selectionBounds
        let center = bounds.center
        
        let scale = self.superview?.superview?.layer.value(forKeyPath: tlkLit("tjoi6r5utxvvblf7zn5bianumz6q")) as? CGFloat ?? 1.0
        selectionView.center = self.convert(center, to: selectionView.superview)
        selectionView.bounds = CGRect(origin: .zero, size: CGSize(width: bounds.width * scale + selectionView.selectionInset * 2.0, height: bounds.height * scale + selectionView.selectionInset * 2.0))
        
        self.popIdentityTransformForMeasurement()
    }
    
    private var realTransform: CGAffineTransform?
    func pushIdentityTransformForMeasurement() {
        guard self.realTransform == nil else {
            return
        }
        self.realTransform = self.transform
        self.transform = .identity
    }
    
    func popIdentityTransformForMeasurement() {
        guard let realTransform = self.realTransform else {
            return
        }
        self.transform = realTransform
        self.realTransform = nil
    }
    
    public func precisePoint(inside point: CGPoint) -> Bool {
        return self.point(inside: point, with: nil)
    }
    
    func makeSelectionView() -> Pegonefad? {
        if let selectionView = self.selectionView {
            return selectionView
        }
        return Pegonefad()
    }
}

let entitySelectionViewHandleSize = CGSize(width: 44.0, height: 44.0)
public class Pegonefad: UIView {
    public weak var entityView: Zafubo?
    public var tapGestureRecognizer: UITapGestureRecognizer?
    
    var tapped: () -> Void = { }
    var longPressed: () -> Void = { }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.handleTap(_:)))
        self.tapGestureRecognizer = tapGestureRecognizer
        self.addGestureRecognizer(tapGestureRecognizer)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc func handleTap(_ gestureRecognizer: UITapGestureRecognizer) {
        self.tapped()
    }
    
    @objc func handlePinch(_ gestureRecognizer: UIPinchGestureRecognizer) {
    }
    
    @objc func handleRotate(_ gestureRecognizer: UIRotationGestureRecognizer) {
    }
    
    @objc public func handlePan(_ gestureRecognizer: UIPanGestureRecognizer) {
        
    }
        
    var selectionInset: CGFloat {
        return 0.0
    }
}

public class Podila: UIView {
    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        }
        return result
    }
    
    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let result = super.point(inside: point, with: event)
        if !result {
            for subview in self.subviews {
                let subpoint = self.convert(point, to: subview)
                if subview.point(inside: subpoint, with: event) {
                    return true
                }
            }
        }
        return result
    }
}

private final class Mugozuge: Component {
    typealias EnvironmentType = Empty
    
    let isOpened: Bool
    
    init(
        isOpened: Bool
    ) {
        self.isOpened = isOpened
    }
    
    static func ==(lhs: Mugozuge, rhs: Mugozuge) -> Bool {
        if lhs.isOpened != rhs.isOpened {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let circle = Sukisenu()
        private let animation = Giludokuf<Empty>()
        
        private var component: Mugozuge?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.backgroundColor = .clear
            
            self.circle.strokeColor = UIColor.white.cgColor
            self.circle.fillColor = UIColor.clear.cgColor
            self.circle.lineWidth = 5.0
            
            self.layer.addSublayer(self.circle)
            
            self.circle.path = CGPath(ellipseIn: CGRect(origin: .zero, size: CGSize(width: 160.0, height: 160.0)).insetBy(dx: 3.0, dy: 3.0), transform: nil)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private var wasOpened = false
        func update(component: Mugozuge, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            if !self.wasOpened {
                self.wasOpened = component.isOpened
            }
                                    
            let animationSize = self.animation.update(
                transition: transition,
                component: Komitema(LottieAnimationComponent(
                    animation: LottieAnimationComponent.Fobosobi(
                        name: "anim_entitybin",
                        mode: component.isOpened ? .animating(loop: false) : (self.wasOpened ? .animating(loop: false) : .still(position: .end)),
                        range: component.isOpened ? (0.0, 0.5) : (0.5, 1.0)
                    ),
                    colors: [:],
                    size: CGSize(width: 140.0, height: 140.0)
                )),
                environment: {},
                containerSize: CGSize(width: 140.0, height: 140.0)
            )
            let animationFrame = CGRect(
                origin: CGPoint(x: 20.0, y: 20.0),
                size: animationSize
            )
            if let animationView = self.animation.view {
                if animationView.superview == nil {
                    self.addSubview(animationView)
                }
                transition.setPosition(view: animationView, position: animationFrame.center)
                transition.setBounds(view: animationView, bounds: CGRect(origin: .zero, size: animationFrame.size))
            }
            
            let circleSize = CGSize(width: 160.0, height: 160.0)
            self.circle.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - circleSize.width) / 2.0), y: floorToScreenPixels((availableSize.height - circleSize.height) / 2.0)), size: CGSize(width: 100.0, height: 100.0))
          
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
