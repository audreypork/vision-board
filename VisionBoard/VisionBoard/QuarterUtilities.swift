import Foundation
import SwiftData

enum QuarterUtilities {
    static func currentQuarterNumber() -> Int {
        let month = Calendar.current.component(.month, from: Date())
        return (month - 1) / 3 + 1
    }

    static func currentYear() -> Int {
        Calendar.current.component(.year, from: Date())
    }

    static func nextQuarter(from quarter: Int, year: Int) -> (quarter: Int, year: Int) {
        if quarter == 4 {
            return (1, year + 1)
        } else {
            return (quarter + 1, year)
        }
    }

    static func ensureCurrentAndNextQuarterExist(context: ModelContext) {
        let currentQ = currentQuarterNumber()
        let currentY = currentYear()
        let (nextQ, nextY) = nextQuarter(from: currentQ, year: currentY)

        let descriptor = FetchDescriptor<QuarterBoard>()
        let boards = (try? context.fetch(descriptor)) ?? []

        // Sync statuses
        for board in boards {
            let isCurrent = board.year == currentY && board.quarterNumber == currentQ
            let isNext = board.year == nextY && board.quarterNumber == nextQ
            if isCurrent && board.status != .current {
                board.status = .current
            } else if isNext && board.status != .next {
                board.status = .next
            } else if !isCurrent && !isNext && board.status != .archived {
                board.status = .archived
            }
        }

        // Create current quarter board if missing
        let hasCurrent = boards.contains { $0.year == currentY && $0.quarterNumber == currentQ }
        if !hasCurrent {
            let board = QuarterBoard(year: currentY, quarterNumber: currentQ, status: .current)
            context.insert(board)
            insertDefaultCategories(for: board, context: context)
        }

        // Create next quarter board if missing
        let hasNext = boards.contains { $0.year == nextY && $0.quarterNumber == nextQ }
        if !hasNext {
            let board = QuarterBoard(year: nextY, quarterNumber: nextQ, status: .next)
            context.insert(board)
            insertDefaultCategories(for: board, context: context)
        }

        try? context.save()
    }

    static func insertDefaultCategories(for board: QuarterBoard, context: ModelContext) {
        for type in CategoryType.allCases.sorted(by: { $0.defaultOrder < $1.defaultOrder }) {
            let category = BoardCategory(boardId: board.id, type: type)
            category.board = board
            context.insert(category)
        }
    }
}
