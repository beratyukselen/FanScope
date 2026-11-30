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

struct SingleTokenTimelineProvider: AppIntentTimelineProvider {
    private let tickerService = ParibuQuickTickerService()
    private let builder = WidgetSnapshotBuilder()

    func placeholder(in context: Context) -> FanScopeWidgetEntry {
        FanScopeWidgetEntry(
            date: Date(),
            tokens: WidgetSnapshotBuilder.placeholderSnapshots(limit: 1),
            isPlaceholder: true
        )
    }

    func snapshot(for configuration: SingleTokenWidgetIntent, in context: Context) async -> FanScopeWidgetEntry {
        if context.isPreview {
            return previewEntry(for: [configuration.token.symbol], limit: 1)
        }
        return await fetchEntry(preferredSymbols: [configuration.token.symbol], limit: 1)
    }

    func timeline(for configuration: SingleTokenWidgetIntent, in context: Context) async -> Timeline<FanScopeWidgetEntry> {
        let entry = await fetchEntry(preferredSymbols: [configuration.token.symbol], limit: 1)
        let nextRefresh = Date().addingTimeInterval(15 * 60)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    private func fetchEntry(preferredSymbols: [String], limit: Int) async -> FanScopeWidgetEntry {
        do {
            let liveTokens = try await tickerService.fetchLiveFanTokens()
            let snapshots = builder.build(from: liveTokens, preferredSymbols: preferredSymbols, limit: limit)
            if !snapshots.isEmpty {
                return FanScopeWidgetEntry(date: Date(), tokens: snapshots, isPlaceholder: false)
            }
        } catch {
            AppLogger.network.warning("Single widget timeline fetch failed: \(error.localizedDescription, privacy: .public)")
        }
        return previewEntry(for: preferredSymbols, limit: limit)
    }

    private func previewEntry(for symbols: [String], limit: Int) -> FanScopeWidgetEntry {
        let placeholders = WidgetSnapshotBuilder.placeholderSnapshots(limit: 6)
        if let first = symbols.first?.uppercased(),
           let matched = placeholders.first(where: { $0.symbol == first }) {
            return FanScopeWidgetEntry(date: Date(), tokens: [matched], isPlaceholder: true)
        }
        if let first = symbols.first, let def = TokenCatalog.token(forSymbol: first) {
            let fallback = WidgetTokenSnapshot(
                symbol: def.symbol,
                name: def.name,
                badgeColors: def.badgeColors,
                lastPriceTRY: Decimal(string: "10.00") ?? 10,
                changePercent24h: 1.25,
                high24hTRY: Decimal(string: "10.40") ?? 10,
                low24hTRY: Decimal(string: "9.60") ?? 9
            )
            return FanScopeWidgetEntry(date: Date(), tokens: [fallback], isPlaceholder: true)
        }
        return FanScopeWidgetEntry(date: Date(), tokens: Array(placeholders.prefix(limit)), isPlaceholder: true)
    }
}

struct MultiTokenTimelineProvider: AppIntentTimelineProvider {
    private let tickerService = ParibuQuickTickerService()
    private let builder = WidgetSnapshotBuilder()

    func placeholder(in context: Context) -> FanScopeWidgetEntry {
        .placeholder
    }

    func snapshot(for configuration: MultiTokenWidgetIntent, in context: Context) async -> FanScopeWidgetEntry {
        let symbols = configuredSymbols(from: configuration)
        if context.isPreview {
            return FanScopeWidgetEntry(
                date: Date(),
                tokens: WidgetSnapshotBuilder.placeholderSnapshots(limit: 6),
                isPlaceholder: true
            )
        }
        return await fetchEntry(preferredSymbols: symbols, limit: 6)
    }

    func timeline(for configuration: MultiTokenWidgetIntent, in context: Context) async -> Timeline<FanScopeWidgetEntry> {
        let symbols = configuredSymbols(from: configuration)
        let entry = await fetchEntry(preferredSymbols: symbols, limit: 6)
        let nextRefresh = Date().addingTimeInterval(15 * 60)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    private func configuredSymbols(from configuration: MultiTokenWidgetIntent) -> [String] {
        [
            configuration.firstToken.symbol,
            configuration.secondToken.symbol,
            configuration.thirdToken.symbol,
        ]
    }

    private func fetchEntry(preferredSymbols: [String], limit: Int) async -> FanScopeWidgetEntry {
        do {
            let liveTokens = try await tickerService.fetchLiveFanTokens()
            let snapshots = builder.build(from: liveTokens, preferredSymbols: preferredSymbols, limit: limit)
            if !snapshots.isEmpty {
                return FanScopeWidgetEntry(date: Date(), tokens: snapshots, isPlaceholder: false)
            }
        } catch {
            AppLogger.network.warning("Board widget timeline fetch failed: \(error.localizedDescription, privacy: .public)")
        }
        return .placeholder
    }
}
