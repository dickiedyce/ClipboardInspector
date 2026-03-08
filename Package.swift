// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ClipboardInspector",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ClipboardInspector",
            path: "Sources"
        )
    ]
)
