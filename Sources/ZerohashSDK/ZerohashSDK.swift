import UIKit

public class ZerohashSDK {

    // MARK: - Public API

    /// Configures a Fund session that can be presented later
    /// - Parameters:
    ///   - jwt: JWT token for authentication
    ///   - environment: Environment to use (defaults to production)
    ///   - theme: UI theme (defaults to system)
    ///   - appRedirectUrl: Link that brings the user back to your app from another
    ///     app, such as a wallet after a WalletConnect approval. It must be a universal
    ///     link (https); any other link is ignored. Without it, a wallet opens a page
    ///     that asks the user to return to the app.
    ///   - callbacks: Optional callbacks for fund events
    /// - Returns: A ZerohashFundSession ready to be presented
    @MainActor
    public static func configureFund(
        jwt: String,
        environment: Environment = .production,
        theme: Theme = .system,
        appRedirectUrl: URL? = nil,
        callbacks: FundCallbacks = FundCallbacks()
    ) -> ZerohashFundSession {
        return ZerohashFundSession(
            jwt: jwt,
            environment: environment,
            theme: theme,
            appRedirectUrl: appRedirectUrl,
            callbacks: callbacks
        )
    }

    /// Configures a crypto-deposits session that can be presented later
    ///
    /// Destination mode is decided by the JWT, not by this call: a
    /// `deposit_details.to_address` claim routes the deposit to that
    /// platform-owned address (external mode), and its absence routes to a
    /// Zero Hash internal wallet (internal mode).
    /// - Parameters:
    ///   - jwt: JWT token for authentication
    ///   - environment: Environment to use (defaults to production)
    ///   - theme: UI theme (defaults to system)
    ///   - appRedirectUrl: Link that brings the user back to your app from another
    ///     app, such as a wallet after a WalletConnect approval. It must be a universal
    ///     link (https); any other link is ignored. Without it, a wallet opens a page
    ///     that asks the user to return to the app.
    ///   - callbacks: Optional callbacks for deposit events
    /// - Returns: A ZerohashCryptoDepositsSession ready to be presented
    @MainActor
    public static func configureCryptoDeposits(
        jwt: String,
        environment: Environment = .production,
        theme: Theme = .system,
        appRedirectUrl: URL? = nil,
        callbacks: CryptoDepositsCallbacks = CryptoDepositsCallbacks()
    ) -> ZerohashCryptoDepositsSession {
        return ZerohashCryptoDepositsSession(
            jwt: jwt,
            environment: environment,
            theme: theme,
            appRedirectUrl: appRedirectUrl,
            callbacks: callbacks
        )
    }

    /// Configures a crypto-withdrawals session that can be presented later
    /// - Parameters:
    ///   - jwt: JWT token for authentication
    ///   - environment: Environment to use (defaults to production)
    ///   - theme: UI theme (defaults to system)
    ///   - appRedirectUrl: Link that brings the user back to your app from another
    ///     app, such as a wallet after a WalletConnect approval. It must be a universal
    ///     link (https); any other link is ignored. Without it, a wallet opens a page
    ///     that asks the user to return to the app.
    ///   - callbacks: Optional callbacks for withdrawal events
    /// - Returns: A ZerohashCryptoWithdrawalsSession ready to be presented
    @MainActor
    public static func configureCryptoWithdrawals(
        jwt: String,
        environment: Environment = .production,
        theme: Theme = .system,
        appRedirectUrl: URL? = nil,
        callbacks: CryptoWithdrawalsCallbacks = CryptoWithdrawalsCallbacks()
    ) -> ZerohashCryptoWithdrawalsSession {
        return ZerohashCryptoWithdrawalsSession(
            jwt: jwt,
            environment: environment,
            theme: theme,
            appRedirectUrl: appRedirectUrl,
            callbacks: callbacks
        )
    }

    /// Configures a fund-withdrawals session that can be presented later
    /// - Parameters:
    ///   - jwt: JWT token for authentication
    ///   - environment: Environment to use (defaults to production)
    ///   - theme: UI theme (defaults to system)
    ///   - appRedirectUrl: Link that brings the user back to your app from another
    ///     app, such as a wallet after a WalletConnect approval. It must be a universal
    ///     link (https); any other link is ignored. Without it, a wallet opens a page
    ///     that asks the user to return to the app.
    ///   - callbacks: Optional callbacks for withdrawal events
    /// - Returns: A ZerohashFundWithdrawalsSession ready to be presented
    @MainActor
    public static func configureFundWithdrawals(
        jwt: String,
        environment: Environment = .production,
        theme: Theme = .system,
        appRedirectUrl: URL? = nil,
        callbacks: FundWithdrawalsCallbacks = FundWithdrawalsCallbacks()
    ) -> ZerohashFundWithdrawalsSession {
        return ZerohashFundWithdrawalsSession(
            jwt: jwt,
            environment: environment,
            theme: theme,
            appRedirectUrl: appRedirectUrl,
            callbacks: callbacks
        )
    }
}

// MARK: - App redirect URL

extension ZerohashSDK {
    // Static because the URL reaches the app, not a session; only the wallet flows register.
    @MainActor static weak var activeWalletFlow: IntegrationsWebViewController?

    /// Hands the SDK the `appRedirectUrl` your app was just opened with.
    ///
    /// When a wallet deposit runs in the wallet's in-app browser, the zerohash page
    /// opens your `appRedirectUrl` once the wallet broadcast the transfer, with the
    /// result in its query. Forwarding the URL lets the SDK tell that return from the
    /// user merely switching back, so it can show the processing screen right away.
    /// Without it the flow still completes once the deposit is detected.
    ///
    /// Call it with every URL your app receives: `onOpenURL`,
    /// `application(_:open:options:)`, `scene(_:openURLContexts:)` and, for universal
    /// links, the `webpageURL` of the `NSUserActivity` from `continue userActivity`.
    /// - Returns: `true` when the URL was a zerohash return and the flow on screen
    ///   received it; `false` for any other URL, which the SDK leaves untouched.
    @MainActor
    @discardableResult
    public static func handleReturnUrl(_ url: URL) -> Bool {
        activeWalletFlow?.handleReturnUrl(url) ?? false
    }
}

// MARK: - SDK Version

extension ZerohashSDK {
    public static let version: String = "1.6.0"
}
