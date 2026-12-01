import FanScopeKit
import Foundation
import OSLog
import WidgetKit

struct FanScopeWidgetEntry: TimelineEntry {
    let date: Date
    let tokens: [WidgetTokenSnapshot]
    let isPlaceholder: Bool

    static let placeholder = FanScopeWidgetEntry(
        date: Date(),
        tokens: WidgetSnapshotBuilder.placeholderSnapshots(limit: 6),
        isPlaceholder: true
    )
}

private enum WidgetTimelineLoader {
    static func fetchEntry(preferredSymbols: [String], limit: Int) async -> FanScopeWidgetEntry {
        let tickerService = ParibuQuickTickerService()
        let builder = WidgetSnapshotBuilder()
        do {
            let liveTokens = try await tickerService.fetchLiveFanTokens()
            let snapshots = builder.build(from: liveTokens, preferredSymbols: preferredSymbols, limit: limit)
            if !snapshots.isEmpty {
                return FanScopeWidgetEntry(date: Date(), tokens: snapshots, isPlaceholder: false)
            }
        } catch {
            AppLogger.network.warning("Widget timeline fetch failed: \(error.localizedDescription, privacy: .public)")
        }
        return previewEntry(for: preferredSymbols, limit: limit)
    }

    static func previewEntry(for symbols: [String], limit: Int) -> FanScopeWidgetEntry {
        let placeholdersBySymbol = Dictionary(
            uniqueKeysWithValues: WidgetSnapshotBuilder.placeholderSnapshots(limit: 6).map { ($0.symbol, $0) }
        )

        var seen: Set<String> = []
        var result: [WidgetTokenSnapshot] = []

        for raw in symbols + WidgetSnapshotBuilder.defaultSymbols {
            let symbol = raw.uppercased()
            guard !seen.contains(symbol) else { continue }
            seen.insert(symbol)

            if let placeholder = placeholdersBySymbol[symbol] {
                result.append(placeholder)
            } else if let def = TokenCatalog.token(forSymbol: symbol) {
                result.append(
                    WidgetTokenSnapshot(
                        symbol: def.symbol,
                        name: def.name,
                        badgeColors: def.badgeColors,
                        lastPriceTRY: Decimal(string: "10.00") ?? 10,
                        changePercent24h: 1.25,
                        high24hTRY: Decimal(string: "10.40") ?? 10,
                        low24hTRY: Decimal(string: "9.60") ?? 9
                    )
                )
            }

            if result.count == limit {
                break
            }
        }

        return FanScopeWidgetEntry(date: Date(), tokens: result, isPlaceholder: true)
    }
}

struct SingleTokenTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FanScopeWidgetEntry {
        WidgetTimelineLoader.previewEntry(for: ["FB"], limit: 1)
    }

    func snapshot(for configuration: SingleTokenWidgetIntent, in context: Context) async -> FanScopeWidgetEntry {
        let symbols = [configuration.token.symbol]
        if context.isPreview {
            return WidgetTimelineLoader.previewEntry(for: symbols, limit: 1)
        }
        return await WidgetTimelineLoader.fetchEntry(preferredSymbols: symbols, limit: 1)
    }

    func timeline(for configuration: SingleTokenWidgetIntent, in context: Context) async -> Timeline<FanScopeWidgetEntry> {
        let entry = await WidgetTimelineLoader.fetchEntry(preferredSymbols: [configuration.token.symbol], limit: 1)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60)))
    }
}

struct MediumBoardTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FanScopeWidgetEntry {
        WidgetTimelineLoader.previewEntry(for: WidgetSnapshotBuilder.defaultSymbols, limit: 3)
    }

    func snapshot(for configuration: MediumBoardWidgetIntent, in context: Context) async -> FanScopeWidgetEntry {
        let symbols = [configuration.firstToken.symbol, configuration.secondToken.symbol, configuration.thirdToken.symbol]
        if context.isPreview {
            return WidgetTimelineLoader.previewEntry(for: symbols, limit: 3)
        }
        return await WidgetTimelineLoader.fetchEntry(preferredSymbols: symbols, limit: 3)
    }

    func timeline(for configuration: MediumBoardWidgetIntent, in context: Context) async -> Timeline<FanScopeWidgetEntry> {
        let symbols = [configuration.firstToken.symbol, configuration.secondToken.symbol, configuration.thirdToken.symbol]
        let entry = await WidgetTimelineLoader.fetchEntry(preferredSymbols: symbols, limit: 3)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60)))
    }
}

struct LargeBoardTimelineProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> FanScopeWidgetEntry {
        WidgetTimelineLoader.previewEntry(for: WidgetSnapshotBuilder.defaultSymbols, limit: 6)
    }

    func snapshot(for configuration: LargeBoardWidgetIntent, in context: Context) async -> FanScopeWidgetEntry {
        let symbols = configuredSymbols(from: configuration)
        if context.isPreview {
            return WidgetTimelineLoader.previewEntry(for: symbols, limit: 6)
        }
        return await WidgetTimelineLoader.fetchEntry(preferredSymbols: symbols, limit: 6)
    }

    func timeline(for configuration: LargeBoardWidgetIntent, in context: Context) async -> Timeline<FanScopeWidgetEntry> {
        let symbols = configuredSymbols(from: configuration)
        let entry = await WidgetTimelineLoader.fetchEntry(preferredSymbols: symbols, limit: 6)
        return Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(15 * 60)))
    }

    private func configuredSymbols(from configuration: LargeBoardWidgetIntent) -> [String] {
        [
            configuration.firstToken.symbol,
            configuration.secondToken.symbol,
            configuration.thirdToken.symbol,
            configuration.fourthToken.symbol,
            configuration.fifthToken.symbol,
            configuration.sixthToken.symbol,
        ]
    }
}
