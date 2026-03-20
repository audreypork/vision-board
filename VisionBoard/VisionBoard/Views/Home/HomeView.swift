import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\QuarterBoard.year, order: .forward),
                  SortDescriptor(\QuarterBoard.quarterNumber, order: .forward)])
    private var boards: [QuarterBoard]

    @State private var selectedBoard: QuarterBoard?

    private var currentBoard: QuarterBoard? {
        boards.first { $0.status == .current }
    }

    private var nextBoard: QuarterBoard? {
        boards.first { $0.status == .next }
    }

    private var archivedBoards: [QuarterBoard] {
        boards.filter { $0.status == .archived }
            .sorted { ($0.year, $0.quarterNumber) > ($1.year, $1.quarterNumber) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.975, green: 0.970, blue: 0.960)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        headerView
                            .padding(.horizontal, VBSpacing.lg)
                            .padding(.top, VBSpacing.xl)
                            .padding(.bottom, VBSpacing.lg)

                        if let current = currentBoard {
                            sectionLabel("This Quarter")
                            NavigationLink(destination: QuarterBoardView(board: current)) {
                                QuarterCardView(board: current)
                                    .padding(.horizontal, VBSpacing.lg)
                            }
                            .buttonStyle(ScrapbookCardButtonStyle())
                        }

                        if let next = nextBoard {
                            sectionLabel("Coming Up")
                            NavigationLink(destination: QuarterBoardView(board: next)) {
                                QuarterCardView(board: next)
                                    .padding(.horizontal, VBSpacing.lg)
                            }
                            .buttonStyle(ScrapbookCardButtonStyle())
                        }

                        if !archivedBoards.isEmpty {
                            sectionLabel("Archive")
                            VStack(spacing: VBSpacing.sm) {
                                ForEach(archivedBoards) { board in
                                    NavigationLink(destination: QuarterBoardView(board: board)) {
                                        ArchivedQuarterRow(board: board)
                                            .padding(.horizontal, VBSpacing.lg)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }

                        Spacer(minLength: VBSpacing.xxxl)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }

    private var headerView: some View {
        VStack(alignment: .leading, spacing: VBSpacing.xs) {
            Text("Vision Board")
                .font(.vbLargeTitle)
                .foregroundStyle(Color(red: 0.18, green: 0.16, blue: 0.14))

            Text(yearLabel)
                .font(.vbCaption)
                .tracking(1.5)
                .foregroundStyle(Color(red: 0.55, green: 0.50, blue: 0.45))
                .textCase(.uppercase)
        }
    }

    private var yearLabel: String {
        let year = Calendar.current.component(.year, from: Date())
        return "Your \(year) chapters"
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.vbLabel)
            .tracking(1.5)
            .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.50))
            .padding(.horizontal, VBSpacing.lg)
            .padding(.top, VBSpacing.xl)
            .padding(.bottom, VBSpacing.sm)
    }
}

struct ScrapbookCardButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct ArchivedQuarterRow: View {
    let board: QuarterBoard

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(board.title)
                    .font(.vbBody)
                    .foregroundStyle(Color(red: 0.30, green: 0.27, blue: 0.24))

                Text(board.quarterLabel)
                    .font(.vbCaption)
                    .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.50))
            }

            Spacer()

            let itemCount = board.items.count
            if itemCount > 0 {
                Text("\(itemCount) \(itemCount == 1 ? "memory" : "memories")")
                    .font(.vbCaption)
                    .foregroundStyle(Color(red: 0.65, green: 0.60, blue: 0.55))
            }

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
}
