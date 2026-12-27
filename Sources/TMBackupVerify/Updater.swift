//
//  Name:     Updater.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// Check for updates on GitHub.

import AppKit
import BackupCore

/// Asks GitHub for the latest release. Installs nothing by itself.
@MainActor
final class Updater: ObservableObject {
    static let shared = Updater()

    private static let latest = URL(string: "https://api.github.com/repos/jolo2000/TimemachineTMBackupVerify/releases/latest")!

    @Published var status = ""
    @Published var checking = false

    /// Automatically at most once a day, and only if enabled.
    func checkIfDue() {
        let last = UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date
        guard Settings.shared.checkUpdates, Date().timeIntervalSince(last ?? .distantPast) > 86_400 else { return }
        check(manual: false)
    }

    /// Fetches the latest release and reports the result in `status`.
    func check(manual: Bool) {
        guard !checking else { return }
        checking = true
        status = tr("Suche …", "Checking …")
        Task {
            defer { checking = false }
            do {
                let (data, response) = try await URLSession.shared.data(from: Self.latest)
                guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
                let release = try JSONDecoder().decode(Release.self, from: data)
                UserDefaults.standard.set(Date(), forKey: "lastUpdateCheck")
                let current = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0"
                if release.isNewer(than: current) {
                    status = tr("Version \(release.version) ist verfügbar.", "Version \(release.version) is available.")
                    offer(release)
                } else {
                    status = tr("Du hast die neueste Version (\(current)).", "You have the latest version (\(current)).")
                }
            } catch {
                status = tr("Update-Prüfung fehlgeschlagen: ", "Update check failed: ") + error.localizedDescription
            }
        }
    }

    /// Asks the user whether to open the release page.
    private func offer(_ release: Release) {
        // Only open pages on github.com, whatever the response contains.
        guard release.page.scheme == "https", release.page.host == "github.com" else { return }
        let alert = NSAlert()
        alert.messageText = status
        alert.informativeText = tr("Auf der Release-Seite kannst du das neue DMG herunterladen.",
                                   "You can download the new DMG on the release page.")
        alert.addButton(withTitle: tr("Seite öffnen", "Open Page"))
        alert.addButton(withTitle: tr("Später", "Later"))
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(release.page)
        }
    }
}
