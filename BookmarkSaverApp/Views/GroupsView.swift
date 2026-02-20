import SwiftUI
import SwiftData

struct GroupsView: View {
    @Bindable var viewModel: BookmarkViewModel
    @Query(sort: \BookmarkGroup.dateCreated) private var groups: [BookmarkGroup]
    @State private var isAddingGroup: Bool = false

    var body: some View {
        NavigationStack {
            Group {
                if groups.isEmpty {
                    emptyState
                } else {
                    groupList
                }
            }
            .navigationTitle("Groups")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAddingGroup = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $isAddingGroup) {
                AddGroupSheet(viewModel: viewModel)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 56))
                .foregroundStyle(.tertiary)
                .symbolEffect(.pulse)

            Text("No Groups")
                .font(.title2.bold())

            Text("Create groups to organize your bookmarks by topic")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                isAddingGroup = true
            } label: {
                Label("Create Group", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .padding()
    }

    private var groupList: some View {
        List {
            ForEach(groups) { group in
                GroupRowView(group: group, viewModel: viewModel)
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct GroupRowView: View {
    let group: BookmarkGroup
    @Bindable var viewModel: BookmarkViewModel

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: group.iconName)
                .font(.title3)
                .foregroundStyle(Color(hex: group.colorHex))
                .frame(width: 36, height: 36)
                .background(Color(hex: group.colorHex).opacity(0.15))
                .clipShape(.rect(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(group.name)
                    .font(.body.weight(.medium))

                let count = group.bookmarks.count
                Text("\(count) bookmark\(count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation {
                    viewModel.deleteGroup(group)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

private struct AddGroupSheet: View {
    @Bindable var viewModel: BookmarkViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var newGroupName: String = ""
    @State private var newGroupIcon: String = "folder.fill"
    @State private var newGroupColor: String = "007AFF"

    private let iconOptions = [
        "folder.fill", "star.fill", "heart.fill", "book.fill",
        "newspaper.fill", "doc.text.fill", "globe", "briefcase.fill",
        "graduationcap.fill", "lightbulb.fill", "wrench.fill", "paintbrush.fill",
        "music.note", "film.fill", "gamecontroller.fill", "cart.fill"
    ]

    private let colorOptions = [
        "007AFF", "34C759", "FF3B30", "FF9500",
        "AF52DE", "FF2D55", "5856D6", "00C7BE",
        "FFD60A", "8E8E93"
    ]

    var body: some View {
        NavigationStack {
            Form {
                nameSection
                iconSection
                colorSection
            }
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        viewModel.addGroup(name: newGroupName, icon: newGroupIcon, colorHex: newGroupColor)
                        dismiss()
                    }
                    .disabled(newGroupName.trimmingCharacters(in: .whitespaces).isEmpty)
                    .fontWeight(.semibold)
                }
            }
        }
    }

    private var nameSection: some View {
        Section("Name") {
            TextField("Group name", text: $newGroupName)
        }
    }

    private var iconSection: some View {
        Section("Icon") {
            iconGrid
        }
    }

    private var iconGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8), spacing: 12) {
            ForEach(iconOptions, id: \.self) { icon in
                IconButton(icon: icon, isSelected: newGroupIcon == icon) {
                    newGroupIcon = icon
                }
            }
        }
    }

    private var colorSection: some View {
        Section("Color") {
            colorGrid
        }
    }

    private var colorGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
            ForEach(colorOptions, id: \.self) { hex in
                ColorButton(hex: hex, isSelected: newGroupColor == hex) {
                    newGroupColor = hex
                }
            }
        }
    }
}

private struct IconButton: View {
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .frame(width: 36, height: 36)
                .background(isSelected ? Color.blue.opacity(0.2) : Color(.tertiarySystemFill))
                .clipShape(.rect(cornerRadius: 8))
        }
        .foregroundStyle(isSelected ? .blue : .primary)
    }
}

private struct ColorButton: View {
    let hex: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(Color(hex: hex))
                .frame(width: 36, height: 36)
                .overlay {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                    }
                }
        }
    }
}
