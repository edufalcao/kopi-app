import Testing
@testable import Kopi

struct ClipboardFilterTests {
    @Test("Shortcut key codes map to filters in order")
    func shortcutMapping() {
        #expect(ClipboardFilter(shortcutKeyCode: 18) == .all)
        #expect(ClipboardFilter(shortcutKeyCode: 19) == .text)
        #expect(ClipboardFilter(shortcutKeyCode: 20) == .images)
        #expect(ClipboardFilter(shortcutKeyCode: 21) == .pinned)
    }

    @Test("Non-shortcut key codes return nil")
    func nonShortcutCodes() {
        #expect(ClipboardFilter(shortcutKeyCode: 36) == nil)  // Return
        #expect(ClipboardFilter(shortcutKeyCode: 51) == nil)  // Backspace
        #expect(ClipboardFilter(shortcutKeyCode: 0) == nil)
    }
}
