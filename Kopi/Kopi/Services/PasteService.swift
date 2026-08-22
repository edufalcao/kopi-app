import AppKit

@MainActor
final class PasteService {
    private let monitor: ClipboardMonitor
    private let imageStorage: ImageStorageService
    private let pasteboard: NSPasteboard
    private let simulatePaste: () -> Void

    init(
        monitor: ClipboardMonitor,
        imageStorage: ImageStorageService = ImageStorageService(),
        pasteboard: NSPasteboard = .general,
        simulatePaste: @escaping () -> Void = { PasteService.postCmdV() }
    ) {
        self.monitor = monitor
        self.imageStorage = imageStorage
        self.pasteboard = pasteboard
        self.simulatePaste = simulatePaste
    }

    /// Writes the item to the pasteboard and marks the write as our own,
    /// so the clipboard monitor does not re-capture it.
    @discardableResult
    func copy(_ item: ClipboardItem) -> Int {
        let changeCount = writeToPasteboard(item)
        monitor.markOwnPasteboardWrite(changeCount: changeCount)
        return changeCount
    }

    func paste(_ item: ClipboardItem) {
        copy(item)
        simulatePaste()
    }

    private func writeToPasteboard(_ item: ClipboardItem) -> Int {
        pasteboard.clearContents()

        switch item.contentType {
        case .text:
            if let text = item.textContent {
                pasteboard.setString(text, forType: .string)
            }
        case .image:
            if let data = resolveImageData(item) {
                pasteboard.setData(data, forType: .tiff)
            }
        }

        return pasteboard.changeCount
    }

    private func resolveImageData(_ item: ClipboardItem) -> Data? {
        if let blob = item.imageData {
            return blob
        }
        if let path = item.imagePath {
            return try? imageStorage.retrieve(path: path)
        }
        return nil
    }

    private nonisolated static func postCmdV() {
        let source = CGEventSource(stateID: .hidSystemState)

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true)  // 0x09 = 'v'
        keyDown?.flags = .maskCommand

        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false)
        keyUp?.flags = .maskCommand

        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
}
