# LocalBuzz - Hyperlocal Neighborhood News Aggregator

**LocalBuzz** is an iOS app that delivers real-time neighborhood news based on your precise geographic location. It aggregates news from multiple sources and visualizes nearby events on an interactive map. Filter by distance, bookmark important updates, and get push notifications for breaking local news.

> People struggle to find very local, neighborhood-level news. Traditional news apps focus on national or city-wide updates. LocalBuzz bridges this gap by delivering street-level news awareness.

## Screenshots

<!-- Add your screenshots here -->
<!-- ![Home Feed](screenshots/home.png) ![Map View](screenshots/map.png) ![Bookmarks](screenshots/bookmarks.png) -->

## Features

- **Location-Based News Fetching** — Automatically detects your location via GPS, reverse geocodes it to your city/neighborhood, and fetches relevant articles from NewsAPI.
- **Interactive Map View** — See where events are happening on an Apple Maps–powered view with color-coded pins (red for breaking, blue for regular). Tap any pin for a quick preview.
- **Radius Filter** — Control how far away news is fetched: 1 mile, 5 miles, 10 miles, or 25 miles. Changing the radius instantly refreshes results and adjusts the map.
- **Bookmark & Save** — Save articles locally for offline reading. Bookmarks persist across app restarts via UserDefaults.
- **Breaking News Alerts** — Background keyword detection flags urgent events (accidents, weather alerts, crime, road closures) and sends push notifications.
- **In-App Article Reader** — Read full articles within the app using an embedded web browser with loading progress indicator.
- **Search** — Filter the news feed by keyword across titles, descriptions, and source names.
- **Pull-to-Refresh** — Swipe down on the home feed to fetch the latest articles.
- **Onboarding Flow** — Clean 3-step onboarding introducing the app and requesting location permission.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Language | Swift |
| UI Framework | SwiftUI |
| Architecture | MVVM + @Observable |
| Location Services | CoreLocation |
| Map Rendering | MapKit |
| Networking | URLSession + async/await |
| News Source | [NewsAPI](https://newsapi.org) |
| Data Persistence | UserDefaults (JSON encoded) |
| Notifications | UserNotifications (UNUserNotificationCenter) |
| In-App Browser | WebKit (WKWebView) |
| Minimum Target | iOS 18.0 |

## Project Structure

```
LocalBuzz/
├── LocalBuzzApp.swift              # App entry point
├── ContentView.swift               # Root view — onboarding vs main tab bar
│
├── Models/
│   └── NewsArticle.swift           # Data models, API DTOs, RadiusOption enum
│
├── Services/
│   ├── LocationManager.swift       # CoreLocation + reverse geocoding
│   ├── NewsService.swift           # NewsAPI integration + sample data fallback
│   ├── BookmarkManager.swift       # Local bookmark persistence
│   └── NotificationManager.swift   # Push notification management
│
├── ViewModels/
│   └── NewsViewModel.swift         # News fetching, filtering, search, radius state
│
├── Views/
│   ├── OnboardingView.swift        # 3-step welcome & location permission
│   ├── HomeView.swift              # News feed with breaking banner & radius chips
│   ├── NewsCardView.swift          # Article card component
│   ├── MapNewsView.swift           # Interactive map with article pins
│   ├── BookmarksView.swift         # Saved articles list
│   ├── SettingsView.swift          # Radius, notifications, about
│   ├── ArticleDetailView.swift     # Full article detail view
│   └── WebView.swift               # WKWebView wrapper for reading articles
│
├── Utilities/
│   └── Constants.swift             # API keys, keywords, config values
│
└── Assets.xcassets/                # App icons, accent color
```

## Getting Started

### Prerequisites

- **Xcode 16+** (or Xcode 26 beta)
- **iOS 18.0+** device or simulator
- A free [NewsAPI key](https://newsapi.org/register)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/YOUR_USERNAME/LocalBuzz.git
   cd LocalBuzz
   ```

2. **Open in Xcode**
   ```bash
   open LocalBuzz.xcodeproj
   ```

3. **Add your NewsAPI key**

   Open `LocalBuzz/Utilities/Constants.swift` and replace the placeholder:
   ```swift
   static let newsAPIKey = "YOUR_NEWSAPI_KEY"
   ```

4. **Build and Run** (Cmd + R)

> **Note:** The app works with sample data even without an API key — you'll see 8 realistic placeholder articles. Once you add your key, it fetches live news.

## App Flow

1. **First Launch** → 3-page onboarding → location permission request
2. **Home Tab** → Scrollable news feed with breaking news banner, radius filter, search
3. **Map Tab** → Interactive map centered on your location with article pins
4. **Bookmarks Tab** → Saved articles for offline reading
5. **Settings Tab** → Radius preference, notification toggle, location status

## Key Design Decisions

- **Privacy-First**: Location data never leaves the device. All processing happens locally.
- **Graceful Degradation**: The app falls back to sample data when the API is unavailable or rate-limited.
- **Battery Efficient**: Uses `distanceFilter` of 1 mile so location updates only trigger on significant movement.
- **Breaking News Detection**: Keyword-based scanning of article titles and descriptions to flag urgent events.
- **Map Coordinates**: Articles without explicit geo-data receive approximate coordinates near the user's location for map visualization.

## User Stories

| ID | Story |
|----|-------|
| US1 | As a user, I want the app to detect my location automatically so I can see nearby news. |
| US2 | As a user, I want to view news on a map so I understand where events are happening. |
| US3 | As a user, I want to filter news by distance so I only see relevant updates. |
| US4 | As a user, I want to bookmark news so I can read it later. |
| US5 | As a user, I want push notifications for breaking news so I stay informed instantly. |

## Future Enhancements (V2)

- [ ] Community reporting (user-submitted news)
- [ ] AI summarization of articles
- [ ] Personalized news preferences
- [ ] Apple Watch notifications
- [ ] Dark mode & widgets
- [ ] RSS feed support for local newspapers
- [ ] CoreData for robust offline storage

## License

This project is available under the [MIT License](LICENSE).

---

*Built with SwiftUI and a passion for hyperlocal news.*
