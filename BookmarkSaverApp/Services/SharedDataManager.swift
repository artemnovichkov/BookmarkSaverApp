import Foundation
import WidgetKit

nonisolated struct SharedBookmarkData: Codable, Sendable {
    let title: String
    let url: String
    let siteName: String
    let dateAdded: Date
    let imageURL: String
    let isRead: Bool
}

enum SharedDataManager {
    static let suiteName = "group.app.rork.bookmark-saver-app"

    static func saveLatestBookmarks(_ bookmarks: [Bookmark]) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }

        let sharedData = bookmarks.prefix(5).map { bookmark in
            SharedBookmarkData(
                title: bookmark.title,
                url: bookmark.url,
                siteName: bookmark.siteName,
                dateAdded: bookmark.dateAdded,
                imageURL: bookmark.imageURL,
                isRead: bookmark.isRead
            )
        }

        if let encoded = try? JSONEncoder().encode(sharedData) {
            defaults.set(encoded, forKey: "latestBookmarks")
        }

        defaults.set(bookmarks.count, forKey: "totalCount")
        defaults.set(bookmarks.filter { !$0.isRead }.count, forKey: "unreadCount")

        WidgetCenter.shared.reloadAllTimelines()
    }

    static func loadLatestBookmarks() -> [SharedBookmarkData] {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: "latestBookmarks"),
              let bookmarks = try? JSONDecoder().decode([SharedBookmarkData].self, from: data) else {
            return []
        }
        return bookmarks
    }

    static func totalCount() -> Int {
        UserDefaults(suiteName: suiteName)?.integer(forKey: "totalCount") ?? 0
    }

    static func unreadCount() -> Int {
        UserDefaults(suiteName: suiteName)?.integer(forKey: "unreadCount") ?? 0
    }
}
