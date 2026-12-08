import SwiftUI
import HouseStyle

/// Settings window for Clipboard Inspector, built on the house-style design
/// system (icon-over-label toolbar navigation, uniform-width `SettingsCard`s).
/// See the HouseStyle repo's STYLE.md for the spec.
struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared

    private enum Pane: SettingsPane {
        case general, inspector

        var id: Pane { self }

        var title: String {
            switch self {
            case .general: return "General"
            case .inspector: return "Inspector"
            }
        }

        var symbolName: String {
            switch self {
            case .general: return "gearshape"
            case .inspector: return "doc.on.clipboard"
            }
        }
    }

    var body: some View {
        SettingsContainer(initialPane: Pane.general) { pane in
            switch pane {
            case .general:
                generalPane
            case .inspector:
                inspectorPane
            }
        }
    }

    // MARK: - General

    @ViewBuilder
    private var generalPane: some View {
        SettingsCard(
            title: "Refresh",
            subtitle: "How the inspector follows clipboard changes."
        ) {
            ToggleField(
                "Auto-refresh",
                caption: "Re-read the clipboard when its contents change. When off, use the refresh button in the inspector.",
                isOn: binding(\.autoRefresh)
            )
            if settings.autoRefresh {
                SettingsRow(
                    "Check every",
                    caption: "How often the inspector polls the pasteboard for changes."
                ) {
                    Stepper(
                        value: binding(\.refreshInterval),
                        in: AppSettings.minRefreshInterval...AppSettings.maxRefreshInterval,
                        step: 0.2
                    ) {
                        Text(intervalText)
                            .monospacedDigit()
                            .frame(width: 56, alignment: .trailing)
                    }
                }
            }
        }

        SettingsCard(title: "About", subtitle: nil) {
            SettingsRow("Clipboard Inspector") {
                Button("About Clipboard Inspector\u{2026}") {
                    ClipboardInspectorAbout.show()
                }
            }
        }
    }

    // MARK: - Inspector

    @ViewBuilder
    private var inspectorPane: some View {
        SettingsCard(
            title: "Previews",
            subtitle: "How much of each pasteboard type is shown in the inspector."
        ) {
            SettingsRow(
                "Preview size",
                caption: "Maximum bytes shown in each preview and hex dump. The full type is still available to copy or save."
            ) {
                Picker("", selection: binding(\.maxPreviewBytes)) {
                    ForEach(AppSettings.previewByteOptions, id: \.self) { bytes in
                        Text(byteLabel(bytes)).tag(bytes)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 120)
            }
        }
    }

    // MARK: - Helpers

    private func binding<T>(_ keyPath: ReferenceWritableKeyPath<AppSettings, T>) -> Binding<T> {
        Binding(
            get: { settings[keyPath: keyPath] },
            set: { settings[keyPath: keyPath] = $0 }
        )
    }

    private var intervalText: String {
        String(format: "%.1fs", settings.refreshInterval)
    }

    private func byteLabel(_ bytes: Int) -> String {
        if bytes < 1024 { return "\(bytes) B" }
        return String(format: "%.0f KB", Double(bytes) / 1024)
    }
}