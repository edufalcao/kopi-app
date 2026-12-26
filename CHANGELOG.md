# Changelog

All notable changes to Kopi will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/).

## [Unreleased]

## [1.3.0] - 2026-12-26

### Added
- `Esc` closes the quick panel
- The first item is selected when the quick panel opens, or when a search or filter hides the selected item

### Fixed
- The quick panel selection now stays on the same item when the list changes, so `Backspace`, `⌘P` and `Enter` no longer act on a different item
- Search no longer matches every text item for `te` or every pinned item for `pin`
- Hovering a quick panel item no longer scrolls the list, and scrolling with the keyboard no longer moves the selection to the item under the mouse
- The quick panel now closes before pasting, so the paste goes to the app behind it

## [1.2.2] - 2026-12-26

### Security
- Content marked as concealed or transient, such as passwords copied from a password manager, is no longer saved to history

### Fixed
- Copying an image that is already in history now moves it to the top and restarts its auto-purge countdown
- The 500-item history cap now also applies when an image is copied
- Auto-purge now runs every hour while the app is open, not only on launch
- Stored images are no longer lost if the home folder path changes

## [1.2.1] - 2026-08-22

### Fixed
- Deleting the selected item in the quick panel now highlights the item above it instead of clearing the selection
- Arrow up/down in the quick panel search field now navigates the item list
- Return in the quick panel search field now pastes the selected item

## [1.2.0] - 2026-08-22

### Added
- `⌘P` shortcut in the quick panel to pin or unpin the selected item
- Settings Shortcuts tab now lists all fixed quick panel shortcuts (`⌘1`–`⌘4` filters, `↑↓` navigate, `⏎` paste, `⌫` delete, `⌘P` pin) alongside the customizable global toggle

### Changed
- Quick panel footer now includes a settings button and a filter-shortcut hint

## [1.1.0] - 2026-08-22

### Fixed
- Copying an item from history no longer re-captures it as a duplicate entry
- Text items are now deduplicated: copying the same text again bumps the existing entry to the top
- History is capped at 500 items, automatically removing the oldest unpinned entries
- Orphaned image files left behind by past crashes are now cleaned up on launch
- History deletion and pinning now go through `ClipboardStore` instead of duplicating persistence logic in views

### Changed
- Removed the Donate tab from Settings (Buy Me a Coffee link disabled)

### Added
- SwiftData schema migration plan (`KopiSchemaV1`) ahead of future model changes
- Structured logging via `os.Logger` for purge, deletion, clear-all, and clipboard monitor failures
- 17 new unit tests covering date grouping, clipboard capture, image deduplication, self-write handling, and copy/paste behavior

## [1.0.2] - 2026-04-05

### Added
- Mouse hover highlighting on quick panel items — rows now highlight on hover, sharing the same selection state as keyboard navigation
- Website and GitHub repository links in Settings > About tab
- Icon for the "Open History" item in the menu bar context menu

## [1.0.1] - 2026-04-05

### Fixed
- Paste-from-history now ignores only Kopi's own pasteboard write, preventing real clipboard copies from being dropped immediately after a paste
- Search now returns matching image items in the quick panel and history views instead of filtering only by text content
- Pasting from the quick panel now closes the panel consistently instead of relying on focus changes
- `Open History` and `Settings...` from the menu bar now work on the first attempt instead of flashing and disappearing on first activation
- The menu bar `Settings...` action now reuses the native app settings scene and only falls back when an actual settings window is already present

### Changed
- Restored the standard macOS Settings toolbar appearance with per-tab icons
- Reorganized Settings into dedicated `General`, `Shortcuts`, `Storage`, `About`, and `Donate` tabs
- Added a `Donate` tab with a Buy Me a Coffee link
- Added regression tests for pasteboard self-write tracking, shared clipboard item search behavior, first-activation window hiding, deferred status menu actions, and native settings scene presentation
- Updated documentation and release metadata for the consolidated 1.0.1 patch release

## [1.0.0] - 2026-03-31

### Added
- Clipboard monitoring for text and images (0.5s polling via NSPasteboard)
- Quick panel with search, filter chips (All/Text/Images/Pinned), and keyboard navigation
- Global hotkey (Ctrl+Space, customizable) to toggle quick panel
- History window with NavigationSplitView, date grouping, and detail preview
- Pinning system — pinned items persist beyond auto-purge
- Image deduplication via SHA-256 hashing
- Hybrid image storage (blob for <128KB, filesystem for larger)
- Paste from history via CGEvent Cmd+V simulation
- 30-day auto-purge (configurable in Settings)
- Settings window with hotkey customization, purge duration, launch at login
- Context menu on items (Paste, Pin/Unpin, Delete)
- App icon — clipboard on blue-purple gradient
- Accessibility permission prompt on first launch
