import Foundation
import SwiftData

enum QuarterStatus: String, Codable {
    case current = "current"
    case next = "next"
    case archived = "archived"
}

@Model
final class QuarterBoard {
    @Attribute(.unique) var id: UUID
    var year: Int
    var quarterNumber: Int
    var status: QuarterStatus
    var memorableQuarterText: String
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \BoardCategory.board)
    var categories: [BoardCategory]

    @Relationship(deleteRule: .cascade, inverse: \BoardItem.board)
    var items: [BoardItem]

    init(
        year: Int,
        quarterNumber: Int,
        status: QuarterStatus = .next,
        memorableQuarterText: String = ""
    ) {
        self.id = UUID()
        self.year = year
        self.quarterNumber = quarterNumber
        self.status = status
        self.memorableQuarterText = memorableQuarterText
        self.createdAt = Date()
        self.updatedAt = Date()
        self.categories = []
        self.items = []
    }

    var title: String {
        "Q\(quarterNumber) \(year)"
    }

    var quarterLabel: String {
        switch quarterNumber {
        case 1: return "January – March"
        case 2: return "April – June"
        case 3: return "July – September"
        case 4: return "October – December"
        default: return ""
        }
    }

    var seasonLabel: String {
        switch quarterNumber {
        case 1: return "New Year"
        case 2: return "Spring"
        case 3: return "Summer"
        case 4: return "Autumn"
        default: return ""
        }
    }

    var isActive: Bool {
        status == .current || status == .next
    }
}
