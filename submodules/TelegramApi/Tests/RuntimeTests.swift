import Foundation
import ObjectiveC
import XCTest
@testable import Palinunob

private func describe(_ object: TLObject) -> [String] {
    var out: [String] = []
    withUnsafeMutablePointer(to: &out) { pointer in
        TLObjectDescribe(object, pointer) { context, field, scalar, value in
            let out = context!.assumingMemoryBound(to: [String].self)
            let name = String(cString: field.pointee.name)
            if let scalar = scalar {
                switch field.pointee.kind {
                case .int32: out.pointee.append("\(name)=\(scalar.load(as: Int32.self))")
                case .int64: out.pointee.append("\(name)=\(scalar.load(as: Int64.self))")
                default: out.pointee.append("\(name)=?")
                }
            } else if let value = value {
                if let text = value as? String {
                    out.pointee.append("\(name)=\(text)")
                } else if let array = value as? [TLObject] {
                    out.pointee.append("\(name)=count=\(array.count)")
                } else if let object = value as? TLObject {
                    out.pointee.append("\(name)=\(String(cString: object.tl_constructorInfo.pointee.name))")
                } else {
                    out.pointee.append("\(name)=?")
                }
            } else {
                out.pointee.append("\(name)=nil")
            }
        }
    }
    return out
}

// A hand-written constructor over plain TLObject storage (number@24 int32, optionalNumber@32 int64
// optional, text@40, child@48, children@56, presence mask@64; 72 bytes), and a fieldless one.
private func cName(_ name: StaticString) -> UnsafePointer<CChar> {
    return UnsafeRawPointer(name.utf8Start).assumingMemoryBound(to: CChar.self)
}

private func field(_ name: StaticString, _ kind: TLFieldKind, element: TLFieldKind = .int32, optional: Bool = false, boxed: Bool = false, flagsField: Int8 = -1, flagBit: UInt8 = 0, presenceBit: UInt8 = 0, offset: UInt32) -> TLFieldInfo {
    return TLFieldInfo(name: cName(name), kind: kind, elementKind: element, isOptional: optional, isBoxedVector: boxed, isBareObject: false, flagsFieldIndex: flagsField, flagBit: flagBit, presenceBit: presenceBit, typeIndex: 0, constructorIndex: 0, offset: offset)
}

private func makeInfo(_ name: StaticString, id: UInt32, caseIndex: UInt16, fields: [TLFieldInfo], instanceSize: UInt32, presentOffset: Int32) -> UnsafePointer<TLConstructorInfo> {
    let state = UnsafeMutablePointer<TLConstructorState>.allocate(capacity: 1)
    state.initialize(to: TLConstructorState(singleton: nil))
    var fieldStorage: UnsafePointer<TLFieldInfo>?
    if !fields.isEmpty {
        let storage = UnsafeMutablePointer<TLFieldInfo>.allocate(capacity: fields.count)
        storage.initialize(from: fields, count: fields.count)
        fieldStorage = UnsafePointer(storage)
    }
    let info = UnsafeMutablePointer<TLConstructorInfo>.allocate(capacity: 1)
    info.initialize(to: TLConstructorInfo(name: cName(name), constructorId: id, typeIndex: 0, caseIndex: caseIndex, fieldCount: UInt16(fields.count), instanceSize: instanceSize, presentOffset: presentOffset, fields: fieldStorage, state: state))
    return UnsafePointer(info)
}

private let fixtureInfo = makeInfo("fixture", id: 0x12345678, caseIndex: 0, fields: [
    field("number", .int32, offset: 24),
    field("optionalNumber", .int64, optional: true, flagsField: 0, flagBit: 0, presenceBit: 0, offset: 32),
    field("text", .string, offset: 40),
    field("child", .object, optional: true, flagsField: 0, flagBit: 1, offset: 48),
    field("children", .vector, element: .object, optional: true, boxed: true, flagsField: 0, flagBit: 2, offset: 56),
], instanceSize: 72, presentOffset: 64)

private let fixtureEmptyInfo: UnsafePointer<TLConstructorInfo> = {
    let info = makeInfo("fixtureEmpty", id: 0x87654321, caseIndex: 1, fields: [], instanceSize: 24, presentOffset: -1)
    TLObjectInstallSingleton(info)
    return info
}()

private func fixtureCreate(_ number: Int32, _ optionalNumber: Int64, _ text: String, _ child: TLObject?, _ children: [TLObject]?, _ present: UInt64) -> TLObject {
    let object = TLObjectAllocate(fixtureInfo)
    let base = UnsafeMutableRawPointer(Unmanaged.passUnretained(object).toOpaque())
    func retained(_ value: AnyObject?) -> UnsafeMutableRawPointer? {
        return value.map { Unmanaged.passRetained($0).toOpaque() }
    }
    base.storeBytes(of: number, toByteOffset: 24, as: Int32.self)
    base.storeBytes(of: optionalNumber, toByteOffset: 32, as: Int64.self)
    base.storeBytes(of: retained(text as NSString), toByteOffset: 40, as: UnsafeMutableRawPointer?.self)
    base.storeBytes(of: retained(child), toByteOffset: 48, as: UnsafeMutableRawPointer?.self)
    base.storeBytes(of: retained(children.map { $0 as NSArray }), toByteOffset: 56, as: UnsafeMutableRawPointer?.self)
    base.storeBytes(of: present, toByteOffset: 64, as: UInt64.self)
    return object
}

private func fixtureNumber(_ object: TLObject) -> Int32 {
    return withExtendedLifetime(object) {
        UnsafeRawPointer(Unmanaged.passUnretained(object).toOpaque()).load(fromByteOffset: 24, as: Int32.self)
    }
}

private func fixtureEmptySingleton() -> TLObject {
    return TLObjectSingleton(fixtureEmptyInfo)
}

private func leaf() -> TLObject {
    return fixtureCreate(1, 0, "leaf", nil, nil, 0)
}

private func root() -> TLObject {
    return fixtureCreate(2, 5, "root", leaf(), [leaf(), fixtureEmptySingleton()], 1)
}

private func assertBalanced(_ name: String, file: StaticString = #filePath, line: UInt = #line, _ body: () -> Void) {
    let before = TLObjectLiveCount()
    body()
    XCTAssertEqual(TLObjectLiveCount(), before, "\(name) leaked", file: file, line: line)
}

final class RuntimeTests: XCTestCase {
    func testCreateAndDestroyReleasesEverything() {
        assertBalanced("tree") {
            let before = TLObjectLiveCount()
            let object = root()
            XCTAssertEqual(TLObjectLiveCount() - before, 3)
            XCTAssertEqual(fixtureNumber(object), 2)
        }
    }

    func testSingletonIsImmortalAndShared() {
        assertBalanced("singleton") {
            let first = fixtureEmptySingleton()
            for _ in 0 ..< 1000 {
                XCTAssertTrue(fixtureEmptySingleton() === first)
            }
            XCTAssertEqual(String(cString: first.tl_constructorInfo.pointee.name), "fixtureEmpty")
            XCTAssertEqual(first.tl_caseIndex, 1)
        }
    }

    func testDescribeReportsPresenceAndValues() {
        XCTAssertEqual(describe(root()), ["number=2", "optionalNumber=5", "text=root", "child=fixture", "children=count=2"])
        XCTAssertEqual(describe(leaf()), ["number=1", "optionalNumber=nil", "text=leaf", "child=nil", "children=nil"])
    }

    func testWeakReferenceClearsOnDealloc() {
        assertBalanced("weak") {
            var strong: TLObject? = leaf()
            weak let weakRef = strong
            XCTAssertNotNil(weakRef)
            strong = nil
            XCTAssertNil(weakRef)
        }
    }

    func testAutoreleasePoolAndCollections() {
        assertBalanced("autorelease + collections") {
            autoreleasepool {
                let object = root()
                _ = Unmanaged.passRetained(object).autorelease()
                let array = NSMutableArray()
                array.add(object)
                let set = NSMutableSet()
                set.add(object)
                let dictionary = NSMutableDictionary()
                dictionary["key"] = object
                XCTAssertTrue(set.contains(object))
                XCTAssertFalse(array.description.isEmpty)
                XCTAssertTrue((object as AnyObject) is TLObject)
            }
        }
    }

    func testConcurrentRetainReleaseIsBalanced() {
        assertBalanced("concurrent") {
            let object = root()
            DispatchQueue.concurrentPerform(iterations: 8) { _ in
                for _ in 0 ..< 20_000 {
                    let copy = object
                    XCTAssertEqual(fixtureNumber(copy), 2)
                }
            }
        }
    }
}
