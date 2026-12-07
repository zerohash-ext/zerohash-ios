import Foundation

/// Checks on the partner app link that brings the user back from another app,
/// such as a wallet after a WalletConnect approval.
internal enum AppRedirect {

    /// An https universal link is the one kind of link every wallet browser reopens the host app with.
    static func isUniversalLink(_ url: URL) -> Bool {
        url.scheme?.lowercased() == "https"
    }

    /// The link when it is a universal link. Any other link is dropped, and a wallet then opens the
    /// zerohash return page: some wallet in-app browsers cannot reopen the host app with a custom scheme.
    static func universalLink(_ url: URL?) -> URL? {
        guard let url else { return nil }
        guard isUniversalLink(url) else {
            Log.error(
                "appRedirectUrl must be a universal link (https), so \(url.absoluteString) is ignored. "
                    + "Register the domain under Associated Domains and pass its https link."
            )
            return nil
        }
        return url
    }
}
