import Foundation

/// The deposit page opened in a wallet's in-app browser appends
/// `zh_wallet_return=sent&zh_tx=<id>` to the host's `appRedirectUrl` once the
/// wallet broadcast the transfer. The web SDK only uses the signal to pick its
/// waiting screen; the deposit itself is still confirmed by the backend.
enum WalletReturn {
    static let sentParam = "zh_wallet_return"
    static let sentValue = "sent"
    static let transactionParam = "zh_tx"

    private static let hexDigits = Set("0123456789abcdefABCDEF")
    private static let base58Digits = Set("123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz")

    /// The transaction id carried by `url`, when `url` is the configured return URL
    /// reopened by the deposit page after a broadcast. Anything else is `nil`.
    static func transactionId(from url: URL, appRedirectUrl: URL?) -> String? {
        guard let appRedirectUrl,
            let incoming = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let expected = URLComponents(url: appRedirectUrl, resolvingAgainstBaseURL: false),
            isReturn(incoming, to: expected),
            let items = incoming.queryItems,
            items.first(where: { $0.name == sentParam })?.value == sentValue,
            let txId = items.first(where: { $0.name == transactionParam })?.value,
            isTransactionId(txId)
        else { return nil }
        return txId
    }

    /// Same scheme, host, port and path as the configured return URL. The query and the
    /// fragment belong to the page, so they are not compared.
    static func isReturn(_ incoming: URLComponents, to expected: URLComponents) -> Bool {
        guard let scheme = incoming.scheme, let expectedScheme = expected.scheme else { return false }
        return scheme.lowercased() == expectedScheme.lowercased()
            && (incoming.host ?? "").lowercased() == (expected.host ?? "").lowercased()
            && incoming.port == expected.port
            && trimmed(incoming.path) == trimmed(expected.path)
    }

    /// An EVM transaction hash (`0x` + 64 hex digits) or a Solana signature (64 bytes in base58: 86 to 88 digits).
    static func isTransactionId(_ value: String) -> Bool {
        if value.hasPrefix("0x") {
            let digits = value.dropFirst(2)
            return digits.count == 64 && digits.allSatisfy(hexDigits.contains)
        }
        return (86...88).contains(value.count) && value.allSatisfy(base58Digits.contains)
    }

    private static func trimmed(_ path: String) -> String {
        path.hasSuffix("/") ? String(path.dropLast()) : path
    }
}
