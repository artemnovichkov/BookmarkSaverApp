import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel: BookmarkViewModel?
    @State private var selectedTab: Int = 0

    var body: some View {
        Group {
            if let viewModel {
                TabView(selection: $selectedTab) {
                    Tab("Bookmarks", systemImage: "bookmark.fill", value: 0) {
                        BookmarkListView(viewModel: viewModel)
                    }

                    Tab("Groups", systemImage: "folder.fill", value: 1) {
                        GroupsView(viewModel: viewModel)
                    }
                }
                .tint(.blue)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = BookmarkViewModel(modelContext: modelContext)
            }
        }
    }
}
