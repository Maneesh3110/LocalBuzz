//
//  NewsArticle.swift
//  LocalBuzz
//

import Foundation
import CoreLocation

// MARK: - App Data Model

struct NewsArticle: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let articleDescription: String?
    let content: String?
    let url: String
    let imageURL: String?
    let sourceName: String
    let publishedAt: Date
    var latitude: Double?
    var longitude: Double?
    var distanceMiles: Double?
    var isBreaking: Bool = false

    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: publishedAt, relativeTo: Date())
    }

    static func == (lhs: NewsArticle, rhs: NewsArticle) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - NewsAPI Response Models

struct NewsAPIResponse: Codable {
    let status: String
    let totalResults: Int?
    let articles: [NewsAPIArticle]?
    let code: String?
    let message: String?
}

struct NewsAPIArticle: Codable {
    let source: NewsAPISource
    let author: String?
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let publishedAt: String
    let content: String?
}

struct NewsAPISource: Codable {
    let id: String?
    let name: String
}

// MARK: - Radius Option

enum RadiusOption: Double, CaseIterable, Identifiable {
    case one = 1
    case five = 5
    case ten = 10
    case twentyFive = 25

    var id: Double { rawValue }

    var displayName: String {
        switch self {
        case .one: return "1 mile"
        case .five: return "5 miles"
        case .ten: return "10 miles"
        case .twentyFive: return "25 miles"
        }
    }

    var meters: Double {
        rawValue * 1609.34
    }
}
