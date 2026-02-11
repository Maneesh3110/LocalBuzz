//
//  NewsViewModel.swift
//  LocalBuzz
//

import Foundation
import CoreLocation

@Observable
class NewsViewModel {
    // MARK: - State
    var articles: [NewsArticle] = []
    var isLoading: Bool = false
    var errorMessage: String?
    var selectedRadius: RadiusOption = .five
    var searchText: String = ""
    var lastRefreshDate: Date?

    // MARK: - Dependencies
    private let newsService = NewsService()

    // MARK: - Computed Properties

    var filteredArticles: [NewsArticle] {
        if searchText.isEmpty {
            return articles
        }
        return articles.filter { article in
            article.title.localizedCaseInsensitiveContains(searchText) ||
            (article.articleDescription?.localizedCaseInsensitiveContains(searchText) ?? false) ||
            article.sourceName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var breakingNews: [NewsArticle] {
        articles.filter { $0.isBreaking }
    }

    var articlesWithCoordinates: [NewsArticle] {
        filteredArticles.filter { $0.coordinate != nil }
    }

    // MARK: - Init

    init() {
        loadSavedRadius()
    }

    // MARK: - Actions

    func fetchNews(location: CLLocation?, city: String, neighborhood: String) async {
        guard let location else {
            // No location available, load sample data
            self.articles = NewsService.sampleArticles(city: city, neighborhood: neighborhood)
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let fetchedArticles = try await newsService.fetchNews(
                for: location,
                radius: selectedRadius,
                city: city,
                neighborhood: neighborhood
            )
            self.articles = fetchedArticles
            self.lastRefreshDate = Date()

            // If no articles from API, use sample data
            if fetchedArticles.isEmpty {
                self.articles = NewsService.sampleArticles(city: city, neighborhood: neighborhood)
            }
        } catch {
            self.errorMessage = error.localizedDescription
            // Fallback to sample data
            if self.articles.isEmpty {
                self.articles = NewsService.sampleArticles(city: city, neighborhood: neighborhood)
            }
        }

        isLoading = false
    }

    func updateRadius(_ radius: RadiusOption) {
        selectedRadius = radius
        saveRadius()
    }

    func refresh(location: CLLocation?, city: String, neighborhood: String) async {
        await fetchNews(location: location, city: city, neighborhood: neighborhood)
    }

    // MARK: - Persistence

    private func loadSavedRadius() {
        let saved = UserDefaults.standard.double(forKey: AppConstants.selectedRadiusKey)
        if saved > 0, let radius = RadiusOption(rawValue: saved) {
            selectedRadius = radius
        }
    }

    private func saveRadius() {
        UserDefaults.standard.set(selectedRadius.rawValue, forKey: AppConstants.selectedRadiusKey)
    }
}
