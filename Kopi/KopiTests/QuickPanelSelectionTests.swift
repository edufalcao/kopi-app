import Testing
@testable import Kopi

@Suite("QuickPanelSelection Tests")
struct QuickPanelSelectionTests {
    @Test("Hover sets selected index")
    func hoverSetsIndex() {
        let selection = QuickPanelSelection()
        #expect(selection.selectedIndex == nil)

        selection.hoverItem(at: 3)
        #expect(selection.selectedIndex == 3)
    }

    @Test("Hover updates selected index to new item")
    func hoverUpdatesIndex() {
        let selection = QuickPanelSelection()
        selection.hoverItem(at: 0)
        selection.hoverItem(at: 2)
        #expect(selection.selectedIndex == 2)
    }

    @Test("Move down from nil selects first item")
    func moveDownFromNil() {
        let selection = QuickPanelSelection()
        selection.moveSelection(by: 1, itemCount: 5)
        #expect(selection.selectedIndex == 0)
    }

    @Test("Move up from nil selects last item")
    func moveUpFromNil() {
        let selection = QuickPanelSelection()
        selection.moveSelection(by: -1, itemCount: 5)
        #expect(selection.selectedIndex == 4)
    }

    @Test("Move down increments index")
    func moveDown() {
        let selection = QuickPanelSelection()
        selection.hoverItem(at: 1)
        selection.moveSelection(by: 1, itemCount: 5)
        #expect(selection.selectedIndex == 2)
    }

    @Test("Move down clamps to last item")
    func moveDownClamps() {
        let selection = QuickPanelSelection()
        selection.hoverItem(at: 4)
        selection.moveSelection(by: 1, itemCount: 5)
        #expect(selection.selectedIndex == 4)
    }

    @Test("Move up clamps to first item")
    func moveUpClamps() {
        let selection = QuickPanelSelection()
        selection.hoverItem(at: 0)
        selection.moveSelection(by: -1, itemCount: 5)
        #expect(selection.selectedIndex == 0)
    }

    @Test("Move does nothing with zero items")
    func moveWithNoItems() {
        let selection = QuickPanelSelection()
        selection.moveSelection(by: 1, itemCount: 0)
        #expect(selection.selectedIndex == nil)
    }

    @Test("Keyboard after hover continues from hovered position")
    func keyboardAfterHover() {
        let selection = QuickPanelSelection()
        selection.hoverItem(at: 2)
        selection.moveSelection(by: 1, itemCount: 5)
        #expect(selection.selectedIndex == 3)
    }
}

@Suite("QuickPanelSelection Deletion Tests")
struct QuickPanelSelectionDeletionTests {
    @Test("Deleting a middle item selects the item above")
    func deleteMiddle() {
        #expect(QuickPanelSelection.indexAfterDeletingItem(at: 2, itemCount: 5) == 1)
    }

    @Test("Deleting the first item selects the new first item")
    func deleteFirst() {
        #expect(QuickPanelSelection.indexAfterDeletingItem(at: 0, itemCount: 3) == 0)
    }

    @Test("Deleting the last item selects the new last item")
    func deleteLast() {
        #expect(QuickPanelSelection.indexAfterDeletingItem(at: 4, itemCount: 5) == 3)
    }

    @Test("Deleting the only item clears selection")
    func deleteOnlyItem() {
        #expect(QuickPanelSelection.indexAfterDeletingItem(at: 0, itemCount: 1) == nil)
        #expect(QuickPanelSelection.indexAfterDeletingItem(at: 0, itemCount: 0) == nil)
    }
}
