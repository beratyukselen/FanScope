# FanScope

Native iOS application for tracking Turkish and global fan token TRY markets, live order book depth, circulating/total supply ratios, and on-chain mint, burn, and exchange wallet flows across Ethereum and Chiliz Chain.

Built with **Swift 6**, **SwiftUI**, **WidgetKit + AppIntents**, **Swift Charts**, **SwiftData**, **UIKit interoperability**, and **Swift Testing** — zero third-party SDK dependencies and no API keys required to build and run.

## Screenshots

| Markets | Token Detail & 7d Chart | Order Book & On-Chain | Watchlist | Home Screen Widget |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/markets.png" alt="FanScope live TRY markets list" width="170" /> | <img src="docs/screenshots/token-detail.png" alt="FanScope token detail with 7-day TRY chart and supply overview" width="170" /> | <img src="docs/screenshots/orderbook-onchain.png" alt="FanScope live order book depth and on-chain transfers" width="170" /> | <img src="docs/screenshots/watchlist.png" alt="FanScope offline-first SwiftData watchlist" width="170" /> | <img src="docs/screenshots/widget.png" alt="FanScope 6-token Home Screen WidgetKit board" width="170" /> |

## Features

- **Live TRY Markets (Paribu — 35 Fan Tokens):** Tracks all 35 fan token TRY pairs listed on Paribu across Turkish clubs (`FB`, `GAL`, `BJK`, `TRA`, `GOZ`, `SAM`), European clubs (`BAR`, `PSG`, `JUV`, `ACM`, `ASR`, `ATM`, `CITY`, `AFC`, `INTER`, `NAP`, `OM`, `SPURS`, `BENFICA`, `SEVILLA`, `VCF`, `AVL`, `EFC`, `ASM`), national teams (`ARG`, `POR`, `SPAIN`, `ITA`, `BELG`, `SFA`, `SAFA`), and ecosystem/motorsport/esports tokens (`CHZ`, `ASTON`, `SAUBER`, `OGFAN`), with 24h volume/top-mover summaries, category filters, sorting, debounced search, 7-day TRY sparklines, and `scenePhase`-aware 15-second live polling.
- **Home & Lock Screen Widgets (WidgetKit + AppIntents):** Ships three configurable widgets in `FanScopeWidgets` — **Fan Token Ticker** (`systemSmall`, `accessoryRectangular`, `accessoryInline`), **Fan Token Strip (3)** (`systemMedium`), and **Fan Token Board (6)** (`systemLarge`) — backed by searchable `AppIntents` (`FanTokenEntityQuery`), a lightweight Paribu-only timeline loader (`ParibuQuickTickerService`), and tap-to-detail `fanscope://token/<SYMBOL>` deep linking.
- **Interactive Charts & Supply Analytics:** Touch-scrubbing 7-day TRY `Swift Charts` (converting CoinGecko USD sparklines to TRY via Paribu's live `usdt_tl` rate, with a 24h price range bar fallback) and merged circulating/total/max supply + holder metrics.
- **On-Chain Flow Explorer:** Classifies Ethereum (Blockscout v2) and Chiliz Chain (Routescan v2) transfers into `Mint`, `Burn`, `Cold Outflow`, `Exchange Inflow`, and standard transfers, computes 30-day supply/exchange flow summaries, lists top holders, and opens live transaction/contract proofs in-app via `SFSafariViewController`.
- **Live Order Book Depth:** Visualizes Paribu bid/ask walls, spread (`TRY` and `%`), and bid pressure ratio.
- **Offline-First SwiftData Watchlist & Price Targets:** Persists favorite tokens, rise/drop TRY targets, and personal trade notes via a `@ModelActor` SwiftData repository, with reached-target tab badges and opt-in local notifications (`UNUserNotificationCenter`).
- **Live EN / TR Localization:** Full English and Turkish localization via `Localizable.xcstrings` with instant in-app locale switching without restarting.

## Architecture

Platform-independent Core, Domain, Data, and Presentation layers live in a local Swift Package (`Packages/FanScopeKit`) shared by both the `FanScope` iOS app target and the `FanScopeWidgets` extension target. ViewModels import only `Foundation` and `Observation` (no `SwiftUI` or `UIKit` coupling), allowing the entire package test suite to execute in milliseconds via `swift test`.

```mermaid
flowchart TD
    subgraph App["FanScope (iOS App Target)"]
        Container["AppContainer (Composition Root)"]
        UI["SwiftUI Views + Swift Charts + Localizable.xcstrings"]
        UIKit["UIKit Bridges (SFSafariViewController, Haptics)"]
        SD["SwiftData (@ModelActor Repository)"]
    end

    subgraph Widgets["FanScopeWidgets (WidgetKit Extension)"]
        Intents["AppIntents (Single, 3-Token Strip, 6-Token Board)"]
        Provider["AppIntentTimelineProviders"]
        WidgetUI["Home & Lock Screen SwiftUI Views"]
    end

    subgraph Kit["FanScopeKit (Local Swift Package)"]
        Presentation["Presentation (@Observable ViewModels, WidgetSnapshot, DeepLinkParser)"]
        Domain["Domain (TokenCatalog, Entities, Flow/OrderBook/Target Evaluators)"]
        Data["Data (Paribu, CoinGecko, Blockscout, Routescan Repositories)"]
        Core["Core (URLSessionHTTPClient, Actor TTLCache, OSLog)"]
    end

    Container --> UI
    Container --> SD
    UI --> Presentation
    UI --> UIKit
    Intents --> Domain
    Provider --> Data
    Provider --> Presentation
    WidgetUI --> Presentation
    WidgetUI -.deep link.-> UI
    Presentation --> Domain
    Data -.implements.-> Domain
    SD -.implements.-> Domain
    Data --> Core
```

## Public Data Sources & Resilience

| Source | Data | Caching & Resilience |
| :--- | :--- | :--- |
| **Paribu Public API** | Live TRY tickers (`/market/ticker`), `usdt_tl` FX rate, and order book depth (`/orderbook`) | 15s / 5s `TTLCache`; direct lightweight fetch for WidgetKit timelines |
| **CoinGecko Public API** | Circulating/total/max supply and 7-day sparklines (normalized from USD to TRY via `usdt_tl`) | 5m `TTLCache` + stale-cache fallback on HTTP `429` |
| **Ethereum Blockscout v2** | On-chain supply, holders, mint/burn/transfers (`FB`, `BJK`, `CHZ`) + address tags | 60s `TTLCache` + partial-failure isolation |
| **Chiliz Routescan v2** | On-chain supply, top holders, and exchange wallet flows (`GAL`, `TRA`, `BAR`, etc.) | 60s `TTLCache` + partial-failure isolation |

## Engineering Decisions

- **Swift 6 Strict Concurrency:** `SWIFT_STRICT_CONCURRENCY = complete` with zero compiler warnings across both Xcode 16.4 (GitHub Actions CI) and Xcode 27. `actor TTLCache`, `@ModelActor` for SwiftData persistence, `@preconcurrency` + `nonisolated` isolation around `UserNotifications`, and `Synchronization.Mutex` in test stubs.
- **Arbitrary-Precision Token Parsing & Currency Normalization:** 18-decimal ERC-20/CAP-20 balances exceed `Int64.max`; `TokenAmountParser` scales uint256 strings using `Decimal` exponents and parses 6-digit fractional ISO-8601 timestamps with `Date.ISO8601FormatStyle`. CoinGecko's 7-day sparkline array is returned in USD even for `vs_currency=try`, so `DefaultMarketRepository` converts each point using Paribu's live `usdt_tl` ticker and treats unverified `0.0` circulating supply fields as `nil`.
- **WidgetKit Budget & AppIntents Separation:** `FanScopeWidgets` stays within iOS widget extension memory limits by calling `ParibuQuickTickerService` (Paribu ticker only, skipping CoinGecko). Medium (3 slots) and Large (6 slots) boards use separate `WidgetConfigurationIntent` definitions so every slot is independently customizable from the native Edit Widget sheet without requiring App Groups entitlements.
- **Graceful Degradation:** Upstream CoinGecko `429` rate limits fall back to `TTLCache.staleValue`, individual on-chain sub-requests (`tokenInfo`, `transfers`, `holders`) fail independently, and `WatchlistViewModel` remains usable offline when market fetches fail.
- **Parallel-Safe Unit Testing:** Because Apple `Swift Testing` runs `@Test` functions in parallel by default, `MockURLProtocol` isolates handlers per unique test host behind `Synchronization.Mutex` instead of a shared static closure.
- **No Third-Party Dependencies:** Built solely on Apple frameworks (`URLSession`, `Observation`, `Swift Charts`, `SwiftData`, `WidgetKit`, `AppIntents`, `SafariServices`, `UserNotifications`, `OSLog`, `Testing`) with `PrivacyInfo.xcprivacy` included.

## Testing & CI

Every pull request runs `.github/workflows/ci.yml` on `macos-15` (executing `swift test` and an iOS Simulator `xcodebuild` check covering both `FanScope` and `FanScopeWidgets`).

- **`FanScopeKitTests` (50 tests across 14 suites):**
  - Core: `HTTPClientTests`, `TTLCacheTests`, `FanScopeFormatterTests`
  - Domain: `TokenCatalogTests`, `OnChainFlowClassifierTests`, `OrderBookAnalyzerTests`, `PriceTargetEvaluatorTests`
  - Data: `TokenAmountParserTests`, `DefaultMarketRepositoryTests` (USD-to-TRY sparkline conversion, zero-supply filtering, and HTTP `429` stale fallback), `DefaultOnChainRepositoryTests` (Ethereum/Chiliz routing + partial failure)
  - Presentation: `MarketListViewModelTests`, `TokenDetailViewModelTests`, `WatchlistViewModelTests` (offline fallback), `WidgetSnapshotBuilderTests` (`DeepLinkParser` + `ParibuQuickTickerService`)
- **`FanScopeTests`:** `LoadStateTests`, `AppLanguageTests`, and in-memory `ModelContainer` CRUD tests for `SwiftDataWatchlistRepository`.

## Running Locally

### Run `FanScopeKit` Unit Tests
```bash
cd Packages/FanScopeKit
swift test
```

### Build & Run iOS App + WidgetKit Extension
1. Open `FanScope.xcodeproj` in Xcode (iOS 18.0+ Simulator or physical iPhone).
2. Select the shared `FanScope` scheme and press `Cmd + R` (or `Cmd + U` for app tests).

Or build from the command line:
```bash
xcodebuild build \
  -project FanScope.xcodeproj \
  -scheme FanScope \
  -sdk iphonesimulator \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO
```

## Disclaimer

FanScope is an independent, read-only market and public blockchain analytics tool. It is not affiliated with, endorsed by, or sponsored by any sports club, token issuer, or cryptocurrency exchange. It does not execute trades, custody funds, or provide investment advice.
