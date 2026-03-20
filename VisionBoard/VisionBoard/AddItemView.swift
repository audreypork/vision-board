import SwiftUI
import PhotosUI
import SwiftData

struct AddItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let board: QuarterBoard
    let category: BoardCategory

    @State private var heading = ""
    @State private var description = ""
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var isSaving = false
    @State private var showImagePicker = false

    @FocusState private var focusedField: Field?

    enum Field { case heading, description }

    private var canSave: Bool {
        !heading.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.975, green: 0.970, blue: 0.960)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: VBSpacing.lg) {
                        imagePicker
                        fieldsSection
                        categoryBadge
                        Spacer(minLength: VBSpacing.xxl)
                    }
                    .padding(.horizontal, VBSpacing.lg)
                    .padding(.top, VBSpacing.lg)
                }
            }
            .navigationTitle("New Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(red: 0.45, green: 0.40, blue: 0.37))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        saveItem()
                    }
                    .font(.vbHeadline)
                    .foregroundStyle(canSave
                                     ? Color(red: 0.35, green: 0.52, blue: 0.42)
                                     : Color(red: 0.70, green: 0.65, blue: 0.62))
                    .disabled(!canSave || isSaving)
                }
            }
            .toolbarBackground(Color(red: 0.975, green: 0.970, blue: 0.960).opacity(0.95), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }

    private var imagePicker: some View {
        PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
            ZStack {
                RoundedRectangle(cornerRadius: VBRadius.lg)
                    .fill(Color.white.opacity(0.7))
                    .frame(height: 220)
                    .overlay(
                        RoundedRectangle(cornerRadius: VBRadius.lg)
                            .stroke(
                                Color(red: 0.82, green: 0.78, blue: 0.73),
                                style: StrokeStyle(lineWidth: 1, dash: [6, 4])
                            )
                    )

                if let image = selectedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 220)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: VBRadius.lg))
                } else {
                    VStack(spacing: VBSpacing.sm) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 32))
                            .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.60))

                        Text("Choose a photo")
                            .font(.vbBody)
                            .foregroundStyle(Color(red: 0.55, green: 0.50, blue: 0.46))

                        Text("From your library")
                            .font(.vbCaption)
                            .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.62))
                    }
                }
            }
        }
        .onChange(of: selectedPhotoItem) { _, newItem in
            Task {
                guard let newItem else { return }
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    await MainActor.run {
                        selectedImage = image
                    }
                }
            }
        }
    }

    private var fieldsSection: some View {
        VStack(spacing: VBSpacing.sm) {
            // Heading field
            VStack(alignment: .leading, spacing: VBSpacing.xxs) {
                Text("HEADING")
                    .font(.vbLabel)
                    .tracking(1.0)
                    .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.50))

                TextField("Give this a title...", text: $heading)
                    .font(.vbBody)
                    .foregroundStyle(Color(red: 0.20, green: 0.18, blue: 0.16))
                    .focused($focusedField, equals: .heading)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .description }
                    .padding(VBSpacing.md)
                    .background(
                        RoundedRectangle(cornerRadius: VBRadius.md)
                            .fill(Color.white.opacity(focusedField == .heading ? 0.95 : 0.75))
                    )
            }

            // Description field
            VStack(alignment: .leading, spacing: VBSpacing.xxs) {
                Text("DESCRIPTION")
                    .font(.vbLabel)
                    .tracking(1.0)
                    .foregroundStyle(Color(red: 0.60, green: 0.55, blue: 0.50))

                ZStack(alignment: .topLeading) {
                    if description.isEmpty {
                        Text("What does this mean to you?")
                            .font(.vbBody)
                            .foregroundStyle(Color(red: 0.72, green: 0.67, blue: 0.63))
                            .padding(.top, VBSpacing.xxs)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $description)
                        .font(.vbBody)
                        .foregroundStyle(Color(red: 0.20, green: 0.18, blue: 0.16))
                        .frame(minHeight: 90)
                        .scrollContentBackground(.hidden)
                        .focused($focusedField, equals: .description)
                }
                .padding(VBSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: VBRadius.md)
                        .fill(Color.white.opacity(focusedField == .description ? 0.95 : 0.75))
                )
            }
        }
    }

    private var categoryBadge: some View {
        HStack {
            VBChip(
                label: category.name,
                color: category.categoryType.color
            )
            Spacer()
        }
    }

    private func saveItem() {
        guard canSave else { return }
        isSaving = true

        var imageFileName: String?
        if let image = selectedImage {
            imageFileName = ImageStorage.save(image)
        }

        let item = BoardItem(
            boardId: board.id,
            categoryId: category.id,
            heading: heading.trimmingCharacters(in: .whitespaces),
            itemDescription: description.trimmingCharacters(in: .whitespaces),
            imageFileName: imageFileName
        )
        item.board = board
        item.category = category

        modelContext.insert(item)
        try? modelContext.save()

        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()

        dismiss()
    }
}
