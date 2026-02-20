import Foundation
import SwiftData
import SwiftUI

@Observable
final class BookmarkViewModel {
    private let modelContext: ModelContext
    private let webService = WebContentService.shared
    private let archiveService = WebArchiveService.shared

    var searchText: String = ""
    var selectedFilter: BookmarkFilter = .all
    var isAddingBookmark: Bool = false
    var newBookmarkURL: String = ""
    var selectedGroup: BookmarkGroup? = nil
    var isLoading: Bool = false
    var errorMessage: String? = nil

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func addBookmark(urlString: String, group: BookmarkGroup? = nil) async {
        var cleanURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        if !cleanURL.hasPrefix("http://") && !cleanURL.hasPrefix("https://") {
            cleanURL = "https://\(cleanURL)"
        }

        guard URL(string: cleanURL) != nil else {
            errorMessage = "Invalid URL"
            return
        }

        isLoading = true
        errorMessage = nil

        let metadata = await webService.fetchMetadata(from: cleanURL)

        let bookmark = Bookmark(
            url: cleanURL,
            title: metadata.title,
            articleDescription: metadata.description,
            siteName: metadata.siteName,
            faviconURL: metadata.faviconURL,
            imageURL: metadata.imageURL,
            group: group
        )

        modelContext.insert(bookmark)

        Task {
            if let archiveData = await archiveService.createWebArchive(from: cleanURL) {
                bookmark.webArchiveData = archiveData
            } else if let content = await webService.fetchOfflineContent(from: cleanURL) {
                bookmark.offlineContent = content
            }
        }

        isLoading = false
        newBookmarkURL = ""
        isAddingBookmark = false

        syncWidgetData()
    }

    func deleteBookmark(_ bookmark: Bookmark) {
        modelContext.delete(bookmark)
        syncWidgetData()
    }

    func toggleRead(_ bookmark: Bookmark) {
        bookmark.isRead.toggle()
        syncWidgetData()
    }

    func toggleFavorite(_ bookmark: Bookmark) {
        bookmark.isFavorite.toggle()
    }

    func moveToGroup(_ bookmark: Bookmark, group: BookmarkGroup?) {
        bookmark.group = group
    }

    func refreshOfflineContent(for bookmark: Bookmark) async {
        if let archiveData = await archiveService.createWebArchive(from: bookmark.url) {
            bookmark.webArchiveData = archiveData
        } else if let content = await webService.fetchOfflineContent(from: bookmark.url) {
            bookmark.offlineContent = content
        }
    }

    func addGroup(name: String, icon: String, colorHex: String) {
        let group = BookmarkGroup(name: name, iconName: icon, colorHex: colorHex)
        modelContext.insert(group)
    }

    func deleteGroup(_ group: BookmarkGroup) {
        modelContext.delete(group)
    }

    func syncWidgetData() {
        do {
            let descriptor = FetchDescriptor<Bookmark>(
                sortBy: [SortDescriptor(\.dateAdded, order: .reverse)]
            )
            let allBookmarks = try modelContext.fetch(descriptor)
            SharedDataManager.saveLatestBookmarks(allBookmarks)
        } catch {
            // Silent fail for widget sync
        }
    }
}

enum BookmarkFilter: String, CaseIterable {
    case all = "All"
    case unread = "Unread"
    case favorites = "Favorites"
    case read = "Read"

    var icon: String {
        switch self {
        case .all: return "bookmark.fill"
        case .unread: return "book.closed.fill"
        case .favorites: return "heart.fill"
        case .read: return "checkmark.circle.fill"
        }
    }
}
