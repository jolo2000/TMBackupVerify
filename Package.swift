// swift-tools-version: 6.0

//
//  Name:     Package.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Swift package: the logic library, the app and the tests.

import PackageDescription

let package = Package(
    name: "TMBackupVerify",
    platforms: [.macOS(.v14)],
    targets: [
        // Pure logic without a user interface, so it is easy to test.
        .target(name: "BackupCore"),
        .executableTarget(name: "TMBackupVerify", dependencies: ["BackupCore"]),
        .testTarget(name: "BackupCoreTests", dependencies: ["BackupCore"]),
    ]
)
