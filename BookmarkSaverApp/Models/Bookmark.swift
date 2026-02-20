import Foundation
import SwiftData

@Model
class Bookmark {
    var id: UUID
    var url: String
    var title: String
    var articleDescription: String
    var siteName: String
    var faviconURL: String
    var imageURL: String
    var isRead: Bool
    var isFavorite: Bool
    var dateAdded: Date
    var offlineContent: String?
    @Attribute(.externalStorage) var webArchiveData: Data?
    var group: BookmarkGroup?

    init(
        url: String,
        title: String = "",
        articleDescription: String = "",
        siteName: String = "",
        faviconURL: String = "",
        imageURL: String = "",
        isRead: Bool = false,
        isFavorite: Bool = false,
        group: BookmarkGroup? = nil
    ) {
        self.id = UUID()
        self.url = url
        self.title = title
        self.articleDescription = articleDescription
        self.siteName = siteName
        self.faviconURL = faviconURL
        self.imageURL = imageURL
        self.isRead = isRead
        self.isFavorite = isFavorite
        self.dateAdded = Date()
        self.offlineContent = nil
        self.group = group
    }
}
