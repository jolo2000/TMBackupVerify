//
//  Name:     HelpView.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// The built-in help.

import BackupCore
import SwiftUI

/// The help window.
struct HelpView: View {
    @ObservedObject var settings = Settings.shared

    /// Headings and texts of the help, in the current language.
    private var sections: [(String, String)] {
        [
            (tr("Was macht die App?", "What does the app do?"),
             tr("Sie zeigt, wohin Time Machine sichert und wie alt das letzte Backup ist, und warnt, wenn es zu alt ist.",
                "It shows where Time Machine backs up to and how old the last backup is, and warns you when it is too old.")),
            (tr("Festplattenvollzugriff", "Full Disk Access"),
             tr("Systemeinstellungen → Datenschutz & Sicherheit → Festplattenvollzugriff. TMBackupVerify hinzufügen und neu starten.",
                "System Settings → Privacy & Security → Full Disk Access. Add TMBackupVerify and restart it.")),
            (tr("Wiederherstellung testen", "Test a restore"),
             tr("Wähle einen Ordner. Die App liest bis zu 20 Dateien aus dem neuesten Backup und vergleicht sie mit den Originalen. Über das Netzwerk dauert das einige Minuten.",
                "Pick a folder. The app reads up to 20 files from the latest backup and compares them with the originals. Over a network this takes a few minutes.")),
            (tr("Was bedeutet das Ergebnis?", "What does the result mean?"),
             tr("„Fehlerhaft“: nicht lesbar oder anderer Inhalt. Lösche dann nichts und prüfe die Datei. „Übersprungen“: größer als 50 MB oder seit dem Backup geändert. Der Test ist eine Stichprobe, keine Garantie.",
                "“Failed”: unreadable or different content. Delete nothing and check the file. “Skipped”: larger than 50 MB or changed since the backup. The test is a sample, not a guarantee.")),
            (tr("Kein Symbol in der Menüleiste?", "No icon in the menu bar?"),
             tr("macOS blendet Symbole aus, wenn die Leiste voll ist. Öffne die App erneut, dann erscheint ihr Fenster.",
                "macOS hides icons when the menu bar is full. Open the app again to show its window.")),
            (tr("Hinweis zu AFP", "About AFP"),
             tr("macOS 27 kann nicht mehr auf AFP-Ziele wie die Time Capsule sichern. Richte vor dem Update ein neues Ziel ein.",
                "macOS 27 can no longer back up to AFP destinations such as Time Capsule. Set up a new destination before upgrading.")),
        ]
    }

    /// A scrollable list of the help sections.
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(sections, id: \.0) { title, text in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title).font(.headline)
                        Text(text).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .frame(width: 480, height: 460)
    }
}
