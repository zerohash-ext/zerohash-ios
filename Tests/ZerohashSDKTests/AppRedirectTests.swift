import XCTest

@testable import ZerohashSDK

final class AppRedirectTests: XCTestCase {
    func testAnHttpsLinkIsAUniversalLink() {
        XCTAssertTrue(AppRedirect.isUniversalLink(URL(string: "https://partner.example/wallet-return")!))
        XCTAssertTrue(AppRedirect.isUniversalLink(URL(string: "HTTPS://partner.example/wallet-return")!))
    }

    func testACustomSchemeIsNotAUniversalLink() {
        XCTAssertFalse(AppRedirect.isUniversalLink(URL(string: "partnerapp://wallet-return")!))
        XCTAssertFalse(AppRedirect.isUniversalLink(URL(string: "http://partner.example/wallet-return")!))
    }

    func testKeepsAUniversalLink() {
        let link = URL(string: "https://partner.example/wallet-return")!
        XCTAssertEqual(AppRedirect.universalLink(link), link)
    }

    func testDropsEveryOtherLink() {
        XCTAssertNil(AppRedirect.universalLink(nil))
        XCTAssertNil(AppRedirect.universalLink(URL(string: "partnerapp://wallet-return")))
        XCTAssertNil(AppRedirect.universalLink(URL(string: "http://partner.example/wallet-return")))
        XCTAssertNil(AppRedirect.universalLink(URL(string: "wallet-return")))
    }
}
