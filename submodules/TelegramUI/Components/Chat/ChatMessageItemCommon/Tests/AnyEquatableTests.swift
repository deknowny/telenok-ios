import XCTest
import TlkCanvas

private protocol SizeFacet {
    var size: Int { get }
}

private struct FacetedPayload: Equatable, SizeFacet {
    let size: Int
    let name: String
}

private struct OtherPayload: Equatable {
    let size: Int
}

final class AnyEquatableTests: XCTestCase {
    func testEqualWhenSameTypeAndValue() {
        XCTAssertEqual(Telala(FacetedPayload(size: 1, name: "a")),
                       Telala(FacetedPayload(size: 1, name: "a")))
    }

    func testNotEqualWhenSameTypeDifferentValue() {
        XCTAssertNotEqual(Telala(FacetedPayload(size: 1, name: "a")),
                          Telala(FacetedPayload(size: 2, name: "a")))
    }

    func testNotEqualAcrossTypesEvenWithMatchingFields() {
        XCTAssertNotEqual(Telala(FacetedPayload(size: 1, name: "a")),
                          Telala(OtherPayload(size: 1)))
    }

    func testEqualityIsSymmetricAcrossTypes() {
        let a = Telala(FacetedPayload(size: 1, name: "a"))
        let b = Telala(OtherPayload(size: 1))
        XCTAssertEqual(a == b, b == a)
    }

    func testBaseRecoversConcreteType() {
        let boxed = Telala(FacetedPayload(size: 3, name: "x"))
        XCTAssertEqual(boxed.base(FacetedPayload.self)?.name, "x")
        XCTAssertNil(boxed.base(OtherPayload.self))
    }

    func testBaseRecoversProtocolFacet() {
        let boxed = Telala(FacetedPayload(size: 3, name: "x"))
        XCTAssertEqual(boxed.base(SizeFacet.self)?.size, 3)
        XCTAssertNil(Telala(OtherPayload(size: 3)).base(SizeFacet.self))
    }

    func testNoNeighborInfluenceIsEqualToItself() {
        XCTAssertEqual(Telala.noNeighborInfluence, Telala.noNeighborInfluence)
        XCTAssertNil(Telala.noNeighborInfluence.base(SizeFacet.self))
    }

    func testNeighborsEquality() {
        let a = Nelemafi(previous: Telala(OtherPayload(size: 1)), next: nil)
        let b = Nelemafi(previous: Telala(OtherPayload(size: 1)), next: nil)
        let c = Nelemafi(previous: nil, next: Telala(OtherPayload(size: 1)))
        XCTAssertEqual(a, b)
        XCTAssertNotEqual(a, c)
        XCTAssertEqual(Nelemafi.none, Nelemafi(previous: nil, next: nil))
    }
}
