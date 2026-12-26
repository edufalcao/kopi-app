# Kopi

<p align="center">
  <img src="Kopi/Kopi/Assets.xcassets/AppIcon.appiconset/icon_256x256.png" width="128" height="128" alt="Kopi Icon">
</p>

<p align="center">
  <strong>A lightweight clipboard manager for macOS</strong><br>
  Text and image history, pinning, global hotkey, and smart search.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2014.6%2B-blue" alt="macOS 14.6+">
  <img src="https://img.shields.io/badge/xcode-16%2B-orange" alt="Xcode 16+">
  <img src="https://img.shields.io/badge/license-GPL--3.0-green" alt="GPL-3.0">
</p>

---

## Why Kopi?

Most clipboard managers for macOS are either paid, closed-source, or text-only. Kopi is a free, open-source alternative that handles both **text and images** — built natively with Swift and SwiftUI.

*"Kopi" means "coffee" in Indonesian and Malay — and it sounds a lot like "copy." Coffee keeps the mind sharp while you work; this app keeps what you copy.*

## Features

- **Clipboard monitoring** — Automatically captures text and images copied from any app (polls every 0.5s)
- **Image support** — Full image history with thumbnails, stored efficiently with hybrid blob/filesystem storage
- **Global hotkey** — Press `Ctrl+Space` to toggle the quick panel from anywhere (customizable)
- **Smart search** — Filter clipboard history by content, type (text/image), or pinned status
- **Pinning** — Pin frequently-used items so they persist beyond the auto-purge window
- **Auto-purge** — Automatically cleans up items older than 30 days (configurable)
- **History cap** — History is limited to 500 items; the oldest unpinned entries are removed first
- **Image deduplication** — SHA-256 hashing prevents duplicate images from cluttering history
- **Text deduplication** — Copying the same text again bumps the existing entry to the top
- **Paste from history** — Click any item to paste it into the active app via simulated Cmd+V
- **History window** — Full browsing experience with master-detail layout and date grouping
- **Launch at login** — Optional, via the Settings panel
- **Menu bar app** — Lives in the menu bar, no Dock icon clutter

## Screenshots

### Quick Panel
Left-click the menu bar icon or press `Ctrl+Space` to open the quick panel:
- Search bar with smart filters (All / Text / Images / Pinned)
- Keyboard navigation: `Up/Down` to navigate, `Enter` to paste, `Backspace` to delete, `Esc` to close
- Shortcut keys: `⌘1`–`⌘4` for filters, `⌘P` to pin/unpin the selected item
- Right-click any item for additional actions (Paste, Pin, Delete)
- Footer with shortcut hints and a settings button

### History Window
Right-click the menu bar icon and select "Open History" for the full browsing experience:
- NavigationSplitView with items grouped by date (Today, Yesterday, etc.)
- Detail pane with full content preview and action buttons (Pin, Copy, Delete)

### Settings
Right-click the menu bar icon and select "Settings..." to configure:
- **General** — Launch at login
- **Shortcuts** — Customize the global hotkey; lists the fixed quick panel shortcuts
- **Storage** — Set auto-purge duration, clear all history
- **About** — App version, website, and repository links

## Requirements

- **macOS 14.6** or later
- **Accessibility permission** — Required for paste simulation (Cmd+V via CGEvent). The app prompts on first launch.

## Installation

### Download a Release

Grab the latest DMG from [GitHub Releases](https://github.com/edufalcao/kopi-app/releases).

### Build from Source

1. Clone the repository:
   ```bash
   git clone https://github.com/edufalcao/kopi-app.git
   cd kopi-app
   ```

2. Open the Xcode project:
   ```bash
   open Kopi/Kopi.xcodeproj
   ```

3. Build and run (`Cmd+R`) in Xcode.

4. Grant **Accessibility permission** when prompted (System Settings > Privacy & Security > Accessibility).

### Dependencies

Kopi uses two Swift packages (resolved automatically by Xcode):

| Package | Author | Purpose |
|---------|--------|---------|
| [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) | Sindre Sorhus | Global hotkey with customizable recorder UI |
| [LaunchAtLogin-Modern](https://github.com/sindresorhus/LaunchAtLogin-Modern) | Sindre Sorhus | Toggle launch at login |

## Architecture

Kopi uses a **hybrid AppKit + SwiftUI** architecture:

```
KopiApp (SwiftUI App)
├── AppDelegate
│   ├── StatusItemManager      — NSStatusItem (menu bar icon), click handling
│   ├── ClipboardMonitor       — Timer-based NSPasteboard polling (0.5s)
│   ├── HotkeyManager          — Ctrl+Space via KeyboardShortcuts
│   └── PasteService            — Write to pasteboard + CGEvent Cmd+V
├── FloatingPanel (NSPanel)
│   └── QuickPanelView          — SwiftUI content via NSHostingView
├── History Window (NSWindow)
│   └── HistoryView             — SwiftUI NavigationSplitView
├── Settings (SwiftUI Settings scene)
│   └── SettingsView            — General, shortcuts, storage, about
└── Services
    ├── ClipboardStore           — SwiftData CRUD, search, purge, history cap
    ├── ImageStorageService      — Hybrid blob/filesystem storage
    └── PasteboardChangeTracker  — Tracks Kopi's own pasteboard writes so they are not re-captured
```

- **AppKit**: `NSStatusItem` (menu bar), `NSPanel` (floating quick panel), `NSWindow` (history)
- **SwiftUI**: All view content, settings window
- **SwiftData**: Persistence with `ClipboardItem` model

### Data Storage

- **Text items**: Stored in SwiftData as strings
- **Small images** (< 128KB): Stored as blobs in SwiftData
- **Large images** (>= 128KB): Saved to `~/Library/Application Support/Kopi/Images/` with a reference in SwiftData
- **Auto-purge**: Non-pinned items older than the configured threshold are deleted on app launch and then every hour
- **History cap**: History is limited to 500 items; the oldest unpinned entries are deleted first

## Usage

| Action | How |
|--------|-----|
| Open quick panel | Left-click menu bar icon or press `Ctrl+Space` |
| Navigate items | `Up/Down` arrow keys |
| Paste selected item | `Enter` or click the item |
| Delete selected item | `Backspace` |
| Filter (All/Text/Images/Pinned) | `⌘1`–`⌘4` |
| Pin/unpin selected item | `⌘P` or right-click |
| Close quick panel | `Esc` |
| Pin/Delete/Paste | Right-click an item for context menu |
| Open history | Right-click menu bar icon > "Open History" |
| Open settings | Right-click menu bar icon > "Settings..." |
| Quit | Right-click menu bar icon > "Quit Kopi" |

## Development

### Running Tests

```bash
xcodebuild -project Kopi/Kopi.xcodeproj -scheme Kopi -destination 'platform=macOS' -only-testing KopiTests test
```

The test suite uses the Swift Testing framework and currently covers 77 tests across 13 suites:
- **ClipboardStore** — CRUD, search, filtering, purge, text/image deduplication, 500-item cap (16 tests)
- **QuickPanelSelection** — Selection movement, hover, scrolling, and deletion logic for the quick panel (17 tests)
- **ImageStorageService** — Blob vs filesystem routing, SHA-256 hashing, file cleanup (7 tests)
- **SettingsScenePresenter** — Native Settings scene routing and fallbacks (6 tests)
- **ClipboardMonitor** — Clipboard capture, self-write skipping, concealed content, image deduplication (7 tests)
- **ClipboardItemSearch** — Shared text and image search/filter behavior for the quick panel and history views (6 tests)
- **ClipboardHistoryGrouper** — Date grouping and sorting for the history window (5 tests)
- **PasteService** — Pasteboard writes, self-write marking, paste simulation, image file fallback (4 tests)
- **PasteboardChangeTracker** — Exact self-write tracking so external clipboard changes are not skipped after paste (3 tests)
- **InitialActivationWindowHider** — First-launch window hiding rules for explicit history/settings opens (2 tests)
- **ClipboardFilter** — Shortcut key-code to filter mapping (2 tests)
- **StatusMenuActionDispatcher** — Deferred status-menu actions so first-open windows are not dismissed (1 test)
- **Smoke coverage** — Base app test target wiring (1 test)

### Project Structure

```
kopi-app/
├── Kopi/
│   ├── Kopi/                    — App source
│   │   ├── Models/              — SwiftData model (ClipboardItem)
│   │   ├── Services/            — Business logic (store, monitor, paste, image storage)
│   │   ├── MenuBar/             — AppKit components (status item, floating panel)
│   │   ├── Views/               — SwiftUI views (panel, history, settings, shared)
│   │   └── Utilities/           — Hotkey manager, logging, window helpers
│   ├── KopiTests/               — Unit tests
│   └── Kopi.xcodeproj/
└── docs/                        — Design specs, implementation plans, release notes
```

## License

This project is licensed under the **GNU General Public License v3.0** — see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) and [LaunchAtLogin-Modern](https://github.com/sindresorhus/LaunchAtLogin-Modern) by [Sindre Sorhus](https://github.com/sindresorhus)
- Inspired by [Maccy](https://github.com/p0deje/Maccy), [Paste](https://pasteapp.io), and other clipboard managers
