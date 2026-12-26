import AppKit
import os

@MainActor
protocol ClipboardStoring: AnyObject {
    func saveText(_ text: String) throws
    func saveImage(data: Data?, path: String?, size: Int, hash: String) throws
    func findByHash(_ hash: String) throws -> ClipboardItem?
    func markCopiedAgain(_ item: ClipboardItem) throws
}

@MainActor
final class ClipboardMonitor {
    /// Markers that password managers and similar apps set on content
    /// that history tools must not record (see nspasteboard.org).
    private static let ignoredTypes: [NSPasteboard.PasteboardType] = [
        .init("org.nspasteboard.ConcealedType"),
        .init("org.nspasteboard.TransientType"),
    ]

    private var timer: Timer?
    private var lastChangeCount: Int
    private let store: any ClipboardStoring
    private let imageStorage: ImageStorageService
    private let pasteboard: NSPasteboard
    private var changeTracker = PasteboardChangeTracker()

    init(
        store: any ClipboardStoring,
        imageStorage: ImageStorageService = ImageStorageService(),
        pasteboard: NSPasteboard = .general
    ) {
        self.store = store
        self.imageStorage = imageStorage
        self.pasteboard = pasteboard
        self.lastChangeCount = pasteboard.changeCount
    }

    func start() {
        timer = Timer.scheduledTimer(
            withTimeInterval: 0.5,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                self?.checkForChanges()
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func markOwnPasteboardWrite(changeCount: Int) {
        changeTracker.markOwnWrite(changeCount: changeCount)
    }

    func checkForChanges() {
        let currentCount = pasteboard.changeCount

        guard currentCount != lastChangeCount else { return }

        // Skip only the specific change count that we wrote ourselves.
        if changeTracker.shouldIgnore(changeCount: currentCount) {
            lastChangeCount = currentCount
            return
        }

        lastChangeCount = currentCount

        do {
            try processClipboardContent(pasteboard)
        } catch {
            Log.monitor.error("Failed to process clipboard: \(error.localizedDescription)")
        }
    }

    private func processClipboardContent(_ pasteboard: NSPasteboard) throws {
        let types = pasteboard.types ?? []
        guard !types.contains(where: { Self.ignoredTypes.contains($0) }) else { return }

        // Check for image first (some apps put both image and text)
        if let imageData = extractImageData(from: pasteboard) {
            try saveImage(imageData)
            return
        }

        // Check for text
        if let text = pasteboard.string(forType: .string), !text.isEmpty {
            try store.saveText(text)
        }
    }

    private func extractImageData(from pasteboard: NSPasteboard) -> Data? {
        let imageTypes: [NSPasteboard.PasteboardType] = [.tiff, .png]
        for type in imageTypes {
            if let data = pasteboard.data(forType: type) {
                return data
            }
        }
        return nil
    }

    private func saveImage(_ imageData: Data) throws {
        // Deduplication: check if this image already exists
        let hash = ImageStorageService.sha256Hash(of: imageData)
        if let existing = try store.findByHash(hash) {
            try store.markCopiedAgain(existing)
            return
        }

        // Store via ImageStorageService (handles blob vs filesystem)
        let result = try imageStorage.store(imageData: imageData)
        try store.saveImage(
            data: result.blob,
            path: result.path,
            size: imageData.count,
            hash: hash
        )
    }
}
