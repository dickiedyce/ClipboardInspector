import AppKit
import SwiftUI
import HouseStyle

/// Presents the house-style settings surface in a dedicated window.
///
/// Owns an `NSWindow` and calls main-actor AppKit APIs, so it is `@MainActor`
/// — which also makes the `shared` singleton concurrency-safe in Swift 6.
/// Same pattern as Vocoder and memotoself (we are a bare `NSApplication` app,
/// not a SwiftUI `App` scene, so we host the window ourselves).
@MainActor
final class SettingsWindowController {
    static let shared = SettingsWindowController()

    private var window: NSWindow?

    private init() {}

    func show() {
        if let window {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let hosting = NSHostingController(rootView: SettingsView())
        let window = NSWindow(contentViewController: hosting)
        window.title = HouseStyle.settingsTitle
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 560, height: 460))
        window.center()
        window.isReleasedWhenClosed = false
        self.window = window

        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}