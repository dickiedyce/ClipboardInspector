import Foundation

/// The app's persistent preferences, backed by `UserDefaults`.
///
/// All reads and writes are synchronous and local; the class is `@MainActor`
/// so it is safely shared between the settings window and the inspector view
/// under Swift 6 concurrency.
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private enum Keys {
        static let autoRefresh = "autoRefresh"
        static let refreshInterval = "refreshInterval"
        static let maxPreviewBytes = "maxPreviewBytes"
    }

    static let minRefreshInterval: Double = 0.2
    static let maxRefreshInterval: Double = 5.0

    static let previewByteOptions = [256, 1024, 4096, 16384]
    static let defaultMaxPreviewBytes = 256

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if defaults.object(forKey: Keys.refreshInterval) == nil {
            defaults.set(1.0, forKey: Keys.refreshInterval)
        }
        if defaults.object(forKey: Keys.maxPreviewBytes) == nil {
            defaults.set(Self.defaultMaxPreviewBytes, forKey: Keys.maxPreviewBytes)
        }
    }

    /// Whether the inspector polls the pasteboard for changes (on a timer).
    /// When off, refresh manually from the inspector's refresh button.
    var autoRefresh: Bool {
        get { defaults.object(forKey: Keys.autoRefresh) == nil || defaults.bool(forKey: Keys.autoRefresh) }
        set {
            objectWillChange.send()
            defaults.set(newValue, forKey: Keys.autoRefresh)
        }
    }

    /// Polling interval for auto-refresh, clamped to the supported range.
    var refreshInterval: Double {
        get {
            let value = defaults.double(forKey: Keys.refreshInterval)
            return value == 0 ? 1.0 : min(max(value, Self.minRefreshInterval), Self.maxRefreshInterval)
        }
        set {
            objectWillChange.send()
            defaults.set(min(max(newValue, Self.minRefreshInterval), Self.maxRefreshInterval), forKey: Keys.refreshInterval)
        }
    }

    /// Maximum bytes shown in the preview / hex dump for each type, clamped to
    /// `previewByteOptions`.
    var maxPreviewBytes: Int {
        get {
            let value = defaults.integer(forKey: Keys.maxPreviewBytes)
            return Self.previewByteOptions.contains(value) ? value : Self.defaultMaxPreviewBytes
        }
        set {
            objectWillChange.send()
            defaults.set(Self.previewByteOptions.contains(newValue) ? newValue : Self.defaultMaxPreviewBytes, forKey: Keys.maxPreviewBytes)
        }
    }
}