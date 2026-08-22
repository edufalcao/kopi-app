import SwiftUI

enum ClipboardFilter: String, CaseIterable {
    case all = "All"
    case text = "Text"
    case images = "Images"
    case pinned = "Pinned"

    /// Maps ⌘1–⌘4 shortcuts to filters.
    init?(shortcutKeyCode code: Int) {
        switch code {
        case 18: self = .all      // ⌘1
        case 19: self = .text     // ⌘2
        case 20: self = .images   // ⌘3
        case 21: self = .pinned   // ⌘4
        default: return nil
        }
    }

    func next() -> ClipboardFilter {
        let all = Self.allCases
        let index = all.firstIndex(of: self)!
        return all[(index + 1) % all.count]
    }

    func previous() -> ClipboardFilter {
        let all = Self.allCases
        let index = all.firstIndex(of: self)!
        return all[(index + all.count - 1) % all.count]
    }
}

struct FilterChipsView: View {
    @Binding var selectedFilter: ClipboardFilter

    var body: some View {
        HStack(spacing: 6) {
            ForEach(ClipboardFilter.allCases, id: \.self) { filter in
                Button {
                    selectedFilter = filter
                } label: {
                    Text(filter == .pinned ? "📌 \(filter.rawValue)" : filter.rawValue)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            selectedFilter == filter
                                ? Color.accentColor
                                : Color.secondary.opacity(0.2)
                        )
                        .foregroundStyle(
                            selectedFilter == filter ? .white : .secondary
                        )
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }
}
