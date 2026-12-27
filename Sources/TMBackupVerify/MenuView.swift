//
//  Name:     MenuView.swift
//  Created:  2026-12-27
//  Changed:  2026-12-28
//  By:       J. Lorenz
//  Copyright © 2026 J. Lorenz
//  SPDX-License-Identifier: MIT (see LICENSE)
//
// The main panel with status, restore test and buttons.

import BackupCore
import SwiftUI

/// Main panel, shown both from the menu bar and as a window.
struct MenuView: View {
    @ObservedObject var model: Model
    @ObservedObject var settings = Settings.shared

    /// Status of each destination, the restore test and the buttons.
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("TMBackupVerify").font(.headline)

            if let problem = model.problem {
                Text(problem).foregroundStyle(.red)
                Button(tr("Systemeinstellungen öffnen", "Open System Settings")) { model.openPrivacySettings() }
            } else if model.destinations.isEmpty {
                Text(tr("Kein Time-Machine-Ziel eingerichtet.", "No Time Machine destination set up."))
            }

            ForEach(model.destinations, id: \.name) { destination in
                VStack(alignment: .leading, spacing: 2) {
                    Text(destination.name).bold()
                    Text(description(model.health(destination)))
                    if destination.usesAFP {
                        Text(tr("Nutzt AFP: Ab macOS 27 sind Backups auf dieses Ziel nicht mehr möglich.",
                                "Uses AFP: from macOS 27 on, backups to this destination stop working."))
                            .foregroundStyle(.orange)
                    }
                }
            }

            Divider()

            if model.checking {
                ProgressView()
                Text(model.progress).lineLimit(2).truncationMode(.middle)
                Button(tr("Abbrechen", "Cancel")) { model.cancelRestoreCheck() }
            } else {
                Button(tr("Wiederherstellung testen …", "Test a Restore …")) { model.startRestoreCheck() }
            }
            if let message = model.checkMessage {
                Text(message).foregroundStyle(.red).textSelection(.enabled)
            }
            if let report = model.report {
                Text(tr("\(report.verified.count) in Ordnung, \(report.failed.count) fehlerhaft, \(report.skipped.count) übersprungen",
                        "\(report.verified.count) OK, \(report.failed.count) failed, \(report.skipped.count) skipped"))
                if report.verified.isEmpty && report.failed.isEmpty {
                    Text(tr("Nichts vergleichbar: Der Test sagt nichts aus.", "Nothing to compare: the test tells you nothing.")).foregroundStyle(.orange)
                }
                if report.cancelled {
                    Text(tr("Abgebrochen: Der Test ist unvollständig.", "Cancelled: the test is incomplete.")).foregroundStyle(.orange)
                }
                ForEach(report.failed.prefix(5), id: \.self) { Text($0).foregroundStyle(.red) }
            }

            Divider()
            HStack {
                Button(tr("Einstellungen …", "Settings …")) { Windows.settings() }
                Button(tr("Hilfe", "Help")) { Windows.help() }
                Button(tr("Über …", "About …")) { Windows.about() }
            }
            HStack {
                Button(tr("Aktualisieren", "Refresh")) { model.refresh() }
                Spacer()
                Button(tr("Beenden", "Quit")) { NSApp.terminate(nil) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .frame(width: 340)
    }

    /// Status line for one destination.
    private func description(_ health: Health) -> String {
        switch health {
        case .ok(let days): "✅ " + tr("Letztes Backup ", "Last backup ") + age(days)
        case .stale(let days): "⚠️ " + tr("Letztes Backup ", "Last backup ") + age(days)
        case .never: "⚠️ " + tr("Noch kein Backup gefunden", "No backup found yet")
        }
    }

    /// The age in words, for example "2 days ago".
    private func age(_ days: Int) -> String {
        switch days {
        case 0: tr("in den letzten 24 Stunden", "within the last 24 hours")
        case 1: tr("vor 1 Tag", "1 day ago")
        default: tr("vor \(days) Tagen", "\(days) days ago")
        }
    }
}
