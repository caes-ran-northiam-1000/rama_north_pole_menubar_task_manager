import Foundation
import SwiftUI

struct AppData: Codable {
    var folders: [Folder]
    var tasks: [TaskItem]
    var selectedFolderID: UUID?
}

@MainActor
final class TaskStore: ObservableObject {
    @Published var folders: [Folder] { didSet { save() } }
    @Published var tasks: [TaskItem] { didSet { save() } }
    @Published var selectedFolderID: UUID? { didSet { save() } }
    @Published var showCompleted: Bool = false

    private let fileURL: URL

    init() {
        let support = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("com.ramanorthpolemenubartaskmanager.rama", isDirectory: true)
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        fileURL = support.appendingPathComponent("data.json")

        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(AppData.self, from: data),
           !decoded.folders.isEmpty {
            folders = decoded.folders
            tasks = decoded.tasks
            selectedFolderID = decoded.selectedFolderID ?? decoded.folders[0].id
        } else {
            let fallback = Folder(name: "Default")
            folders = [fallback]
            tasks = []
            selectedFolderID = fallback.id
        }
    }

    // MARK: Derived data

    var currentFolder: Folder? {
        folders.first { $0.id == selectedFolderID }
    }

    var folderTasks: [TaskItem] {
        tasks.filter { $0.folderID == selectedFolderID }
    }

    var openTasks: [TaskItem] {
        folderTasks.filter { !$0.isDone }
    }

    var completedTasks: [TaskItem] {
        folderTasks
            .filter { $0.isDone }
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    var visibleTasks: [TaskItem] {
        showCompleted ? completedTasks : openTasks
    }

    // MARK: Folders

    func addFolder(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let folder = Folder(name: trimmed)
        folders.append(folder)
        selectedFolderID = folder.id
    }

    func deleteFolder(_ id: UUID) {
        guard folders.count > 1 else { return }
        folders.removeAll { $0.id == id }
        tasks.removeAll { $0.folderID == id }
        if selectedFolderID == id {
            selectedFolderID = folders.first?.id
        }
    }

    // MARK: Tasks

    func addTask(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let folderID = selectedFolderID else { return }
        tasks.append(TaskItem(title: trimmed, folderID: folderID))
    }

    func toggleTask(_ id: UUID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].isDone.toggle()
        tasks[i].completedAt = tasks[i].isDone ? Date() : nil
    }

    func deleteTask(_ id: UUID) {
        tasks.removeAll { $0.id == id }
    }

    func clearCompleted() {
        let ids = Set(completedTasks.map(\.id))
        tasks.removeAll { ids.contains($0.id) }
    }

    func setNotes(_ notes: String, for id: UUID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].notes = notes
    }

    func updateTaskTitle(_ title: String, for id: UUID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].title = title
    }

    // MARK: Subtasks

    func addSubtask(_ title: String, to id: UUID) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].subtasks.append(Subtask(title: trimmed))
    }

    func toggleSubtask(_ subID: UUID, in id: UUID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }),
              let j = tasks[i].subtasks.firstIndex(where: { $0.id == subID }) else { return }
        tasks[i].subtasks[j].isDone.toggle()
    }

    func deleteSubtask(_ subID: UUID, in id: UUID) {
        guard let i = tasks.firstIndex(where: { $0.id == id }) else { return }
        tasks[i].subtasks.removeAll { $0.id == subID }
    }

    // MARK: Persistence

    private func save() {
        let payload = AppData(folders: folders, tasks: tasks, selectedFolderID: selectedFolderID)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    // MARK: Export / Import

    func exportData() throws -> Data {
        let payload = AppData(folders: folders, tasks: tasks, selectedFolderID: selectedFolderID)
        return try JSONEncoder().encode(payload)
    }

    func importData(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let imported = try JSONDecoder().decode(AppData.self, from: data)

        // Merge folders - add new ones, ignore duplicates by name
        let existingFolderNames = Set(folders.map { $0.name })
        for folder in imported.folders {
            if !existingFolderNames.contains(folder.name) {
                folders.append(folder)
            }
        }

        // Map imported folder IDs to new local IDs
        var folderIDMap: [UUID: UUID] = [:]
        for folder in imported.folders {
            if let existing = folders.first(where: { $0.name == folder.name }) {
                folderIDMap[folder.id] = existing.id
            }
        }

        // Merge tasks - remap folder IDs and add new tasks
        for task in imported.tasks {
            let remappedID = folderIDMap[task.folderID] ?? task.folderID

            // Check if task already exists (by title and folder)
            let alreadyExists = tasks.contains { $0.title == task.title && $0.folderID == remappedID }

            if !alreadyExists {
                var newTask = task
                newTask.folderID = remappedID
                tasks.append(newTask)
            }
        }

        // If no folder was selected or it doesn't exist, select the first one
        if selectedFolderID == nil || !folders.contains(where: { $0.id == selectedFolderID }) {
            selectedFolderID = folders.first?.id
        }

        save()
    }
}
