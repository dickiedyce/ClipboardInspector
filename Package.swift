// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipboardInspector",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/dickiedyce/HouseStyle", from: "0.2.2")
    ],
    targets: [
        .executableTarget(
            name: "ClipboardInspector",
            dependencies: ["HouseStyle"],
            path: "Sources",
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ClipboardInspectorTests",
            dependencies: ["ClipboardInspector"],
            swiftSettings: [.swiftLanguageMode(.v6)]
        )
    ]
)