import Foundation

struct Folder: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
}

struct Subtask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isDone: Bool = false
}

struct TaskItem: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var folderID: UUID
    var isDone: Bool = false
    var createdAt: Date = Date()
    var completedAt: Date? = nil
    var notes: String = ""
    var subtasks: [Subtask] = []
}
