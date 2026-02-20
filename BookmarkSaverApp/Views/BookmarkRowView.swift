import SwiftUI

struct BookmarkRowView: View {
    let bookmark: Bookmark
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                faviconView

                VStack(alignment: .leading, spacing: 4) {
                    Text(bookmark.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(2)

                    if !bookmark.articleDescription.isEmpty {
                        Text(bookmark.articleDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    HStack(spacing: 6) {
                        if !bookmark.siteName.isEmpty {
                            Text(bookmark.siteName)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.secondary)
                        }

                        if bookmark.isRead {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.caption2)
                                .foregroundStyle(.green)
                        }

                        if bookmark.isFavorite {
                            Image(systemName: "heart.fill")
                                .font(.caption2)
                                .foregroundStyle(.red)
                        }

                        if bookmark.offlineContent != nil {
                            Image(systemName: "arrow.down.circle.fill")
                                .font(.caption2)
                                .foregroundStyle(.blue)
                        }

                        Spacer()

                        Text(bookmark.dateAdded, style: .relative)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }

                if let group = bookmark.group {
                    Circle()
                        .fill(Color(hex: group.colorHex))
                        .frame(width: 8, height: 8)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var faviconView: some View {
        AsyncImage(url: URL(string: bookmark.faviconURL)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            default:
                Image(systemName: "globe")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 32, height: 32)
        .background(Color(.tertiarySystemFill))
        .clipShape(.rect(cornerRadius: 6))
    }
}
