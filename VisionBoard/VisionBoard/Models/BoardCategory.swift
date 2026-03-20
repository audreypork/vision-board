import Foundation
import SwiftData

enum CategoryType: String, Codable, CaseIterable {
    case finance = "Finance"
    case relationships = "Relationships"
    case projects = "Projects"
    case work = "Work"
    case health = "Health"

    var icon: String {
        switch self {
        case .finance: return "leaf.fill"
        case .relationships: return "heart.fill"
        case .projects: return "sparkles"
        case .work: return "briefcase.fill"
        case .health: return "figure.walk"
        }
    }

    var accentColorName: String {
        switch self {
        case .finance: return "CategoryFinance"
        case .relationships: return "CategoryRelationships"
        case .projects: return "CategoryProjects"
        case .work: return "CategoryWork"
        case .health: return "CategoryHealth"
        }
    }

    var defaultOrder: Int {
        switch self {
        case .finance: return 0
        case .relationships: return 1
        case .projects: return 2
        case .work: return 3
        case .health: return 4
        }
    }
}

@Model
final class BoardCategory {
    @Attribute(.unique) var id: UUID
    var boardId: UUID
    var name: String
    var order: Int
    var createdAt: Date

    var board: QuarterBoard?

    @Relationship(deleteRule: .cascade, inverse: \BoardItem.category)
    var items: [BoardItem]

    init(boardId: UUID, type: CategoryType) {
        self.id = UUID()
        self.boardId = boardId
        self.name = type.rawValue
        self.order = type.defaultOrder
        self.createdAt = Date()
        self.items = []
    }

    var categoryType: CategoryType {
        CategoryType(rawValue: name) ?? .projects
    }

    var sortedItems: [BoardItem] {
        items.sorted { $0.createdAt < $1.createdAt }
    }
}
