import UIKit

@MainActor
public class ZerohashCryptoDepositsSession {

    // MARK: - Properties

    private let jwt: String
    private let environment: Environment
    private let theme: Theme
    private let appRedirectUrl: URL?
    private let callbacks: CryptoDepositsCallbacks
    private var webViewController: IntegrationsWebViewController?
    private var isPresented: Bool = false

    /// Hash route served by the mobile web app (`createHashRouter`, base `/mobile`).
    /// The route embeds the crypto-deposits web component + iframe.
    private static let appIdentifier = "crypto-deposits"

    // MARK: - Initialization

    public init(
        jwt: String,
        environment: Environment = .production,
        theme: Theme = .system,
        appRedirectUrl: URL? = nil,
        callbacks: CryptoDepositsCallbacks = CryptoDepositsCallbacks()
    ) {
        self.jwt = jwt
        self.environment = environment
        self.theme = theme
        self.appRedirectUrl = appRedirectUrl
        self.callbacks = callbacks
    }

    // MARK: - Public API

    /// Presents the crypto-deposits UI from the specified view controller
    public func present(from viewController: UIViewController) {
        guard !isPresented else { return }
        guard !jwt.isEmpty else { return }

        let callbacks = self.callbacks
        let webVC = IntegrationsWebViewController(
            appIdentifier: Self.appIdentifier,
            jwt: jwt,
            environment: environment,
            theme: theme,
            appRedirectUrl: appRedirectUrl,
            callbacks: IntegrationsWebViewCallbacks(
                onClose: { [weak self] in
                    self?.finish()
                    callbacks.onClose?()
                },
                onCompleted: { data, jsonString in
                    callbacks.onCompleted?(CryptoDepositsEvent(from: data, jsonString: jsonString))
                },
                onFailed: { data, jsonString in
                    callbacks.onFailed?(CryptoDepositsEvent(from: data, jsonString: jsonString))
                },
                // A status rather than an outcome, so it gets its own event type
                // and never touches onCompleted. Same payload the Fund flow
                // receives — both come from the shared integrations hook.
                onDepositStatus: { data, jsonString in
                    callbacks.onDeposit?(IntegrationsDepositEvent(from: data, jsonString: jsonString))
                },
                onError: callbacks.onError,
                onLoaded: callbacks.onLoaded,
                onEvent: callbacks.onEvent
            )
        )
        self.webViewController = webVC

        let nav = UINavigationController(rootViewController: webVC)
        nav.modalPresentationStyle = .fullScreen
        nav.modalPresentationCapturesStatusBarAppearance = true

        if theme.shouldUseDarkMode(in: nav.traitCollection) {
            nav.view.backgroundColor = Theme.darkBackgroundColor
        } else {
            nav.view.backgroundColor = .systemBackground
        }

        if let navigationBar = nav.navigationBar as UINavigationBar? {
            theme.configureNavigationBar(navigationBar, traitCollection: nav.traitCollection)
        }

        isPresented = true
        ZerohashSDK.activeWalletFlow = webVC
        viewController.present(nav, animated: true)
    }

    /// Gives the running flow a new JWT. Returns `false` if the flow is not showing or the JWT is empty.
    @discardableResult
    public func updateJwt(_ jwt: String) -> Bool {
        guard isPresented, !jwt.isEmpty, let webViewController, !webViewController.didFireClose else { return false }
        webViewController.updateJwt(jwt)
        return true
    }

    /// Cancels the current session
    public func cancel() {
        webViewController?.dismiss(animated: true)
        finish()
    }

    private func finish() {
        if ZerohashSDK.activeWalletFlow === webViewController {
            ZerohashSDK.activeWalletFlow = nil
        }
        webViewController = nil
        isPresented = false
    }

    /// Whether this session is currently active
    public var isActive: Bool {
        return isPresented
    }
}
