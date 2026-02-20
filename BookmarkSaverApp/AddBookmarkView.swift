import SwiftUI

struct AddBookmarkView: View {
    @Bindable var viewModel: BookmarkViewModel
    let groups: [BookmarkGroup]
    @Environment(\.dismiss) private var dismiss
    @State private var selectedGroup: BookmarkGroup?
    @FocusState private var isURLFieldFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                VStack(spacing: 12) {
                    Image(systemName: "link.badge.plus")
                        .font(.system(size: 40))
                        .foregroundStyle(.tint)
                        .padding(.top, 8)

                    Text("Add Bookmark")
                        .font(.title2.bold())
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("URL")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)

                    TextField("https://example.com/article", text: $viewModel.newBookmarkURL)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($isURLFieldFocused)
                }

                if !groups.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Group (Optional)")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                groupOption(nil, label: "None")
                                ForEach(groups) { group in
                                    groupOption(group, label: group.name)
                                }
                            }
                        }
                    }
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                Spacer()
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.newBookmarkURL = ""
                        viewModel.errorMessage = nil
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            await viewModel.addBookmark(urlString: viewModel.newBookmarkURL, group: selectedGroup)
                        }
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("Save")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(viewModel.newBookmarkURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isLoading)
                }
            }
            .onAppear {
                isURLFieldFocused = true
            }
        }
        .presentationDetents([.medium])
    }

    private func groupOption(_ group: BookmarkGroup?, label: String) -> some View {
        let isSelected = selectedGroup?.id == group?.id
        return Button {
            selectedGroup = group
        } label: {
            HStack(spacing: 4) {
                if let group {
                    Image(systemName: group.iconName)
                        .font(.caption)
                }
                Text(label)
                    .font(.subheadline)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.tertiarySystemFill))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
    }
}
