//
//  MapNewsView.swift
//  LocalBuzz
//

import SwiftUI
import MapKit

struct MapNewsView: View {
    let locationManager: LocationManager
    @Bindable var viewModel: NewsViewModel
    let bookmarkManager: BookmarkManager

    @State private var selectedArticle: NewsArticle?
    @State private var cameraPosition: MapCameraPosition = .userLocation(fallback: .automatic)

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Map
                Map(position: $cameraPosition, selection: $selectedArticle) {
                    UserAnnotation()

                    ForEach(viewModel.articlesWithCoordinates) { article in
                        if let coordinate = article.coordinate {
                            Annotation(article.title, coordinate: coordinate) {
                                ArticleMapPin(isBreaking: article.isBreaking)
                            }
                            .tag(article)
                        }
                    }
                }
                .mapControls {
                    MapUserLocationButton()
                    MapCompass()
                    MapScaleView()
                }
                .mapStyle(.standard(pointsOfInterest: .excludingAll))

                // Top overlay: radius filter
                VStack {
                    radiusOverlay
                        .padding(.top, 8)

                    Spacer()

                    // Bottom overlay: article preview
                    if let selected = selectedArticle {
                        NavigationLink(destination: ArticleDetailView(article: selected, bookmarkManager: bookmarkManager)) {
                            ArticlePreviewCard(
                                article: selected,
                                isBookmarked: bookmarkManager.isBookmarked(selected),
                                onBookmarkToggle: {
                                    bookmarkManager.toggleBookmark(selected)
                                },
                                onDismiss: {
                                    withAnimation {
                                        selectedArticle = nil
                                    }
                                }
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                        .padding(.bottom, 12)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationTitle("News Map")
            .navigationBarTitleDisplayMode(.inline)
            .animation(.easeInOut(duration: 0.25), value: selectedArticle)
            .onChange(of: viewModel.selectedRadius) { _, _ in
                updateMapRegion()
            }
        }
    }

    // MARK: - Radius Overlay

    private var radiusOverlay: some View {
        HStack(spacing: 6) {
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
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            viewModel.selectedRadius == radius
                                ? .blue
                                : Color(.systemBackground)
                        )
                        .foregroundStyle(
                            viewModel.selectedRadius == radius ? .white : .primary
                        )
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                }
            }
        }
    }

    // MARK: - Helpers

    private func updateMapRegion() {
        guard let location = locationManager.currentLocation else { return }
        let radiusInMeters = viewModel.selectedRadius.meters
        let region = MKCoordinateRegion(
            center: location.coordinate,
            latitudinalMeters: radiusInMeters * 2.2,
            longitudinalMeters: radiusInMeters * 2.2
        )
        withAnimation(.easeInOut) {
            cameraPosition = .region(region)
        }
    }
}

// MARK: - Map Pin

struct ArticleMapPin: View {
    let isBreaking: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isBreaking ? .red : .blue)
                .frame(width: 34, height: 34)
                .shadow(color: .black.opacity(0.2), radius: 3, y: 2)

            Image(systemName: isBreaking ? "bolt.fill" : "newspaper.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Article Preview Card

struct ArticlePreviewCard: View {
    let article: NewsArticle
    let isBookmarked: Bool
    let onBookmarkToggle: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    if article.isBreaking {
                        Text("BREAKING")
                            .font(.caption2.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.red, in: Capsule())
                    }

                    Text(article.sourceName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.blue)
                }

                Text(article.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(.primary)

                HStack(spacing: 8) {
                    if let distance = article.distanceMiles {
                        Label(
                            String(format: "%.1f mi", distance),
                            systemImage: "location.fill"
                        )
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    }

                    Text(article.timeAgo)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }

            Spacer(minLength: 4)

            VStack(spacing: 12) {
                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)

                Button {
                    onBookmarkToggle()
                } label: {
                    Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isBookmarked ? .blue : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.1), radius: 10, y: 4)
    }
}
