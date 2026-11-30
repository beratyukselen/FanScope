import AppIntents
import FanScopeKit
import Foundation

struct FanTokenEntity: AppEntity, Hashable, Sendable {
    let id: String
    let symbol: String
    let name: String

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Fan Token"
    static let defaultQuery = FanTokenEntityQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(symbol)",
            subtitle: "\(name)"
        )
    }

    init(definition: TokenDefinition) {
        self.id = definition.symbol.uppercased()
        self.symbol = definition.symbol.uppercased()
        self.name = definition.name
    }

    static var defaultFirst: FanTokenEntity {
        entity(for: "FB")
    }

    static var defaultSecond: FanTokenEntity {
        entity(for: "GAL")
    }

    static var defaultThird: FanTokenEntity {
        entity(for: "BJK")
    }

    private static func entity(for symbol: String) -> FanTokenEntity {
        if let def = TokenCatalog.token(forSymbol: symbol) {
            return FanTokenEntity(definition: def)
        }
        return FanTokenEntity(definition: TokenCatalog.all[0])
    }
}

struct FanTokenEntityQuery: EntityStringQuery, Sendable {
    func entities(for identifiers: [String]) async throws -> [FanTokenEntity] {
        let lookup = Set(identifiers.map { $0.uppercased() })
        return TokenCatalog.all
            .filter { lookup.contains($0.symbol.uppercased()) }
            .map(FanTokenEntity.init(definition:))
    }

    func entities(matching string: String) async throws -> [FanTokenEntity] {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return try await suggestedEntities()
        }
        return TokenCatalog.all
            .filter {
                $0.symbol.localizedCaseInsensitiveContains(trimmed)
                    || $0.name.localizedCaseInsensitiveContains(trimmed)
            }
            .map(FanTokenEntity.init(definition:))
    }

    func suggestedEntities() async throws -> [FanTokenEntity] {
        TokenCatalog.all.map(FanTokenEntity.init(definition:))
    }

    func defaultResult() async -> FanTokenEntity? {
        .defaultFirst
    }
}

struct SingleTokenWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Select Fan Token"
    static let description = IntentDescription("Choose which Paribu fan token to display live on your Home or Lock Screen.")

    @Parameter(title: "Fan Token", default: FanTokenEntity.defaultFirst)
    var token: FanTokenEntity
}

struct MultiTokenWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure Fan Token Board"
    static let description = IntentDescription("Choose up to three primary fan tokens for the live ticker board.")

    @Parameter(title: "Token 1", default: FanTokenEntity.defaultFirst)
    var firstToken: FanTokenEntity

    @Parameter(title: "Token 2", default: FanTokenEntity.defaultSecond)
    var secondToken: FanTokenEntity

    @Parameter(title: "Token 3", default: FanTokenEntity.defaultThird)
    var thirdToken: FanTokenEntity
}
