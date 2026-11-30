import Foundation
import Testing
@testable import FanScopeKit

@Suite("WidgetSnapshot & DeepLinkParser")
struct WidgetSnapshotBuilderTests {
    @Test("Builds and parses fanscope://token deep link URLs")
    func deepLinkRoundTrip() throws {
        let url = try #require(DeepLinkParser.tokenURL(symbol: "gal"))
        #expect(url.absoluteString == "fanscope://token/GAL")
        #expect(DeepLinkParser.parse(url) == .token(symbol: "GAL"))

        let invalidScheme = try #require(URL(string: "https://token/GAL"))
        #expect(DeepLinkParser.parse(invalidScheme) == nil)

        let emptySymbol = try #require(URL(string: "fanscope://token/"))
        #expect(DeepLinkParser.parse(emptySymbol) == nil)
    }

    @Test("Orders preferred symbols, deduplicates, and fills remaining slots from defaults")
    func buildsOrderedUniqueSnapshots() throws {
        let symbols = ["FB", "GAL", "BJK", "TRA", "SPAIN"]
        let tokens: [FanToken] = try symbols.map { sym in
            let def = try #require(TokenCatalog.token(forSymbol: sym))
            return FanToken(
                definition: def,
                ticker: MarketTicker(
                    lastPriceTRY: Decimal(10),
                    change24hTRY: Decimal(0),
                    changePercent24h: 1.5,
                    high24hTRY: Decimal(11),
                    low24hTRY: Decimal(9),
                    volumeToken24h: 1000,
                    volumeTRY24h: Decimal(10_000)
                )
            )
        }

        let builder = WidgetSnapshotBuilder()
        let result = builder.build(
            from: tokens,
            preferredSymbols: ["spain", "GAL", "SPAIN", "UNKNOWN"],
            limit: 3
        )

        #expect(result.map(\.symbol) == ["SPAIN", "GAL", "FB"])
        #expect(result[0].deepLinkURL?.absoluteString == "fanscope://token/SPAIN")
    }

    @Test("ParibuQuickTickerService fetches only Paribu tickers without calling CoinGecko")
    func quickTickerServiceFetchesParibuOnly() async throws {
        let paribuJSON = Data(#"""
        [
          {
            "market": "spain_tl",
            "last": "3.30",
            "change": "0.10",
            "percentage": "3.12",
            "high": "3.40",
            "low": "3.15",
            "volume": "500000",
            "pair_volume": "1650000"
          }
        ]
        """#.utf8)

        let stub = StubHTTPClient { endpoint in
            #expect(endpoint.host == "api.paribu.com")
            return paribuJSON
        }

        let service = ParibuQuickTickerService(httpClient: stub)
        let tokens = try await service.fetchLiveFanTokens()

        #expect(tokens.count == 1)
        #expect(tokens[0].definition.symbol == "SPAIN")
        #expect(tokens[0].ticker.lastPriceTRY == Decimal(string: "3.30"))
    }
}
