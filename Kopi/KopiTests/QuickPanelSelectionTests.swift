import Foundation
import Testing
@testable import Kopi

@Suite("QuickPanelSelection Tests")
@MainActor
struct QuickPanelSelectionTests {
    let selection = QuickPanelSelection()
    let ids = (0..<5).map { _ in UUID() }

    @Test("Hover selects the item without scrolling")
    func hoverSelects() {
        #expect(selection.selectedID == nil)

        selection.hoverItem(ids[3])
        #expect(selection.selectedID == ids[3])
        #expect(selection.scrollTargetID == nil)
    }

    @Test("Hover updates selection to new item")
    func hoverUpdatesSelection() {
        selection.hoverItem(ids[0])
        selection.hoverItem(ids[2])
        #expect(selection.selectedID == ids[2])
    }

    @Test("Move down from nil selects first item")
    func moveDownFromNil() {
        selection.moveSelection(by: 1, in: ids)
        #expect(selection.selectedID == ids[0])
    }

    @Test("Move up from nil selects last item")
    func moveUpFromNil() {
        selection.moveSelection(by: -1, in: ids)
        #expect(selection.selectedID == ids[4])
    }

    @Test("Move down selects and scrolls to the next item")
    func moveDown() {
        selection.hoverItem(ids[1])
        selection.moveSelection(by: 1, in: ids)
        #expect(selection.selectedID == ids[2])
        #expect(selection.scrollTargetID == ids[2])
    }

    @Test("Move down clamps to last item")
    func moveDownClamps() {
        selection.hoverItem(ids[4])
        selection.moveSelection(by: 1, in: ids)
        #expect(selection.selectedID == ids[4])
    }

    @Test("Move up clamps to first item")
    func moveUpClamps() {
        selection.hoverItem(ids[0])
        selection.moveSelection(by: -1, in: ids)
        #expect(selection.selectedID == ids[0])
    }

    @Test("Move does nothing with zero items")
    func moveWithNoItems() {
        selection.moveSelection(by: 1, in: [])
        #expect(selection.selectedID == nil)
    }

    @Test("Selection follows the item when a new one is added above it")
    func selectionFollowsItem() {
        selection.hoverItem(ids[1])
        let idsAfterCopy = [UUID()] + ids

        selection.moveSelection(by: 1, in: idsAfterCopy)
        #expect(selection.selectedID == ids[2])
    }

    @Test("Move starts from the top when the selected item is filtered out")
    func moveAfterSelectedItemFilteredOut() {
        selection.hoverItem(ids[4])
        selection.moveSelection(by: 1, in: [ids[0], ids[1]])
        #expect(selection.selectedID == ids[0])
    }

    @Test("Opening the panel selects the first item")
    func selectFirst() {
        selection.hoverItem(ids[3])
        selection.selectFirst(in: ids)
        #expect(selection.selectedID == ids[0])
    }

    @Test("Search selects the first result only when the selected item is hidden")
    func selectFirstIfHidden() {
        selection.hoverItem(ids[3])

        selection.selectFirstIfHidden(in: [ids[1], ids[3]])
        #expect(selection.selectedID == ids[3])

        selection.selectFirstIfHidden(in: [ids[1], ids[2]])
        #expect(selection.selectedID == ids[1])
    }

    @Test("Hover is ignored after a keyboard move until the mouse moves")
    func hoverIgnoredWhileMouseIsStill() {
        let still = CGPoint(x: 10, y: 10)
        selection.moveSelection(by: 1, in: ids, mouseLocation: still)

        selection.hoverItem(ids[3], mouseLocation: still)
        #expect(selection.selectedID == ids[0])

        selection.hoverItem(ids[3], mouseLocation: CGPoint(x: 11, y: 10))
        #expect(selection.selectedID == ids[3])
    }
}

@Suite("QuickPanelSelection Deletion Tests")
@MainActor
struct QuickPanelSelectionDeletionTests {
    let selection = QuickPanelSelection()
    let ids = (0..<5).map { _ in UUID() }

    @Test("Deleting a middle item selects the item above")
    func deleteMiddle() {
        selection.selectAfterDeleting(ids[2], from: ids)
        #expect(selection.selectedID == ids[1])
    }

    @Test("Deleting the first item selects the new first item")
    func deleteFirst() {
        selection.selectAfterDeleting(ids[0], from: ids)
        #expect(selection.selectedID == ids[1])
    }

    @Test("Deleting the last item selects the new last item")
    func deleteLast() {
        selection.selectAfterDeleting(ids[4], from: ids)
        #expect(selection.selectedID == ids[3])
    }

    @Test("Deleting the only item clears selection")
    func deleteOnlyItem() {
        selection.hoverItem(ids[0])
        selection.selectAfterDeleting(ids[0], from: [ids[0]])
        #expect(selection.selectedID == nil)
    }
}
