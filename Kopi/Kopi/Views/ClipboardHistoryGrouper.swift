import Foundation

enum ClipboardHistoryGrouper {
    static func group(
        _ items: [ClipboardItem],
        calendar: Calendar = .current
    ) -> [(String, [ClipboardItem])] {
        let grouped = Dictionary(grouping: items) { item -> String in
            if calendar.isDateInToday(item.createdAt) {
                return "Today"
            } else if calendar.isDateInYesterday(item.createdAt) {
                return "Yesterday"
            } else {
                return item.createdAt.formatted(date: .abbreviated, time: .omitted)
            }
        }

        let order = ["Today", "Yesterday"]
        return grouped.sorted { a, b in
            let aIndex = order.firstIndex(of: a.key) ?? Int.max
            let bIndex = order.firstIndex(of: b.key) ?? Int.max
            if aIndex != bIndex { return aIndex < bIndex }
            return (a.value.first?.createdAt ?? .distantPast) >
                   (b.value.first?.createdAt ?? .distantPast)
        }
    }
}
