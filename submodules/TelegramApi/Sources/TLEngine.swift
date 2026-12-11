import Foundation

// Parsing, serialization and function results, driven by the schema table. The generated Swift
// has no parse/serialize bodies: Api.parse falls through to tlParseTopLevel, serialize and
// descriptionFields come from TLObjectSupport.swift. Where parsing stops on a failure mirrors
// the pre-engine Swift parser exactly (ParseFailureTests pins it).

struct TLReader {
    var bytes: UnsafePointer<UInt8>?
    var length: Int
    var offset: Int
}

struct TLWriter {
    var bytes: UnsafeMutablePointer<UInt8>?
    var length: Int = 0
    var capacity: Int = 0
}

private let tlVectorConstructorId: Int32 = 481674261

private let tlIntId: Int32 = -1471112230
private let tlLongId: Int32 = 570911930
private let tlDoubleId: Int32 = 571523412
private let tlInt256Id: Int32 = 0x0929C32F
private let tlStringId: Int32 = -1255641564

/// Ids Api.parse handles as primitives (int, long, double, int256, string/bytes). In an object
/// position they fail the field silently, as the Swift `as? Api.X` cast did.
private func tlIsBuiltinId(_ constructorId: Int32) -> Bool {
    switch constructorId {
    case tlIntId, tlLongId, tlDoubleId, tlInt256Id, tlStringId:
        return true
    default:
        return false
    }
}

private var tlUnknownConstructorHandler: ((Int32) -> Void)?

func TLSetUnknownConstructorHandler(_ handler: ((Int32) -> Void)?) {
    tlUnknownConstructorHandler = handler
}

/// Stores `value` +1 into the slot at `offset` of `base` (released by TLObject's deinit).
@inline(__always)
private func tlStoreRetained(_ base: UnsafeMutableRawPointer, _ offset: UInt32, _ value: AnyObject) {
    base.storeBytes(of: Unmanaged.passRetained(value).toOpaque(), toByteOffset: Int(offset), as: UnsafeMutableRawPointer.self)
}

@inline(__always)
private func tlStoredReference(_ base: UnsafeRawPointer, _ offset: UInt32) -> AnyObject? {
    return base.load(fromByteOffset: Int(offset), as: UnsafeRawPointer?.self).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
}

// MARK: - Reading (mirrors BufferReader / parseBytes, including where it stops on failure)

private extension TLReader {
    mutating func readRaw<T>(_ type: T.Type) -> T? {
        let count = MemoryLayout<T>.size
        guard let bytes = self.bytes, self.offset + count <= self.length else {
            return nil
        }
        let value = UnsafeRawPointer(bytes).loadUnaligned(fromByteOffset: self.offset, as: T.self)
        self.offset += count
        return value
    }

    mutating func readInt32() -> Int32? {
        return self.readRaw(Int32.self)
    }

    mutating func readInt64() -> Int64? {
        return self.readRaw(Int64.self)
    }

    mutating func readDouble() -> Double? {
        return self.readRaw(Double.self)
    }

    mutating func readBytesRange() -> UnsafeBufferPointer<UInt8>? {
        guard let first = self.readRaw(UInt8.self) else {
            return nil
        }
        let count: Int
        let padding: Int
        if first == 254 {
            // One 3-byte read: when it does not fit, the offset stays put.
            guard self.offset + 3 <= self.length else {
                return nil
            }
            let lengthBytes = self.bytes! + self.offset
            self.offset += 3
            count = Int(lengthBytes[0]) | (Int(lengthBytes[1]) << 8) | (Int(lengthBytes[2]) << 16)
            padding = tlRoundUp4(count) - count
        } else {
            count = Int(first)
            padding = tlRoundUp4(count + 1) - (count + 1)
        }
        if self.offset + count > self.length {
            // parseBytes skipped the padding even when readBuffer failed; the next field (and
            // the constructor id it may log) is read from there.
            self.offset = min(self.length, self.offset + padding)
            return nil
        }
        let range = UnsafeBufferPointer(start: self.bytes! + self.offset, count: count)
        self.offset += count
        self.offset = min(self.length, self.offset + padding)
        return range
    }

    mutating func readString() -> NSString? {
        guard let range = self.readBytesRange() else {
            return nil
        }
        return NSString(bytes: range.baseAddress!, length: range.count, encoding: String.Encoding.utf8.rawValue) ?? NSString()
    }

    mutating func readData() -> NSData? {
        guard let range = self.readBytesRange() else {
            return nil
        }
        return NSData(bytes: range.baseAddress, length: range.count)
    }
}

private func tlRoundUp4(_ value: Int) -> Int {
    return value % 4 == 0 ? value : value + 4 - (value % 4)
}

/// A primitive's id in an object position: Api.parse read the primitive before the `as? Api.X`
/// cast failed, so consume its value the same way (each read independently, as the Swift
/// readers did) and let the next field start where the Swift parser's did.
private func tlSkipBuiltinValue(_ reader: inout TLReader, _ constructorId: Int32) {
    switch constructorId {
    case tlIntId:
        _ = reader.readInt32()
    case tlLongId, tlDoubleId:
        _ = reader.readInt64()
    case tlInt256Id:
        for _ in 0 ..< 4 {
            _ = reader.readInt64()
        }
    case tlStringId:
        _ = reader.readBytesRange()
    default:
        break
    }
}

private func tlParseObjectValue(_ reader: inout TLReader, _ typeIndex: UInt16, _ bare: Bool, _ constructorIndex: UInt16) -> TLObject? {
    if bare {
        return tlParseBody(&reader, TLApiTypeAt(UInt32(typeIndex)).pointee.constructors[Int(constructorIndex)])
    }
    guard let constructorId = reader.readInt32() else {
        return nil
    }
    return TLParseConstructor(&reader, constructorId, typeIndex)
}

private func tlParseVector(_ reader: inout TLReader, _ elementKind: TLFieldKind, _ boxed: Bool, _ typeIndex: UInt16, _ bareElements: Bool, _ constructorIndex: UInt16) -> AnyObject? {
    if boxed && reader.readInt32() == nil {
        return nil
    }
    guard let count = reader.readInt32() else {
        return nil
    }
    switch elementKind {
    case .int32:
        let data = NSMutableData()
        var i: Int32 = 0
        while i < count {
            guard var value = reader.readInt32() else {
                return nil
            }
            data.append(&value, length: 4)
            i += 1
        }
        return data
    case .int64:
        let data = NSMutableData()
        var i: Int32 = 0
        while i < count {
            guard var value = reader.readInt64() else {
                return nil
            }
            data.append(&value, length: 8)
            i += 1
        }
        return data
    case .string, .bytes, .object:
        let array = NSMutableArray()
        var i: Int32 = 0
        while i < count {
            let element: AnyObject?
            switch elementKind {
            case .string:
                element = reader.readString()
            case .bytes:
                element = reader.readData()
            default:
                element = tlParseObjectValue(&reader, typeIndex, bareElements, constructorIndex)
            }
            guard let element = element else {
                return nil
            }
            array.add(element)
            i += 1
        }
        return array
    case .int256, .double, .vector:
        return nil
    }
}

/// Fields are all attempted even after one fails (as the generated Swift did), so nested unknown
/// ids later in a failing constructor are still reported.
private func tlParseField(_ reader: inout TLReader, _ field: UnsafePointer<TLFieldInfo>, _ base: UnsafeMutableRawPointer) -> Bool {
    let offset = Int(field.pointee.offset)
    switch field.pointee.kind {
    case .int32:
        guard let value = reader.readInt32() else { return false }
        base.storeBytes(of: value, toByteOffset: offset, as: Int32.self)
        return true
    case .int64:
        guard let value = reader.readInt64() else { return false }
        base.storeBytes(of: value, toByteOffset: offset, as: Int64.self)
        return true
    case .double:
        guard let value = reader.readDouble() else { return false }
        base.storeBytes(of: value, toByteOffset: offset, as: Double.self)
        return true
    case .int256:
        let v0 = reader.readInt64()
        let v1 = reader.readInt64()
        let v2 = reader.readInt64()
        let v3 = reader.readInt64()
        guard let v0 = v0, let v1 = v1, let v2 = v2, let v3 = v3 else { return false }
        base.storeBytes(of: TLInt256(_0: v0, _1: v1, _2: v2, _3: v3), toByteOffset: offset, as: TLInt256.self)
        return true
    case .string:
        guard let value = reader.readString() else { return false }
        tlStoreRetained(base, field.pointee.offset, value)
        return true
    case .bytes:
        guard let value = reader.readData() else { return false }
        tlStoreRetained(base, field.pointee.offset, value)
        return true
    case .object:
        guard let value = tlParseObjectValue(&reader, field.pointee.typeIndex, field.pointee.isBareObject, field.pointee.constructorIndex) else { return false }
        tlStoreRetained(base, field.pointee.offset, value)
        return true
    case .vector:
        guard let value = tlParseVector(&reader, field.pointee.elementKind, field.pointee.isBoxedVector, field.pointee.typeIndex, field.pointee.isBareObject, field.pointee.constructorIndex) else { return false }
        tlStoreRetained(base, field.pointee.offset, value)
        return true
    }
}

private func tlParseBody(_ reader: inout TLReader, _ info: UnsafePointer<TLConstructorInfo>) -> TLObject? {
    guard let fields = info.pointee.fields else {
        return TLObjectSingleton(info)
    }
    let object = TLObjectAllocate(info)
    let ok = withExtendedLifetime(object) { () -> Bool in
        let base = UnsafeMutableRawPointer(Unmanaged.passUnretained(object).toOpaque())
        var present: UInt64 = 0
        var ok = true
        for i in 0 ..< Int(info.pointee.fieldCount) {
            let field = fields + i
            if field.pointee.flagsFieldIndex >= 0 {
                let flags = base.load(fromByteOffset: Int(fields[Int(field.pointee.flagsFieldIndex)].offset), as: UInt32.self)
                if (flags & (1 << UInt32(field.pointee.flagBit))) == 0 {
                    continue
                }
            }
            if !tlParseField(&reader, field, base) {
                ok = false
                continue
            }
            if field.pointee.isOptional && field.pointee.kind.isScalar {
                present |= 1 << UInt64(field.pointee.presenceBit)
            }
        }
        if info.pointee.presentOffset >= 0 {
            base.storeBytes(of: present, toByteOffset: Int(info.pointee.presentOffset), as: UInt64.self)
        }
        return ok
    }
    return ok ? object : nil
}

/// Parses the body of the constructor `constructorId` (already read). Fails (nil) on truncation,
/// on an unknown id (reported to the unknown-constructor handler unless it is a built-in
/// primitive id), or when the constructor is not of `expectedTypeIndex`.
func TLParseConstructor(_ reader: inout TLReader, _ constructorId: Int32, _ expectedTypeIndex: UInt16) -> TLObject? {
    guard let info = TLApiConstructorWithId(constructorId) else {
        if tlIsBuiltinId(constructorId) {
            tlSkipBuiltinValue(&reader, constructorId)
        } else {
            tlUnknownConstructorHandler?(constructorId)
        }
        return nil
    }
    // Parse fully before the type check, as `Api.parse(…) as? Api.X` did (nested ids are still
    // reported when the outer type turns out to be wrong).
    guard let object = tlParseBody(&reader, info) else {
        return nil
    }
    if expectedTypeIndex != TLAnyTypeIndex && info.pointee.typeIndex != expectedTypeIndex {
        return nil
    }
    return object
}

/// Parses a response to `info`'s function: a boxed object, or a vector of objects/ints/longs/strings.
func TLParseFunctionResult(_ reader: inout TLReader, _ info: UnsafePointer<TLFunctionInfo>) -> AnyObject? {
    let result = info.pointee.result
    switch result.kind {
    case .object:
        guard let constructorId = reader.readInt32() else {
            return nil
        }
        return TLParseConstructor(&reader, constructorId, result.typeIndex)
    case .vector:
        return tlParseVector(&reader, result.elementKind, result.isBoxedVector, result.typeIndex, result.isBareObject, result.constructorIndex)
    default:
        return nil
    }
}

// MARK: - Writing (mirrors Buffer.append* / serializeBytes / serializeString)

private extension TLWriter {
    mutating func reserve(_ extra: Int) {
        if self.length + extra <= self.capacity {
            return
        }
        var capacity = self.capacity == 0 ? 64 : self.capacity
        while capacity < self.length + extra {
            capacity *= 2
        }
        guard let bytes = realloc(self.bytes, capacity) else {
            fatalError("TL: out of memory serializing", file: #fileID)
        }
        self.bytes = bytes.assumingMemoryBound(to: UInt8.self)
        self.capacity = capacity
    }

    mutating func writeRaw(_ bytes: UnsafeRawPointer?, _ count: Int) {
        guard count != 0, let bytes = bytes else {
            return
        }
        self.reserve(count)
        memcpy(self.bytes! + self.length, bytes, count)
        self.length += count
    }

    mutating func writeInt32(_ value: Int32) {
        var value = value
        self.writeRaw(&value, 4)
    }

    mutating func writeBytes(_ bytes: UnsafeRawPointer?, _ count: Int) {
        let padding: Int
        if count >= 254 {
            var header: (UInt8, UInt8, UInt8, UInt8) = (254, UInt8(count & 0xff), UInt8((count >> 8) & 0xff), UInt8((count >> 16) & 0xff))
            self.writeRaw(&header, 4)
            padding = tlRoundUp4(count) - count
        } else {
            var header = UInt8(count)
            self.writeRaw(&header, 1)
            padding = tlRoundUp4(count + 1) - (count + 1)
        }
        self.writeRaw(bytes, count)
        var zeros: UInt32 = 0
        self.writeRaw(&zeros, padding)
    }

    mutating func writeData(_ data: NSData) {
        self.writeBytes(data.bytes, data.length)
    }

    mutating func writeString(_ string: NSString) {
        var data = string.data(using: String.Encoding.utf8.rawValue, allowLossyConversion: true)
        if data == nil && string.length != 0 {
            data = tlUTF8DataReplacingUnpairedSurrogates(string)
        }
        guard let data = data else {
            self.writeBytes(nil, 0)
            return
        }
        data.withUnsafeBytes { raw in
            self.writeBytes(raw.baseAddress, raw.count)
        }
    }
}

/// UTF-16 -> UTF-8 with U+FFFD for every unpaired surrogate: what Swift's
/// `data(using: .utf8, allowLossyConversion: true)` produced. Foundation's lossy conversion
/// returns nil for such a string instead, which would send the field empty.
private func tlUTF8DataReplacingUnpairedSurrogates(_ string: NSString) -> Data {
    let length = string.length
    var characters = [unichar](repeating: 0, count: max(length, 1))
    string.getCharacters(&characters, range: NSRange(location: 0, length: length))
    var data = Data(capacity: length * 3)
    var i = 0
    while i < length {
        var scalar = UInt32(characters[i])
        if scalar >= 0xD800 && scalar <= 0xDBFF && i + 1 < length && characters[i + 1] >= 0xDC00 && characters[i + 1] <= 0xDFFF {
            scalar = 0x10000 + ((scalar - 0xD800) << 10) + (UInt32(characters[i + 1]) - 0xDC00)
            i += 1
        } else if scalar >= 0xD800 && scalar <= 0xDFFF {
            scalar = 0xFFFD
        }
        if scalar < 0x80 {
            data.append(UInt8(scalar))
        } else if scalar < 0x800 {
            data.append(UInt8(0xC0 | (scalar >> 6)))
            data.append(UInt8(0x80 | (scalar & 0x3F)))
        } else if scalar < 0x10000 {
            data.append(UInt8(0xE0 | (scalar >> 12)))
            data.append(UInt8(0x80 | ((scalar >> 6) & 0x3F)))
            data.append(UInt8(0x80 | (scalar & 0x3F)))
        } else {
            data.append(UInt8(0xF0 | (scalar >> 18)))
            data.append(UInt8(0x80 | ((scalar >> 12) & 0x3F)))
            data.append(UInt8(0x80 | ((scalar >> 6) & 0x3F)))
            data.append(UInt8(0x80 | (scalar & 0x3F)))
        }
        i += 1
    }
    return data
}

private func tlWriteVector(_ writer: inout TLWriter, _ field: UnsafePointer<TLFieldInfo>, _ value: AnyObject) {
    if field.pointee.isBoxedVector {
        writer.writeInt32(tlVectorConstructorId)
    }
    switch field.pointee.elementKind {
    case .int32, .int64:
        let data = unsafeDowncast(value, to: NSData.self)
        let width = field.pointee.elementKind == .int32 ? 4 : 8
        writer.writeInt32(Int32(truncatingIfNeeded: data.length / width))
        writer.writeRaw(data.bytes, data.length)
    case .string, .bytes, .object:
        let array = unsafeDowncast(value, to: NSArray.self)
        writer.writeInt32(Int32(truncatingIfNeeded: array.count))
        for element in array {
            switch field.pointee.elementKind {
            case .string:
                writer.writeString(element as! NSString)
            case .bytes:
                writer.writeData(element as! NSData)
            default:
                TLSerialize(element as! TLObject, &writer, !field.pointee.isBareObject)
            }
        }
    case .int256, .double, .vector:
        break
    }
}

/// Appends `object` (its id first when `boxed`) to `writer`.
func TLSerialize(_ object: TLObject, _ writer: inout TLWriter, _ boxed: Bool) {
    let info = object.tl_constructorInfo
    if boxed {
        writer.writeInt32(Int32(bitPattern: info.pointee.constructorId))
    }
    guard let fields = info.pointee.fields else {
        return
    }
    withExtendedLifetime(object) {
        let base = UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque())
        let present: UInt64 = info.pointee.presentOffset >= 0 ? base.load(fromByteOffset: Int(info.pointee.presentOffset), as: UInt64.self) : 0
        for i in 0 ..< Int(info.pointee.fieldCount) {
            let field = fields + i
            let slot = base + Int(field.pointee.offset)
            if field.pointee.flagsFieldIndex >= 0 {
                let flags = base.load(fromByteOffset: Int(fields[Int(field.pointee.flagsFieldIndex)].offset), as: UInt32.self)
                if (flags & (1 << UInt32(field.pointee.flagBit))) == 0 {
                    continue
                }
                let isPresent = field.pointee.kind.isScalar ? (present & (1 << UInt64(field.pointee.presenceBit))) != 0 : slot.load(as: UnsafeRawPointer?.self) != nil
                if !isPresent {
                    fatalError("TL: \(String(cString: info.pointee.name)).\(String(cString: field.pointee.name)) has its flag bit set but no value", file: #fileID)
                }
            }
            switch field.pointee.kind {
            case .int32:
                writer.writeRaw(slot, 4)
            case .int64, .double:
                writer.writeRaw(slot, 8)
            case .int256:
                writer.writeRaw(slot, 32)
            case .string:
                writer.writeString(unsafeDowncast(tlStoredReference(base, field.pointee.offset)!, to: NSString.self))
            case .bytes:
                writer.writeData(unsafeDowncast(tlStoredReference(base, field.pointee.offset)!, to: NSData.self))
            case .object:
                TLSerialize(unsafeDowncast(tlStoredReference(base, field.pointee.offset)!, to: TLObject.self), &writer, !field.pointee.isBareObject)
            case .vector:
                tlWriteVector(&writer, field, tlStoredReference(base, field.pointee.offset)!)
            }
        }
    }
}

func TLWriterFree(_ writer: inout TLWriter) {
    free(writer.bytes)
    writer = TLWriter()
}
