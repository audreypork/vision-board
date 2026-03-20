import SwiftUI
import PhotosUI
import SwiftData

struct EditItemView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var item: BoardItem

    @State private var heading: String
    @State private var description: String
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var currentImage: UIImage?
    @State private var showDeleteConfirm = false

    @FocusState private var focusedField: Field?
    enum Field { case heading, description }

    init(item: BoardItem) {
        self.item = item
        _heading = State(initialValue: item.heading)
        _description = State(initialValue: item.itemDescription)
        _currentImage = State(initialValue: item.imageFileName.flatMap { ImageStorage.load(fileName: $0) })
    }

    private var categoryColor: Color {
        item.category?.categoryType.color ?? Color(red: 0.55, green: 0.50, blue: 0.48)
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
                        deleteSection
                        Spacer(minLength: VBSpacing.xxl)
                    }
                    .padding(.horizontal, VBSpacing.lg)
                    .padding(.top, VBSpacing.lg)
                }
            }
            .navigationTitle("Edit Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(red: 0.45, green: 0.40, blue: 0.37))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .font(.vbHeadline)
                    .foregroundStyle(Color(red: 0.35, green: 0.52, blue: 0.42))
                }
            }
            .toolbarBackground(Color(red: 0.975, green: 0.970, blue: 0.960).opacity(0.95), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .confirmationDialog(
                "Delete this item?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete", role: .destructive) {
                    deleteItem()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This cannot be undone.")
            }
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

                if let image = currentImage {
                    ZStack(alignment: .bottomTrailing) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: VBRadius.lg))

                        Label("Change", systemImage: "photo.badge.plus")
                            .font(.vbCaption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, VBSpacing.xs)
                            .padding(.vertical, VBSpacing.xxs)
                            .background(Color.black.opacity(0.4), in: Capsule())
                            .padding(VBSpacing.sm)
                    }
                } else {
                    VStack(spacing: VBSpacing.sm) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 32))
                            .foregroundStyle(Color(red: 0.70, green: 0.65, blue: 0.60))
                        Text("Choose a photo")
                            .font(.vbBody)
                            .foregroundStyle(Color(red: 0.55, green: 0.50, blue: 0.46))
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
                        currentImage = image
                    }
                }
            }
        }
    }

    private var fieldsSection: some View {
        VStack(spacing: VBSpacing.sm) {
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

    private var deleteSection: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            HStack {
                Spacer()
                Text("Remove item")
                    .font(.vbCaption)
                    .foregroundStyle(Color(red: 0.70, green: 0.42, blue: 0.38))
                Spacer()
            }
        }
        .padding(.top, VBSpacing.sm)
    }

    private func saveChanges() {
        item.heading = heading.trimmingCharacters(in: .whitespaces)
        item.itemDescription = description.trimmingCharacters(in: .whitespaces)
        item.updatedAt = Date()

        if selectedPhotoItem != nil, let newImage = currentImage {
            // Delete old image if it exists
            if let oldFileName = item.imageFileName {
                ImageStorage.delete(fileName: oldFileName)
            }
            item.imageFileName = ImageStorage.save(newImage)
        }

        try? modelContext.save()
        dismiss()
    }

    private func deleteItem() {
        if let fileName = item.imageFileName {
            ImageStorage.delete(fileName: fileName)
        }
        modelContext.delete(item)
        try? modelContext.save()
        dismiss()
    }
}
