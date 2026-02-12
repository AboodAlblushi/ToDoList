import Foundation

enum ToDoCategory: String, CaseIterable, Codable {
    case work = "Work"
    case personal = "Personal"
    case completed = "Completed"
}

struct ToDo: Equatable, Codable {
    let id: UUID
    var title: String
    var isComplete: Bool
    var dueDate: Date
    var notes: String?
    var category: ToDoCategory
}
