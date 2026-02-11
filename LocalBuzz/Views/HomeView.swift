//
//  HomeView.swift
//  LocalBuzz
//

import SwiftUI

struct HomeView: View {
    let locationManager: LocationManager
    @Bindable var viewModel: NewsViewModel
    let bookmarkManager: BookmarkManager

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    // Location header
                    locationHeader
                        .padding(.top, 4)

                    // Breaking news banner
                    if !viewModel.breakingNews.isEmpty {
                        breakingNewsBanner
                    }

                    // Radius filter chips
                    radiusFilter

                    // Error message
                    if let error = viewModel.errorMessage {
                        errorBanner(error)
                    }

                    // Articles
                    if viewModel.isLoading && viewModel.articles.isEmpty {
                        loadingView
                    } else if viewModel.filteredArticles.isEmpty {
                        emptyStateView
                    } else {
                        articlesListView
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle("LocalBuzz")
            .searchable(text: $viewModel.searchText, prompt: "Search nearby news...")
            .refreshable {
                await viewModel.refresh(
                    location: locationManager.currentLocation,
                    city: locationManager.cityName,
                    neighborhood: locationManager.neighborhoodName
                )
            }
            .task {
                if viewModel.articles.isEmpty {
                    await viewModel.fetchNews(
                        location: locationManager.currentLocation,
                        city: locationManager.cityName,
                        neighborhood: locationManager.neighborhoodName
                    )
                }
            }
        }
    }

    // MARK: - Location Header

    private var locationHeader: some View {
        HStack(spacing: 8) {
            Image(systemName: "location.fill")
                .font(.caption)
                .foregroundStyle(.blue)

            Text(locationManager.locationName)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            Spacer()

            if let date = viewModel.lastRefreshDate {
                Text(date, style: .relative)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                +
                Text(" ago")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Breaking News

    private var breakingNewsBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .foregroundStyle(.yellow)
                Text("BREAKING NEWS")
                    .font(.caption.bold())
                    .foregroundStyle(.white)
                Spacer()
            }

            ForEach(viewModel.breakingNews.prefix(2)) { article in
                NavigationLink(destination: ArticleDetailView(article: article, bookmarkManager: bookmarkManager)) {
                    Text(article.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
        }
        .padding()
        .background(
            LinearGradient(
                colors: [.red, .red.opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        )
    }

    // MARK: - Radius Filter

    private var radiusFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(RadiusOption.allCases) { radius in
                    Button {
                        viewModel.updateRadius(radius)
                        Task {
                            await viewModel.fetchNews(
                                location: locationManager.currentLocation,
                                city: locationManager.cityName,
                                neighborhood: locationManager.neighborhoodName
                            )
                        }
                    } label: {
                        Text(radius.displayName)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                viewModel.selectedRadius == radius
                                    ? AnyShapeStyle(.blue)
                                    : AnyShapeStyle(.quaternary)
                            )
                            .foregroundStyle(
                                viewModel.selectedRadius == radius ? .white : .primary
                            )
                            .clipShape(Capsule())
                    }
                }

                Spacer()
            }
        }
    }

    // MARK: - Error Banner

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
        .background(.orange.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Fetching nearby news...")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "newspaper")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)

            Text("No News Nearby")
                .font(.headline)

            Text("Try expanding your search radius\nor check back later for updates.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    // MARK: - Articles List

    private var articlesListView: some View {
        ForEach(viewModel.filteredArticles) { article in
            NavigationLink(destination: ArticleDetailView(article: article, bookmarkManager: bookmarkManager)) {
                NewsCardView(
                    article: article,
                    isBookmarked: bookmarkManager.isBookmarked(article),
                    onBookmarkToggle: {
                        bookmarkManager.toggleBookmark(article)
                    }
                )
            }
            .buttonStyle(.plain)
        }
    }
}
