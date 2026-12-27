//
//  Name:     SplashView.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// The splash screen.

import AppKit
import BackupCore
import SwiftUI

/// Icon, name and version, shown briefly at launch.
struct SplashView: View {
    /// Draws the splash screen.
    var body: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 128, height: 128)
            Text(verbatim: "TMBackupVerify").font(.largeTitle.bold())
            Text(tr("Prüft deine Backups", "Checks your backups")).foregroundStyle(.secondary)
            Text("Version \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–")")
                .font(.caption).foregroundStyle(.secondary)
        }
        .frame(width: 360, height: 290)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}
