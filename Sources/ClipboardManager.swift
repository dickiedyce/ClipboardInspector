import AppKit
import UniformTypeIdentifiers

struct PasteboardItemInfo: Identifiable {
    let id = UUID()
    let index: Int
    let types: [PasteboardTypeDetail]
}

struct PasteboardTypeDetail: Identifiable {
    let id = UUID()
    let type: NSPasteboard.PasteboardType
    let displayName: String
    let dataSize: Int
    let preview: String
    let rawBytes: String
    let utType: UTType?
    let isText: Bool
}

/// Reads and describes the general pasteboard. `@MainActor` because it is
/// shared with the SwiftUI views (`@Published` state) and `NSPasteboard` is
/// main-thread AppKit; this makes it safe under Swift 6 concurrency.
@MainActor
final class ClipboardManager: ObservableObject {
    @Published var items: [PasteboardItemInfo] = []
    @Published var changeCount: Int = 0

    func refresh() {
        let pb = NSPasteboard.general
        changeCount = pb.changeCount

        guard let pbItems = pb.pasteboardItems else {
            items = []
            return
        }

        items = pbItems.enumerated().map { index, item in
            let types = item.types.map { type -> PasteboardTypeDetail in
                let data = item.data(forType: type)
                let dataSize = data?.count ?? 0

                let preview = makePreview(data: data, type: type)
                let rawBytes = makeHexDump(data: data)

                let utType = UTType(type.rawValue)

                let displayName: String
                if let ut = utType {
                    displayName = ut.localizedDescription ?? ut.identifier
                } else {
                    displayName = type.rawValue
                }

                let isText = (data.flatMap { String(data: $0, encoding: .utf8) }) != nil

                return PasteboardTypeDetail(
                    type: type,
                    displayName: displayName,
                    dataSize: dataSize,
                    preview: preview,
                    rawBytes: rawBytes,
                    utType: utType,
                    isText: isText
                )
            }

            return PasteboardItemInfo(index: index, types: types)
        }
    }

    private func makePreview(data: Data?, type: NSPasteboard.PasteboardType) -> String {
        guard let data = data else { return "(no data)" }

        if let str = String(data: data, encoding: .utf8), !str.isEmpty {
            return String(str.prefix(maxPreviewBytes))
        }

        if isPlistData(data) {
            return formatPlist(data)
        }

        let imageTypes: Set<String> = [
            NSPasteboard.PasteboardType.tiff.rawValue,
            NSPasteboard.PasteboardType.png.rawValue,
            "public.jpeg",
            "public.png",
            "public.tiff",
            "com.apple.icns",
        ]
        if imageTypes.contains(type.rawValue), let image = NSImage(data: data) {
            let rep = image.representations.first
            let w = rep?.pixelsWide ?? Int(image.size.width)
            let h = rep?.pixelsHigh ?? Int(image.size.height)
            return "[Image: \(w) x \(h) px]"
        }

        return "[Binary data: \(data.count) bytes]"
    }

    private func isPlistData(_ data: Data) -> Bool {
        // Check for bplist or XML plist header
        if data.starts(with: [0x62, 0x70, 0x6C, 0x69, 0x73, 0x74]) { return true }
        if let str = String(data: data.prefix(64), encoding: .utf8),
           str.contains("<?xml") && str.contains("plist") { return true }
        return false
    }

    private func formatPlist(_ data: Data) -> String {
        do {
            let obj = try PropertyListSerialization.propertyList(
                from: data, options: [], format: nil
            )
            let prettyData = try PropertyListSerialization.data(
                fromPropertyList: obj, format: .xml, options: 0
            )
            if let str = String(data: prettyData, encoding: .utf8) {
                return String(str.prefix(maxPreviewBytes))
            }
        } catch {}
        return "[Plist: \(data.count) bytes]"
    }

    private func makeHexDump(data: Data?) -> String {
        guard let data = data, !data.isEmpty else { return "" }

        let maxBytes = maxPreviewBytes
        let slice = data.prefix(maxBytes)
        var lines: [String] = []

        for offset in stride(from: 0, to: slice.count, by: 16) {
            let end = min(offset + 16, slice.count)
            let chunk = slice[offset..<end]

            let hex = chunk.map { String(format: "%02x", $0) }
                .enumerated()
                .map { i, h in i == 8 ? " \(h)" : h }
                .joined(separator: " ")

            let ascii = chunk.map { byte -> Character in
                (0x20...0x7E).contains(byte) ? Character(UnicodeScalar(byte)) : "."
            }

            let hexPadded = hex.padding(toLength: 49, withPad: " ", startingAt: 0)
            lines.append(String(format: "%08x  %@  |%@|", offset, hexPadded, String(ascii)))
        }

        if data.count > maxBytes {
            lines.append("... (\(data.count - maxBytes) more bytes)")
        }

        return lines.joined(separator: "\n")
    }

    private var maxPreviewBytes: Int {
        AppSettings.shared.maxPreviewBytes
    }
}