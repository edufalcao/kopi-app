import Testing
import Foundation
import AppKit
@testable import Kopi

@MainActor
final class FakeClipboardStore: ClipboardStoring {
    var savedTexts: [String] = []
    var savedImages: [(data: Data?, path: String?, size: Int, hash: String)] = []
    var lastUpdatedItem: ClipboardItem?
    private var knownHashes: Set<String> = []

    func saveText(_ text: String) throws {
        savedTexts.append(text)
    }

    func saveImage(data: Data?, path: String?, size: Int, hash: String) throws {
        savedImages.append((data, path, size, hash))
        knownHashes.insert(hash)
    }

    func findByHash(_ hash: String) throws -> ClipboardItem? {
        knownHashes.contains(hash) ? ClipboardItem(contentType: .image, contentHash: hash) : nil
    }

    func markCopiedAgain(_ item: ClipboardItem) throws {
        lastUpdatedItem = item
    }
}

@Suite("ClipboardMonitor Tests", .serialized)
@MainActor
struct ClipboardMonitorTests {
    let store: FakeClipboardStore
    let pasteboard: NSPasteboard

    init() {
        store = FakeClipboardStore()
        pasteboard = NSPasteboard(name: NSPasteboard.Name("KopiMonitorTest-\(UUID().uuidString)"))
    }

    private func makeMonitor() -> ClipboardMonitor {
        ClipboardMonitor(store: store, imageStorage: ImageStorageService(imagesDirectory: FileManager.default.temporaryDirectory), pasteboard: pasteboard)
    }

    @Test("Captures new text content")
    func capturesText() {
        let monitor = makeMonitor()
        pasteboard.clearContents()
        pasteboard.setString("Hello", forType: .string)

        monitor.checkForChanges()

        #expect(store.savedTexts == ["Hello"])
    }

    @Test("Does not re-capture unchanged pasteboard")
    func ignoresUnchangedPasteboard() {
        let monitor = makeMonitor()
        pasteboard.clearContents()
        pasteboard.setString("Hello", forType: .string)

        monitor.checkForChanges()
        monitor.checkForChanges()

        #expect(store.savedTexts.count == 1)
    }

    @Test("Ignores its own marked pasteboard write")
    func ignoresOwnWrite() {
        let monitor = makeMonitor()
        pasteboard.clearContents()
        pasteboard.setString("Own write", forType: .string)
        monitor.markOwnPasteboardWrite(changeCount: pasteboard.changeCount)

        monitor.checkForChanges()

        #expect(store.savedTexts.isEmpty)
        #expect(store.savedImages.isEmpty)
    }

    @Test("Processes a newer external change after an own write")
    func processesExternalChangeAfterOwnWrite() {
        let monitor = makeMonitor()
        pasteboard.clearContents()
        pasteboard.setString("Own write", forType: .string)
        monitor.markOwnPasteboardWrite(changeCount: pasteboard.changeCount)

        pasteboard.clearContents()
        pasteboard.setString("External", forType: .string)

        monitor.checkForChanges()

        #expect(store.savedTexts == ["External"])
    }

    @Test("Deduplicates identical images by hash")
    func deduplicatesImages() throws {
        let monitor = makeMonitor()
        let imageData = Data(repeating: 0xAB, count: 512)

        for _ in 0...1 {
            pasteboard.clearContents()
            pasteboard.setData(imageData, forType: .tiff)
            monitor.checkForChanges()
        }

        #expect(store.savedImages.count == 1)
        #expect(store.lastUpdatedItem != nil)
    }

    @Test("Ignores concealed and transient content", arguments: [
        "org.nspasteboard.ConcealedType",
        "org.nspasteboard.TransientType",
    ])
    func ignoresMarkedContent(marker: String) {
        let monitor = makeMonitor()
        let markerType = NSPasteboard.PasteboardType(marker)
        pasteboard.declareTypes([.string, markerType], owner: nil)
        pasteboard.setString("secret", forType: .string)
        pasteboard.setString("", forType: markerType)

        monitor.checkForChanges()

        #expect(store.savedTexts.isEmpty)
    }

    @Test("Prefers image when pasteboard contains both image and text")
    func imageTakesPriorityOverText() {
        let monitor = makeMonitor()
        pasteboard.declareTypes([.string, .tiff], owner: nil)
        pasteboard.setString("caption", forType: .string)
        pasteboard.setData(Data(repeating: 0xCD, count: 256), forType: .tiff)

        monitor.checkForChanges()

        #expect(store.savedImages.count == 1)
        #expect(store.savedTexts.isEmpty)
    }
}
