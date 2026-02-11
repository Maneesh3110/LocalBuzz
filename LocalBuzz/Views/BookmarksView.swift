//
//  BookmarksView.swift
//  LocalBuzz
//

import SwiftUI

struct BookmarksView: View {
    let bookmarkManager: BookmarkManager

    var body: some View {
        NavigationStack {
            Group {
                if bookmarkManager.bookmarkedArticles.isEmpty {
                    emptyState
                } else {
                    articlesList
                }
            }
            .navigationTitle("Bookmarks")
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "bookmark")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)

            Text("No Bookmarks Yet")
                .font(.title3.bold())

            Text("Save articles to read them later,\neven when you're offline.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
    }

    // MARK: - Articles List

    private var articlesList: some View {
        List {
            ForEach(bookmarkManager.bookmarkedArticles) { article in
                NavigationLink(destination: ArticleDetailView(article: article, bookmarkManager: bookmarkManager)) {
                    BookmarkRowView(article: article)
                }
            }
            .onDelete { indexSet in
                for index in indexSet {
                    let article = bookmarkManager.bookmarkedArticles[index]
                    bookmarkManager.removeBookmark(article)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Bookmark Row

struct BookmarkRowView: View {
    let article: NewsArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(article.sourceName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.blue)

                Spacer()

                if article.isBreaking {
                    Label("Breaking", systemImage: "bolt.fill")
                        .font(.caption2.bold())
                        .foregroundStyle(.red)
                }
            }

            Text(article.title)
                .font(.subheadline.weight(.medium))
                .lineLimit(2)
                .foregroundStyle(.primary)

            HStack(spacing: 4) {
                Text(article.timeAgo)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)

                if let distance = article.distanceMiles {
                    Text("·")
                        .foregroundStyle(.tertiary)
                    Label(
                        String(format: "%.1f mi", distance),
                        systemImage: "location"
                    )
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
