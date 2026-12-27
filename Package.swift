// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BackupVerify",
    platforms: [.macOS(.v14)],
    targets: [
        // Pure logic without a user interface, so it is easy to test.
        .target(name: "BackupCore"),
        .executableTarget(name: "BackupVerify", dependencies: ["BackupCore"]),
        .testTarget(name: "BackupCoreTests", dependencies: ["BackupCore"]),
    ]
)
