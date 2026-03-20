import SwiftUI

struct QuarterCardView: View {
    let board: QuarterBoard

    private var itemCount: Int { board.items.count }
    private var completedCount: Int { board.items.filter(\.isComplete).count }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Card background
            RoundedRectangle(cornerRadius: VBRadius.xl)
                .fill(cardGradient)
                .frame(height: 200)
                .overlay(
                    RoundedRectangle(cornerRadius: VBRadius.xl)
                        .stroke(Color.white.opacity(0.5), lineWidth: 1)
                )

            // Decorative corner element
            VStack {
                HStack {
                    Spacer()
                    decorativeCorner
                        .padding(.top, VBSpacing.lg)
                        .padding(.trailing, VBSpacing.lg)
                }
                Spacer()
            }

            // Content
            VStack(alignment: .leading, spacing: VBSpacing.xs) {
                statusPill
                    .padding(.bottom, VBSpacing.xxs)

                Text(board.title)
                    .font(.vbTitle)
                    .foregroundStyle(Color(red: 0.18, green: 0.16, blue: 0.14))

                Text(board.quarterLabel)
                    .font(.vbCaption)
                    .tracking(0.5)
                    .foregroundStyle(Color(red: 0.40, green: 0.36, blue: 0.32))

                if itemCount > 0 {
                    Spacer().frame(height: VBSpacing.xxs)
                    HStack(spacing: VBSpacing.xxs) {
                        ForEach(0..<min(itemCount, 12), id: \.self) { i in
                            Circle()
                                .fill(i < completedCount
                                      ? Color(red: 0.40, green: 0.50, blue: 0.44)
                                      : Color(red: 0.70, green: 0.65, blue: 0.60).opacity(0.5))
                                .frame(width: 5, height: 5)
                        }
                    }
                }
            }
            .padding(VBSpacing.lg)
        }
        .vbCardShadow()
    }

    private var cardGradient: LinearGradient {
        switch board.status {
        case .current:
            return LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.92, blue: 0.87),
                    Color(red: 0.90, green: 0.88, blue: 0.84)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .next:
            return LinearGradient(
                colors: [
                    Color(red: 0.92, green: 0.94, blue: 0.96),
                    Color(red: 0.88, green: 0.90, blue: 0.93)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .archived:
            return LinearGradient(
                colors: [
                    Color(red: 0.88, green: 0.86, blue: 0.84),
                    Color(red: 0.84, green: 0.82, blue: 0.80)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var statusPill: some View {
        Text(statusText.uppercased())
            .font(.vbLabel)
            .tracking(1.0)
            .foregroundStyle(statusColor)
            .padding(.horizontal, VBSpacing.xs)
            .padding(.vertical, 3)
            .background(statusColor.opacity(0.12), in: Capsule())
    }

    private var statusText: String {
        switch board.status {
        case .current: return "Now"
        case .next: return "Next"
        case .archived: return "Archived"
        }
    }

    private var statusColor: Color {
        switch board.status {
        case .current: return Color(red: 0.40, green: 0.50, blue: 0.44)
        case .next: return Color(red: 0.45, green: 0.50, blue: 0.65)
        case .archived: return Color(red: 0.55, green: 0.50, blue: 0.48)
        }
    }

    private var decorativeCorner: some View {
        ZStack {
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 48, height: 48)
            Text(board.seasonLabel.prefix(1))
                .font(.system(size: 22))
        }
    }
}
