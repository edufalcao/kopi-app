import SwiftUI
import SwiftData
import KeyboardShortcuts
import LaunchAtLogin
import os

struct SettingsView: View {
    @AppStorage("purgeDays") private var purgeDays: Int = 30
    @Environment(\.modelContext) private var modelContext
    @State private var showClearConfirmation = false

    var body: some View {
        TabView {
            generalTab
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            shortcutsTab
                .tabItem {
                    Label("Shortcuts", systemImage: "keyboard")
                }

            storageTab
                .tabItem {
                    Label("Storage", systemImage: "internaldrive")
                }

            aboutTab
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 500, height: 260)
    }

    private var generalTab: some View {
        Form {
            Section("Startup") {
                LaunchAtLogin.Toggle("Launch at login")
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var shortcutsTab: some View {
        Form {
            Section("Customizable") {
                LabeledContent("Toggle Quick Panel") {
                    KeyboardShortcuts.Recorder(for: .toggleQuickPanel)
                }
            }

            Section("Quick Panel Shortcuts") {
                LabeledContent("Filter: All") {
                    Text("⌘1")
                }
                LabeledContent("Filter: Text") {
                    Text("⌘2")
                }
                LabeledContent("Filter: Images") {
                    Text("⌘3")
                }
                LabeledContent("Filter: Pinned") {
                    Text("⌘4")
                }
                LabeledContent("Navigate Items") {
                    Text("↑↓")
                }
                LabeledContent("Paste Selected Item") {
                    Text("⏎")
                }
                LabeledContent("Delete Selected Item") {
                    Text("⌫")
                }
                LabeledContent("Pin / Unpin Selected Item") {
                    Text("⌘P")
                }
                LabeledContent("Close Quick Panel") {
                    Text("⎋")
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var storageTab: some View {
        Form {
            Section("Auto-Purge") {
                Picker("Delete items older than", selection: $purgeDays) {
                    Text("7 days").tag(7)
                    Text("14 days").tag(14)
                    Text("30 days").tag(30)
                    Text("60 days").tag(60)
                    Text("90 days").tag(90)
                }
            }

            Section("Danger Zone") {
                Button("Clear All History", role: .destructive) {
                    showClearConfirmation = true
                }
                .confirmationDialog(
                    "Clear all clipboard history?",
                    isPresented: $showClearConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Clear All", role: .destructive) {
                        clearAllHistory()
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("This will delete all clipboard history including pinned items. This cannot be undone.")
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private var aboutTab: some View {
        Form {
            Section("Application") {
                LabeledContent("Version") {
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                }
            }

            Section("Links") {
                Link(destination: URL(string: "https://edufalcao.com")!) {
                    Label("edufalcao.com", systemImage: "globe")
                }
                Link(destination: URL(string: "https://github.com/edufalcao/kopi-app")!) {
                    Label("GitHub Repository", systemImage: "chevron.left.forwardslash.chevron.right")
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }

    private func clearAllHistory() {
        let imageStorage = ImageStorageService()
        let store = ClipboardStore(modelContext: modelContext, imageStorage: imageStorage)
        do {
            try store.clearAll()
        } catch {
            Log.store.error("Failed to clear history: \(error.localizedDescription)")
        }
    }
}
