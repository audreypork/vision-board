# Vision Board — iOS App

A quarterly scrapbook-style vision board for iPhone. Not a productivity tool.

---

## Architecture

**Stack:** SwiftUI · SwiftData · PhotosUI · iOS 17+

**Pattern:** MVVM-light. SwiftData's `@Query` and `@Bindable` handle most reactive state. ViewModels are lightweight coordination objects. Business logic lives in utility functions (`QuarterUtilities`, `ImageStorage`).

**Persistence:** SwiftData (local SQLite). Images saved as JPEG files to the app's Documents directory via `ImageStorage`.

---

## Screen List

| Screen | Purpose |
|---|---|
| `HomeView` | Navigation hub — current, next, archived quarters |
| `QuarterBoardView` | Full board for a quarter — reflection + categories |
| `AddItemView` | Sheet: create a new board item with image |
| `EditItemView` | Sheet: update or delete an existing item |
| `ArchiveView` | List of all past quarters |

---

## Navigation Structure

```
HomeView (NavigationStack root)
├── QuarterBoardView (current quarter)      [NavigationLink]
│   ├── AddItemView (sheet)
│   └── EditItemView (sheet)
├── QuarterBoardView (next quarter)         [NavigationLink]
│   ├── AddItemView (sheet)
│   └── EditItemView (sheet)
└── QuarterBoardView (archived quarter)    [NavigationLink]
```

---

## Data Model

```
QuarterBoard          BoardCategory         BoardItem
────────────          ─────────────         ─────────
id: UUID              id: UUID              id: UUID
year: Int             boardId: UUID         boardId: UUID
quarterNumber: Int    name: String          categoryId: UUID
status: enum          order: Int            heading: String
memorableText: String createdAt: Date       itemDescription: String
createdAt: Date                             imageFileName: String?
updatedAt: Date                             isComplete: Bool
                                            completedAt: Date?
                                            createdAt: Date
                                            updatedAt: Date
```

**Quarter Status:** `current` · `next` · `archived`
Managed automatically by `QuarterUtilities.ensureCurrentAndNextQuarterExist()` at app launch.

**Categories (fixed):** Finance · Relationships · Projects · Work · Health

---

## Key Components

| File | Role |
|---|---|
| `DesignSystem.swift` | Fonts, spacing, colors, shadow modifiers, reusable primitives |
| `QuarterUtilities.swift` | Quarter/year logic, auto-creates boards on launch |
| `ImageStorage.swift` | Save/load/delete images from Documents directory |
| `QuarterCardView.swift` | Home screen quarter preview card |
| `CategorySectionView.swift` | Scrapbook zone for one category |
| `ItemCardView.swift` | Individual item card with long-press complete gesture |
| `ReflectionPromptView.swift` | Editable "What would make this quarter memorable?" prompt |

---

## Design Language

- Background: warm off-white `rgb(249, 247, 245)`
- Typography: serif (New York) for headings/reflection, system for UI
- Cards: white/translucent, soft shadows, rounded corners
- Categories: each has a muted accent color (sage, blush, periwinkle, sand, teal)
- Completion: long-press → soft haptic + strikethrough + muted styling (no checkboxes)
- Spacing: generous — 16/24/32/48pt rhythm

---

## Item Completion

Long-press any item card in **view mode** to toggle complete/incomplete.

- Soft haptic feedback
- Gentle visual shift: opacity reduced, text struck through in category color
- Small colored checkmark badge appears top-right
- No progress bars, scores, or gamification

---

## Running the App

1. Open `VisionBoard/VisionBoard.xcodeproj` in Xcode 15+
2. Select an iOS 17+ simulator or device
3. Build & run (`⌘R`)

The app automatically creates the current and next quarter boards on first launch. No sign-in required — all data is local.

---

## Out of Scope (V1)

Social features · collaboration · habit tracking · reminders · analytics · AI writing · streaks · gamification · infinite canvas · Pinterest integration
