// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BackupVerify",
    platforms: [.macOS(.v14)],
    targets: [
        // Reine Logik ohne Oberfläche, deshalb gut testbar.
        .target(name: "BackupCore"),
        .executableTarget(name: "BackupVerify", dependencies: ["BackupCore"]),
        .testTarget(name: "BackupCoreTests", dependencies: ["BackupCore"]),
    ]
)
