//
//  NewsService.swift
//  LocalBuzz
//

import Foundation
import CoreLocation

class NewsService {
    private let session = URLSession.shared
    private let decoder = JSONDecoder()

    // MARK: - Public API

    func fetchNews(
        for location: CLLocation,
        radius: RadiusOption,
        city: String,
        neighborhood: String
    ) async throws -> [NewsArticle] {
        // Fetch from NewsAPI
        var articles = try await fetchFromNewsAPI(city: city, neighborhood: neighborhood)

        // Assign approximate coordinates near the user for map display
        articles = assignNearbyCoordinates(
            to: articles,
            center: location,
            radiusMiles: radius.rawValue
        )

        // Calculate distance from user and filter by radius
        articles = articles.compactMap { article -> NewsArticle? in
            var mutable = article
            if let coord = article.coordinate {
                let articleLocation = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
                let distance = location.distance(from: articleLocation) / 1609.34
                mutable.distanceMiles = distance
                return distance <= radius.rawValue ? mutable : nil
            }
            mutable.distanceMiles = nil
            return mutable
        }

        return articles.sorted { $0.publishedAt > $1.publishedAt }
    }

    // MARK: - NewsAPI Fetching

    private func fetchFromNewsAPI(city: String, neighborhood: String) async throws -> [NewsArticle] {
        let queryParts = [neighborhood, city].filter { !$0.isEmpty }
        let query = queryParts.joined(separator: " OR ")
        guard !query.isEmpty else { return [] }

        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            throw NewsError.invalidURL
        }

        let urlString = "\(AppConstants.newsAPIBaseURL)/everything?q=\(encodedQuery)&sortBy=publishedAt&language=en&pageSize=50&apiKey=\(AppConstants.newsAPIKey)"

        guard let url = URL(string: urlString) else {
            throw NewsError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NewsError.invalidResponse
        }

        // If API key is invalid or rate limited, return sample data
        if httpResponse.statusCode == 401 || httpResponse.statusCode == 426 || httpResponse.statusCode == 429 {
            return Self.sampleArticles(city: city, neighborhood: neighborhood)
        }

        guard httpResponse.statusCode == 200 else {
            throw NewsError.httpError(httpResponse.statusCode)
        }

        let apiResponse = try decoder.decode(NewsAPIResponse.self, from: data)

        guard let apiArticles = apiResponse.articles else {
            return Self.sampleArticles(city: city, neighborhood: neighborhood)
        }

        return apiArticles.compactMap { apiArticle -> NewsArticle? in
            guard let date = Self.parseDate(apiArticle.publishedAt) else { return nil }
            guard apiArticle.title != "[Removed]" else { return nil }

            let isBreaking = AppConstants.breakingKeywords.contains { keyword in
                apiArticle.title.localizedCaseInsensitiveContains(keyword) ||
                (apiArticle.description?.localizedCaseInsensitiveContains(keyword) ?? false)
            }

            return NewsArticle(
                id: apiArticle.url,
                title: apiArticle.title,
                articleDescription: apiArticle.description,
                content: apiArticle.content,
                url: apiArticle.url,
                imageURL: apiArticle.urlToImage,
                sourceName: apiArticle.source.name,
                publishedAt: date,
                latitude: nil,
                longitude: nil,
                distanceMiles: nil,
                isBreaking: isBreaking
            )
        }
    }

    // MARK: - Coordinate Assignment

    /// Assigns random nearby coordinates to articles that lack location data,
    /// so they appear on the map.
    private func assignNearbyCoordinates(
        to articles: [NewsArticle],
        center: CLLocation,
        radiusMiles: Double
    ) -> [NewsArticle] {
        articles.enumerated().map { index, article in
            var mutable = article
            if mutable.coordinate == nil {
                let angle = Double(index) * (2 * .pi / Double(max(articles.count, 1)))
                let randomDistance = Double.random(in: 0.2...radiusMiles)
                let offsetLat = (randomDistance / 69.0) * cos(angle)
                let offsetLon = (randomDistance / (69.0 * cos(center.coordinate.latitude * .pi / 180))) * sin(angle)
                mutable.latitude = center.coordinate.latitude + offsetLat
                mutable.longitude = center.coordinate.longitude + offsetLon
            }
            return mutable
        }
    }

    // MARK: - Helpers

    private static func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: dateString) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: dateString)
    }

    // MARK: - Sample Data

    static func sampleArticles(city: String = "San Francisco", neighborhood: String = "Mission District") -> [NewsArticle] {
        let now = Date()
        let displayCity = city.isEmpty ? "Your City" : city
        let displayNeighborhood = neighborhood.isEmpty ? "Downtown" : neighborhood

        return [
            NewsArticle(
                id: "sample-1",
                title: "New Community Garden Opens in \(displayNeighborhood)",
                articleDescription: "Residents celebrate the opening of a new community garden space bringing fresh produce and green space to the neighborhood.",
                content: "The new community garden, located at the heart of \(displayNeighborhood), features 40 individual plots available for local residents. The initiative was funded through a city grant program aimed at promoting urban agriculture and community engagement.",
                url: "https://example.com/community-garden",
                imageURL: nil,
                sourceName: "\(displayCity) Chronicle",
                publishedAt: now.addingTimeInterval(-3600),
                latitude: nil, longitude: nil,
                distanceMiles: 0.3,
                isBreaking: false
            ),
            NewsArticle(
                id: "sample-2",
                title: "Road Closure on Main Street Due to Water Main Break",
                articleDescription: "Emergency crews are responding to a water main break affecting traffic in downtown \(displayCity). Drivers should use alternate routes.",
                content: "A significant water main break has caused flooding on Main Street between 3rd and 5th Avenue. City crews are on site working to repair the break. The road is expected to remain closed until tomorrow morning.",
                url: "https://example.com/road-closure",
                imageURL: nil,
                sourceName: "\(displayCity) News",
                publishedAt: now.addingTimeInterval(-1800),
                latitude: nil, longitude: nil,
                distanceMiles: 0.8,
                isBreaking: true
            ),
            NewsArticle(
                id: "sample-3",
                title: "Local Farmers Market Expands Weekend Hours",
                articleDescription: "The popular weekend farmers market will now be open on Fridays, offering more opportunities for residents to shop local produce.",
                content: "Due to overwhelming demand, the \(displayNeighborhood) Farmers Market will extend its operations to include Friday afternoons from 2 PM to 7 PM, in addition to its regular Saturday and Sunday hours.",
                url: "https://example.com/farmers-market",
                imageURL: nil,
                sourceName: "Neighborhood Post",
                publishedAt: now.addingTimeInterval(-7200),
                latitude: nil, longitude: nil,
                distanceMiles: 1.2,
                isBreaking: false
            ),
            NewsArticle(
                id: "sample-4",
                title: "Weather Alert: Heavy Rain Expected This Weekend",
                articleDescription: "National Weather Service issues advisory for heavy rainfall. Residents in low-lying areas should prepare for possible flooding.",
                content: "The National Weather Service has issued a weather advisory for the \(displayCity) metropolitan area. Heavy rainfall of 2-4 inches is expected between Saturday evening and Sunday morning.",
                url: "https://example.com/weather-alert",
                imageURL: nil,
                sourceName: "Weather Central",
                publishedAt: now.addingTimeInterval(-900),
                latitude: nil, longitude: nil,
                distanceMiles: 2.1,
                isBreaking: true
            ),
            NewsArticle(
                id: "sample-5",
                title: "New Coffee Shop 'Bean & Brew' Opens on Oak Avenue",
                articleDescription: "A new artisanal coffee shop has opened its doors, featuring locally roasted beans and a cozy atmosphere for the neighborhood.",
                content: "Bean & Brew, the latest addition to Oak Avenue's growing food scene, opened its doors this week. The shop features single-origin beans roasted locally and a menu of seasonal specialties.",
                url: "https://example.com/new-coffee-shop",
                imageURL: nil,
                sourceName: "Local Eats",
                publishedAt: now.addingTimeInterval(-14400),
                latitude: nil, longitude: nil,
                distanceMiles: 0.5,
                isBreaking: false
            ),
            NewsArticle(
                id: "sample-6",
                title: "City Council Approves New Bike Lane Network",
                articleDescription: "The city council voted unanimously to expand the bike lane network through \(displayNeighborhood), connecting major transit hubs.",
                content: "In a unanimous decision, the \(displayCity) City Council approved a $4.2 million project to build protected bike lanes connecting \(displayNeighborhood) to three major transit stations.",
                url: "https://example.com/bike-lanes",
                imageURL: nil,
                sourceName: "\(displayCity) Tribune",
                publishedAt: now.addingTimeInterval(-21600),
                latitude: nil, longitude: nil,
                distanceMiles: 1.8,
                isBreaking: false
            ),
            NewsArticle(
                id: "sample-7",
                title: "Local School Wins State Science Competition",
                articleDescription: "Students from \(displayNeighborhood) Middle School took first place in the state science fair with their innovative water purification project.",
                content: "A team of five students from \(displayNeighborhood) Middle School won first place at the state science fair. Their project demonstrated a low-cost water purification system using locally sourced materials.",
                url: "https://example.com/school-wins",
                imageURL: nil,
                sourceName: "Education Today",
                publishedAt: now.addingTimeInterval(-28800),
                latitude: nil, longitude: nil,
                distanceMiles: 3.2,
                isBreaking: false
            ),
            NewsArticle(
                id: "sample-8",
                title: "Fire Department Hosts Community Safety Workshop",
                articleDescription: "The local fire department is hosting a free community safety workshop this Saturday, covering emergency preparedness and fire prevention.",
                content: "The \(displayCity) Fire Department invites all residents to a free safety workshop this Saturday at Station 12. Topics include home fire prevention, earthquake preparedness, and basic first aid.",
                url: "https://example.com/safety-workshop",
                imageURL: nil,
                sourceName: "\(displayCity) Fire Dept",
                publishedAt: now.addingTimeInterval(-43200),
                latitude: nil, longitude: nil,
                distanceMiles: 1.5,
                isBreaking: false
            ),
        ]
    }
}

// MARK: - Error Types

enum NewsError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError
    case noData

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .invalidResponse: return "Invalid response from server"
        case .httpError(let code): return "Server error (code \(code))"
        case .decodingError: return "Failed to process news data"
        case .noData: return "No data received"
        }
    }
}
