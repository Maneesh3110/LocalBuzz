//
//  BookmarkManager.swift
//  LocalBuzz
//

import Foundation

@Observable
class BookmarkManager {
    private(set) var bookmarkedArticles: [NewsArticle] = []
    private let defaults = UserDefaults.standard

    init() {
        loadBookmarks()
    }

    var bookmarkedIDs: Set<String> {
        Set(bookmarkedArticles.map(\.id))
    }

    func isBookmarked(_ article: NewsArticle) -> Bool {
        bookmarkedIDs.contains(article.id)
    }

    func toggleBookmark(_ article: NewsArticle) {
        if isBookmarked(article) {
            removeBookmark(article)
        } else {
            addBookmark(article)
        }
    }

    func addBookmark(_ article: NewsArticle) {
        guard !isBookmarked(article) else { return }
        bookmarkedArticles.insert(article, at: 0)
        saveBookmarks()
    }

    func removeBookmark(_ article: NewsArticle) {
        bookmarkedArticles.removeAll { $0.id == article.id }
        saveBookmarks()
    }

    // MARK: - Persistence

    private func loadBookmarks() {
        guard let data = defaults.data(forKey: AppConstants.bookmarksKey) else { return }
        do {
            let articles = try JSONDecoder().decode([NewsArticle].self, from: data)
            bookmarkedArticles = articles
        } catch {
            print("Failed to load bookmarks: \(error)")
        }
    }

    private func saveBookmarks() {
        do {
            let data = try JSONEncoder().encode(bookmarkedArticles)
            defaults.set(data, forKey: AppConstants.bookmarksKey)
        } catch {
            print("Failed to save bookmarks: \(error)")
        }
    }
}
