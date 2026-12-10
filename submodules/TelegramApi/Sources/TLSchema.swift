import Compression
import Foundation

// The schema table: the runtime structs the engine, TLObject's deinit and the description walk,
// decoded once from the compressed image that SwiftTL emits into TLApiSchemaData.swift (format:
// build-system/SwiftTL/Sources/SwiftTL/SchemaBlob.swift). Everything here is allocated once and
// handed out as stable pointers, the way the generated code and the engine address it.

enum TLFieldKind: UInt8 {
    case int32 = 0
    case int64 = 1
    case int256 = 2
    case double = 3
    case string = 4   // NSString
    case bytes = 5    // NSData
    case object = 6   // TLObject
    case vector = 7   // Int32/Int64: packed NSData; String: NSArray<NSString>; Bytes: NSArray<NSData>; Object: NSArray<TLObject>

    var isScalar: Bool {
        switch self {
        case .int32, .int64, .int256, .double:
            return true
        case .string, .bytes, .object, .vector:
            return false
        }
    }

    /// Bytes the field takes in an object's storage.
    var storageSize: UInt32 {
        switch self {
        case .int32:
            return 4
        case .int256:
            return 32
        default:
            return 8
        }
    }
}

@usableFromInline
struct TLInt256 {
    @usableFromInline var _0: Int64
    @usableFromInline var _1: Int64
    @usableFromInline var _2: Int64
    @usableFromInline var _3: Int64

    @usableFromInline
    init(_0: Int64, _1: Int64, _2: Int64, _3: Int64) {
        self._0 = _0
        self._1 = _1
        self._2 = _2
        self._3 = _3
    }
}

/// "Any type" for TLParseConstructor's expected type.
let TLAnyTypeIndex: UInt16 = 0xFFFF

struct TLFieldInfo {
    var name: UnsafePointer<CChar>
    var kind: TLFieldKind
    var elementKind: TLFieldKind
    var isOptional: Bool
    var isBoxedVector: Bool
    var isBareObject: Bool
    var flagsFieldIndex: Int8
    var flagBit: UInt8
    var presenceBit: UInt8
    var typeIndex: UInt16
    var constructorIndex: UInt16
    var offset: UInt32   // byte offset in the object's storage
}

struct TLConstructorState {
    /// The shared immortal instance of a fieldless constructor (+1, never released).
    var singleton: Unmanaged<TLObject>?
}

struct TLConstructorInfo {
    var name: UnsafePointer<CChar>
    var constructorId: UInt32
    var typeIndex: UInt16
    var caseIndex: UInt16
    var fieldCount: UInt16
    var instanceSize: UInt32   // storage size in bytes, header included
    var presentOffset: Int32   // offset of the presence mask, -1 if none
    var fields: UnsafePointer<TLFieldInfo>?
    var state: UnsafeMutablePointer<TLConstructorState>
}

struct TLTypeInfo {
    var name: UnsafePointer<CChar>
    var constructorCount: UInt16
    var constructors: UnsafePointer<UnsafePointer<TLConstructorInfo>>
}

/// A function: its id, arguments (as a constructor) and the shape of its result.
struct TLFunctionInfo {
    var constructor: TLConstructorInfo
    var result: TLFieldInfo
}

/// Outcome of decoding the compressed schema table. Anything but ok means a corrupt binary:
/// TLApiSchemaTable() aborts on it, tests assert on it.
enum TLSchemaDecodeResult: Int32 {
    case ok = 0
    case inflateFailed = 1
    case truncated = 2
    case badMagic = 3
    case badVersion = 4
    case lengthMismatch = 7
    case stringOutOfRange = 8
    case invalidRecord = 9
    case notSorted = 10
    case outOfMemory = 11
}

/// A decoded table: the structs on the heap, names pointing into `pool` (a copy of the image's
/// string pool, which the table owns; the record sections are not kept).
struct TLSchemaTable {
    var pool: UnsafeMutablePointer<CChar>?
    var poolLength: Int = 0
    var types: UnsafeMutablePointer<TLTypeInfo>?
    var typeCount: UInt32 = 0
    var constructors: UnsafeMutablePointer<TLConstructorInfo>?   // ascending constructor id: TLApiConstructorAt order
    var constructorCount: UInt32 = 0
    var functions: UnsafeMutablePointer<TLFunctionInfo>?
    var functionCount: UInt32 = 0
    var fields: UnsafeMutablePointer<TLFieldInfo>?
    var fieldCount: UInt32 = 0
    var typeConstructors: UnsafeMutablePointer<UnsafePointer<TLConstructorInfo>>?
    var typeConstructorCount: UInt32 = 0
    var states: UnsafeMutablePointer<TLConstructorState>?
    var heapBytes: Int = 0   // all of the above, including the pool
}

let TLSchemaImageHeaderSize = 72
let TLSchemaMaxImageLength = 16 * 1024 * 1024

private let tlSchemaMagic: UInt32 = 0x31534C54
private let tlSchemaVersion: UInt32 = 3
private let tlSchemaTypeRecordSize = 12
private let tlSchemaTypeConstructorRecordSize = 4
private let tlSchemaConstructorRecordSize = 28
private let tlSchemaFieldRecordSize = 20
private let tlSchemaFunctionRecordSize = 28
private let tlSchemaMaxInstanceSize: UInt32 = 65536

// MARK: - Inflate (zlib stream: RFC 1950 header, raw DEFLATE, big-endian Adler-32)

private func tlAdler32(_ bytes: UnsafePointer<UInt8>, _ count: Int) -> UInt32 {
    var a: UInt32 = 1
    var b: UInt32 = 0
    var index = 0
    while index < count {
        // 5552 is zlib's NMAX: the largest run before the sums can overflow 32 bits.
        let end = min(index + 5552, count)
        while index < end {
            a &+= UInt32(bytes[index])
            b &+= a
            index += 1
        }
        a %= 65521
        b %= 65521
    }
    return (b << 16) | a
}

/// Inflates a zlib stream into a malloc'd image (caller frees). Fails beyond TLSchemaMaxImageLength.
func TLSchemaInflate(_ compressed: UnsafePointer<UInt8>, _ compressedLength: Int, _ image: inout UnsafeMutablePointer<UInt8>?, _ imageLength: inout Int) -> TLSchemaDecodeResult {
    image = nil
    imageLength = 0
    guard compressedLength >= 6 else {
        return .inflateFailed
    }
    let cmf = compressed[0]
    let flg = compressed[1]
    // Deflate method, no preset dictionary, header check bits.
    guard cmf & 0x0F == 8, flg & 0x20 == 0, ((UInt16(cmf) << 8) | UInt16(flg)) % 31 == 0 else {
        return .inflateFailed
    }
    let stream = UnsafeMutablePointer<compression_stream>.allocate(capacity: 1)
    defer {
        stream.deallocate()
    }
    guard compression_stream_init(stream, COMPRESSION_STREAM_DECODE, COMPRESSION_ZLIB) == COMPRESSION_STATUS_OK else {
        return .outOfMemory
    }
    defer {
        compression_stream_destroy(stream)
    }
    var capacity = min(TLSchemaMaxImageLength, compressedLength * 8 + 4096)
    guard var buffer = malloc(capacity)?.assumingMemoryBound(to: UInt8.self) else {
        return .outOfMemory
    }
    stream.pointee.src_ptr = compressed + 2
    stream.pointee.src_size = compressedLength - 6
    var length = 0
    var status = COMPRESSION_STATUS_OK
    while true {
        if length == capacity {
            if capacity >= TLSchemaMaxImageLength {
                status = COMPRESSION_STATUS_ERROR
                break
            }
            let grown = min(capacity * 2, TLSchemaMaxImageLength)
            guard let resized = realloc(buffer, grown)?.assumingMemoryBound(to: UInt8.self) else {
                free(buffer)
                return .outOfMemory
            }
            buffer = resized
            capacity = grown
        }
        let lengthBefore = length
        let sourceBefore = stream.pointee.src_size
        stream.pointee.dst_ptr = buffer + length
        stream.pointee.dst_size = capacity - length
        status = compression_stream_process(stream, Int32(bitPattern: COMPRESSION_STREAM_FINALIZE.rawValue))
        length = capacity - stream.pointee.dst_size
        if status != COMPRESSION_STATUS_OK {
            break
        }
        // Compression may return OK with room left (it flushes the window in 64 KiB steps after the
        // input is consumed); only a step that neither read nor wrote anything means a truncated stream.
        if length == lengthBefore && stream.pointee.src_size == sourceBefore {
            status = COMPRESSION_STATUS_ERROR
            break
        }
    }
    let trailer = compressed + (compressedLength - 4)
    let expectedAdler = (UInt32(trailer[0]) << 24) | (UInt32(trailer[1]) << 16) | (UInt32(trailer[2]) << 8) | UInt32(trailer[3])
    guard status == COMPRESSION_STATUS_END, tlAdler32(buffer, length) == expectedAdler else {
        free(buffer)
        return .inflateFailed
    }
    image = buffer
    imageLength = length
    return .ok
}

// MARK: - Decode

/// Every multi-byte read is unaligned: records are packed, not aligned for their members.
private struct TLImage {
    let bytes: UnsafePointer<UInt8>
    let length: Int

    func u8(_ offset: Int) -> UInt8 {
        return bytes[offset]
    }

    func u16(_ offset: Int) -> UInt16 {
        return UInt16(littleEndian: UnsafeRawPointer(bytes).loadUnaligned(fromByteOffset: offset, as: UInt16.self))
    }

    func u32(_ offset: Int) -> UInt32 {
        return UInt32(littleEndian: UnsafeRawPointer(bytes).loadUnaligned(fromByteOffset: offset, as: UInt32.self))
    }

    func sectionFits(_ offset: UInt32, _ count: UInt32, _ recordSize: Int) -> Bool {
        return UInt64(offset) + UInt64(count) * UInt64(recordSize) <= UInt64(length)
    }
}

func TLSchemaTableFree(_ table: inout TLSchemaTable) {
    free(table.pool)
    table.types?.deallocate()
    table.constructors?.deallocate()
    table.functions?.deallocate()
    table.fields?.deallocate()
    table.typeConstructors?.deallocate()
    table.states?.deallocate()
    table = TLSchemaTable()
}

private func tlFieldsAreConsistent(_ fields: UnsafePointer<TLFieldInfo>, _ count: UInt16) -> Bool {
    for i in 0 ..< Int(count) {
        if fields[i].flagsFieldIndex < -1 || Int(fields[i].flagsFieldIndex) >= Int(count) {
            return false
        }
    }
    return true
}

/// Every field and the presence mask lie inside the object's storage, past the header.
private func tlStorageIsConsistent(_ fields: UnsafePointer<TLFieldInfo>, _ count: UInt16, _ instanceSize: UInt32, _ presentOffset: Int32) -> Bool {
    let headerSize = UInt32(TLObjectHeaderSize)
    if instanceSize < headerSize || instanceSize % 8 != 0 || instanceSize > tlSchemaMaxInstanceSize {
        return false
    }
    for i in 0 ..< Int(count) {
        if fields[i].offset < headerSize || UInt64(fields[i].offset) + UInt64(fields[i].kind.storageSize) > UInt64(instanceSize) {
            return false
        }
    }
    return presentOffset == -1 || (presentOffset >= Int32(headerSize) && Int64(presentOffset) + 8 <= Int64(instanceSize))
}

private struct TLSectionOffsets {
    var poolLength: UInt32
    var types: UInt32
    var typeConstructors: UInt32
    var constructors: UInt32
    var fields: UInt32
    var functions: UInt32
}

private func tlSchemaFill(_ image: TLImage, _ table: inout TLSchemaTable, _ sections: TLSectionOffsets) -> TLSchemaDecodeResult {
    let pool = UnsafePointer(table.pool!)
    let fields = table.fields!
    let constructors = table.constructors!
    let functions = table.functions!
    let types = table.types!
    let typeConstructors = table.typeConstructors!
    let states = table.states!
    let fieldCount = Int(table.fieldCount)

    for i in 0 ..< fieldCount {
        let o = Int(sections.fields) + i * tlSchemaFieldRecordSize
        let name = image.u32(o)
        if name >= sections.poolLength {
            return .stringOutOfRange
        }
        let typeIndex = image.u16(o + 12)
        guard let kind = TLFieldKind(rawValue: image.u8(o + 4)), let elementKind = TLFieldKind(rawValue: image.u8(o + 5)),
              UInt32(typeIndex) < table.typeCount || typeIndex == TLAnyTypeIndex else {
            return .invalidRecord
        }
        fields[i] = TLFieldInfo(
            name: pool + Int(name),
            kind: kind,
            elementKind: elementKind,
            isOptional: image.u8(o + 6) != 0,
            isBoxedVector: image.u8(o + 7) != 0,
            isBareObject: image.u8(o + 8) != 0,
            flagsFieldIndex: Int8(bitPattern: image.u8(o + 9)),
            flagBit: image.u8(o + 10),
            presenceBit: image.u8(o + 11),
            typeIndex: typeIndex,
            constructorIndex: image.u16(o + 14),
            offset: image.u32(o + 16)
        )
    }

    var previousId: UInt32 = 0
    for i in 0 ..< Int(table.constructorCount) {
        let o = Int(sections.constructors) + i * tlSchemaConstructorRecordSize
        let name = image.u32(o)
        let constructorId = image.u32(o + 4)
        let typeIndex = image.u16(o + 8)
        let firstField = image.u32(o + 12)
        let count = image.u16(o + 16)
        let instanceSize = image.u32(o + 20)
        let presentOffset = Int32(bitPattern: image.u32(o + 24))
        if name >= sections.poolLength {
            return .stringOutOfRange
        }
        if UInt32(typeIndex) >= table.typeCount || UInt64(firstField) + UInt64(count) > UInt64(fieldCount) {
            return .invalidRecord
        }
        let first = UnsafePointer(fields + Int(firstField))
        if !tlFieldsAreConsistent(first, count) || !tlStorageIsConsistent(first, count, instanceSize, presentOffset) {
            return .invalidRecord
        }
        if i > 0 && constructorId <= previousId {
            return .notSorted
        }
        previousId = constructorId
        constructors[i] = TLConstructorInfo(
            name: pool + Int(name),
            constructorId: constructorId,
            typeIndex: typeIndex,
            caseIndex: image.u16(o + 10),
            fieldCount: count,
            instanceSize: instanceSize,
            presentOffset: presentOffset,
            fields: count > 0 ? first : nil,
            state: states + i
        )
    }

    for i in 0 ..< Int(table.typeCount) {
        let o = Int(sections.types) + i * tlSchemaTypeRecordSize
        let name = image.u32(o)
        let first = image.u32(o + 4)
        let count = image.u32(o + 8)
        if name >= sections.poolLength {
            return .stringOutOfRange
        }
        if UInt64(first) + UInt64(count) > UInt64(table.typeConstructorCount) || count > UInt32(UInt16.max) {
            return .invalidRecord
        }
        for k in 0 ..< Int(count) {
            let index = image.u32(Int(sections.typeConstructors) + (Int(first) + k) * tlSchemaTypeConstructorRecordSize)
            if index >= table.constructorCount {
                return .invalidRecord
            }
            let info = UnsafePointer(constructors + Int(index))
            if Int(info.pointee.typeIndex) != i || Int(info.pointee.caseIndex) != k {
                return .invalidRecord
            }
            typeConstructors[Int(first) + k] = info
        }
        types[i] = TLTypeInfo(name: pool + Int(name), constructorCount: UInt16(count), constructors: UnsafePointer(typeConstructors + Int(first)))
    }

    for i in 0 ..< fieldCount {
        let field = fields[i]
        if field.isBareObject && (UInt32(field.typeIndex) >= table.typeCount || field.constructorIndex >= types[Int(field.typeIndex)].constructorCount) {
            return .invalidRecord
        }
    }

    for i in 0 ..< Int(table.functionCount) {
        let o = Int(sections.functions) + i * tlSchemaFunctionRecordSize
        let name = image.u32(o)
        let firstField = image.u32(o + 8)
        let count = image.u16(o + 12)
        let result = image.u32(o + 16)
        let instanceSize = image.u32(o + 20)
        let presentOffset = Int32(bitPattern: image.u32(o + 24))
        if name >= sections.poolLength {
            return .stringOutOfRange
        }
        if UInt64(firstField) + UInt64(count) > UInt64(fieldCount) || Int(result) >= fieldCount {
            return .invalidRecord
        }
        let first = UnsafePointer(fields + Int(firstField))
        if !tlFieldsAreConsistent(first, count) || !tlStorageIsConsistent(first, count, instanceSize, presentOffset) {
            return .invalidRecord
        }
        functions[i] = TLFunctionInfo(
            constructor: TLConstructorInfo(
                name: pool + Int(name),
                constructorId: image.u32(o + 4),
                typeIndex: TLAnyTypeIndex,
                caseIndex: 0,
                fieldCount: count,
                instanceSize: instanceSize,
                presentOffset: presentOffset,
                fields: count > 0 ? first : nil,
                state: states + Int(table.constructorCount) + i
            ),
            result: fields[Int(result)]
        )
    }
    return .ok
}

/// Validates `image` and builds `table` from it (the table copies what it keeps). On failure
/// `table` is left empty.
func TLSchemaDecodeImage(_ bytes: UnsafePointer<UInt8>, _ imageLength: Int, _ table: inout TLSchemaTable) -> TLSchemaDecodeResult {
    table = TLSchemaTable()
    if imageLength < TLSchemaImageHeaderSize {
        return .truncated
    }
    let image = TLImage(bytes: bytes, length: imageLength)
    if image.u32(0) != tlSchemaMagic {
        return .badMagic
    }
    if image.u32(4) != tlSchemaVersion {
        return .badVersion
    }
    if Int(image.u32(16)) != imageLength {
        return .lengthMismatch
    }
    let typeCount = image.u32(20)
    let constructorCount = image.u32(24)
    let functionCount = image.u32(28)
    let fieldCount = image.u32(32)
    let typeConstructorCount = image.u32(36)
    let poolOffset = image.u32(40)
    let sections = TLSectionOffsets(
        poolLength: image.u32(44),
        types: image.u32(48),
        typeConstructors: image.u32(52),
        constructors: image.u32(56),
        fields: image.u32(60),
        functions: image.u32(64)
    )
    if !image.sectionFits(sections.types, typeCount, tlSchemaTypeRecordSize) ||
        !image.sectionFits(sections.typeConstructors, typeConstructorCount, tlSchemaTypeConstructorRecordSize) ||
        !image.sectionFits(sections.constructors, constructorCount, tlSchemaConstructorRecordSize) ||
        !image.sectionFits(sections.fields, fieldCount, tlSchemaFieldRecordSize) ||
        !image.sectionFits(sections.functions, functionCount, tlSchemaFunctionRecordSize) ||
        !image.sectionFits(poolOffset, sections.poolLength, 1) {
        return .truncated
    }
    if sections.poolLength == 0 || image.u8(Int(poolOffset) + Int(sections.poolLength) - 1) != 0 {
        return .stringOutOfRange
    }

    let poolLength = Int(sections.poolLength)
    guard let pool = malloc(poolLength)?.assumingMemoryBound(to: CChar.self) else {
        return .outOfMemory
    }
    memcpy(pool, bytes + Int(poolOffset), poolLength)
    table.pool = pool
    table.poolLength = poolLength
    table.typeCount = typeCount
    table.constructorCount = constructorCount
    table.functionCount = functionCount
    table.fieldCount = fieldCount
    table.typeConstructorCount = typeConstructorCount
    // Records are written in full by tlSchemaFill before anything reads them; the states start empty.
    table.fields = .allocate(capacity: max(Int(fieldCount), 1))
    table.constructors = .allocate(capacity: max(Int(constructorCount), 1))
    table.functions = .allocate(capacity: max(Int(functionCount), 1))
    table.types = .allocate(capacity: max(Int(typeCount), 1))
    table.typeConstructors = .allocate(capacity: max(Int(typeConstructorCount), 1))
    let stateCount = max(Int(constructorCount) + Int(functionCount), 1)
    let states = UnsafeMutablePointer<TLConstructorState>.allocate(capacity: stateCount)
    states.initialize(repeating: TLConstructorState(singleton: nil), count: stateCount)
    table.states = states
    table.heapBytes = poolLength +
        Int(fieldCount) * MemoryLayout<TLFieldInfo>.stride +
        Int(constructorCount) * MemoryLayout<TLConstructorInfo>.stride +
        Int(functionCount) * MemoryLayout<TLFunctionInfo>.stride +
        (Int(constructorCount) + Int(functionCount)) * MemoryLayout<TLConstructorState>.stride +
        Int(typeCount) * MemoryLayout<TLTypeInfo>.stride +
        Int(typeConstructorCount) * MemoryLayout<UnsafePointer<TLConstructorInfo>>.stride

    let result = tlSchemaFill(image, &table, sections)
    if result != .ok {
        TLSchemaTableFree(&table)
    }
    return result
}

func TLSchemaDecode(_ compressed: UnsafePointer<UInt8>, _ compressedLength: Int, _ table: inout TLSchemaTable) -> TLSchemaDecodeResult {
    table = TLSchemaTable()
    var image: UnsafeMutablePointer<UInt8>?
    var imageLength = 0
    var result = TLSchemaInflate(compressed, compressedLength, &image, &imageLength)
    if result != .ok {
        return result
    }
    result = TLSchemaDecodeImage(image!, imageLength, &table)
    free(image)
    return result
}

// MARK: - The app's table

/// The compressed table, decoded from the generated base64 once.
private let tlApiSchemaCompressed: UnsafeBufferPointer<UInt8> = {
    guard let data = Data(base64Encoded: TLApiSchemaCompressedBase64, options: .ignoreUnknownCharacters), data.count == TLApiSchemaCompressedLength else {
        fatalError("TL: the generated schema table is not valid base64", file: #fileID)
    }
    let bytes = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: data.count)
    _ = bytes.initialize(from: data)
    return UnsafeBufferPointer(bytes)
}()

private var tlApiSchemaLoads: UInt32 = 0

// A Swift global: initialized once, under swift_once, on first use from any thread.
private let tlApiLoadedSchema: UnsafeMutablePointer<TLSchemaTable> = {
    TLObjectCheckHeaderSize()
    let table = UnsafeMutablePointer<TLSchemaTable>.allocate(capacity: 1)
    table.initialize(to: TLSchemaTable())
    let result = TLSchemaDecode(TLApiSchemaCompressedBytes(), TLApiSchemaCompressedByteCount(), &table.pointee)
    if result != .ok {
        fatalError("TL: the compressed schema table does not decode (TLSchemaDecodeResult \(result.rawValue))", file: #fileID)
    }
    // Fieldless constructors share one immortal object each, made before the table is visible.
    for i in 0 ..< Int(table.pointee.constructorCount) {
        let info = UnsafePointer(table.pointee.constructors! + i)
        if info.pointee.fieldCount == 0 {
            TLObjectInstallSingleton(info)
        }
    }
    tlApiSchemaLoads += 1
    return table
}()

/// The app's table, decoded from the generated compressed image on first call; traps if corrupt.
func TLApiSchemaTable() -> UnsafePointer<TLSchemaTable> {
    return UnsafePointer(tlApiLoadedSchema)
}

/// How many times this process decoded the app's table (exactly 1 once used).
func TLApiSchemaLoadCount() -> UInt32 {
    _ = tlApiLoadedSchema
    return tlApiSchemaLoads
}

func TLApiSchemaCompressedBytes() -> UnsafePointer<UInt8> {
    return tlApiSchemaCompressed.baseAddress!
}

func TLApiSchemaCompressedByteCount() -> Int {
    return tlApiSchemaCompressed.count
}

// MARK: - Accessors (the generated code addresses constructors and functions by index)

func TLApiTypeAt(_ index: UInt32) -> UnsafePointer<TLTypeInfo> {
    return UnsafePointer(tlApiLoadedSchema.pointee.types! + Int(index))
}

/// Ascending constructor id.
func TLApiConstructorAt(_ index: UInt32) -> UnsafePointer<TLConstructorInfo> {
    return UnsafePointer(tlApiLoadedSchema.pointee.constructors! + Int(index))
}

func TLApiFunctionAt(_ index: UInt32) -> UnsafePointer<TLFunctionInfo> {
    return UnsafePointer(tlApiLoadedSchema.pointee.functions! + Int(index))
}

private let tlFunctionConstructorOffset = MemoryLayout<TLFunctionInfo>.offset(of: \TLFunctionInfo.constructor)!

/// `&TLApiFunctionAt(index).constructor`: a function's argument object points at it, and
/// TLObjectFunctionInfo goes back to the function from there.
func TLApiFunctionConstructorAt(_ index: UInt32) -> UnsafePointer<TLConstructorInfo> {
    return (UnsafeRawPointer(TLApiFunctionAt(index)) + tlFunctionConstructorOffset).assumingMemoryBound(to: TLConstructorInfo.self)
}

/// The function table entry of a generated argument object.
func TLObjectFunctionInfo(_ object: TLObject) -> UnsafePointer<TLFunctionInfo> {
    return (UnsafeRawPointer(object.tl_constructorInfo) - tlFunctionConstructorOffset).assumingMemoryBound(to: TLFunctionInfo.self)
}

func TLApiConstructorWithId(_ constructorId: Int32) -> UnsafePointer<TLConstructorInfo>? {
    let table = tlApiLoadedSchema
    let constructors = table.pointee.constructors!
    let key = UInt32(bitPattern: constructorId)
    var low = 0
    var high = Int(table.pointee.constructorCount)
    while low < high {
        let middle = low + (high - low) / 2
        let value = constructors[middle].constructorId
        if value == key {
            return UnsafePointer(constructors + middle)
        } else if value < key {
            low = middle + 1
        } else {
            high = middle
        }
    }
    return nil
}
