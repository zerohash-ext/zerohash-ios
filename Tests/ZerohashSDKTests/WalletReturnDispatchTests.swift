import UIKit
import WebKit
import XCTest

@testable import ZerohashSDK

@MainActor
final class WalletReturnDispatchTests: XCTestCase {
    private let redirect = URL(string: "https://acme.test/redirect")!
    private let returnUrl = URL(
        string: "https://acme.test/redirect?zh_wallet_return=sent&zh_tx=0x9b1f6a4f0a9d7c4b2e8d1f3a5c7e9b0d2f4a6c8e0b1d3f5a7c9e1b3d5f7a9c1e"
    )!
    private var window: UIWindow?

    override func tearDown() {
        ZerohashSDK.activeWalletFlow = nil
        window = nil
        super.tearDown()
    }

    func testIgnoresTheUrlWhenNoWalletFlowIsOnScreen() {
        XCTAssertNil(ZerohashSDK.activeWalletFlow)
        XCTAssertFalse(ZerohashSDK.handleReturnUrl(returnUrl))
    }

    func testFundSessionRegistersOnPresentAndClearsOnCancel() {
        let session = ZerohashFundSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect)
        session.present(from: hostViewController())

        XCTAssertNotNil(ZerohashSDK.activeWalletFlow)
        XCTAssertTrue(session.isActive)

        session.cancel()
        XCTAssertNil(ZerohashSDK.activeWalletFlow)
        XCTAssertFalse(session.isActive)
        XCTAssertFalse(ZerohashSDK.handleReturnUrl(returnUrl))
    }

    func testCryptoDepositsSessionRegistersOnPresentAndClearsOnCancel() {
        let session = ZerohashCryptoDepositsSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect)
        session.present(from: hostViewController())

        XCTAssertNotNil(ZerohashSDK.activeWalletFlow)

        session.cancel()
        XCTAssertNil(ZerohashSDK.activeWalletFlow)
    }

    func testDropsTheReturnUntilThePageLoaded() {
        let session = ZerohashFundSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect)
        session.present(from: hostViewController())
        ZerohashSDK.activeWalletFlow?.loadViewIfNeeded()

        XCTAssertFalse(ZerohashSDK.handleReturnUrl(returnUrl))
        session.cancel()
    }

    func testSendsTheReturnOnlyWhileThePageIsAlive() {
        let handler = IntegrationsWebViewMessageHandler(jwt: "", theme: .light, appRedirectUrl: redirect, environment: .sandbox)
        let webView = WKWebView()

        XCTAssertFalse(handler.sendWalletReturn(txId: "0x00"))
        handler.webView(webView, didFinish: nil)
        XCTAssertTrue(handler.sendWalletReturn(txId: "0x00"))
        handler.webViewWebContentProcessDidTerminate(webView)
        XCTAssertFalse(handler.sendWalletReturn(txId: "0x00"))
        handler.webView(webView, didFinish: nil)
        XCTAssertTrue(handler.sendWalletReturn(txId: "0x00"))
    }

    func testReportsAFailedExternalOpenOnlyWhileThePageIsAlive() {
        let handler = IntegrationsWebViewMessageHandler(jwt: "", theme: .light, appRedirectUrl: redirect, environment: .sandbox)
        let webView = WKWebView()

        XCTAssertFalse(handler.sendExternalOpenFailed(scheme: "okxwallet"))
        handler.webView(webView, didFinish: nil)
        XCTAssertTrue(handler.sendExternalOpenFailed(scheme: "okxwallet"))
        handler.webViewWebContentProcessDidTerminate(webView)
        XCTAssertFalse(handler.sendExternalOpenFailed(scheme: "okxwallet"))
    }

    func testWithdrawalSessionsNeverRegister() {
        let host = hostViewController()
        ZerohashCryptoWithdrawalsSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect).present(from: host)
        XCTAssertNil(ZerohashSDK.activeWalletFlow)
        XCTAssertFalse(ZerohashSDK.handleReturnUrl(returnUrl))
    }

    func testTheLaterSessionWins() {
        let host = hostViewController()
        let first = ZerohashFundSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect)
        first.present(from: host)
        let firstFlow = ZerohashSDK.activeWalletFlow
        let second = ZerohashCryptoDepositsSession(jwt: "jwt", environment: .sandbox, appRedirectUrl: redirect)
        second.present(from: host)

        XCTAssertTrue(ZerohashSDK.activeWalletFlow !== firstFlow)
        first.cancel()
        XCTAssertNotNil(ZerohashSDK.activeWalletFlow)
        second.cancel()
        XCTAssertNil(ZerohashSDK.activeWalletFlow)
    }

    private func hostViewController() -> UIViewController {
        let host = UIViewController()
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = host
        window.makeKeyAndVisible()
        self.window = window
        return host
    }
}
