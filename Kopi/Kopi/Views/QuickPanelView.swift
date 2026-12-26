import SwiftUI
import SwiftData

struct QuickPanelView: View {
    let store: ClipboardStore
    let pasteService: PasteService
    let onClose: () -> Void
    var onOpenSettings: () -> Void = {}
    let imageStorage = ImageStorageService()

    @Query(sort: \ClipboardItem.createdAt, order: .reverse)
    private var allItems: [ClipboardItem]

    @State private var searchText = ""
    @State private var selectedFilter: ClipboardFilter = .all
    @State private var selection = QuickPanelSelection()
    @FocusState private var isListFocused: Bool

    private var filteredItems: [ClipboardItem] {
        ClipboardItemSearch.filter(
            allItems,
            selectedFilter: selectedFilter,
            query: searchText
        )
    }

    private var selectedItem: ClipboardItem? {
        filteredItems.first { $0.id == selection.selectedID }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search clipboard history...", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12))
                    .onSubmit {
                        pasteSelectedItem()
                    }
                    .onKeyPress(.upArrow) {
                        moveSelection(by: -1)
                        return .handled
                    }
                    .onKeyPress(.downArrow) {
                        moveSelection(by: 1)
                        return .handled
                    }
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            Divider()

            // Filter chips
            FilterChipsView(selectedFilter: $selectedFilter)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)

            Divider()

            // Items list (ScrollView + Buttons instead of List for reliable clicks)
            if filteredItems.isEmpty {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "clipboard")
                        .font(.largeTitle)
                        .foregroundStyle(.quaternary)
                    Text("No items")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 2) {
                            ForEach(filteredItems) { item in
                                Button {
                                    selection.selectedID = item.id
                                    paste(item)
                                } label: {
                                    ClipboardItemRow(item: item, imageStorage: imageStorage)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                }
                                .buttonStyle(.plain)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(selection.selectedID == item.id
                                              ? Color.accentColor.opacity(0.2)
                                              : Color.clear)
                                )
                                .id(item.id)
                                .onHover { isHovered in
                                    if isHovered {
                                        selection.hoverItem(item.id)
                                    }
                                }
                                .contextMenu {
                                    Button("Paste") {
                                        paste(item)
                                    }
                                    Button(item.isPinned ? "Unpin" : "Pin") {
                                        try? store.togglePin(item)
                                    }
                                    Divider()
                                    Button("Delete", role: .destructive) {
                                        try? store.delete(item)
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onChange(of: selection.scrollTargetID) { _, targetID in
                        if let targetID {
                            withAnimation {
                                proxy.scrollTo(targetID, anchor: .center)
                            }
                        }
                    }
                }
                .focusable()
                .focused($isListFocused)
                .focusEffectDisabled()
                .onKeyPress(.upArrow) {
                    moveSelection(by: -1)
                    return .handled
                }
                .onKeyPress(.downArrow) {
                    moveSelection(by: 1)
                    return .handled
                }
                .onKeyPress(.return) {
                    pasteSelectedItem()
                    return .handled
                }
                .onKeyPress(.delete) {
                    deleteSelectedItem()
                    return .handled
                }
            }

            Divider()

            // Keyboard hints
            HStack(spacing: 10) {
                Text("↑↓ Navigate")
                Text("⏎ Paste")
                Text("⌫ Delete")
                Text("⌘1-4 Filter")
                Spacer()
                Button {
                    onOpenSettings()
                } label: {
                    Image(systemName: "gearshape")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Settings")
            }
            .font(.system(size: 11))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .frame(width: 340, height: 480)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        // Also listen for notifications from the NSEvent monitor (backup path)
        .onReceive(NotificationCenter.default.publisher(for: .panelDeleteItem)) { _ in
            deleteSelectedItem()
        }
        .onReceive(NotificationCenter.default.publisher(for: .panelPasteItem)) { _ in
            pasteSelectedItem()
        }
        .onReceive(NotificationCenter.default.publisher(for: .panelSelectFilter)) { note in
            if let filter = note.object as? ClipboardFilter {
                selectedFilter = filter
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .panelTogglePin)) { _ in
            togglePinSelectedItem()
        }
        .onAppear {
            isListFocused = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .panelDidShow)) { _ in
            isListFocused = true
            selection.selectFirst(in: filteredItems.map(\.id))
        }
        .onChange(of: searchText) {
            selection.selectFirstIfHidden(in: filteredItems.map(\.id))
        }
        .onChange(of: selectedFilter) {
            selection.selectFirstIfHidden(in: filteredItems.map(\.id))
        }
    }

    private func deleteSelectedItem() {
        guard let item = selectedItem else { return }
        let id = item.id
        let idsBeforeDelete = filteredItems.map(\.id)
        try? store.delete(item)
        selection.selectAfterDeleting(id, from: idsBeforeDelete)
    }

    private func togglePinSelectedItem() {
        if let item = selectedItem {
            try? store.togglePin(item)
        }
    }

    private func pasteSelectedItem() {
        if let item = selectedItem {
            paste(item)
        }
    }

    private func moveSelection(by offset: Int) {
        selection.moveSelection(by: offset, in: filteredItems.map(\.id))
    }

    private func paste(_ item: ClipboardItem) {
        // Close first, so the simulated ⌘V goes to the app behind the panel.
        onClose()
        pasteService.paste(item)
        try? store.updateLastUsed(item)
    }
}
