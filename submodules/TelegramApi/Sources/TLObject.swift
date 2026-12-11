import Foundation
import os

/// Bytes before the first field: Swift's object header (metadata pointer + reference counts, 16)
/// and ManagedBuffer's header (the constructor info pointer, 8). Field offsets in the generated
/// Swift and in the schema table count from the object's start, so this must hold; the table
/// load checks it once (TLObjectCheckHeaderSize).
let TLObjectHeaderSize = 24

/// The storage of every generated TL payload: a plain Swift object whose fields live in tail
/// storage at the offsets of the schema table (`TLSchemaLayout.storageLayout` in SwiftTL). The
/// generated accessors load them, the initializers and `Api.functions` builders store them, and
/// the engine, `deinit` and the description read the same offsets from the table.
///
/// References in the storage (NSString, NSData, NSArray, TLObject) are +1, released by `deinit`.
/// Not an NSObject: nothing it inherits has a `hash` or `description` a TL field could resolve to.
public final class TLObject: ManagedBuffer<UnsafeRawPointer, UInt64> {
    var tl_constructorInfo: UnsafePointer<TLConstructorInfo> {
        return self.header.assumingMemoryBound(to: TLConstructorInfo.self)
    }

    var tl_typeIndex: UInt16 {
        return self.tl_constructorInfo.pointee.typeIndex
    }

    var tl_caseIndex: UInt16 {
        return self.tl_constructorInfo.pointee.caseIndex
    }

    deinit {
        let info = self.tl_constructorInfo.pointee
        if let fields = info.fields {
            self.withUnsafeMutablePointerToElements { elements in
                let base = UnsafeMutableRawPointer(elements) - TLObjectHeaderSize
                for i in 0 ..< Int(info.fieldCount) where !fields[i].kind.isScalar {
                    if let value = base.load(fromByteOffset: Int(fields[i].offset), as: UnsafeRawPointer?.self) {
                        Unmanaged<AnyObject>.fromOpaque(value).release()
                    }
                }
            }
        }
        tlLiveCounter.add(-1)
    }
}

// MARK: - Live count (leak tests)

private final class TLLiveCounter {
    private let lock: UnsafeMutablePointer<os_unfair_lock> = {
        let lock = UnsafeMutablePointer<os_unfair_lock>.allocate(capacity: 1)
        lock.initialize(to: os_unfair_lock())
        return lock
    }()
    private var value: Int64 = 0

    func add(_ delta: Int64) {
        os_unfair_lock_lock(self.lock)
        self.value += delta
        os_unfair_lock_unlock(self.lock)
    }

    func load() -> Int64 {
        os_unfair_lock_lock(self.lock)
        defer { os_unfair_lock_unlock(self.lock) }
        return self.value
    }
}

private let tlLiveCounter = TLLiveCounter()

/// Live (allocated, not destroyed, not immortal) TL objects. For leak tests.
func TLObjectLiveCount() -> Int64 {
    return tlLiveCounter.load()
}

// MARK: - Allocation

/// A zeroed object of `info`'s storage size (header included). Every TL payload is a plain
/// TLObject; its fields live at the table's offsets.
func TLObjectAllocate(_ info: UnsafePointer<TLConstructorInfo>) -> TLObject {
    let words = (Int(info.pointee.instanceSize) - TLObjectHeaderSize) / 8
    let object = unsafeDowncast(TLObject.create(minimumCapacity: words, makingHeaderWith: { _ in UnsafeRawPointer(info) }), to: TLObject.self)
    object.withUnsafeMutablePointerToElements { elements in
        elements.initialize(repeating: 0, count: words)
    }
    tlLiveCounter.add(1)
    return object
}

/// Makes `info`'s shared immortal instance (a fieldless constructor). The app's table installs
/// all of them while it loads, before any other thread can see it.
func TLObjectInstallSingleton(_ info: UnsafePointer<TLConstructorInfo>) {
    precondition(info.pointee.state.pointee.singleton == nil, file: #fileID)
    let object = TLObjectAllocate(info)
    tlLiveCounter.add(-1)
    info.pointee.state.pointee.singleton = Unmanaged.passRetained(object)
}

/// The shared immortal instance of a fieldless constructor.
func TLObjectSingleton(_ info: UnsafePointer<TLConstructorInfo>) -> TLObject {
    guard let singleton = info.pointee.state.pointee.singleton else {
        preconditionFailure("TL: no singleton for \(String(cString: info.pointee.name))", file: #fileID)
    }
    return singleton.takeUnretainedValue()
}

/// A one-word constructor for TLObjectCheckHeaderSize's probe.
private let tlHeaderProbeInfo: UnsafePointer<TLConstructorInfo> = {
    let state = UnsafeMutablePointer<TLConstructorState>.allocate(capacity: 1)
    state.initialize(to: TLConstructorState(singleton: nil))
    let info = UnsafeMutablePointer<TLConstructorInfo>.allocate(capacity: 1)
    info.initialize(to: TLConstructorInfo(
        name: UnsafeRawPointer(("tlHeaderProbe" as StaticString).utf8Start).assumingMemoryBound(to: CChar.self),
        constructorId: 0, typeIndex: TLAnyTypeIndex, caseIndex: 0, fieldCount: 0,
        instanceSize: UInt32(TLObjectHeaderSize + 8), presentOffset: -1, fields: nil, state: state
    ))
    return UnsafePointer(info)
}()

/// Traps unless a TLObject's fields start where the offsets assume.
func TLObjectCheckHeaderSize() {
    let probe = TLObjectAllocate(tlHeaderProbeInfo)
    let elements = probe.withUnsafeMutablePointerToElements { UnsafeRawPointer($0) }
    let start = UnsafeRawPointer(Unmanaged.passUnretained(probe).toOpaque())
    withExtendedLifetime(probe) {
        precondition(elements - start == TLObjectHeaderSize, "TL: TLObject's storage starts at \(elements - start), not \(TLObjectHeaderSize)", file: #fileID)
    }
}

// MARK: - Description

/// Calls `sink` for every field of `object` in schema order. Scalar kinds: `scalar` points at the
/// value (nil for an absent optional), `value` is nil. Other kinds: `scalar` is nil, `value` is
/// the stored reference (nil when absent).
func TLObjectDescribe(_ object: TLObject, _ context: UnsafeMutableRawPointer?, _ sink: (UnsafeMutableRawPointer?, UnsafePointer<TLFieldInfo>, UnsafeRawPointer?, AnyObject?) -> Void) {
    let info = object.tl_constructorInfo.pointee
    guard let fields = info.fields else {
        return
    }
    withExtendedLifetime(object) {
        let base = UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
        let present: UInt64 = info.presentOffset >= 0 ? base.load(fromByteOffset: Int(info.presentOffset), as: UInt64.self) : 0
        for i in 0 ..< Int(info.fieldCount) {
            let field = fields + i
            let slot = base + Int(field.pointee.offset)
            if field.pointee.kind.isScalar {
                if field.pointee.isOptional && (present & (1 << UInt64(field.pointee.presenceBit))) == 0 {
                    sink(context, field, nil, nil)
                } else {
                    sink(context, field, slot, nil)
                }
            } else {
                let value = slot.load(as: UnsafeRawPointer?.self).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
                sink(context, field, nil, value)
            }
        }
    }
}
