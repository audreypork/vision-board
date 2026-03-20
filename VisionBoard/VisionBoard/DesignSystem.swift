import SwiftUI

// MARK: - Color Palette

extension Color {
    // Backgrounds
    static let vbBackground = Color("VBBackground")
    static let vbSurface = Color("VBSurface")
    static let vbSurfaceElevated = Color("VBSurfaceElevated")

    // Text
    static let vbText = Color("VBText")
    static let vbTextSecondary = Color("VBTextSecondary")
    static let vbTextTertiary = Color("VBTextTertiary")

    // Accent
    static let vbAccent = Color("VBAccent")
    static let vbAccentSoft = Color("VBAccentSoft")

    // Category accents (fallback to system colors if asset not found)
    static let categoryFinance = Color("CategoryFinance")
    static let categoryRelationships = Color("CategoryRelationships")
    static let categoryProjects = Color("CategoryProjects")
    static let categoryWork = Color("CategoryWork")
    static let categoryHealth = Color("CategoryHealth")
}

// MARK: - Typography

extension Font {
    static let vbLargeTitle = Font.system(size: 34, weight: .light, design: .serif)
    static let vbTitle = Font.system(size: 24, weight: .light, design: .serif)
    static let vbTitle2 = Font.system(size: 20, weight: .regular, design: .serif)
    static let vbHeadline = Font.system(size: 17, weight: .semibold, design: .default)
    static let vbBody = Font.system(size: 16, weight: .regular, design: .default)
    static let vbBodySerif = Font.system(size: 16, weight: .regular, design: .serif)
    static let vbCaption = Font.system(size: 12, weight: .regular, design: .default)
    static let vbLabel = Font.system(size: 11, weight: .medium, design: .default)
}

// MARK: - Spacing

enum VBSpacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let xxxl: CGFloat = 64
}

// MARK: - Corner Radius

enum VBRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let card: CGFloat = 14
}

// MARK: - Shadows

extension View {
    func vbCardShadow() -> some View {
        self.shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
            .shadow(color: .black.opacity(0.03), radius: 2, x: 0, y: 1)
    }

    func vbLiftedShadow() -> some View {
        self.shadow(color: .black.opacity(0.10), radius: 20, x: 0, y: 8)
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// MARK: - Category Color

extension CategoryType {
    var color: Color {
        switch self {
        case .finance: return Color(red: 0.6, green: 0.75, blue: 0.65)
        case .relationships: return Color(red: 0.85, green: 0.65, blue: 0.65)
        case .projects: return Color(red: 0.65, green: 0.70, blue: 0.85)
        case .work: return Color(red: 0.80, green: 0.72, blue: 0.58)
        case .health: return Color(red: 0.65, green: 0.78, blue: 0.78)
        }
    }

    var softColor: Color {
        color.opacity(0.15)
    }
}

// MARK: - Reusable Components

struct VBDivider: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.06))
            .frame(height: 1)
    }
}

struct VBChip: View {
    let label: String
    let color: Color

    var body: some View {
        Text(label.uppercased())
            .font(.vbLabel)
            .tracking(0.8)
            .foregroundStyle(color)
            .padding(.horizontal, VBSpacing.xs)
            .padding(.vertical, VBSpacing.xxs)
            .background(color.opacity(0.12), in: Capsule())
    }
}

struct VBSectionHeader: View {
    let title: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: VBSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(color)
            Text(title.uppercased())
                .font(.vbLabel)
                .tracking(1.2)
                .foregroundStyle(color)
            Spacer()
        }
    }
}

struct ScrapbookPaperBackground: View {
    var body: some View {
        ZStack {
            Color(red: 0.975, green: 0.970, blue: 0.960)

            // Subtle texture lines
            VStack(spacing: 28) {
                ForEach(0..<40, id: \.self) { _ in
                    Rectangle()
                        .fill(Color(red: 0.88, green: 0.85, blue: 0.80).opacity(0.25))
                        .frame(height: 0.5)
                }
            }
        }
    }
}
