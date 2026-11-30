import SwiftUI
import WidgetKit

struct FanScopeSingleTokenWidget: Widget {
    let kind: String = "FanScopeSingleTokenWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: SingleTokenWidgetIntent.self,
            provider: SingleTokenTimelineProvider()
        ) { entry in
            SingleTokenWidgetView(entry: entry)
        }
        .configurationDisplayName("Fan Token Ticker")
        .description("Live Paribu TRY price and 24h change for your selected fan token.")
        .supportedFamilies([.systemSmall, .accessoryRectangular, .accessoryInline])
    }
}

struct FanScopeBoardWidget: Widget {
    let kind: String = "FanScopeBoardWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: MultiTokenWidgetIntent.self,
            provider: MultiTokenTimelineProvider()
        ) { entry in
            MultiTokenBoardWidgetView(entry: entry)
        }
        .configurationDisplayName("Fan Token Board")
        .description("Track 3 or 6 live Paribu fan token TRY markets right on your Home Screen.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

@main
struct FanScopeWidgetsBundle: WidgetBundle {
    var body: some Widget {
        FanScopeSingleTokenWidget()
        FanScopeBoardWidget()
    }
}
