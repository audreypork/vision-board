import Foundation
import SwiftData

@Model
final class BoardItem {
    @Attribute(.unique) var id: UUID
    var boardId: UUID
    var categoryId: UUID
    var heading: String
    var itemDescription: String
    var imageFileName: String?
    var isComplete: Bool
    var completedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    var board: QuarterBoard?
    var category: BoardCategory?

    init(
        boardId: UUID,
        categoryId: UUID,
        heading: String,
        itemDescription: String,
        imageFileName: String? = nil
    ) {
        self.id = UUID()
        self.boardId = boardId
        self.categoryId = categoryId
        self.heading = heading
        self.itemDescription = itemDescription
        self.imageFileName = imageFileName
        self.isComplete = false
        self.completedAt = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }

    func markComplete() {
        isComplete = true
        completedAt = Date()
        updatedAt = Date()
    }

    func markIncomplete() {
        isComplete = false
        completedAt = nil
        updatedAt = Date()
    }
}
