import AppKit
import HouseStyle

/// Clipboard Inspector's About box, built on the shared HouseStyle
/// ``AboutView`` / ``AboutWindowController``. The app supplies only its data
/// (name, description, credits) via ``AppAboutInfo``; HouseStyle renders the
/// box and owns the window. Version and build are read from `Bundle.main`'s
/// Info.plist by `AppAboutInfo` (so they stay in sync with the built app).
enum ClipboardInspectorAbout {

    static var info: AppAboutInfo {
        AppAboutInfo(
            name: "Clipboard Inspector",
            description: "A macOS menu bar app that shows exactly what is on your clipboard — every pasteboard type, previews, and raw hex dumps.",
            credits: [
                .init(label: "Inspection", value: "All pasteboard types, plist pretty-printing, hex dumps"),
                .init(label: "Privacy", value: "Everything stays local; no network access"),
                .init(label: "Design system", value: "HouseStyle"),
            ]
        )
    }

    /// Shows (or re-shows) the About box. Must be called from the main actor —
    /// HouseStyle's `AboutWindowController` is `@MainActor`.
    @MainActor
    static func show() {
        AboutWindowController.shared.show(info: info)
    }
}