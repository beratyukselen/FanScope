import Foundation

/// Lightweight Paribu-only ticker fetcher tailored for WidgetKit extensions with tight memory and timeout budgets.
public final class ParibuQuickTickerService: Sendable {
    private let httpClient: any HTTPClientProtocol
    private let catalog: [TokenDefinition]

    public init(
        httpClient: any HTTPClientProtocol = URLSessionHTTPClient(),
        catalog: [TokenDefinition] = TokenCatalog.all
    ) {
        self.httpClient = httpClient
        self.catalog = catalog
    }

    public func fetchLiveFanTokens() async throws -> [FanToken] {
        let dtos: [ParibuTickerDTO] = try await httpClient.send(FanScopeEndpoints.Paribu.marketTicker())
        let tickersByMarket = Dictionary(
            dtos.compactMap { dto -> (String, MarketTicker)? in
                guard let ticker = dto.toDomain() else { return nil }
                return (dto.market.lowercased(), ticker)
            },
            uniquingKeysWith: { first, _ in first }
        )

        return catalog.compactMap { definition -> FanToken? in
            guard let ticker = tickersByMarket[definition.paribuMarket.lowercased()] else {
                return nil
            }
            return FanToken(definition: definition, ticker: ticker)
        }
    }
}
