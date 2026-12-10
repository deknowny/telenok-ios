import Foundation
import Security
import XCTest
import Godaduta

/// Fixtures (EC P-256, made 2026-12-02 with openssl, private keys not kept): a test root, a leaf for
/// api.telenok.me it signed (serverAuth, SAN) and a self-signed leaf with the same name. The test root
/// stands in for a system root through the trust's anchors; the verify date is fixed, so the
/// fixtures do not expire.
private enum Fixture {
    static let root = "MIIBfDCCASKgAwIBAgIUb4d+b6S0SHm2WDCEQ7bbWAS81UAwCgYIKoZIzj0EAwIwHDEaMBgGA1UEAwwRVGVsZW5vayBUZXN0IFJvb3QwHhcNMjYxMjAyMDIxOTU2WhcNMzYxMTI5MDIxOTU2WjAcMRowGAYDVQQDDBFUZWxlbm9rIFRlc3QgUm9vdDBZMBMGByqGSM49AgEGCCqGSM49AwEHA0IABKRGm/cmQx4HCMoE6uLyZz/7i/QeWaEbGLQoB6fKnEgtMxNnwxmxJ1uWNNhIxNOAFAwCvPxzeV85U2awt0kX8sKjQjBAMA8GA1UdEwEB/wQFMAMBAf8wDgYDVR0PAQH/BAQDAgEGMB0GA1UdDgQWBBR+bKv6IRp8WJEvDq0CMi2bznw25zAKBggqhkjOPQQDAgNIADBFAiEA+cEVXzb6z/sjQSOaMeY9Yhhw7CvhJuGUyxU7myrYRGUCIBAiIUvuALytB1/EkT32yg+MUaWGtP1GJmbSXXtAEfA6"
    static let leaf = "MIIBpzCCAU6gAwIBAgIUMi2oeUhLP7INxoIX8WElYI2Lo7kwCgYIKoZIzj0EAwIwHDEaMBgGA1UEAwwRVGVsZW5vayBUZXN0IFJvb3QwHhcNMjYxMjAyMDIxOTU2WhcNMjcxMjI3MDIxOTU2WjAZMRcwFQYDVQQDDA5hcGkudGVsZW5vay5tZTBZMBMGByqGSM49AgEGCCqGSM49AwEHA0IABEEFlC9DCIOkNscjQSOxjbIUFea+af0AW7tv51HQWCXOE0++bgY463ZXp2+O6lgMOqSfrWLdBO4ASJwsBejHP5CjcTBvMAwGA1UdEwEB/wQCMAAwDgYDVR0PAQH/BAQDAgeAMBMGA1UdJQQMMAoGCCsGAQUFBwMBMBkGA1UdEQQSMBCCDmFwaS50ZWxlbm9rLm1lMB8GA1UdIwQYMBaAFH5sq/ohGnxYkS8OrQIyLZvOfDbnMAoGCCqGSM49BAMCA0cAMEQCIHjpc1Fu+gZkxrzTBbv4CMquy1xnVcTefpIQ15x8hlSGAiBl5XtEjGo53KXhYfwT3vcQ25KkWR6a3zOJawu037v9dg=="
    static let selfSigned = "MIIBhTCCASqgAwIBAgIUX8ySIZYEqMwnIceJNmS8SJlYlzswCgYIKoZIzj0EAwIwGTEXMBUGA1UEAwwOYXBpLnRlbGVub2subWUwHhcNMjYxMjAyMDIxOTU2WhcNMjcxMjI3MDIxOTU2WjAZMRcwFQYDVQQDDA5hcGkudGVsZW5vay5tZTBZMBMGByqGSM49AgEGCCqGSM49AwEHA0IABHSEMYLeFFDFHm3zEEb2xmUeU69wInMS3wbRwSBaBYMvg7+BpsnHpDr35jt+prIKC2ZfX2JbAySaKkgs1t2EMKOjUDBOMAwGA1UdEwEB/wQCMAAwDgYDVR0PAQH/BAQDAgeAMBMGA1UdJQQMMAoGCCsGAQUFBwMBMBkGA1UdEQQSMBCCDmFwaS50ZWxlbm9rLm1lMAoGCCqGSM49BAMCA0kAMEYCIQC5lkCJQtgzRG0QN3+K5CW1Vuvty3xyfxqD6DqV+IsKCgIhALWeUjr8sckPCC+6fdXGQbx3/8Lkm58JZLR8Ss6RJXuc"

    /// 2026-12-10, inside every fixture's validity.
    static let verifyDate = Date(timeIntervalSince1970: 1796860800)
    /// 2028-01-10, after the leaves expired.
    static let lateDate = Date(timeIntervalSince1970: 1831075200)

    static func certificate(_ base64: String) -> SecCertificate {
        let data = Data(base64Encoded: base64)!
        return SecCertificateCreateWithData(nil, data as CFData)!
    }

    /// A trust as the TLS handshake hands it: the server's chain under a basic X.509 policy, the
    /// verdict's anchors set only where `anchored` (a root the system would trust).
    static func trust(_ chain: [SecCertificate], anchored: Bool, date: Date = verifyDate) -> SecTrust {
        var trust: SecTrust?
        XCTAssertEqual(SecTrustCreateWithCertificates(chain as CFArray, SecPolicyCreateBasicX509(), &trust), errSecSuccess)
        let result = trust!
        if anchored {
            XCTAssertEqual(SecTrustSetAnchorCertificates(result, [certificate(root)] as CFArray), errSecSuccess)
        } else {
            // No system root signs the fixtures either; an empty anchor list keeps the test from
            // depending on the host's keychain.
            XCTAssertEqual(SecTrustSetAnchorCertificates(result, [SecCertificate]() as CFArray), errSecSuccess)
        }
        XCTAssertEqual(SecTrustSetAnchorCertificatesOnly(result, true), errSecSuccess)
        XCTAssertEqual(SecTrustSetNetworkFetchAllowed(result, false), errSecSuccess)
        XCTAssertEqual(SecTrustSetVerifyDate(result, date as CFDate), errSecSuccess)
        return result
    }
}

@available(macOS 10.14, iOS 12.0, *)
final class StreamTrustTests: XCTestCase {
    func testValidChainForTheNameOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.leaf), Fixture.certificate(Fixture.root)], anchored: true)
        XCTAssertTrue(rustStreamTrustAccepts(trust, serverName: "api.telenok.me"))
    }

    func testSelfSignedCertificateNeverOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.selfSigned)], anchored: false)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: "api.telenok.me"))
    }

    func testSelfSignedCertificateNeverOpensEvenNextToARoot() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.selfSigned)], anchored: true)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: "api.telenok.me"))
    }

    func testValidChainForAnotherNameNeverOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.leaf), Fixture.certificate(Fixture.root)], anchored: true)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: "edge.telenok.me"))
    }

    func testUnknownRootNeverOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.leaf), Fixture.certificate(Fixture.root)], anchored: false)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: "api.telenok.me"))
    }

    func testExpiredChainNeverOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.leaf), Fixture.certificate(Fixture.root)], anchored: true, date: Fixture.lateDate)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: "api.telenok.me"))
    }

    func testEmptyNameNeverOpens() {
        let trust = Fixture.trust([Fixture.certificate(Fixture.leaf), Fixture.certificate(Fixture.root)], anchored: true)
        XCTAssertFalse(rustStreamTrustAccepts(trust, serverName: ""))
    }
}
