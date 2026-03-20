import Foundation
import SwiftData
import Combine

// HomeViewModel is intentionally lightweight.
// Business logic for quarter management lives in QuarterUtilities.
// SwiftData @Query in HomeView handles reactive data updates automatically.
@Observable
final class HomeViewModel {
    var selectedQuarterBoard: QuarterBoard?

    func selectBoard(_ board: QuarterBoard) {
        selectedQuarterBoard = board
    }
}
