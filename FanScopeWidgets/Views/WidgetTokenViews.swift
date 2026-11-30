import FanScopeKit
import SwiftUI
import WidgetKit

private enum WidgetPalette {
    static let positive = Color(red: 0.08, green: 0.68, blue: 0.42)
    static let negative = Color(red: 0.88, green: 0.25, blue: 0.29)

    static func movement(_ pct: Double) -> Color {
        if pct > 0 { return positive }
        if pct < 0 { return negative }
        return .secondary
    }
}

private struct WidgetClubBadge: View {
    let symbol: String
    let colors: ClubColorPalette
    var size: CGFloat = 28

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: colors.primary.red, green: colors.primary.green, blue: colors.primary.blue),
                            Color(red: colors.secondary.red, green: colors.secondary.green, blue: colors.secondary.blue),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text(symbol)
                .font(.system(size: size * 0.30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .minimumScaleFactor(0.42)
                .lineLimit(1)
                .padding(.horizontal, 3)
        }
        .frame(width: size, height: size)
    }
}

struct SingleTokenWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FanScopeWidgetEntry

    private var token: WidgetTokenSnapshot? { entry.tokens.first }

    var body: some View {
        if let token {
            switch family {
            case .accessoryRectangular:
                lockScreenRectangular(token)
            case .accessoryInline:
                lockScreenInline(token)
            default:
                homeScreenSmall(token)
            }
        } else {
            Text("FanScope")
                .font(.headline)
                .containerBackground(.fill.tertiary, for: .widget)
        }
    }

    private func homeScreenSmall(_ token: WidgetTokenSnapshot) -> some View {
        let color = WidgetPalette.movement(token.changePercent24h)
        let low = NSDecimalNumber(decimal: token.low24hTRY).doubleValue
        let high = NSDecimalNumber(decimal: token.high24hTRY).doubleValue
        let current = NSDecimalNumber(decimal: token.lastPriceTRY).doubleValue
        let progress = high > low ? min(max((current - low) / (high - low), 0), 1) : 0.5

        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                WidgetClubBadge(symbol: token.symbol, colors: token.badgeColors, size: 30)

                VStack(alignment: .leading, spacing: 1) {
                    Text(token.symbol)
                        .font(.headline.weight(.bold))
                        .lineLimit(1)
                    Text("TRY")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }

            Spacer(minLength: 6)

            Text(FanScopeFormatter.tryPrice(token.lastPriceTRY))
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Text(FanScopeFormatter.signedPercentage(token.changePercent24h))
                .font(.caption.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(color)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(color.opacity(0.16), in: Capsule())
                .padding(.top, 3)

            Spacer(minLength: 6)

            VStack(spacing: 4) {
                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.secondary.opacity(0.22))
                            .frame(height: 4)
                        Capsule()
                            .fill(color)
                            .frame(width: max(6, proxy.size.width * progress), height: 4)
                    }
                }
                .frame(height: 4)

                HStack {
                    Text(FanScopeFormatter.tryPrice(token.low24hTRY))
                    Spacer()
                    Text(entry.date, format: .dateTime.hour().minute())
                }
                .font(.system(size: 9, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
        .widgetURL(token.deepLinkURL)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func lockScreenRectangular(_ token: WidgetTokenSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(token.symbol)
                    .font(.headline.weight(.bold))
                Spacer()
                Text(FanScopeFormatter.signedPercentage(token.changePercent24h))
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()
            }

            Text(FanScopeFormatter.tryPrice(token.lastPriceTRY))
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)

            Text("FanScope · Paribu")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .widgetURL(token.deepLinkURL)
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func lockScreenInline(_ token: WidgetTokenSnapshot) -> some View {
        Text(
            "\(token.symbol) \(FanScopeFormatter.tryPrice(token.lastPriceTRY)) \(FanScopeFormatter.signedPercentage(token.changePercent24h))"
        )
        .monospacedDigit()
        .widgetURL(token.deepLinkURL)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MultiTokenBoardWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FanScopeWidgetEntry

    private var visibleTokens: [WidgetTokenSnapshot] {
        let count = family == .systemLarge ? 6 : 3
        return Array(entry.tokens.prefix(count))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: family == .systemLarge ? 10 : 6) {
            HStack {
                Text("FanScope")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.primary)
                Text("· Paribu TRY")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(entry.date, format: .dateTime.hour().minute())
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)
            }

            ForEach(visibleTokens) { token in
                if let url = token.deepLinkURL {
                    Link(destination: url) {
                        boardRow(token)
                    }
                } else {
                    boardRow(token)
                }
            }

            Spacer(minLength: 0)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private func boardRow(_ token: WidgetTokenSnapshot) -> some View {
        let color = WidgetPalette.movement(token.changePercent24h)
        return HStack(spacing: 8) {
            WidgetClubBadge(
                symbol: token.symbol,
                colors: token.badgeColors,
                size: family == .systemLarge ? 30 : 26
            )

            VStack(alignment: .leading, spacing: 1) {
                Text(token.symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                if family == .systemLarge {
                    Text(token.name)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            Text(FanScopeFormatter.tryPrice(token.lastPriceTRY))
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .lineLimit(1)

            Text(FanScopeFormatter.signedPercentage(token.changePercent24h))
                .font(.caption2.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(color)
                .frame(minWidth: 52, alignment: .trailing)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(color.opacity(0.15), in: Capsule())
                .lineLimit(1)
        }
    }
}
