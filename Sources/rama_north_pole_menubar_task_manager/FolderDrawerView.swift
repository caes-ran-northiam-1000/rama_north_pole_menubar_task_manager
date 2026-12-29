import SwiftUI

struct FolderDrawerView: View {
    @EnvironmentObject var store: TaskStore
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("selectedTheme") private var selectedThemeRaw: String = AppTheme.system.rawValue

    @Binding var isPresented: Bool
    @State private var newFolderName = ""
    @State private var showNewFolder = false

    private var theme: ThemeColors {
        ThemeColors.theme(for: AppTheme(rawValue: selectedThemeRaw)?.colorScheme ?? colorScheme)
    }

    var body: some View {
        ZStack(alignment: .leading) {
            if isPresented {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isPresented = false
                        }
                    }

                VStack(alignment: .leading, spacing: 0) {
                    header
                    Divider()
                        .background(theme.cardBorder)
                    folderList
                    Spacer()
                }
                .frame(width: 320)
                .background(
                    LinearGradient(
                        colors: [theme.canvasGradientStart, theme.canvasGradientEnd],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [theme.cardBorder.opacity(0.5), Color.clear],
                                startPoint: .trailing,
                                endPoint: .leading
                            )
                        )
                        .frame(width: 1),
                    alignment: .trailing
                )
                .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Folders")
                    .appFont(24, .bold)
                    .foregroundStyle(theme.primaryText)
                Spacer()
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isPresented = false
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(theme.cardBackground)
                            .frame(width: 36, height: 36)
                        Image(systemName: "xmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(theme.secondaryText)
                    }
                }
                .buttonStyle(.plain)
            }

            if showNewFolder {
                newFolderInput
            } else {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        showNewFolder = true
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(theme.accent)
                        Text("New Folder")
                            .appFont(15, .medium)
                            .foregroundStyle(theme.primaryText)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.cardBackground)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(theme.cardBorder, lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(24)
    }

    private var newFolderInput: some View {
        HStack(spacing: 10) {
            TextField("Folder name", text: $newFolderName)
                .appFont(15)
                .foregroundStyle(theme.primaryText)
                .textFieldStyle(.plain)
                .onSubmit(createFolder)

            Button("Create", action: createFolder)
                .appFont(15, .semibold)
                .foregroundStyle(theme.buttonText)
                .background(theme.buttonBackground)
                .cornerRadius(10)
                .disabled(newFolderName.trimmingCharacters(in: .whitespaces).isEmpty)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showNewFolder = false
                    newFolderName = ""
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(theme.tertiaryText)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.inputBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(theme.inputBorder, lineWidth: 1)
                )
        )
    }

    private var folderList: some View {
        ScrollView {
            VStack(spacing: 4) {
                ForEach(store.folders) { folder in
                    FolderRow(
                        folder: folder,
                        isSelected: folder.id == store.selectedFolderID,
                        theme: theme,
                        onSelect: {
                            store.selectedFolderID = folder.id
                            withAnimation(.easeInOut(duration: 0.3)) {
                                isPresented = false
                            }
                        },
                        onDelete: {
                            store.deleteFolder(folder.id)
                        },
                        canDelete: store.folders.count > 1
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private func createFolder() {
        let trimmed = newFolderName.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        store.addFolder(named: trimmed)
        newFolderName = ""
        withAnimation(.easeInOut(duration: 0.2)) {
            showNewFolder = false
        }
    }
}

struct FolderRow: View {
    let folder: Folder
    let isSelected: Bool
    let theme: ThemeColors
    let onSelect: () -> Void
    let onDelete: () -> Void
    let canDelete: Bool

    @State private var isHovering = false
    @EnvironmentObject var store: TaskStore

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "folder.fill")
                .font(.system(size: 18))
                .foregroundStyle(isSelected ? theme.accent : theme.secondaryText)
                .frame(width: 24)

            Text(folder.name)
                .appFont(16, .medium)
                .foregroundStyle(isSelected ? theme.primaryText : theme.secondaryText)
                .lineLimit(1)

            Spacer()

            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(theme.accent)
            }

            if canDelete {
                Button {
                    onDelete()
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundStyle(theme.danger)
                }
                .buttonStyle(.plain)
                .opacity(isHovering ? 1 : 0)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? theme.cardHover : Color.clear)
        )
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovering = hovering
            }
        }
        .onTapGesture {
            onSelect()
        }
    }
}
