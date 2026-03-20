import SwiftUI

struct ItemCardView: View {
    @Bindable var item: BoardItem
    let categoryColor: Color
    let isEditMode: Bool
    let onEdit: () -> Void

    @State private var showCompleteAnimation = false
    @State private var isPressed = false

    private var loadedImage: UIImage? {
        guard let fileName = item.imageFileName else { return nil }
        return ImageStorage.load(fileName: fileName)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            cardBody

            if isEditMode {
                editButton
            }

            if item.isComplete {
                completedOverlay
            }
        }
        .onLongPressGesture(minimumDuration: 0.5, perform: {
            guard !isEditMode else { return }
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                showCompleteAnimation = true
                if item.isComplete {
                    item.markIncomplete()
                } else {
                    item.markComplete()
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                showCompleteAnimation = false
            }
            let impact = UIImpactFeedbackGenerator(style: .soft)
            impact.impactOccurred()
        })
        .overlay(
            showCompleteAnimation ? completeFlash : nil
        )
    }

    private var cardBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            imageSection
            textSection
        }
        .background(
            RoundedRectangle(cornerRadius: VBRadius.card)
                .fill(item.isComplete
                      ? Color.white.opacity(0.5)
                      : Color.white.opacity(0.92))
                .overlay(
                    RoundedRectangle(cornerRadius: VBRadius.card)
                        .stroke(
                            item.isComplete
                            ? categoryColor.opacity(0.3)
                            : Color.white.opacity(0.6),
                            lineWidth: 1
                        )
                )
        )
        .vbCardShadow()
        .opacity(item.isComplete ? 0.7 : 1.0)
    }

    @ViewBuilder
    private var imageSection: some View {
        if let image = loadedImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 110)
                .clipped()
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: VBRadius.card,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: VBRadius.card
                    )
                )
        } else {
            ZStack {
                Rectangle()
                    .fill(categoryColor.opacity(0.08))
                    .frame(height: 80)
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: VBRadius.card,
                            bottomLeadingRadius: 0,
                            bottomTrailingRadius: 0,
                            topTrailingRadius: VBRadius.card
                        )
                    )
                Image(systemName: "photo")
                    .font(.system(size: 20))
                    .foregroundStyle(categoryColor.opacity(0.3))
            }
        }
    }

    private var textSection: some View {
        VStack(alignment: .leading, spacing: VBSpacing.xxs) {
            Text(item.heading)
                .font(.system(size: 13, weight: .medium, design: .default))
                .foregroundStyle(item.isComplete
                                 ? Color(red: 0.55, green: 0.50, blue: 0.47)
                                 : Color(red: 0.20, green: 0.18, blue: 0.16))
                .lineLimit(2)
                .strikethrough(item.isComplete, color: categoryColor.opacity(0.5))

            if !item.itemDescription.isEmpty {
                Text(item.itemDescription)
                    .font(.system(size: 11, weight: .regular, design: .default))
                    .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.52))
                    .lineLimit(2)
            }
        }
        .padding(.horizontal, VBSpacing.xs)
        .padding(.vertical, VBSpacing.xs)
    }

    private var editButton: some View {
        Button(action: onEdit) {
            Image(systemName: "pencil.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(Color.white, Color(red: 0.50, green: 0.46, blue: 0.42))
                .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
        }
        .padding(VBSpacing.xxs)
    }

    private var completedOverlay: some View {
        VStack {
            HStack {
                Spacer()
                ZStack {
                    Circle()
                        .fill(categoryColor)
                        .frame(width: 22, height: 22)
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(VBSpacing.xs)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var completeFlash: some View {
        RoundedRectangle(cornerRadius: VBRadius.card)
            .fill(categoryColor.opacity(0.15))
            .allowsHitTesting(false)
            .transition(.opacity)
    }
}
