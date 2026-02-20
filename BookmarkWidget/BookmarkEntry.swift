import WidgetKit
import SwiftUI

nonisolated struct BookmarkEntry: TimelineEntry {
    let date: Date
    let title: String
    let siteName: String
    let url: String
    let dateAdded: Date
    let unreadCount: Int
    let totalCount: Int
    let recentBookmarks: [RecentBookmark]
}

nonisolated struct RecentBookmark: Identifiable, Sendable {
    let id: String
    let title: String
    let siteName: String
    let dateAdded: Date
    let isRead: Bool
}

nonisolated struct SharedBookmarkData: Codable, Sendable {
    let title: String
    let url: String
    let siteName: String
    let dateAdded: Date
    let imageURL: String
    let isRead: Bool
}

nonisolated struct BookmarkProvider: TimelineProvider {
    private let suiteName = "group.app.rork.bookmark-saver-app"

    func placeholder(in context: Context) -> BookmarkEntry {
        BookmarkEntry(
            date: .now,
            title: "My Article",
            siteName: "example.com",
            url: "",
            dateAdded: .now,
            unreadCount: 3,
            totalCount: 12,
            recentBookmarks: []
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (BookmarkEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BookmarkEntry>) -> Void) {
        let entry = loadEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func loadEntry() -> BookmarkEntry {
        let defaults = UserDefaults(suiteName: suiteName)
        let totalCount = defaults?.integer(forKey: "totalCount") ?? 0
        let unreadCount = defaults?.integer(forKey: "unreadCount") ?? 0

        var bookmarks: [SharedBookmarkData] = []
        if let data = defaults?.data(forKey: "latestBookmarks") {
            bookmarks = (try? JSONDecoder().decode([SharedBookmarkData].self, from: data)) ?? []
        }

        let recent = bookmarks.prefix(5).map { b in
            RecentBookmark(
                id: b.url,
                title: b.title,
                siteName: b.siteName,
                dateAdded: b.dateAdded,
                isRead: b.isRead
            )
        }

        let latest = bookmarks.first

        return BookmarkEntry(
            date: .now,
            title: latest?.title ?? "No Bookmarks",
            siteName: latest?.siteName ?? "",
            url: latest?.url ?? "",
            dateAdded: latest?.dateAdded ?? .now,
            unreadCount: unreadCount,
            totalCount: totalCount,
            recentBookmarks: Array(recent)
        )
    }
}

struct SmallWidgetView: View {
    let entry: BookmarkEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bookmark.fill")
                    .font(.caption)
                    .foregroundStyle(.blue)
                Text("Bookmarks")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }

            Spacer()

            if entry.totalCount > 0 {
                Text(entry.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)

                if !entry.siteName.isEmpty {
                    Text(entry.siteName)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                HStack {
                    Label("\(entry.unreadCount)", systemImage: "book.closed.fill")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.orange)
                    Spacer()
                    Text(entry.dateAdded, style: .relative)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            } else {
                Text("Tap to add your first bookmark")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct MediumWidgetView: View {
    let entry: BookmarkEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "bookmark.fill")
                    .font(.caption)
                    .foregroundStyle(.blue)
                Text("Recent Bookmarks")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(entry.unreadCount) unread")
                    .font(.caption2)
                    .foregroundStyle(.orange)
            }

            if entry.recentBookmarks.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Image(systemName: "bookmark.slash")
                            .font(.title3)
                            .foregroundStyle(.tertiary)
                        Text("No bookmarks yet")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(entry.recentBookmarks.prefix(3)) { bookmark in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(bookmark.isRead ? Color.green : Color.orange)
                            .frame(width: 6, height: 6)

                        Text(bookmark.title)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)

                        Spacer()

                        if !bookmark.siteName.isEmpty {
                            Text(bookmark.siteName)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                                .lineLimit(1)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct LargeWidgetView: View {
    let entry: BookmarkEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "bookmark.fill")
                    .font(.subheadline)
                    .foregroundStyle(.blue)
                Text("Bookmarks")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(entry.totalCount) saved")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    Text("\(entry.unreadCount) unread")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }

            Divider()

            if entry.recentBookmarks.isEmpty {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "bookmark.slash")
                            .font(.largeTitle)
                            .foregroundStyle(.tertiary)
                        Text("No bookmarks yet")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Tap to add your first article")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                }
                Spacer()
            } else {
                ForEach(entry.recentBookmarks) { bookmark in
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(bookmark.isRead ? Color.green : Color.orange)
                                .frame(width: 6, height: 6)
                            Text(bookmark.title)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                        }

                        HStack {
                            if !bookmark.siteName.isEmpty {
                                Text(bookmark.siteName)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(bookmark.dateAdded, style: .relative)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }

                    if bookmark.id != entry.recentBookmarks.last?.id {
                        Divider()
                    }
                }

                Spacer(minLength: 0)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct BookmarkWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: BookmarkProvider.Entry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .systemMedium:
            MediumWidgetView(entry: entry)
        case .systemLarge:
            LargeWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

struct BookmarkWidget: Widget {
    let kind: String = "BookmarkWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BookmarkProvider()) { entry in
            BookmarkWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Recent Bookmarks")
        .description("See your latest saved articles at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
