import SwiftUI
import SwiftData

struct HistoryView: View {
    let pasteService: PasteService

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ClipboardItem.createdAt, order: .reverse)
    private var allItems: [ClipboardItem]

    @State private var searchText = ""
    @State private var selectedFilter: ClipboardFilter = .all
    @State private var selectedItem: ClipboardItem?

    private var store: ClipboardStore { ClipboardStore(modelContext: modelContext) }
    private let imageStorage = ImageStorageService()

    private var filteredItems: [ClipboardItem] {
        ClipboardItemSearch.filter(
            allItems,
            selectedFilter: selectedFilter,
            query: searchText
        )
    }

    private var groupedItems: [(String, [ClipboardItem])] {
        ClipboardHistoryGrouper.group(filteredItems)
    }

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)
                    TextField("Search...", text: $searchText)
                        .textFieldStyle(.plain)
                }
                .padding(10)

                Divider()

                FilterChipsView(selectedFilter: $selectedFilter)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)

                Divider()

                List(selection: $selectedItem) {
                    ForEach(groupedItems, id: \.0) { group, items in
                        Section(group) {
                            ForEach(items) { item in
                                ClipboardItemRow(item: item, imageStorage: imageStorage)
                                    .tag(item)
                            }
                        }
                    }
                }
                .listStyle(.sidebar)
            }
            .navigationSplitViewColumnWidth(min: 220, ideal: 260, max: 350)
        } detail: {
            if let item = selectedItem {
                HistoryDetailView(
                    item: item,
                    imageStorage: imageStorage,
                    onCopy: {
                        pasteService.copy(item)
                        try? store.updateLastUsed(item)
                    },
                    onTogglePin: {
                        try? store.togglePin(item)
                    },
                    onDelete: {
                        selectedItem = nil
                        try? store.delete(item)
                    }
                )
            } else {
                ContentUnavailableView(
                    "Select an item",
                    systemImage: "clipboard",
                    description: Text("Choose a clipboard item to see its full content.")
                )
            }
        }
    }
}
