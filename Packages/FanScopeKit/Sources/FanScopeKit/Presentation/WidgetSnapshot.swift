import Foundation

public enum DeepLinkRoute: Equatable, Hashable, Sendable {
    case token(symbol: String)
}

public enum DeepLinkParser {
    public static let scheme = "fanscope"

    public static func tokenURL(symbol: String) -> URL? {
        var components = URLComponents()
        components.scheme = scheme
        components.host = "token"
        components.path = "/\(symbol.uppercased())"
        return components.url
    }

    public static func parse(_ url: URL) -> DeepLinkRoute? {
        guard url.scheme?.lowercased() == scheme else { return nil }
        guard url.host?.lowercased() == "token" else { return nil }
        let symbol = url.path
            .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            .uppercased()
        guard !symbol.isEmpty else { return nil }
        return .token(symbol: symbol)
    }
}

public struct WidgetTokenSnapshot: Identifiable, Hashable, Sendable {
    public var id: String { symbol.lowercased() }
    public let symbol: String
    public let name: String
    public let badgeColors: ClubColorPalette
    public let lastPriceTRY: Decimal
    public let changePercent24h: Double
    public let high24hTRY: Decimal
    public let low24hTRY: Decimal
    public let deepLinkURL: URL?

    public init(
        symbol: String,
        name: String,
        badgeColors: ClubColorPalette,
        lastPriceTRY: Decimal,
        changePercent24h: Double,
        high24hTRY: Decimal,
        low24hTRY: Decimal,
        deepLinkURL: URL? = nil
    ) {
        self.symbol = symbol
        self.name = name
        self.badgeColors = badgeColors
        self.lastPriceTRY = lastPriceTRY
        self.changePercent24h = changePercent24h
        self.high24hTRY = high24hTRY
        self.low24hTRY = low24hTRY
        self.deepLinkURL = deepLinkURL ?? DeepLinkParser.tokenURL(symbol: symbol)
    }

    public init(token: FanToken) {
        self.init(
            symbol: token.definition.symbol,
            name: token.definition.name,
            badgeColors: token.definition.badgeColors,
            lastPriceTRY: token.ticker.lastPriceTRY,
            changePercent24h: token.ticker.changePercent24h,
            high24hTRY: token.ticker.high24hTRY,
            low24hTRY: token.ticker.low24hTRY
        )
    }
}

public struct WidgetSnapshotBuilder: Sendable {
    public static let defaultSymbols = ["FB", "GAL", "BJK", "TRA", "GOZ", "CHZ"]

    public init() {}

    public func build(
        from tokens: [FanToken],
        preferredSymbols: [String],
        limit: Int
    ) -> [WidgetTokenSnapshot] {
        guard limit > 0 else { return [] }

        let tokensBySymbol = Dictionary(
            tokens.map { ($0.definition.symbol.uppercased(), $0) },
            uniquingKeysWith: { first, _ in first }
        )

        var seen: Set<String> = []
        var ordered: [WidgetTokenSnapshot] = []

        let candidates = preferredSymbols + Self.defaultSymbols + tokens.map(\.definition.symbol)
        for raw in candidates {
            let symbol = raw.uppercased()
            guard !seen.contains(symbol), let token = tokensBySymbol[symbol] else {
                continue
            }
            seen.insert(symbol)
            ordered.append(WidgetTokenSnapshot(token: token))
            if ordered.count == limit {
                break
            }
        }

        return ordered
    }

    public static func placeholderSnapshots(limit: Int = 6) -> [WidgetTokenSnapshot] {
        let samples: [(String, Decimal, Double, Decimal, Decimal)] = [
            ("FB", Decimal(string: "9.49") ?? 9, 0.42, Decimal(string: "9.70") ?? 10, Decimal(string: "9.30") ?? 9),
            ("GAL", Decimal(string: "40.67") ?? 40, 2.21, Decimal(string: "41.29") ?? 41, Decimal(string: "39.80") ?? 39),
            ("BJK", Decimal(string: "9.64") ?? 9, 4.66, Decimal(string: "9.85") ?? 10, Decimal(string: "9.10") ?? 9),
            ("TRA", Decimal(string: "13.88") ?? 13, 5.47, Decimal(string: "14.10") ?? 14, Decimal(string: "13.00") ?? 13),
            ("GOZ", Decimal(string: "3.21") ?? 3, 5.94, Decimal(string: "3.30") ?? 3, Decimal(string: "2.95") ?? 3),
            ("CHZ", Decimal(string: "0.4577") ?? 1, 0.06, Decimal(string: "0.47") ?? 1, Decimal(string: "0.44") ?? 0),
        ]

        return Array(samples.prefix(limit)).compactMap { symbol, price, pct, high, low in
            guard let def = TokenCatalog.token(forSymbol: symbol) else { return nil }
            return WidgetTokenSnapshot(
                symbol: def.symbol,
                name: def.name,
                badgeColors: def.badgeColors,
                lastPriceTRY: price,
                changePercent24h: pct,
                high24hTRY: high,
                low24hTRY: low
            )
        }
    }
}
