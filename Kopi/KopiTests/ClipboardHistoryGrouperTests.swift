import Testing
import Foundation
@testable import Kopi

struct ClipboardHistoryGrouperTests {
    let calendar = Calendar.current

    private func date(daysAgo days: Int) -> Date {
        calendar.date(byAdding: .day, value: -days, to: Date())!
    }

    @Test("Items from today are grouped under Today")
    func todayGroup() {
        let item = ClipboardItem(contentType: .text, textContent: "a")
        item.createdAt = Date()

        let groups = ClipboardHistoryGrouper.group([item])

        #expect(groups.count == 1)
        #expect(groups[0].0 == "Today")
    }

    @Test("Items from yesterday are grouped under Yesterday")
    func yesterdayGroup() {
        let item = ClipboardItem(contentType: .text, textContent: "a")
        item.createdAt = date(daysAgo: 1)

        let groups = ClipboardHistoryGrouper.group([item])

        #expect(groups.count == 1)
        #expect(groups[0].0 == "Yesterday")
    }

    @Test("Older items are grouped by abbreviated date")
    func olderGroup() {
        let item = ClipboardItem(contentType: .text, textContent: "a")
        item.createdAt = date(daysAgo: 10)

        let groups = ClipboardHistoryGrouper.group([item])

        #expect(groups.count == 1)
        #expect(groups[0].0 == item.createdAt.formatted(date: .abbreviated, time: .omitted))
    }

    @Test("Today sorts before Yesterday and dated groups")
    func groupOrdering() {
        let today = ClipboardItem(contentType: .text, textContent: "t")
        today.createdAt = Date()
        let yesterday = ClipboardItem(contentType: .text, textContent: "y")
        yesterday.createdAt = date(daysAgo: 1)
        let older = ClipboardItem(contentType: .text, textContent: "o")
        older.createdAt = date(daysAgo: 10)

        let groups = ClipboardHistoryGrouper.group([older, yesterday, today])
        let labels = groups.map(\.0)

        #expect(labels.count == 3)
        #expect(labels[0] == "Today")
        #expect(labels[1] == "Yesterday")
    }

    @Test("Dated groups sort by most recent item")
    func datedGroupsSortByRecency() {
        let older = ClipboardItem(contentType: .text, textContent: "old")
        older.createdAt = date(daysAgo: 20)
        let newer = ClipboardItem(contentType: .text, textContent: "new")
        newer.createdAt = date(daysAgo: 10)

        let groups = ClipboardHistoryGrouper.group([older, newer])

        #expect(groups.count == 2)
        #expect(groups[0].0 == newer.createdAt.formatted(date: .abbreviated, time: .omitted))
        #expect(groups[1].0 == older.createdAt.formatted(date: .abbreviated, time: .omitted))
    }
}
