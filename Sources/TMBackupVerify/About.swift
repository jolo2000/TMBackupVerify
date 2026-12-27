//
//  Name:     About.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// The About window.

import AppKit
import BackupCore
import SwiftUI

/// Name, version, license and used components.
struct AboutView: View {
    @ObservedObject var settings = Settings.shared

    /// Reads a text value from the app's Info.plist.
    private func info(_ key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "–"
    }

    /// The license text shipped inside the app bundle.
    private var license: String {
        Bundle.main.url(forResource: "LICENSE", withExtension: nil)
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "MIT License"
    }

    /// The content of the About window.
    var body: some View {
        VStack(spacing: 10) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96)
            Text(verbatim: "TMBackupVerify").font(.title.bold())
            Text("Version \(info("CFBundleShortVersionString")) (\(info("CFBundleVersion")))")
                .textSelection(.enabled)
            Text(info("NSHumanReadableCopyright")).font(.callout).foregroundStyle(.secondary)
            Text(tr("Enthält keine fremden Bibliotheken, nur Bestandteile von macOS.",
                    "Contains no third-party libraries, only parts of macOS."))
                .font(.callout).multilineTextAlignment(.center)
            GroupBox(tr("Lizenz (MIT)", "License (MIT)")) {
                ScrollView {
                    Text(verbatim: license).font(.caption).textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading).padding(4)
                }
                .frame(height: 170)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(20)
        .frame(width: 460)
    }
}

