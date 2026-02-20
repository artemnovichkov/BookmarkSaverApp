import SwiftUI

struct BookmarkDetailView: View {
    let bookmark: Bookmark
    @Bindable var viewModel: BookmarkViewModel
    let groups: [BookmarkGroup]
    @Environment(\.dismiss) private var dismiss
    @State private var showReader: Bool = false
    @State private var showGroupPicker: Bool = false
    @State private var isRefreshing: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    heroSection
                    actionBar
                    detailsSection
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            viewModel.toggleFavorite(bookmark)
                        } label: {
                            Label(
                                bookmark.isFavorite ? "Unfavorite" : "Favorite",
                                systemImage: bookmark.isFavorite ? "heart.slash" : "heart"
                            )
                        }

                        Button {
                            viewModel.toggleRead(bookmark)
                        } label: {
                            Label(
                                bookmark.isRead ? "Mark Unread" : "Mark Read",
                                systemImage: bookmark.isRead ? "book.closed" : "checkmark.circle"
                            )
                        }

                        Button { showGroupPicker = true } label: {
                            Label("Move to Group", systemImage: "folder")
                        }

                        Button {
                            isRefreshing = true
                            Task {
                                await viewModel.refreshOfflineContent(for: bookmark)
                                isRefreshing = false
                            }
                        } label: {
                            Label("Refresh Offline Content", systemImage: "arrow.clockwise")
                        }

                        Divider()

                        if let url = URL(string: bookmark.url) {
                            ShareLink(item: url) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                        }

                        Button(role: .destructive) {
                            viewModel.deleteBookmark(bookmark)
                            dismiss()
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showReader) {
                ReaderView(bookmark: bookmark)
            }
            .sheet(isPresented: $showGroupPicker) {
                GroupPickerView(bookmark: bookmark, viewModel: viewModel, groups: groups)
            }
        }
    }

    private var heroSection: some View {
        VStack(spacing: 16) {
            if !bookmark.imageURL.isEmpty {
                Color(.secondarySystemBackground)
                    .frame(height: 200)
                    .overlay {
                        AsyncImage(url: URL(string: bookmark.imageURL)) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .allowsHitTesting(false)
                            }
                        }
                    }
                    .clipShape(.rect(cornerRadius: 16))
                    .padding(.horizontal, 16)
            }

            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    AsyncImage(url: URL(string: bookmark.faviconURL)) { phase in
                        if let image = phase.image {
                            image.resizable().aspectRatio(contentMode: .fit)
                        } else {
                            Image(systemName: "globe")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 20, height: 20)
                    .clipShape(.rect(cornerRadius: 4))

                    Text(bookmark.siteName.isEmpty ? (URL(string: bookmark.url)?.host ?? "") : bookmark.siteName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                    Spacer()

                    statusBadges
                }

                Text(bookmark.title)
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)

                if !bookmark.articleDescription.isEmpty {
                    Text(bookmark.articleDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 16)
        }
        .padding(.top, 16)
    }

    private var statusBadges: some View {
        HStack(spacing: 4) {
            if bookmark.isRead {
                Label("Read", systemImage: "checkmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.green)
            }
            if bookmark.isFavorite {
                Image(systemName: "heart.fill")
                    .font(.caption2)
                    .foregroundStyle(.red)
            }
            if bookmark.webArchiveData != nil || bookmark.offlineContent != nil {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.blue)
            }
        }
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            if let url = URL(string: bookmark.url) {
                Link(destination: url) {
                    Label("Open in Safari", systemImage: "safari")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .clipShape(.rect(cornerRadius: 12))
                }
            }

            Button {
                showReader = true
            } label: {
                Label(
                    (bookmark.webArchiveData != nil || bookmark.offlineContent != nil) ? "Read Offline" : "Reader",
                    systemImage: (bookmark.webArchiveData != nil || bookmark.offlineContent != nil) ? "text.book.closed.fill" : "doc.text"
                )
                .font(.subheadline.weight(.medium))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color(.tertiarySystemFill))
                .foregroundStyle(.primary)
                .clipShape(.rect(cornerRadius: 12))
            }
        }
        .padding(16)
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            DetailRow(label: "Added", value: bookmark.dateAdded.formatted(date: .abbreviated, time: .shortened))

            DetailRow(label: "URL", value: bookmark.url)

            if let group = bookmark.group {
                HStack {
                    Text("Group")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color(hex: group.colorHex))
                            .frame(width: 8, height: 8)
                        Text(group.name)
                            .font(.subheadline)
                    }
                }
            }

            if isRefreshing {
                HStack {
                    ProgressView()
                    Text("Refreshing offline content...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(16)
    }
}

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(width: 60, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .textSelection(.enabled)
        }
    }
}

struct GroupPickerView: View {
    let bookmark: Bookmark
    @Bindable var viewModel: BookmarkViewModel
    let groups: [BookmarkGroup]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Button {
                    viewModel.moveToGroup(bookmark, group: nil)
                    dismiss()
                } label: {
                    HStack {
                        Label("No Group", systemImage: "xmark.circle")
                        Spacer()
                        if bookmark.group == nil {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                }

                ForEach(groups) { group in
                    Button {
                        viewModel.moveToGroup(bookmark, group: group)
                        dismiss()
                    } label: {
                        HStack {
                            Label(group.name, systemImage: group.iconName)
                                .foregroundStyle(Color(hex: group.colorHex))
                            Spacer()
                            if bookmark.group?.id == group.id {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.tint)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Move to Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
