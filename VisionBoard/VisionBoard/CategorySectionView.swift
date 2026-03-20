import SwiftUI

struct CategorySectionView: View {
    let category: BoardCategory
    let isEditMode: Bool
    let onAddItem: () -> Void
    let onEditItem: (BoardItem) -> Void

    private var categoryType: CategoryType {
        category.categoryType
    }

    private var sortedItems: [BoardItem] {
        category.sortedItems
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VBSpacing.md) {
            categoryHeader

            if sortedItems.isEmpty {
                emptyState
            } else {
                itemsGrid
            }

            if isEditMode {
                addButton
            }
        }
        .padding(VBSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: VBRadius.lg)
                .fill(categoryType.softColor.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: VBRadius.lg)
                        .stroke(categoryType.color.opacity(0.2), lineWidth: 0.5)
                )
        )
    }

    private var categoryHeader: some View {
        HStack(spacing: VBSpacing.xs) {
            Image(systemName: categoryType.icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(categoryType.color)

            Text(category.name.uppercased())
                .font(.vbLabel)
                .tracking(1.2)
                .foregroundStyle(categoryType.color)

            Spacer()

            if !sortedItems.isEmpty {
                let completed = sortedItems.filter(\.isComplete).count
                Text("\(completed)/\(sortedItems.count)")
                    .font(.vbCaption)
                    .foregroundStyle(categoryType.color.opacity(0.7))
            }
        }
    }

    private var emptyState: some View {
        Group {
            if isEditMode {
                HStack {
                    Text("Tap + to add your first item")
                        .font(.vbCaption)
                        .foregroundStyle(categoryType.color.opacity(0.6))
                        .italic()
                    Spacer()
                }
                .padding(.vertical, VBSpacing.xs)
            } else {
                HStack {
                    Text("Nothing here yet")
                        .font(.vbCaption)
                        .foregroundStyle(categoryType.color.opacity(0.5))
                        .italic()
                    Spacer()
                }
                .padding(.vertical, VBSpacing.sm)
            }
        }
    }

    private var itemsGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: VBSpacing.sm),
                GridItem(.flexible(), spacing: VBSpacing.sm)
            ],
            spacing: VBSpacing.sm
        ) {
            ForEach(sortedItems) { item in
                ItemCardView(
                    item: item,
                    categoryColor: categoryType.color,
                    isEditMode: isEditMode,
                    onEdit: { onEditItem(item) }
                )
            }
        }
    }

    private var addButton: some View {
        Button(action: onAddItem) {
            HStack(spacing: VBSpacing.xxs) {
                Image(systemName: "plus")
                    .font(.system(size: 12, weight: .medium))
                Text("Add")
                    .font(.vbCaption)
            }
            .foregroundStyle(categoryType.color)
            .padding(.horizontal, VBSpacing.sm)
            .padding(.vertical, VBSpacing.xxs)
            .background(
                Capsule()
                    .fill(categoryType.color.opacity(0.12))
            )
        }
        .padding(.top, VBSpacing.xxs)
    }
}
