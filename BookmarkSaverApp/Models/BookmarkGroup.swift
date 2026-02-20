import Foundation
import SwiftData

@Model
class BookmarkGroup {
    var id: UUID
    var name: String
    var iconName: String
    var colorHex: String
    var dateCreated: Date
    @Relationship(deleteRule: .nullify, inverse: \Bookmark.group)
    var bookmarks: [Bookmark] = []

    init(name: String, iconName: String = "folder.fill", colorHex: String = "007AFF") {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.dateCreated = Date()
    }
}
