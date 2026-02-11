//
//  NewsCardView.swift
//  LocalBuzz
//

import SwiftUI

struct NewsCardView: View {
    let article: NewsArticle
    let isBookmarked: Bool
    let onBookmarkToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Article image
            if let imageURL = article.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 180)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    case .failure:
                        imagePlaceholder
                    case .empty:
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(.quaternary)
                                .frame(height: 180)
                            ProgressView()
                        }
                    @unknown default:
                        imagePlaceholder
                    }
                }
            }

            // Content
            VStack(alignment: .leading, spacing: 8) {
                // Source & time row
                HStack(spacing: 6) {
                    if article.isBreaking {
                        Label("BREAKING", systemImage: "bolt.fill")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.red, in: Capsule())
                    }

                    Text(article.sourceName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.blue)

                    Spacer()

                    Text(article.timeAgo)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }

                // Title
                Text(article.title)
                    .font(.headline)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)

                // Description
                if let description = article.articleDescription {
                    Text(description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }

                // Footer: distance + bookmark
                HStack {
                    if let distance = article.distanceMiles {
                        Label(
                            String(format: "%.1f mi away", distance),
                            systemImage: "location.fill"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        onBookmarkToggle()
                    } label: {
                        Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                            .font(.body)
                            .foregroundStyle(isBookmarked ? .blue : .secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
    }

    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(.quaternary)
            .frame(height: 180)
            .overlay {
                Image(systemName: "newspaper")
                    .font(.largeTitle)
                    .foregroundStyle(.tertiary)
            }
    }
}
