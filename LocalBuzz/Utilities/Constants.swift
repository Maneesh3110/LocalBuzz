//
//  Constants.swift
//  LocalBuzz
//

import Foundation

enum AppConstants {
    // MARK: - News API
    // Replace with your actual NewsAPI key from https://newsapi.org
    static let newsAPIKey = "7d9d3d2a49d74284a730bfb9921e1c83"
    static let newsAPIBaseURL = "https://newsapi.org/v2"

    // MARK: - Defaults
    static let defaultRadius: RadiusOption = .five

    // MARK: - Breaking News Keywords
    static let breakingKeywords = [
        "breaking", "urgent", "accident", "weather alert", "crime",
        "road closure", "fire", "emergency", "shooting", "tornado",
        "flood", "earthquake", "evacuation", "amber alert"
    ]

    // MARK: - Refresh
    static let backgroundRefreshInterval: TimeInterval = 1800 // 30 minutes

    // MARK: - UserDefaults Keys
    static let hasCompletedOnboarding = "hasCompletedOnboarding"
    static let selectedRadiusKey = "selectedRadius"
    static let notificationsEnabledKey = "notificationsEnabled"
    static let bookmarksKey = "bookmarkedArticles"
}
