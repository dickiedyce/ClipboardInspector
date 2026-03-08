import SwiftUI

struct ClipboardInspectorView: View {
    @StateObject private var manager = ClipboardManager()
    @State private var expandedTypes: Set<UUID> = []
    @State private var showHex: Set<UUID> = []
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            if manager.items.isEmpty {
                emptyState
            } else {
                itemsList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { manager.refresh() }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("Clipboard Inspector")
                .font(.headline)

            Spacer()

            Text("Change #\(manager.changeCount)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button(action: {
                expandedTypes.removeAll()
                showHex.removeAll()
                manager.refresh()
            }) {
                Image(systemName: "arrow.clockwise")
            }
            .buttonStyle(.borderless)
            .help("Refresh")

            Button(action: {
                NSApp.terminate(nil)
            }) {
                Image(systemName: "xmark.circle")
            }
            .buttonStyle(.borderless)
            .help("Quit")
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Clipboard is empty")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Items List

    private var itemsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(manager.items) { item in
                    itemSection(item)
                }
            }
            .padding(.vertical, 4)
        }
    }

    @ViewBuilder
    private func itemSection(_ item: PasteboardItemInfo) -> some View {
        if manager.items.count > 1 {
            Text("Item \(item.index + 1)")
                .font(.subheadline.bold())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 4)
        }

        Text("\(item.types.count) type\(item.types.count == 1 ? "" : "s") available")
            .font(.caption)
            .foregroundStyle(.tertiary)
            .padding(.horizontal, 12)
            .padding(.bottom, 4)

        ForEach(item.types) { detail in
            typeRow(detail)
            Divider().padding(.leading, 12)
        }
    }

    // MARK: - Type Row

    private func typeRow(_ detail: PasteboardTypeDetail) -> some View {
        let isExpanded = expandedTypes.contains(detail.id)
        let isHex = showHex.contains(detail.id)

        return VStack(alignment: .leading, spacing: 0) {
            // Type header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.15)) {
                    if isExpanded {
                        expandedTypes.remove(detail.id)
                    } else {
                        expandedTypes.insert(detail.id)
                    }
                }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .frame(width: 10)

                    VStack(alignment: .leading, spacing: 1) {
                        Text(detail.type.rawValue)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.primary)
                            .lineLimit(1)

                        if detail.displayName != detail.type.rawValue {
                            Text(detail.displayName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }

                    Spacer()

                    Text(formatSize(detail.dataSize))
                        .font(.caption)
                        .foregroundStyle(.tertiary)

                    if detail.isText {
                        Button(action: { saveToFile(detail) }) {
                            Image(systemName: "square.and.arrow.down")
                                .font(.caption)
                        }
                        .buttonStyle(.borderless)
                        .help("Save to file")
                    }

                    Button(action: { copyTypeContent(detail) }) {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                    }
                    .buttonStyle(.borderless)
                    .help("Copy this representation")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded content
            if isExpanded {
                VStack(alignment: .leading, spacing: 4) {
                    // Toggle between preview and hex
                    HStack {
                        Picker("View", selection: Binding(
                            get: { isHex },
                            set: { newVal in
                                if newVal { showHex.insert(detail.id) }
                                else { showHex.remove(detail.id) }
                            }
                        )) {
                            Text("Preview").tag(false)
                            Text("Hex").tag(true)
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 160)

                        Spacer()
                    }
                    .padding(.horizontal, 28)

                    ScrollView(.horizontal, showsIndicators: true) {
                        Text(isHex ? detail.rawBytes : detail.preview)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .lineLimit(nil)
                            .padding(8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .background(Color(nsColor: .controlBackgroundColor))
                    .cornerRadius(4)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 8)
                    .frame(maxHeight: 200)
                }
            }
        }
    }

    // MARK: - Helpers

    private func formatSize(_ bytes: Int) -> String {
        if bytes < 1024 { return "\(bytes) B" }
        if bytes < 1024 * 1024 { return String(format: "%.1f KB", Double(bytes) / 1024) }
        return String(format: "%.1f MB", Double(bytes) / (1024 * 1024))
    }

    private func copyTypeContent(_ detail: PasteboardTypeDetail) {
        let pb = NSPasteboard.general
        // Read full data before clearing, since clearing destroys the current contents
        let fullText: String
        if let item = pb.pasteboardItems?.first,
           let data = item.data(forType: detail.type),
           let text = String(data: data, encoding: .utf8) {
            fullText = text
        } else {
            fullText = detail.preview
        }
        pb.clearContents()
        pb.setString(fullText, forType: .string)
    }

    private func saveToFile(_ detail: PasteboardTypeDetail) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "clipboard.txt"
        panel.allowedContentTypes = [.plainText]
        panel.canCreateDirectories = true

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            // Read full data from the pasteboard instead of using the truncated preview
            if let item = NSPasteboard.general.pasteboardItems?.first,
               let data = item.data(forType: detail.type),
               let fullText = String(data: data, encoding: .utf8) {
                try fullText.write(to: url, atomically: true, encoding: .utf8)
            } else {
                try detail.preview.write(to: url, atomically: true, encoding: .utf8)
            }
        } catch {
            let alert = NSAlert(error: error)
            alert.runModal()
        }
    }
}
