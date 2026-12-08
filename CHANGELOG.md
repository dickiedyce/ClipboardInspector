# Changelog

All notable changes to `ClipboardInspector` are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

_Nothing yet._

## [1.1.0] — 2026-12-08

### Added

- **HouseStyle settings surface.** A house-style Settings window
  (`SettingsPane` enum → `SettingsContainer` → `SettingsCard`s) opened from the
  popover's **Settings…** item (⌘,), with three preferences: auto-refresh,
  the clipboard polling interval (0.2–5 s), and the preview size (256 B – 16 KB
  per type). Preferences live in `AppSettings` (`UserDefaults`).
- **HouseStyle About box.** `AppAboutInfo` + `AboutWindowController` from the
  HouseStyle package, wired to the popover's **About Clipboard Inspector**
  item and built from the app's own data in `ClipboardInspectorAbout.swift`.
- **Tests.** A `ClipboardInspectorTests` target (swift-testing) covering
  `AppSettings` defaults, clamping, and persistence.

### Changed

- **Swift 6 language mode.** `Package.swift` now declares
  `swift-tools-version: 6.0` and the target uses `.swiftLanguageMode(.v6)`;
  `AppDelegate` and `ClipboardManager` are `@MainActor`-isolated so the
  published state and AppKit calls are compile-time enforced.
- **HouseStyle tokens throughout the inspector.** Fonts, spacing, `cardFill`,
  and `cornerRadius` now come from `HouseStyle` instead of hard-coded values;
  the preview/hex pane and rows follow the house look. Quit moved to the
  popover's footer row beside Settings… and About.
- **Dropped `import Cocoa`** for `import AppKit` (Cocoa is a legacy umbrella
  framework; only AppKit is used). README now states the Swift 6 requirement.

## [1.0.0] — 2026-03-08

### Added

- Initial release: menu bar clipboard inspector with pasteboard type listing,
  text/image previews, plist pretty-printing, hex dumps, copy/save actions,
  and clipboard-change refresh.