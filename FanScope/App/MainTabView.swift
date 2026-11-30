import FanScopeKit
import SwiftUI

struct MainTabView: View {
    private enum AppTab: Hashable {
        case markets
        case watchlist
    }

    let container: AppContainer
    @State private var selectedTab: AppTab = .markets
    @State private var pendingDeepLinkSymbol: String?

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("tab.markets", systemImage: "chart.line.uptrend.xyaxis", value: AppTab.markets) {
                MarketListView(
                    container: container,
                    pendingDeepLinkSymbol: $pendingDeepLinkSymbol
                )
            }

            Tab("tab.watchlist", systemImage: "star.fill", value: AppTab.watchlist) {
                WatchlistView(container: container)
            }
            .badge(container.watchlistViewModel.reachedTargetCount)
        }
        .tint(AppColors.accent)
        .task {
            await container.watchlistViewModel.load()
        }
        .onOpenURL { url in
            guard case .token(let symbol) = DeepLinkParser.parse(url) else {
                return
            }
            selectedTab = .markets
            pendingDeepLinkSymbol = symbol
        }
    }
}

#Preview {
    MainTabView(container: AppContainer())
}
