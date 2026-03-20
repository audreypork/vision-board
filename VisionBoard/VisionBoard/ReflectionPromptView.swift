import SwiftUI

struct ReflectionPromptView: View {
    @Binding var text: String
    let isEditable: Bool

    @FocusState private var isFocused: Bool
    @State private var isExpanded = true

    private let prompt = "What would make this quarter memorable?"

    var body: some View {
        VStack(alignment: .leading, spacing: VBSpacing.sm) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: VBSpacing.xs) {
                    Text(prompt)
                        .font(.vbBodySerif)
                        .foregroundStyle(Color(red: 0.35, green: 0.32, blue: 0.28))
                        .multilineTextAlignment(.leading)

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color(red: 0.65, green: 0.60, blue: 0.55))
                }
            }
            .buttonStyle(PlainButtonStyle())

            if isExpanded {
                if isEditable {
                    ZStack(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("Write your intention for this quarter...")
                                .font(.vbBody)
                                .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.60))
                                .padding(.top, VBSpacing.xxs)
                                .allowsHitTesting(false)
                        }

                        TextEditor(text: $text)
                            .font(.vbBody)
                            .foregroundStyle(Color(red: 0.25, green: 0.22, blue: 0.19))
                            .frame(minHeight: 80)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .focused($isFocused)
                    }
                    .padding(VBSpacing.sm)
                    .background(
                        RoundedRectangle(cornerRadius: VBRadius.md)
                            .fill(Color.white.opacity(isFocused ? 0.9 : 0.6))
                            .overlay(
                                RoundedRectangle(cornerRadius: VBRadius.md)
                                    .stroke(
                                        isFocused
                                        ? Color(red: 0.65, green: 0.58, blue: 0.50).opacity(0.4)
                                        : Color.clear,
                                        lineWidth: 1
                                    )
                            )
                    )
                    .animation(.easeInOut(duration: 0.2), value: isFocused)
                } else {
                    if text.isEmpty {
                        Text("No reflection written for this quarter.")
                            .font(.vbBody)
                            .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.60))
                            .italic()
                    } else {
                        Text(text)
                            .font(.vbBodySerif)
                            .foregroundStyle(Color(red: 0.30, green: 0.27, blue: 0.24))
                            .lineSpacing(5)
                            .padding(VBSpacing.sm)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: VBRadius.md)
                                    .fill(Color.white.opacity(0.6))
                            )
                    }
                }
            }
        }
        .padding(VBSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: VBRadius.lg)
                .fill(Color(red: 0.96, green: 0.94, blue: 0.90).opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: VBRadius.lg)
                        .stroke(Color(red: 0.88, green: 0.84, blue: 0.78), lineWidth: 0.5)
                )
        )
    }
}
