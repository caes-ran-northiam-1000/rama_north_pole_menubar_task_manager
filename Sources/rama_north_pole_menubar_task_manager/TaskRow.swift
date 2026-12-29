import SwiftUI

struct TaskRow: View {
    @EnvironmentObject var store: TaskStore
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("selectedTheme") private var selectedThemeRaw: String = AppTheme.system.rawValue

    let task: TaskItem

    @State private var expanded = false
    @State private var notesDraft = ""
    @State private var subtaskDraft = ""
    @State private var isEditingTitle = false
    @State private var titleDraft = ""

    private var doneSubtasks: Int {
        task.subtasks.filter { $0.isDone }.count
    }

    private var theme: ThemeColors {
        ThemeColors.theme(for: AppTheme(rawValue: selectedThemeRaw)?.colorScheme ?? colorScheme)
    }

    private var progress: Double {
        guard !task.subtasks.isEmpty else { return task.isDone ? 1.0 : 0.0 }
        return Double(doneSubtasks) / Double(task.subtasks.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top, spacing: 16) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        store.toggleTask(task.id)
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(theme.cardBackground)
                            .frame(width: 32, height: 32)
                        Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 26))
                            .foregroundStyle(
                                task.isDone ?
                                LinearGradient(
                                    colors: [theme.success, Color(red: 0.4, green: 0.8, blue: 0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                LinearGradient(
                                    colors: [theme.secondaryText, theme.tertiaryText],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 8) {
                    if isEditingTitle {
                        TextField("", text: $titleDraft)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .foregroundStyle(theme.primaryText)
                            .textFieldStyle(.plain)
                            .onSubmit {
                                saveTitleEdit()
                            }
                            .onDisappear {
                                saveTitleEdit()
                            }
                    } else {
                        Text(task.title)
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .strikethrough(task.isDone)
                            .foregroundStyle(task.isDone ? theme.tertiaryText : theme.primaryText)
                            .lineLimit(expanded ? nil : 2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !task.isDone {
                                    titleDraft = task.title
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        isEditingTitle = true
                                    }
                                }
                            }
                    }

                    if !task.subtasks.isEmpty {
                        HStack(spacing: 10) {
                            ProgressView(value: progress)
                                .progressViewStyle(LinearProgressViewStyle(tint: theme.accent))
                                .frame(width: 100)
                            Text("\(doneSubtasks)/\(task.subtasks.count)")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(theme.secondaryText)
                        }
                    }
                }

                Spacer()

                HStack(spacing: 10) {
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { expanded.toggle() }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(theme.cardBackground)
                                .frame(width: 36, height: 36)
                            Image(systemName: expanded ? "info.circle.fill" : "info.circle")
                                .font(.system(size: 18))
                                .foregroundStyle(theme.secondaryText)
                        }
                    }
                    .buttonStyle(.plain)
                    .help("Notes and subtasks")

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            store.deleteTask(task.id)
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(theme.danger.opacity(0.15))
                                .frame(width: 36, height: 36)
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundStyle(theme.danger)
                        }
                    }
                    .buttonStyle(.plain)
                    .help("Delete task")
                }
            }

            if expanded {
                details
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(theme.cardBorder, lineWidth: 1)
                )
        )
        .onAppear {
            notesDraft = task.notes
            titleDraft = task.title
        }
    }

    private func saveTitleEdit() {
        let trimmedTitle = titleDraft.trimmingCharacters(in: .whitespaces)
        if !trimmedTitle.isEmpty {
            store.updateTaskTitle(trimmedTitle, for: task.id)
        }
        withAnimation(.easeInOut(duration: 0.2)) {
            isEditingTitle = false
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .topLeading) {
                TextEditor(text: $notesDraft)
                    .font(.system(size: 15, design: .rounded))
                    .scrollContentBackground(.hidden)
                    .frame(height: 80)
                    .padding(12)
                    .foregroundStyle(theme.primaryText)
                    .background(Color.clear)
                    .onChange(of: notesDraft) { newValue in
                        store.setNotes(newValue, for: task.id)
                    }
                if notesDraft.isEmpty {
                    Text("Add notes…")
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(theme.placeholderText)
                        .padding(16)
                        .allowsHitTesting(false)
                }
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

            VStack(alignment: .leading, spacing: 12) {
                ForEach(task.subtasks) { sub in
                    HStack(spacing: 12) {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                store.toggleSubtask(sub.id, in: task.id)
                            }
                        } label: {
                            Image(systemName: sub.isDone ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20))
                                .foregroundStyle(
                                    sub.isDone ?
                                    LinearGradient(
                                        colors: [theme.success, Color(red: 0.4, green: 0.8, blue: 0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ) :
                                    LinearGradient(
                                        colors: [theme.secondaryText, theme.tertiaryText],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .buttonStyle(.plain)

                        Text(sub.title)
                            .font(.system(size: 15, design: .rounded))
                            .strikethrough(sub.isDone)
                            .foregroundStyle(sub.isDone ? theme.tertiaryText : theme.primaryText)
                        Spacer()
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                store.deleteSubtask(sub.id, in: task.id)
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(theme.tertiaryText)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.leading, 8)
                }

                HStack(spacing: 12) {
                    Image(systemName: "plus.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(theme.secondaryText)
                    TextField("Add subtask…", text: $subtaskDraft)
                        .font(.system(size: 15, design: .rounded))
                        .foregroundStyle(theme.primaryText)
                        .textFieldStyle(.plain)
                        .onSubmit(addSubtask)
                }
                .padding(.leading, 8)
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
        }
        .padding(.top, 12)
    }

    private func addSubtask() {
        store.addSubtask(subtaskDraft, to: task.id)
        subtaskDraft = ""
    }
}
