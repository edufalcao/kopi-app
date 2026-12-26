import AppKit
import Observation

@Observable
final class QuickPanelSelection {
    var selectedID: UUID?

    /// The item to scroll to. Set by keyboard actions only: scrolling on hover
    /// would move the rows under the mouse.
    private(set) var scrollTargetID: UUID?

    @ObservationIgnored private var mouseLocationAtLastScroll: CGPoint?

    func selectFirst(in ids: [UUID], mouseLocation: CGPoint = NSEvent.mouseLocation) {
        selectAndScroll(to: ids.first, mouseLocation: mouseLocation)
    }

    /// Selects the first item when a search or filter hides the selected one.
    func selectFirstIfHidden(in ids: [UUID], mouseLocation: CGPoint = NSEvent.mouseLocation) {
        guard !ids.contains(where: { $0 == selectedID }) else { return }
        selectFirst(in: ids, mouseLocation: mouseLocation)
    }

    func moveSelection(
        by offset: Int,
        in ids: [UUID],
        mouseLocation: CGPoint = NSEvent.mouseLocation
    ) {
        guard !ids.isEmpty else { return }

        let newIndex: Int
        if let current = ids.firstIndex(where: { $0 == selectedID }) {
            newIndex = max(0, min(ids.count - 1, current + offset))
        } else {
            newIndex = offset > 0 ? 0 : ids.count - 1
        }
        selectAndScroll(to: ids[newIndex], mouseLocation: mouseLocation)
    }

    func hoverItem(_ id: UUID, mouseLocation: CGPoint = NSEvent.mouseLocation) {
        // Rows scrolling under a still mouse also report a hover.
        guard mouseLocation != mouseLocationAtLastScroll else { return }
        selectedID = id
        scrollTargetID = nil
    }

    /// Selects the item above the deleted one. `ids` is the list before the deletion.
    func selectAfterDeleting(
        _ id: UUID,
        from ids: [UUID],
        mouseLocation: CGPoint = NSEvent.mouseLocation
    ) {
        guard let index = ids.firstIndex(of: id) else { return }
        let remaining = ids.filter { $0 != id }
        let newID = remaining.isEmpty ? nil : remaining[max(0, index - 1)]
        selectAndScroll(to: newID, mouseLocation: mouseLocation)
    }

    private func selectAndScroll(to id: UUID?, mouseLocation: CGPoint) {
        selectedID = id
        scrollTargetID = id
        mouseLocationAtLastScroll = mouseLocation
    }
}
