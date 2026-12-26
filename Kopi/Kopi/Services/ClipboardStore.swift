import Foundation
import SwiftData
import os

@MainActor
final class ClipboardStore: ClipboardStoring {
    nonisolated static let defaultMaxItems = 500

    private let modelContext: ModelContext
    private let imageStorage: ImageStorageService
    private let maxItems: Int

    init(
        modelContext: ModelContext,
        imageStorage: ImageStorageService = ImageStorageService(),
        maxItems: Int = ClipboardStore.defaultMaxItems
    ) {
        self.modelContext = modelContext
        self.imageStorage = imageStorage
        self.maxItems = maxItems
    }

    // MARK: - Save

    func saveText(_ text: String) throws {
        if let existing = try findTextItem(matching: text) {
            try markCopiedAgain(existing)
            return
        }

        let item = ClipboardItem(contentType: .text, textContent: text)
        modelContext.insert(item)
        try modelContext.save()
        try trimToMaxItems()
    }

    func saveImage(data: Data?, path: String? = nil, size: Int, hash: String) throws {
        let item = ClipboardItem(
            contentType: .image,
            imageData: data,
            imagePath: path,
            imageSize: size,
            contentHash: hash
        )
        modelContext.insert(item)
        try modelContext.save()
        try trimToMaxItems()
    }

    private func findTextItem(matching text: String) throws -> ClipboardItem? {
        try fetchAll().first { $0.contentType == .text && $0.textContent == text }
    }

    /// Keeps at most `maxItems` items, deleting the oldest unpinned ones.
    private func trimToMaxItems() throws {
        guard maxItems > 0 else { return }
        let items = try fetchAll()
        guard items.count > maxItems else { return }

        for item in items[maxItems...] where !item.isPinned {
            deleteFileIfPresent(for: item)
            modelContext.delete(item)
        }
        try modelContext.save()
    }

    // MARK: - Fetch

    func fetchAll() throws -> [ClipboardItem] {
        let descriptor = FetchDescriptor<ClipboardItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetch(contentType: ContentType) throws -> [ClipboardItem] {
        // SwiftData #Predicate with enum comparisons can crash on macOS 14/15;
        // fetch all and filter in memory instead.
        let all = try fetchAll()
        return all.filter { $0.contentType == contentType }
    }

    func fetchPinned() throws -> [ClipboardItem] {
        let descriptor = FetchDescriptor<ClipboardItem>(
            predicate: #Predicate { $0.isPinned == true },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func search(query: String) throws -> [ClipboardItem] {
        let descriptor = FetchDescriptor<ClipboardItem>(
            predicate: #Predicate {
                $0.textContent?.localizedStandardContains(query) == true
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func findByHash(_ hash: String) throws -> ClipboardItem? {
        // SwiftData #Predicate fetches are crash-prone here; filter in memory
        // like fetch(contentType:) does.
        try fetchAll().first { $0.contentHash == hash }
    }

    // MARK: - Update

    func togglePin(_ item: ClipboardItem) throws {
        item.isPinned.toggle()
        try modelContext.save()
    }

    func updateLastUsed(_ item: ClipboardItem) throws {
        item.lastUsedAt = Date()
        try modelContext.save()
    }

    /// Moves an item to the top of the history and restarts its purge countdown.
    func markCopiedAgain(_ item: ClipboardItem) throws {
        item.createdAt = Date()
        item.lastUsedAt = Date()
        try modelContext.save()
    }

    // MARK: - Delete

    func delete(_ item: ClipboardItem) throws {
        deleteFileIfPresent(for: item)
        modelContext.delete(item)
        try modelContext.save()
    }

    func clearAll() throws {
        for item in try fetchAll() {
            deleteFileIfPresent(for: item)
            modelContext.delete(item)
        }
        try modelContext.save()
    }

    /// Returns deleted items (so caller can clean up filesystem if needed)
    func purgeOldItems(olderThanDays days: Int = 30) throws -> [ClipboardItem] {
        let cutoff = Calendar.current.date(
            byAdding: .day, value: -days, to: Date()
        )!
        let descriptor = FetchDescriptor<ClipboardItem>(
            predicate: #Predicate {
                $0.isPinned == false && $0.createdAt < cutoff
            }
        )
        let oldItems = try modelContext.fetch(descriptor)
        var deleted: [ClipboardItem] = []

        for item in oldItems {
            deleteFileIfPresent(for: item)
            deleted.append(item)
            modelContext.delete(item)
        }

        try modelContext.save()
        return deleted
    }

    /// Removes image files on disk that no longer belong to any history item.
    func cleanupOrphanedFiles() {
        do {
            let validPaths = Set(try fetchAll().compactMap(\.imagePath))
            try imageStorage.deleteOrphanedFiles(validPaths: validPaths)
        } catch {
            Log.store.error("Failed to clean up orphaned image files: \(error.localizedDescription)")
        }
    }

    private func deleteFileIfPresent(for item: ClipboardItem) {
        guard let path = item.imagePath else { return }
        do {
            try imageStorage.deleteFile(at: path)
        } catch {
            Log.store.error("Failed to delete image file at \(path): \(error.localizedDescription)")
        }
    }
}
