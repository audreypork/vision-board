import Foundation
import SwiftData

// QuarterBoardViewModel supplements the board view with
// edit state and item management helpers.
@Observable
final class QuarterBoardViewModel {
    var isEditMode = false
    var selectedCategoryForAdd: BoardCategory?
    var editingItem: BoardItem?

    func toggleEditMode() {
        isEditMode.toggle()
    }

    func beginAddItem(to category: BoardCategory) {
        selectedCategoryForAdd = category
    }

    func beginEditItem(_ item: BoardItem) {
        editingItem = item
    }

    func clearSelection() {
        selectedCategoryForAdd = nil
        editingItem = nil
    }
}
