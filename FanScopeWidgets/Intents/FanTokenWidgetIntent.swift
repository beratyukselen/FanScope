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

    static var defaultFirst: FanTokenEntity { entity(for: "FB") }
    static var defaultSecond: FanTokenEntity { entity(for: "GAL") }
    static var defaultThird: FanTokenEntity { entity(for: "BJK") }
    static var defaultFourth: FanTokenEntity { entity(for: "TRA") }
    static var defaultFifth: FanTokenEntity { entity(for: "GOZ") }
    static var defaultSixth: FanTokenEntity { entity(for: "CHZ") }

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
    static let description = IntentDescription(
        "Choose which Paribu fan token to display live on your Home or Lock Screen."
    )

    @Parameter(title: "Fan Token", default: FanTokenEntity.defaultFirst)
    var token: FanTokenEntity
}

struct MediumBoardWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure 3-Token Strip"
    static let description = IntentDescription(
        "Choose 3 Paribu fan tokens for the medium Home Screen widget."
    )

    @Parameter(title: "Token 1", default: FanTokenEntity.defaultFirst)
    var firstToken: FanTokenEntity

    @Parameter(title: "Token 2", default: FanTokenEntity.defaultSecond)
    var secondToken: FanTokenEntity

    @Parameter(title: "Token 3", default: FanTokenEntity.defaultThird)
    var thirdToken: FanTokenEntity
}

struct LargeBoardWidgetIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Configure 6-Token Board"
    static let description = IntentDescription(
        "Choose all 6 Paribu fan tokens for the large Home Screen board."
    )

    @Parameter(title: "Token 1", default: FanTokenEntity.defaultFirst)
    var firstToken: FanTokenEntity

    @Parameter(title: "Token 2", default: FanTokenEntity.defaultSecond)
    var secondToken: FanTokenEntity

    @Parameter(title: "Token 3", default: FanTokenEntity.defaultThird)
    var thirdToken: FanTokenEntity

    @Parameter(title: "Token 4", default: FanTokenEntity.defaultFourth)
    var fourthToken: FanTokenEntity

    @Parameter(title: "Token 5", default: FanTokenEntity.defaultFifth)
    var fifthToken: FanTokenEntity

    @Parameter(title: "Token 6", default: FanTokenEntity.defaultSixth)
    var sixthToken: FanTokenEntity
}
