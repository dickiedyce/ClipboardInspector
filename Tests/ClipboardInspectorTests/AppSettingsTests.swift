import Foundation
import Testing
@testable import ClipboardInspector

/// Tests for `AppSettings` clamping/persistence — the settings surface added
/// with the HouseStyle adoption (v1.1.0).
@MainActor
struct AppSettingsTests {
    private func makeSettings() -> AppSettings {
        let defaults = UserDefaults(suiteName: "ClipboardInspectorTests-\(UUID().uuidString)")!
        return AppSettings(defaults: defaults)
    }

    @Test func defaultsAreCreatedOnInit() {
        let settings = makeSettings()
        #expect(settings.autoRefresh)
        #expect(settings.refreshInterval == 1.0)
        #expect(settings.maxPreviewBytes == AppSettings.defaultMaxPreviewBytes)
    }

    @Test func refreshIntervalIsClamped() {
        let settings = makeSettings()
        settings.refreshInterval = 0.0
        #expect(settings.refreshInterval == AppSettings.minRefreshInterval)
        settings.refreshInterval = 99
        #expect(settings.refreshInterval == AppSettings.maxRefreshInterval)
    }

    @Test func maxPreviewBytesRejectsUnknownValues() {
        let settings = makeSettings()
        settings.maxPreviewBytes = 777
        #expect(settings.maxPreviewBytes == AppSettings.defaultMaxPreviewBytes)
        settings.maxPreviewBytes = 4096
        #expect(settings.maxPreviewBytes == 4096)
    }

    @Test func autoRefreshRoundTrips() {
        let settings = makeSettings()
        settings.autoRefresh = false
        #expect(!settings.autoRefresh)
        settings.autoRefresh = true
        #expect(settings.autoRefresh)
    }
}