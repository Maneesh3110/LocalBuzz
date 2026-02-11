//
//  ArticleDetailView.swift
//  LocalBuzz
//

import SwiftUI

struct ArticleDetailView: View {
    let article: NewsArticle
    let bookmarkManager: BookmarkManager

    @State private var showWebView = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Hero image
                articleImage

                VStack(alignment: .leading, spacing: 16) {
                    // Breaking badge
                    if article.isBreaking {
                        Label("BREAKING NEWS", systemImage: "bolt.fill")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.red, in: Capsule())
                    }

                    // Source & date
                    HStack {
                        Text(article.sourceName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.blue)

                        Text("·")
                            .foregroundStyle(.tertiary)

                        Text(article.publishedAt, style: .relative)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Text("ago")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        Spacer()
                    }

                    // Title
                    Text(article.title)
                        .font(.title2.bold())
                        .fixedSize(horizontal: false, vertical: true)

                    // Distance
                    if let distance = article.distanceMiles {
                        Label(
                            String(format: "%.1f miles away", distance),
                            systemImage: "location.fill"
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 10)
                        .background(.blue.opacity(0.1), in: Capsule())
                    }

                    Divider()

                    // Description
                    if let description = article.articleDescription {
                        Text(description)
                            .font(.body)
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // Content
                    if let content = article.content {
                        Text(content)
                            .font(.body)
                            .lineSpacing(6)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    // Actions
                    VStack(spacing: 12) {
                        Button {
                            showWebView = true
                        } label: {
                            HStack {
                                Image(systemName: "safari")
                                Text("Read Full Article")
                            }
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.blue, in: RoundedRectangle(cornerRadius: 14))
                        }

                        if let url = URL(string: article.url) {
                            ShareLink(item: url) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("Share Article")
                                }
                                .font(.headline)
                                .foregroundStyle(.blue)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    bookmarkManager.toggleBookmark(article)
                } label: {
                    Image(systemName: bookmarkManager.isBookmarked(article) ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(bookmarkManager.isBookmarked(article) ? .blue : .primary)
                }
            }
        }
        .sheet(isPresented: $showWebView) {
            if let url = URL(string: article.url) {
                WebViewSheet(url: url, title: article.sourceName)
            }
        }
    }

    // MARK: - Article Image

    @ViewBuilder
    private var articleImage: some View {
        if let imageURL = article.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxHeight: 260)
                        .clipped()
                case .failure:
                    headerPlaceholder
                case .empty:
                    ZStack {
                        Rectangle()
                            .fill(.quaternary)
                            .frame(height: 200)
                        ProgressView()
                    }
                @unknown default:
                    headerPlaceholder
                }
            }
        } else {
            headerPlaceholder
        }
    }

    private var headerPlaceholder: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [.blue.opacity(0.3), .blue.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: 180)
            .overlay {
                Image(systemName: "newspaper.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(.blue.opacity(0.5))
            }
    }
}
