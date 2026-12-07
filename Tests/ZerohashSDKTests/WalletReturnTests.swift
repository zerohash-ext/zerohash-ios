import XCTest

@testable import ZerohashSDK

final class WalletReturnTests: XCTestCase {
    private let evmHash = "0x9b1f6a4f0a9d7c4b2e8d1f3a5c7e9b0d2f4a6c8e0b1d3f5a7c9e1b3d5f7a9c1e"
    private let solanaSignature =
        "5VERv8NMvzbJMEkV8xnrLkEaWRtSz9CosKDYjCJjBRnbJLgp8uirBgmQpjKhoR4tjF3ZpRzrFmBV6UjKdiSZkQUW"
    private let redirect = URL(string: "acmeapp://redirect")!

    private func returnUrl(_ query: String, base: String = "acmeapp://redirect") -> URL {
        URL(string: "\(base)?\(query)")!
    }

    func testReadsTheTransactionIdFromTheConfiguredReturnUrl() {
        let url = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)")
        XCTAssertEqual(WalletReturn.transactionId(from: url, appRedirectUrl: redirect), evmHash)
    }

    func testAcceptsASolanaSignature() {
        let url = returnUrl("zh_wallet_return=sent&zh_tx=\(solanaSignature)")
        XCTAssertEqual(WalletReturn.transactionId(from: url, appRedirectUrl: redirect), solanaSignature)
    }

    func testAcceptsTheRareShorterSolanaSignature() {
        for length in 86...88 {
            XCTAssertTrue(WalletReturn.isTransactionId(String(solanaSignature.prefix(length))), "\(length)")
        }
        XCTAssertFalse(WalletReturn.isTransactionId(String(solanaSignature.prefix(85))))
    }

    func testComparesThePort() {
        let appLink = URL(string: "https://acme.test/return")!
        let otherPort = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "https://acme.test:8443/return")
        XCTAssertNil(WalletReturn.transactionId(from: otherPort, appRedirectUrl: appLink))
        let samePort = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "https://acme.test:8443/return")
        XCTAssertEqual(
            WalletReturn.transactionId(from: samePort, appRedirectUrl: URL(string: "https://acme.test:8443/return")!),
            evmHash)
    }

    func testKeepsTheHostAppsOwnQueryAndIgnoresCase() {
        let url = returnUrl("screen=wallet&zh_wallet_return=sent&zh_tx=\(evmHash)", base: "AcmeApp://Redirect")
        XCTAssertEqual(WalletReturn.transactionId(from: url, appRedirectUrl: redirect), evmHash)
    }

    func testMatchesAnHttpsAppLinkByPath() {
        let appLink = URL(string: "https://acme.test/return")!
        let url = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "https://acme.test/return/")
        XCTAssertEqual(WalletReturn.transactionId(from: url, appRedirectUrl: appLink), evmHash)
        let other = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "https://acme.test/other")
        XCTAssertNil(WalletReturn.transactionId(from: other, appRedirectUrl: appLink))
    }

    func testIsNilWithoutAConfiguredReturnUrl() {
        let url = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)")
        XCTAssertNil(WalletReturn.transactionId(from: url, appRedirectUrl: nil))
    }

    func testIsNilForAnotherSchemeOrHost() {
        let scheme = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "otherapp://redirect")
        XCTAssertNil(WalletReturn.transactionId(from: scheme, appRedirectUrl: redirect))
        let host = returnUrl("zh_wallet_return=sent&zh_tx=\(evmHash)", base: "acmeapp://elsewhere")
        XCTAssertNil(WalletReturn.transactionId(from: host, appRedirectUrl: redirect))
    }

    func testIsNilWithoutTheSentMarker() {
        XCTAssertNil(WalletReturn.transactionId(from: returnUrl("zh_tx=\(evmHash)"), appRedirectUrl: redirect))
        XCTAssertNil(
            WalletReturn.transactionId(
                from: returnUrl("zh_wallet_return=cancelled&zh_tx=\(evmHash)"), appRedirectUrl: redirect))
        XCTAssertNil(WalletReturn.transactionId(from: redirect, appRedirectUrl: redirect))
    }

    func testRejectsAnythingThatIsNotATransactionId() {
        for value in ["", "sent", "0x1234", evmHash + "ff", "javascript:alert(1)", String(solanaSignature.prefix(40))] {
            XCTAssertFalse(WalletReturn.isTransactionId(value), value)
            XCTAssertNil(
                WalletReturn.transactionId(
                    from: returnUrl("zh_wallet_return=sent&zh_tx=\(value)"), appRedirectUrl: redirect), value)
        }
    }
}
