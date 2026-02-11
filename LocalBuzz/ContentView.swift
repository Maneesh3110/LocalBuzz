//
//  ContentView.swift
//  LocalBuzz
//

import SwiftUI

struct ContentView: View {
    @State private var locationManager = LocationManager()
    @State private var newsViewModel = NewsViewModel()
    @State private var bookmarkManager = BookmarkManager()
    @State private var notificationManager = NotificationManager()
    @State private var hasCompletedOnboarding = UserDefaults.standard.bool(forKey: AppConstants.hasCompletedOnboarding)
    @State private var selectedTab = 0
    @State private var hasLoadedInitialNews = false

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView(locationManager: locationManager) {
                    withAnimation(.easeInOut) {
                        hasCompletedOnboarding = true
                    }
                }
            } else {
                mainTabView
            }
        }
        .onChange(of: locationManager.cityName) { oldValue, newValue in
            // Fetch news when we first get a city name
            if !newValue.isEmpty && !hasLoadedInitialNews {
                hasLoadedInitialNews = true
                Task {
                    await newsViewModel.fetchNews(
                        location: locationManager.currentLocation,
                        city: locationManager.cityName,
                        neighborhood: locationManager.neighborhoodName
                    )
                    // Check for breaking news to send notifications
                    notificationManager.checkForBreakingNews(articles: newsViewModel.articles)
                }
            }
        }
        .onAppear {
            if locationManager.isAuthorized {
                locationManager.startUpdating()
            }
        }
    }

    // MARK: - Main Tab View

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "newspaper.fill", value: 0) {
                HomeView(
                    locationManager: locationManager,
                    viewModel: newsViewModel,
                    bookmarkManager: bookmarkManager
                )
            }

            Tab("Map", systemImage: "map.fill", value: 1) {
                MapNewsView(
                    locationManager: locationManager,
                    viewModel: newsViewModel,
                    bookmarkManager: bookmarkManager
                )
            }

            Tab("Bookmarks", systemImage: "bookmark.fill", value: 2) {
                BookmarksView(bookmarkManager: bookmarkManager)
            }

            Tab("Settings", systemImage: "gearshape.fill", value: 3) {
                SettingsView(
                    locationManager: locationManager,
                    viewModel: newsViewModel,
                    notificationManager: notificationManager
                )
            }
        }
        .tint(.blue)
    }
}

#Preview {
    ContentView()
}
