import SwiftUI
import SwiftData

struct QuarterBoardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var board: QuarterBoard

    @State private var isEditMode = false
    @State private var showAddItem = false
    @State private var selectedCategoryForAdd: BoardCategory?
    @State private var editingItem: BoardItem?
    @State private var reflectionExpanded = true

    private var sortedCategories: [BoardCategory] {
        board.categories.sorted { $0.order < $1.order }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            backgroundView

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    boardHeader
                        .padding(.horizontal, VBSpacing.lg)
                        .padding(.top, VBSpacing.lg)

                    VBDivider()
                        .padding(.horizontal, VBSpacing.lg)
                        .padding(.vertical, VBSpacing.lg)

                    ReflectionPromptView(
                        text: $board.memorableQuarterText,
                        isEditable: isEditMode || board.status != .archived
                    )
                    .padding(.horizontal, VBSpacing.lg)

                    if !sortedCategories.isEmpty {
                        VStack(spacing: VBSpacing.xl) {
                            ForEach(sortedCategories) { category in
                                CategorySectionView(
                                    category: category,
                                    isEditMode: isEditMode,
                                    onAddItem: {
                                        selectedCategoryForAdd = category
                                        showAddItem = true
                                    },
                                    onEditItem: { item in
                                        editingItem = item
                                    }
                                )
                            }
                        }
                        .padding(.top, VBSpacing.xl)
                        .padding(.horizontal, VBSpacing.lg)
                    }

                    Spacer(minLength: VBSpacing.xxxl + 80)
                }
            }

            if board.isActive {
                editModeToggle
                    .padding(.bottom, VBSpacing.lg)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(board.title)
                    .font(.vbHeadline)
                    .foregroundStyle(Color(red: 0.25, green: 0.22, blue: 0.19))
            }
        }
        .toolbarBackground(Color(red: 0.975, green: 0.970, blue: 0.960).opacity(0.95), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .sheet(isPresented: $showAddItem) {
            if let category = selectedCategoryForAdd {
                AddItemView(board: board, category: category)
            }
        }
        .sheet(item: $editingItem) { item in
            EditItemView(item: item)
        }
    }

    private var backgroundView: some View {
        Color(red: 0.975, green: 0.970, blue: 0.960)
            .ignoresSafeArea()
    }

    private var boardHeader: some View {
        VStack(alignment: .leading, spacing: VBSpacing.xs) {
            HStack {
                VStack(alignment: .leading, spacing: VBSpacing.xxs) {
                    statusChip
                    Text(board.quarterLabel)
                        .font(.vbCaption)
                        .tracking(0.5)
                        .foregroundStyle(Color(red: 0.55, green: 0.50, blue: 0.46))
                }
                Spacer()
                seasonGlyph
            }
        }
    }

    private var statusChip: some View {
        let (label, color) = statusInfo
        return VBChip(label: label, color: color)
    }

    private var statusInfo: (String, Color) {
        switch board.status {
        case .current: return ("Current Quarter", Color(red: 0.35, green: 0.52, blue: 0.42))
        case .next: return ("Next Quarter", Color(red: 0.40, green: 0.45, blue: 0.65))
        case .archived: return ("Archived", Color(red: 0.55, green: 0.50, blue: 0.48))
        }
    }

    private var seasonGlyph: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.92, green: 0.88, blue: 0.82))
                .frame(width: 44, height: 44)
            Text(seasonEmoji)
                .font(.system(size: 20))
        }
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

    private var editModeToggle: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isEditMode.toggle()
            }
        } label: {
            HStack(spacing: VBSpacing.xs) {
                Image(systemName: isEditMode ? "checkmark" : "pencil")
                    .font(.system(size: 14, weight: .medium))
                Text(isEditMode ? "Done" : "Edit Board")
                    .font(.vbBody)
            }
            .foregroundStyle(isEditMode ? Color.white : Color(red: 0.25, green: 0.22, blue: 0.19))
            .padding(.horizontal, VBSpacing.lg)
            .padding(.vertical, VBSpacing.sm)
            .background(
                Capsule()
                    .fill(isEditMode
                          ? Color(red: 0.35, green: 0.52, blue: 0.42)
                          : Color.white.opacity(0.95))
                    .vbCardShadow()
            )
        }
    }
}
