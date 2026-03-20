import SwiftUI
import SwiftData

// ArchiveView shows all past quarter boards in a timeline-style list.
// This is accessed from HomeView via NavigationLink.
struct ArchiveView: View {
    @Query(
        filter: #Predicate<QuarterBoard> { $0.status == .archived },
        sort: [
            SortDescriptor(\QuarterBoard.year, order: .reverse),
            SortDescriptor(\QuarterBoard.quarterNumber, order: .reverse)
        ]
    )
    private var archivedBoards: [QuarterBoard]

    var body: some View {
        ZStack {
            Color(red: 0.975, green: 0.970, blue: 0.960)
                .ignoresSafeArea()

            if archivedBoards.isEmpty {
                emptyState
            } else {
                ScrollView {
                    LazyVStack(spacing: VBSpacing.sm) {
                        ForEach(archivedBoards) { board in
                            NavigationLink(destination: QuarterBoardView(board: board)) {
                                ArchiveBoardRow(board: board)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, VBSpacing.lg)
                    .padding(.vertical, VBSpacing.lg)
                }
            }
        }
        .navigationTitle("Archive")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(red: 0.975, green: 0.970, blue: 0.960).opacity(0.95), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    private var emptyState: some View {
        VStack(spacing: VBSpacing.md) {
            Image(systemName: "archivebox")
                .font(.system(size: 36))
                .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.60))
            Text("No archived quarters yet")
                .font(.vbBody)
                .foregroundStyle(Color(red: 0.55, green: 0.50, blue: 0.46))
            Text("Completed quarters will appear here")
                .font(.vbCaption)
                .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.62))
        }
    }
}

struct ArchiveBoardRow: View {
    let board: QuarterBoard

    private var itemCount: Int { board.items.count }
    private var completedCount: Int { board.items.filter(\.isComplete).count }

    var body: some View {
        HStack(spacing: VBSpacing.md) {
            // Season glyph
            ZStack {
                RoundedRectangle(cornerRadius: VBRadius.sm)
                    .fill(Color(red: 0.92, green: 0.88, blue: 0.82))
                    .frame(width: 48, height: 48)
                Text(seasonEmoji)
                    .font(.system(size: 22))
            }

            VStack(alignment: .leading, spacing: VBSpacing.xxs) {
                Text(board.title)
                    .font(.vbBody)
                    .foregroundStyle(Color(red: 0.25, green: 0.22, blue: 0.19))

                Text(board.quarterLabel)
                    .font(.vbCaption)
                    .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.50))

                if itemCount > 0 {
                    Text("\(completedCount) of \(itemCount) completed")
                        .font(.vbCaption)
                        .foregroundStyle(Color(red: 0.65, green: 0.60, blue: 0.55))
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color(red: 0.75, green: 0.70, blue: 0.65))
        }
        .padding(VBSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: VBRadius.md)
                .fill(Color.white.opacity(0.7))
                .vbCardShadow()
        )
    }

    private var seasonEmoji: String {
        switch board.quarterNumber {
        case 1: return "❄️"
        case 2: return "🌸"
        case 3: return "☀️"
        case 4: return "🍂"
        default: return "✨"
        }
    }
}
