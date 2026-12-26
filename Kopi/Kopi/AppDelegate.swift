import AppKit
import SwiftUI
import SwiftData
import os

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItemManager: StatusItemManager?
    private var clipboardMonitor: ClipboardMonitor?
    private var hotkeyManager: HotkeyManager?
    private var store: ClipboardStore?
    private var pasteService: PasteService?
    private var historyWindow: NSWindow?
    private var purgeTimer: Timer?
    private let settingsScenePresenter = SettingsScenePresenter()
    private var initialActivationWindowHider = InitialActivationWindowHider()

    var modelContainer: ModelContainer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let container = modelContainer else {
            fatalError("ModelContainer not set before app launch")
        }

        let context = container.mainContext
        let imageStorage = ImageStorageService()
        let store = ClipboardStore(modelContext: context, imageStorage: imageStorage)
        self.store = store

        // Purge old items on launch and then hourly, since the app can stay open for weeks
        purgeOldItems()
        store.cleanupOrphanedFiles()
        purgeTimer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.purgeOldItems()
            }
        }

        // Clipboard monitor
        let monitor = ClipboardMonitor(store: store, imageStorage: imageStorage)
        monitor.start()
        clipboardMonitor = monitor

        // Paste service
        let pasteService = PasteService(monitor: monitor, imageStorage: imageStorage)
        self.pasteService = pasteService

        // Menu bar
        let statusManager = StatusItemManager(modelContainer: container)
        statusManager.setup(store: store, pasteService: pasteService)
        statusManager.onOpenHistory = { [weak self] in
            self?.showHistoryWindow()
        }
        statusManager.onOpenSettings = { [weak self] in
            self?.showSettingsWindow()
        }
        statusItemManager = statusManager

        // Global hotkey
        let hotkey = HotkeyManager()
        hotkey.setup { [weak statusManager] in
            statusManager?.togglePanel()
        }
        hotkeyManager = hotkey

        // Check accessibility permission (needed for CGEvent paste simulation)
        checkAccessibilityPermission()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        // Hide any windows that SwiftUI auto-opened on launch.
        // If the first activation was triggered by an explicit window open,
        // keep that requested window visible.
        if initialActivationWindowHider.shouldHideWindowsOnActivation() {
            for window in NSApp.windows {
                window.orderOut(nil)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        clipboardMonitor?.stop()
        purgeTimer?.invalidate()
    }

    private func purgeOldItems() {
        let purgeDays = UserDefaults.standard.integer(forKey: "purgeDays")
        do {
            _ = try store?.purgeOldItems(olderThanDays: purgeDays > 0 ? purgeDays : 30)
        } catch {
            Log.app.error("Purge failed: \(error.localizedDescription)")
        }
    }

    private func showHistoryWindow() {
        initialActivationWindowHider.prepareForExplicitWindowPresentation()
        NSApp.activate(ignoringOtherApps: true)

        if let window = historyWindow {
            window.makeKeyAndOrderFront(nil)
            return
        }

        guard let container = modelContainer, let pasteService else { return }
        let hostingView = NSHostingView(
            rootView: HistoryView(pasteService: pasteService)
                .modelContainer(container)
        )

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 700, height: 500),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Clipboard History"
        window.contentView = hostingView
        window.center()
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        historyWindow = window
    }

    private func showSettingsWindow() {
        initialActivationWindowHider.prepareForExplicitWindowPresentation()
        NSApp.activate(ignoringOtherApps: true)
        _ = settingsScenePresenter.present()
    }

    private func checkAccessibilityPermission() {
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue(): true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(options)
        if !trusted {
            Log.app.warning("Accessibility permission not granted. Paste simulation will not work until granted.")
        }
    }
}
