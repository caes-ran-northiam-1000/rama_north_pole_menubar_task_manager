import SwiftUI
import AppKit

struct ContentView: View {
    @EnvironmentObject var store: TaskStore
    @EnvironmentObject var panel: PanelController
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("selectedTheme") private var selectedThemeRaw: String = AppTheme.system.rawValue

    @State private var newTaskTitle = ""
    @State private var confirmClear = false
    @State private var showingSettings = false
    @State private var showingFolderDrawer = false

    private var theme: ThemeColors {
        ThemeColors.theme(for: AppTheme(rawValue: selectedThemeRaw)?.colorScheme ?? colorScheme)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.canvasGradientStart, theme.canvasGradientEnd],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                header
                inputBar
                tabs
                taskList
            }
            .padding(20)

            FolderDrawerView(isPresented: $showingFolderDrawer)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(AppTheme(rawValue: selectedThemeRaw)?.colorScheme)
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .top, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("WORKSPACE")
                    .appFont(11, .semibold)
                    .tracking(3)
                    .foregroundStyle(theme.accent)

                HStack(spacing: 12) {
                    Text("Tasks")
                        .appFont(30, .bold)
                        .foregroundStyle(theme.primaryText)

                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showingFolderDrawer = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "folder.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(theme.accent)
                            Text(store.currentFolder?.name ?? "Default")
                                .appFont(16, .semibold)
                                .foregroundStyle(theme.primaryText)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(theme.secondaryText)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(theme.cardBackground)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(theme.cardBorder, lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer()

            Button {
                panel.isPinned.toggle()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(panel.isPinned ? theme.cardHover : theme.cardBackground)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(theme.cardBorder, lineWidth: 1))
                        .frame(width: 44, height: 44)
                    Image(systemName: panel.isPinned ? "pin.fill" : "pin")
                        .font(.system(size: 18))
                        .foregroundStyle(panel.isPinned ? theme.accent : theme.secondaryText)
                }
            }
            .buttonStyle(.plain)
            .help("Pin: act like a normal window (other windows can cover it)")

            Button {
                showingSettings = true
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(theme.cardBorder, lineWidth: 1)
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(theme.secondaryText)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 28)
    }



    // MARK: Input

    private var inputBar: some View {
        HStack(spacing: 16) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 24))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.accentGradientStart, theme.accentGradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            TextField("What are you working on?", text: $newTaskTitle)
                .appFont(17)
                .foregroundStyle(theme.primaryText)
                .textFieldStyle(.plain)
                .onSubmit(addTask)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
        .padding(.bottom, 24)
    }

    private func addTask() {
        store.addTask(title: newTaskTitle)
        newTaskTitle = ""
    }

    // MARK: Tabs

    private var tabs: some View {
        HStack(spacing: 0) {
            HStack(spacing: 6) {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { store.showCompleted = false }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "list.bullet")
                            .font(.system(size: 15))
                        Text("Open")
                            .appFont(15, .semibold)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(!store.showCompleted ? theme.cardHover : Color.clear)
                    )
                    .foregroundStyle(!store.showCompleted ? theme.primaryText : theme.secondaryText)
                }
                .buttonStyle(.plain)

                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { store.showCompleted = true }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 15))
                        Text("Completed")
                            .appFont(15, .semibold)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(store.showCompleted ? theme.cardHover : Color.clear)
                    )
                    .foregroundStyle(store.showCompleted ? theme.primaryText : theme.secondaryText)
                }
                .buttonStyle(.plain)
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(theme.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(theme.cardBorder, lineWidth: 1)
                    )
            )

            Spacer()

            if store.showCompleted && !store.completedTasks.isEmpty {
                Button(role: .destructive) { confirmClear = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                        Text("Clear all")
                            .appFont(14, .medium)
                    }
                    .foregroundStyle(theme.danger)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 20)
        .confirmationDialog(
            "Remove all completed tasks in this folder?",
            isPresented: $confirmClear,
            titleVisibility: .visible
        ) {
            Button("Clear completed", role: .destructive) { store.clearCompleted() }
        }
    }

    // MARK: List

    private var taskList: some View {
        Group {
            if store.visibleTasks.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(store.visibleTasks) { task in
                            TaskRow(task: task)
                                .transition(.asymmetric(
                                    insertion: .scale(scale: 0.9).combined(with: .opacity),
                                    removal: .scale(scale: 0.9).combined(with: .opacity)
                                ))
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: store.showCompleted ? "tray.fill" : "sparkles")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        colors: [theme.accentGradientStart, theme.accentGradientEnd],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Text(store.showCompleted ? "No completed tasks" : "Your task list is clear")
                .appFont(22, .semibold)
                .foregroundStyle(theme.primaryText)
            Text(store.showCompleted ? "Completed tasks will appear here." : "Add a task above to get started.")
                .appFont(15)
                .foregroundStyle(theme.secondaryText)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 48)
    }
}
