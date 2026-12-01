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

struct FanScopeMediumBoardWidget: Widget {
    let kind: String = "FanScopeMediumBoardWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: MediumBoardWidgetIntent.self,
            provider: MediumBoardTimelineProvider()
        ) { entry in
            MultiTokenBoardWidgetView(entry: entry)
        }
        .configurationDisplayName("Fan Token Strip (3)")
        .description("Choose 3 live Paribu fan tokens for your Home Screen.")
        .supportedFamilies([.systemMedium])
    }
}

struct FanScopeLargeBoardWidget: Widget {
    let kind: String = "FanScopeLargeBoardWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: LargeBoardWidgetIntent.self,
            provider: LargeBoardTimelineProvider()
        ) { entry in
            MultiTokenBoardWidgetView(entry: entry)
        }
        .configurationDisplayName("Fan Token Board (6)")
        .description("Choose all 6 live Paribu fan tokens for your Home Screen.")
        .supportedFamilies([.systemLarge])
    }
}

@main
struct FanScopeWidgetsBundle: WidgetBundle {
    var body: some Widget {
        FanScopeSingleTokenWidget()
        FanScopeMediumBoardWidget()
        FanScopeLargeBoardWidget()
    }
}
