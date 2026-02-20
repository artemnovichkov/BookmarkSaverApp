import SwiftUI
import SwiftData

struct BookmarkListView: View {
    @Bindable var viewModel: BookmarkViewModel
    @Query(sort: \Bookmark.dateAdded, order: .reverse) private var allBookmarks: [Bookmark]
    @Query(sort: \BookmarkGroup.dateCreated) private var groups: [BookmarkGroup]
    @State private var selectedBookmark: Bookmark?

    private var filteredBookmarks: [Bookmark] {
        var results = allBookmarks

        switch viewModel.selectedFilter {
        case .all: break
        case .unread: results = results.filter { !$0.isRead }
        case .favorites: results = results.filter { $0.isFavorite }
        case .read: results = results.filter { $0.isRead }
        }

        if let group = viewModel.selectedGroup {
            results = results.filter { $0.group?.id == group.id }
        }

        if !viewModel.searchText.isEmpty {
            results = results.filter {
                $0.title.localizedStandardContains(viewModel.searchText) ||
                $0.url.localizedStandardContains(viewModel.searchText) ||
                $0.siteName.localizedStandardContains(viewModel.searchText) ||
                $0.articleDescription.localizedStandardContains(viewModel.searchText)
            }
        }

        return results
    }

    var body: some View {
        NavigationStack {
            ZStack {
                if allBookmarks.isEmpty {
                    emptyState
                } else {
                    bookmarkContent
                }
            }
            .navigationTitle("Bookmarks")
            .searchable(text: $viewModel.searchText, prompt: "Search bookmarks...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.isAddingBookmark = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $viewModel.isAddingBookmark) {
                AddBookmarkView(viewModel: viewModel, groups: groups)
            }
            .sheet(item: $selectedBookmark) { bookmark in
                BookmarkDetailView(bookmark: bookmark, viewModel: viewModel, groups: groups)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bookmark.slash")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
                .symbolEffect(.pulse)

            Text("No Bookmarks Yet")
                .font(.title2.bold())

            Text("Tap the + button to save your first article")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                viewModel.isAddingBookmark = true
            } label: {
                Label("Add Bookmark", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .padding()
    }

    private var bookmarkContent: some View {
        VStack(spacing: 0) {
            filterBar
            bookmarkList
        }
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BookmarkFilter.allCases, id: \.self) { filter in
                    filterChip(filter)
                }

                if !groups.isEmpty {
                    Divider()
                        .frame(height: 20)

                    groupChip(nil, label: "All Groups")

                    ForEach(groups) { group in
                        groupChip(group, label: group.name)
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .contentMargins(.horizontal, 16)
    }

    private func filterChip(_ filter: BookmarkFilter) -> some View {
        let isSelected = viewModel.selectedFilter == filter
        return Button {
            withAnimation(.snappy) {
                viewModel.selectedFilter = filter
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: filter.icon)
                    .font(.caption)
                Text(filter.rawValue)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }

    private func groupChip(_ group: BookmarkGroup?, label: String) -> some View {
        let isSelected = viewModel.selectedGroup?.id == group?.id
        return Button {
            withAnimation(.snappy) {
                viewModel.selectedGroup = group
            }
        } label: {
            Text(label)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color(.systemGray) : Color(.tertiarySystemFill))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }

    private var bookmarkList: some View {
        List {
            ForEach(filteredBookmarks) { bookmark in
                BookmarkRowView(bookmark: bookmark) {
                    selectedBookmark = bookmark
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        withAnimation {
                            viewModel.deleteBookmark(bookmark)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                    Button {
                        withAnimation {
                            viewModel.toggleRead(bookmark)
                        }
                    } label: {
                        Label(
                            bookmark.isRead ? "Unread" : "Read",
                            systemImage: bookmark.isRead ? "book.closed" : "checkmark.circle"
                        )
                    }
                    .tint(bookmark.isRead ? .orange : .green)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
        }
        .listStyle(.plain)
        .overlay {
            if filteredBookmarks.isEmpty && !allBookmarks.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            }
        }
    }
}
