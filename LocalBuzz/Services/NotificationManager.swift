//
//  NotificationManager.swift
//  LocalBuzz
//

import Foundation
import UserNotifications

@Observable
class NotificationManager {
    var isEnabled: Bool = false
    var authorizationStatus: UNAuthorizationStatus = .notDetermined

    private var notifiedArticleIDs: Set<String> = []

    init() {
        checkAuthorizationStatus()
    }

    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            self.isEnabled = granted
            self.authorizationStatus = granted ? .authorized : .denied
        } catch {
            print("Notification permission error: \(error)")
        }
    }

    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            Task { @MainActor in
                self.authorizationStatus = settings.authorizationStatus
                self.isEnabled = settings.authorizationStatus == .authorized
            }
        }
    }

    func sendBreakingNewsNotification(article: NewsArticle) {
        guard isEnabled else { return }
        guard !notifiedArticleIDs.contains(article.id) else { return }

        notifiedArticleIDs.insert(article.id)

        let content = UNMutableNotificationContent()
        content.title = "Breaking News Nearby"
        content.body = article.title
        content.sound = .default
        content.userInfo = ["articleID": article.id, "articleURL": article.url]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(
            identifier: "breaking-\(article.id)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("Notification error: \(error)")
            }
        }
    }

    func checkForBreakingNews(articles: [NewsArticle]) {
        let breakingArticles = articles.filter { $0.isBreaking }
        for article in breakingArticles.prefix(3) {
            sendBreakingNewsNotification(article: article)
        }
    }
}
