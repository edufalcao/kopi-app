import Foundation

enum ClipboardItemSearch {
    static func filter(
        _ items: [ClipboardItem],
        selectedFilter: ClipboardFilter,
        query: String
    ) -> [ClipboardItem] {
        items.filter {
            matchesFilter($0, selectedFilter: selectedFilter) &&
            matches($0, query: query)
        }
    }

    static func matches(_ item: ClipboardItem, query: String) -> Bool {
        let normalizedQuery = query
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalizedQuery.isEmpty else { return true }

        switch item.contentType {
        case .text:
            return item.textContent?.localizedCaseInsensitiveContains(normalizedQuery) ?? false
        case .image:
            // "image" must be typed in full, so partial words do not match every image.
            return normalizedQuery.lowercased() == ContentType.image.rawValue
                || imageFileName(for: item)?.localizedCaseInsensitiveContains(normalizedQuery) ?? false
        }
    }

    private static func matchesFilter(
        _ item: ClipboardItem,
        selectedFilter: ClipboardFilter
    ) -> Bool {
        switch selectedFilter {
        case .all:
            true
        case .text:
            item.contentType == .text
        case .images:
            item.contentType == .image
        case .pinned:
            item.isPinned
        }
    }

    private static func imageFileName(for item: ClipboardItem) -> String? {
        item.imagePath.map { URL(fileURLWithPath: $0).lastPathComponent }
    }
}
