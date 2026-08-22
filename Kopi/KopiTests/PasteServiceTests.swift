import Testing
import Foundation
import AppKit
@testable import Kopi

@Suite("PasteService Tests", .serialized)
@MainActor
struct PasteServiceTests {
    let store: FakeClipboardStore
    let pasteboard: NSPasteboard

    init() {
        store = FakeClipboardStore()
        pasteboard = NSPasteboard(name: NSPasteboard.Name("KopiPasteTest-\(UUID().uuidString)"))
    }

    private func makeService(simulate: @escaping () -> Void = {}) -> PasteService {
        let monitor = ClipboardMonitor(
            store: store,
            imageStorage: ImageStorageService(imagesDirectory: FileManager.default.temporaryDirectory),
            pasteboard: pasteboard
        )
        return PasteService(monitor: monitor, pasteboard: pasteboard, simulatePaste: simulate)
    }

    @Test("Copy writes text to the pasteboard")
    func copyWritesText() {
        let item = ClipboardItem(contentType: .text, textContent: "Copy me")
        let service = makeService()

        service.copy(item)

        #expect(pasteboard.string(forType: .string) == "Copy me")
    }

    @Test("Copy marks the write so the monitor does not re-capture it")
    func copyMarksOwnWrite() {
        let item = ClipboardItem(contentType: .text, textContent: "No duplicate")
        let monitor = ClipboardMonitor(store: store, pasteboard: pasteboard)
        let service = PasteService(monitor: monitor, pasteboard: pasteboard)

        service.copy(item)
        monitor.checkForChanges()

        #expect(store.savedTexts.isEmpty)
    }

    @Test("Paste writes content and invokes the paste simulation once")
    func pasteSimulatesCmdV() {
        let item = ClipboardItem(contentType: .text, textContent: "Paste me")
        var simulationCount = 0
        let service = makeService(simulate: { simulationCount += 1 })

        service.paste(item)

        #expect(pasteboard.string(forType: .string) == "Paste me")
        #expect(simulationCount == 1)
    }

    @Test("Image copy falls back to file when blob is nil")
    func imageCopyFallsBackToFile() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("KopiPasteTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let imageData = Data(repeating: 0x12, count: 64)
        let fileURL = directory.appendingPathComponent("image.png")
        try imageData.write(to: fileURL)

        let item = ClipboardItem(
            contentType: .image,
            imagePath: fileURL.path,
            imageSize: imageData.count
        )
        let imageStorage = ImageStorageService(imagesDirectory: directory)
        let monitor = ClipboardMonitor(store: store, imageStorage: imageStorage, pasteboard: pasteboard)
        let service = PasteService(
            monitor: monitor,
            imageStorage: imageStorage,
            pasteboard: pasteboard
        )

        service.copy(item)

        #expect(pasteboard.data(forType: .tiff) == imageData)
    }
}
